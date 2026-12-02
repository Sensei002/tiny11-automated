<#
.SYNOPSIS
    Pins the contract shared by the Standard, Core and Nano builders.

.DESCRIPTION
    The three builders used to carry private copies of logging, prerequisite
    checks, emergency cleanup and ISO assembly. The copies drifted, and each
    drift was a way to publish a broken ISO or to destroy another build's work.
    These tests read the sources and fail if a builder grows its own copy again,
    or if a safety gate is dropped from the shared implementation.

    Run: Invoke-Pester ./tests/Test-SharedInfrastructure.Tests.ps1
#>

BeforeAll {
    $repoRoot = Split-Path -Parent $PSScriptRoot
    $scriptRoot = Join-Path $repoRoot 'scripts'
    $commonPath = Join-Path $scriptRoot 'image-common.ps1'
    $common = Get-Content -LiteralPath $commonPath -Raw
    $builders = @(
        @{ Name = 'Standard'; Path = Join-Path $scriptRoot 'tiny11maker-headless.ps1' }
        @{ Name = 'Core';     Path = Join-Path $scriptRoot 'tiny11coremaker-headless.ps1' }
        @{ Name = 'Nano';     Path = Join-Path $scriptRoot 'nano11builder-headless.ps1' }
    )
    foreach ($builder in $builders) {
        $builder.Source = Get-Content -LiteralPath $builder.Path -Raw
    }
}

Describe 'Shared builder infrastructure' {

    It 'defines Write-Log exactly once, on the host stream' {
        ([regex]::Matches($common, '(?m)^function Write-Log \{')).Count | Should -Be 1
        $common | Should -Match 'Write-Host \$logMessage'
        # Write-Output here is what corrupted every function that logged and
        # returned a value.
        $common | Should -Not -Match 'Write-Output \$logMessage'
    }

    It 'guards the log file under StrictMode' {
        # Dot-sourced from a builder, $script:logFile resolves in the caller's
        # scope. Reading it unguarded throws when a caller has not set it.
        $common | Should -Match 'if \(\$script:logFile\)'
    }

    It 'is dot-sourced by every builder and replaces local copies' {
        foreach ($builder in $builders) {
            $builder.Source | Should -Match '\. "\$PSScriptRoot\\image-common\.ps1"' -Because "$($builder.Name) must load the shared module"
            ([regex]::Matches($builder.Source, '(?m)^function Write-Log \{')).Count | Should -Be 0 -Because "$($builder.Name) must not redefine logging"
            ([regex]::Matches($builder.Source, '(?m)^function Test-Prerequisites \{')).Count | Should -Be 0 -Because "$($builder.Name) must use the shared prerequisite check"
        }
    }

    It 'fails the disk check instead of warning' {
        # The warning-and-continue version let a build run for 40 minutes on a
        # volume that could never hold the image.
        $common | Should -Match 'throw "Only \$\{freeGB\}GB free'
        foreach ($builder in $builders) {
            $builder.Source | Should -Match 'Test-BuildPrerequisites .* -MinimumFreeGB \d+'
            $builder.Source | Should -Match '-SkipDiskCheck:\$SkipDiskCheck'
        }
    }

    It 'only cleans up mounts and hives the build owns' {
        # The old catch block dismounted every mounted image on the machine.
        $common | Should -Match 'function Invoke-EmergencyCleanup'
        $common | Should -Not -Match 'Get-WindowsImage -Mounted \|'
        foreach ($builder in $builders) {
            $builder.Source | Should -Match 'Invoke-EmergencyCleanup -MountPaths @\(\$scratchDir\)'
            $builder.Source | Should -Not -Match 'Get-WindowsImage -Mounted'
        }
    }

    It 'pins the downloaded oscdimg.exe by hash and checks its exit code' {
        $common | Should -Match "OscdimgSha256 = '[0-9A-F]{64}'"
        $common | Should -Match 'Assert-OscdimgHash'
        $common | Should -Match 'function Assert-IsoResult'
        foreach ($builder in $builders) {
            $builder.Source | Should -Match 'Resolve-Oscdimg -ScriptRoot \$PSScriptRoot'
            $builder.Source | Should -Match 'Assert-IsoResult -Path \$outputISO -ExitCode \$oscdimgExit'
        }
    }

    It 'verifies the exported image before assembling the ISO' {
        $common | Should -Match 'function Assert-ExportedImage'
        $common | Should -Match 'winre\.wim'
        # /CheckIntegrity is a modifier, not a command. Passing it alone exits 87
        # on a healthy image - which is exactly what failed three builds in CI.
        $common | Should -Not -Match "dism\.exe /English /CheckIntegrity"
        $common | Should -Match "\$mountArgs \+= '/CheckIntegrity'"
        $common | Should -Match '& dism\.exe @mountArgs'
        foreach ($builder in $builders) {
            if ($builder.Name -eq 'Core') {
                # Core still owns a stricter check: it also warns when a zeroed
                # ReAgent.xml stub survived next to a present winre.wim.
                $builder.Source | Should -Match 'Assert-InstallImageRecoveryConsistent -ImagePath \$wimFilePath'
            } else {
                $builder.Source | Should -Match 'Assert-ExportedImage -ImagePath \$wimFilePath'
            }
            $builder.Source | Should -Match 'Assert-IsoBuildInputs -Root'
        }
    }

    It 'never deletes boot.wim before a verified replacement exists' {
        $nano = ($builders | Where-Object { $_.Name -eq 'Nano' }).Source
        $nano | Should -Not -Match 'Remove-Item -Path \$bootWimPath -Force'
        $nano | Should -Match 'Move-Item -LiteralPath \$finalBootWimPath -Destination \$bootWimPath -Force'
        $nano | Should -Match 'The original boot.wim was not touched'
    }
}

Describe 'Failure handling added after review' {

    BeforeAll {
        $repoRoot = Split-Path -Parent $PSScriptRoot
        $scriptRoot = Join-Path $repoRoot 'scripts'
        $lcu = Get-Content -LiteralPath (Join-Path $scriptRoot 'apply-latest-lcu.ps1') -Raw
        $firstBoot = Get-Content -LiteralPath (Join-Path $scriptRoot 'gaming-firstboot.ps1') -Raw
        $manifest = Get-Content -LiteralPath (Join-Path $scriptRoot 'gaming-profile.ps1') -Raw
        $gui = Get-Content -LiteralPath (Join-Path $repoRoot 'local/gui.ps1') -Raw
    }

    It 'retries a failed update-catalog request' {
        $lcu | Should -Match '\$attempts = 3'
        $lcu | Should -Match 'Start-Sleep -Seconds \(5 \* \$attempt\)'
        $lcu | Should -Match 'Catalog request failed after'
    }

    It 'rejects an update package that is not signed by Microsoft' {
        $lcu | Should -Match 'function Assert-MsuSignature'
        $lcu | Should -Match 'Get-AuthenticodeSignature'
        $lcu | Should -Match "SignerCertificate.Subject -notmatch 'Microsoft'"
        ([regex]::Matches($lcu, 'Assert-MsuSignature -Path \$Destination')).Count | Should -Be 2 -Because 'both aria2c and Invoke-WebRequest must verify the file'
    }

    It 'does not mark a failed gaming first boot as complete' {
        $firstBoot | Should -Match '\$script:MaxAttempts = 3'
        $firstBoot | Should -Match 'Test-Path -LiteralPath \$script:AttemptsFile'
        $firstBoot | Should -Match 'Leaving the completion marker unwritten'
        $firstBoot | Should -Match 'if \(\$script:Failures -gt 0\) \{ exit 1 \}'
    }

    It 'reports counted gaming outcomes in the manifest' {
        $manifest | Should -Match 'What this build actually did'
        $manifest | Should -Match '\$script:GamingStats\.registry'
        $manifest | Should -Match 'not the'
    }

    It 'shows builder stderr and cleans up a cancelled build' {
        $gui | Should -Match 'function Read-ErrorChunk'
        $gui | Should -Match '\$script:State\.LogPath\)\.err'
        $gui | Should -Match 'function Clear-CancelledBuild'
        $gui | Should -Match 'Clear-CancelledBuild'
        $gui | Should -Match 'Dismount-WindowsImage -Path \$_\.Path -Discard'
        $gui | Should -Match '\$script:State\.BuildPlan = \$plan'
    }
}
