<#
.SYNOPSIS
    Shared infrastructure for the Tiny11 headless builders (Standard, Core, Nano).

.DESCRIPTION
    The three builders used to carry their own copies of logging, prerequisite
    checks, emergency cleanup and ISO creation. The copies drifted: the disk-space
    floor differed, only Core verified the exported image, and only some of them
    checked that oscdimg actually succeeded. This file is the single implementation
    they dot-source instead.

    Nothing here knows which variant is building. Variant policy (what to remove,
    which registry tweaks to apply) stays in the builders; only the mechanics that
    must behave identically everywhere live here.

.NOTES
    Dot-source this file after `$logFile` has been assigned. Functions log through
    Write-Host on purpose - see Write-Log.
#>

function Write-Log {
    # Diagnostics must not share the success stream with data.
    #
    # This used to call Write-Output. Every function that logged and then returned
    # a value handed back an array of log lines plus the value, so
    # `if (Remove-TreeForcefully -Path $p)` tested a non-empty array - always true -
    # and the graceful 'keep the original WinSxS' fallback was unreachable. Logging
    # belongs on the host stream; the pipeline carries results only.
    param([string]$Message, [string]$Level = 'INFO')
    $timestamp = Get-Date -Format 'yyyy-MM-dd HH:mm:ss'
    $logMessage = "[$timestamp] [$Level] $Message"
    Write-Host $logMessage

    try {
        if ($script:logFile) {
            Add-Content -Path $script:logFile -Value $logMessage -Encoding UTF8 -ErrorAction SilentlyContinue
        }
    } catch { }
}

function Test-BuildPrerequisites {
    # Admin rights, Windows media and scratch space. The disk check is fatal:
    # warning and continuing used to let a build run for 40 minutes on a volume
    # that could never hold the image, after the source media had already been
    # modified. -SkipDiskCheck exists for a deliberate, watched build on a tight
    # volume.
    param(
        [Parameter(Mandatory = $true)][string]$DriveLetter,
        [Parameter(Mandatory = $true)][string]$ScratchDisk,
        [Parameter(Mandatory = $true)][int]$MinimumFreeGB,
        [Parameter(Mandatory = $true)][string]$BuildName,
        [switch]$SkipDiskCheck
    )

    Write-Log 'Checking prerequisites...'

    $myWindowsID = [System.Security.Principal.WindowsIdentity]::GetCurrent()
    $myWindowsPrincipal = New-Object System.Security.Principal.WindowsPrincipal($myWindowsID)
    $adminRole = [System.Security.Principal.WindowsBuiltInRole]::Administrator
    if (-not $myWindowsPrincipal.IsInRole($adminRole)) {
        Write-Log 'Script must run as Administrator!' 'ERROR'
        throw 'Administrative privileges required'
    }

    if (-not (Test-Path -LiteralPath "$DriveLetter\sources\boot.wim")) {
        Write-Log "boot.wim not found at $DriveLetter\sources\" 'ERROR'
        throw 'Invalid Windows 11 ISO mount point'
    }

    if (-not (Test-Path -LiteralPath "$DriveLetter\sources\install.wim") -and
        -not (Test-Path -LiteralPath "$DriveLetter\sources\install.esd")) {
        Write-Log 'No install.wim or install.esd found' 'ERROR'
        throw 'Windows installation files not found'
    }

    if ($SkipDiskCheck) {
        Write-Log 'Disk-space check skipped (-SkipDiskCheck)' 'WARN'
        Write-Log 'Prerequisites check passed'
        return
    }

    $driveName = $ScratchDisk.Substring(0, 1)
    $disk = Get-PSDrive -Name $driveName -ErrorAction SilentlyContinue
    if (-not $disk) {
        throw "Scratch volume '$driveName': was not found. Pass -SCRATCH with a local drive letter."
    }

    $freeGB = [math]::Round($disk.Free / 1GB, 2)
    Write-Log "Available space on ${driveName}: ${freeGB}GB (minimum for ${BuildName}: ${MinimumFreeGB}GB)"
    if ($freeGB -lt $MinimumFreeGB) {
        throw "Only ${freeGB}GB free on ${driveName}: - a $BuildName build needs at least ${MinimumFreeGB}GB. Free some space, choose another -SCRATCH volume, or pass -SkipDiskCheck to try anyway."
    }

    Write-Log 'Prerequisites check passed'
}

function Invoke-EmergencyCleanup {
    # Releases only the state this build owns.
    #
    # The old catch block walked Get-WindowsImage -Mounted and discarded *every*
    # mount on the machine, so a failure in one build killed a parallel build's
    # mounted image and unloaded its hives. Callers pass the paths and hives they
    # mounted; anything else is somebody else's.
    param(
        [string[]]$MountPaths = @(),
        [string[]]$Hives = @()
    )

    foreach ($path in $MountPaths) {
        if ([string]::IsNullOrWhiteSpace($path)) { continue }
        try {
            $mounted = @(Get-WindowsImage -Mounted -ErrorAction SilentlyContinue |
                Where-Object { $_.Path -eq $path })
            if ($mounted.Count -gt 0) {
                Write-Log "Emergency dismount: $path" 'WARN'
                Dismount-WindowsImage -Path $path -Discard -ErrorAction SilentlyContinue | Out-Null
            }
        } catch {
            Write-Log "Could not dismount ${path}: $_" 'ERROR'
        }
    }

    foreach ($hive in $Hives) {
        if ([string]::IsNullOrWhiteSpace($hive)) { continue }
        try {
            if (Test-Path -LiteralPath "HKLM:\$hive") {
                reg unload "HKLM\$hive" 2>$null | Out-Null
            }
        } catch {
            Write-Log "Could not unload HKLM\${hive}: $_" 'WARN'
        }
    }
}

$script:OscdimgSha256 = 'F5129F313ED7EB46F2677CF522E64264A225F226307ED0DDB52BB14C46E7CFDD'

function Assert-OscdimgHash {
    # The copy served from the Microsoft symbol server is NOT Authenticode-signed,
    # so signature verification cannot be used. It is pinned by hash instead: the
    # URL carries a fixed build id and the payload never changes. A mismatch means
    # a corrupt download (an interrupted run leaves one behind) or tampering, and
    # either way the binary must not be executed elevated.
    param([Parameter(Mandatory = $true)][string]$Path)

    $actual = (Get-FileHash -LiteralPath $Path -Algorithm SHA256).Hash
    if ($actual -ne $script:OscdimgSha256) {
        throw "oscdimg.exe at $Path has SHA256 $actual, expected $script:OscdimgSha256. Delete it and re-run, or install the Windows ADK."
    }
    Write-Log 'Verified oscdimg.exe against the pinned SHA256'
}

function Resolve-Oscdimg {
    # Returns a path to oscdimg.exe, from the ADK when present, otherwise a
    # verified one downloaded next to the builder.
    param([Parameter(Mandatory = $true)][string]$ScriptRoot)

    $arch = $env:PROCESSOR_ARCHITECTURE
    $candidates = @()
    if ($env:OSCDIMG_PATH) { $candidates += $env:OSCDIMG_PATH }

    try {
        $kitsRoot = (Get-ItemProperty -LiteralPath 'HKLM:\SOFTWARE\Microsoft\Windows Kits\Installed Roots' -Name KitsRoot10 -ErrorAction Stop).KitsRoot10
        if ($kitsRoot) {
            $candidates += (Join-Path $kitsRoot "Assessment and Deployment Kit\Deployment Tools\$arch\Oscdimg\oscdimg.exe")
        }
    } catch { }

    $candidates += "C:\Program Files (x86)\Windows Kits\10\Assessment and Deployment Kit\Deployment Tools\$arch\Oscdimg\oscdimg.exe"

    $localPath = Join-Path $ScriptRoot 'oscdimg.exe'
    foreach ($candidate in $candidates) {
        if ($candidate -and (Test-Path -LiteralPath $candidate)) {
            Write-Log "Using oscdimg.exe from $candidate"
            return $candidate
        }
    }

    if (Test-Path -LiteralPath $localPath) {
        try {
            Assert-OscdimgHash -Path $localPath
            Write-Log "Using verified oscdimg.exe from $localPath"
            return $localPath
        } catch {
            Write-Log "Removing the damaged local oscdimg.exe: $_" 'WARN'
            Remove-Item -LiteralPath $localPath -Force -ErrorAction SilentlyContinue
        }
    }

    Write-Log 'ADK not found - downloading oscdimg.exe from Microsoft...'
    $url = 'https://msdl.microsoft.com/download/symbols/oscdimg.exe/3D44737265000/oscdimg.exe'
    Invoke-WebRequest -Uri $url -OutFile $localPath -UseBasicParsing
    try {
        Assert-OscdimgHash -Path $localPath
    } catch {
        Remove-Item -LiteralPath $localPath -Force -ErrorAction SilentlyContinue
        throw
    }
    return $localPath
}

function Assert-IsoBuildInputs {
    # Everything oscdimg needs must exist before it runs. A missing boot file
    # produces an ISO that looks fine and is not bootable, which is only discovered
    # by the person writing it to a USB stick.
    param([Parameter(Mandatory = $true)][string]$Root)

    $missing = @()
    foreach ($relative in @('boot\etfsboot.com', 'efi\microsoft\boot\efisys.bin', 'sources\boot.wim')) {
        if (-not (Test-Path -LiteralPath (Join-Path $Root $relative))) { $missing += $relative }
    }
    if (-not (Test-Path -LiteralPath (Join-Path $Root 'sources\install.wim')) -and
        -not (Test-Path -LiteralPath (Join-Path $Root 'sources\install.esd'))) {
        $missing += 'sources\install.wim or sources\install.esd'
    }

    if ($missing.Count -gt 0) {
        throw "ISO root $Root is missing: $($missing -join ', '). Refusing to build an ISO that cannot boot or cannot install."
    }
}

function Assert-IsoResult {
    # oscdimg's exit code was never checked; only Test-Path was. A run killed
    # mid-write leaves a partial ISO that Test-Path happily accepts.
    param(
        [Parameter(Mandatory = $true)][string]$Path,
        [Parameter(Mandatory = $true)][int]$ExitCode
    )

    if ($ExitCode -ne 0) {
        throw "oscdimg.exe failed (exit $ExitCode). The ISO at $Path was not published."
    }
    if (-not (Test-Path -LiteralPath $Path)) {
        throw "oscdimg.exe reported success but did not produce $Path."
    }

    $sizeGB = [math]::Round((Get-Item -LiteralPath $Path).Length / 1GB, 2)
    if ($sizeGB -lt 1) {
        throw "The ISO at $Path is only ${sizeGB}GB - it looks truncated. Refusing to publish it."
    }
    Write-Log "ISO created successfully: $Path (${sizeGB}GB)" 'SUCCESS'
}

function Assert-ExportedImage {
    # Last gate before the ISO is assembled: the exported install image must mount
    # and must still carry a usable winre.wim. SetupHost stages SafeOS out of the
    # image it is applying; an image without winre.wim installs to ~10% and then
    # dies, on real hardware, after the user has waited through the whole download.
    param(
        [Parameter(Mandatory = $true)][string]$ImagePath,
        [Parameter(Mandatory = $true)][string]$ScratchDisk,
        [switch]$SkipIntegrityCheck
    )

    if (-not (Test-Path -LiteralPath $ImagePath)) {
        throw "Expected the exported image at $ImagePath, but it is not there."
    }
    $imageMB = [math]::Round((Get-Item -LiteralPath $ImagePath).Length / 1MB, 1)
    if ($imageMB -lt 500) {
        throw "$([System.IO.Path]::GetFileName($ImagePath)) is only ${imageMB}MB - it looks truncated. Refusing to publish."
    }

    # Integrity is checked by the mount below, not by a separate /CheckIntegrity
    # call. DISM accepts /CheckIntegrity only as a modifier of capture, export,
    # mount and commit; on its own it exits 87 (ERROR_INVALID_PARAMETER) whether
    # or not the image is damaged. Paired with the mount, it stops the mount when
    # DISM detects corruption. A recovery-compressed .esd does not take the
    # modifier, so for those the read-only mount is the whole check.

    $verifyDir = Join-Path $ScratchDisk 'tiny11-verify'
    if (Test-Path -LiteralPath $verifyDir) {
        Remove-Item -LiteralPath $verifyDir -Recurse -Force -ErrorAction SilentlyContinue
    }
    New-Item -Path $verifyDir -ItemType Directory -Force | Out-Null

    $mountArgs = @('/English', '/Mount-Image', "/ImageFile:$ImagePath", '/Index:1', "/MountDir:$verifyDir", '/ReadOnly')
    if ($SkipIntegrityCheck) {
        Write-Log 'Image integrity check skipped (-SkipIntegrityCheck)' 'WARN'
    } elseif ($ImagePath -notmatch '\.esd$') {
        $mountArgs += '/CheckIntegrity'
    }

    $mounted = $false
    try {
        # Index 1: every exporter re-exports a single index, so the committed file
        # never contains the user's original index (say 6).
        & dism.exe @mountArgs | Out-Null
        if ($LASTEXITCODE -ne 0) {
            throw "DISM could not mount the exported image (exit $LASTEXITCODE). It is corrupt or not a usable WIM; Windows Setup would fail while applying it."
        }
        $mounted = $true

        $winre = Join-Path $verifyDir 'Windows\System32\Recovery\winre.wim'
        if (-not (Test-Path -LiteralPath $winre)) {
            throw "The install image has no winre.wim ($winre). SetupHost has nothing to stage SafeOS from and the install dies at ~10% - refusing to publish this ISO."
        }
        $winreMB = [math]::Round((Get-Item -LiteralPath $winre).Length / 1MB, 1)
        if ($winreMB -lt 100) {
            throw "winre.wim is only ${winreMB}MB - it looks truncated. Refusing to publish this ISO."
        }
        Write-Log "Publish gate passed: image mounts and carries winre.wim (${winreMB}MB)" 'SUCCESS'
    } finally {
        if ($mounted) {
            & dism.exe /English /Unmount-Image "/MountDir:$verifyDir" /Discard | Out-Null
        }
        # A mount DISM refused leaves its scratch mount directory behind, and the
        # next attempt pre-creates nothing - it would then fail on a non-empty
        # directory rather than on the real reason. Dismount anything the verify
        # path still owes before deleting it.
        try {
            if (@(Get-WindowsImage -Mounted -ErrorAction SilentlyContinue | Where-Object { $_.Path -eq $verifyDir }).Count -gt 0) {
                Dismount-WindowsImage -Path $verifyDir -Discard -ErrorAction SilentlyContinue | Out-Null
            }
        } catch { }
        Remove-Item -LiteralPath $verifyDir -Recurse -Force -ErrorAction SilentlyContinue
    }
}
