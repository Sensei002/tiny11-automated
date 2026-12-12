# Tiny11 Automated Builder

[![Build Tiny11](https://github.com/Sensei002/tiny11-automated/actions/workflows/build-tiny11.yml/badge.svg)](https://github.com/Sensei002/tiny11-automated/actions/workflows/build-tiny11.yml)
[![Build Tiny11 Core](https://github.com/Sensei002/tiny11-automated/actions/workflows/build-tiny11-core.yml/badge.svg)](https://github.com/Sensei002/tiny11-automated/actions/workflows/build-tiny11-core.yml)
[![Build Nano11](https://github.com/Sensei002/tiny11-automated/actions/workflows/build-nano11.yml/badge.svg)](https://github.com/Sensei002/tiny11-automated/actions/workflows/build-nano11.yml)
[![Build Tiny11 Core-Gaming](https://github.com/Sensei002/tiny11-automated/actions/workflows/build-tiny11-core-gaming.yml/badge.svg)](https://github.com/Sensei002/tiny11-automated/actions/workflows/build-tiny11-core-gaming.yml)
[![Build Tiny11 Standard-Gaming](https://github.com/Sensei002/tiny11-automated/actions/workflows/build-tiny11-standard-gaming.yml/badge.svg)](https://github.com/Sensei002/tiny11-automated/actions/workflows/build-tiny11-standard-gaming.yml)
[![SourceForge Downloads](https://img.shields.io/sourceforge/dt/tiny11-automated.svg)](https://sourceforge.net/projects/tiny11-automated/files/latest/download)
[![License](https://img.shields.io/badge/license-MIT-blue.svg)](LICENSE)



[![Code of Conduct](https://img.shields.io/badge/code%20of%20conduct-contributor%20covenant-purple.svg)](CODE_OF_CONDUCT.md)

**Automated tools for creating streamlined Windows 11 images with CI/CD support.**

<div align="center">

[🚀 Quick Start](#-quick-start) • [📥 Download](#-downloads) • [📖 Documentation](#-documentation) • [🤝 Contributing](#-contributing) • [💬 Community](#-community)

</div>

---

## 📸 What You Get

Real screenshots from a Tiny11 build — a near-empty, fast, bloat-free Windows 11 running on modest hardware (Intel Core i5-4570 / 8 GB RAM / NVIDIA GTX 950):

<table>
  <tr>
    <td align="center" width="50%">
      <img src="assets/screenshots/01-windows-11-pro-26h2.png" alt="Windows 11 Pro 26H2 in Settings > About"><br>
      <sub><b>Windows 11 Pro, 26H2</b> — build 26300.9457, full edition intact</sub>
    </td>
    <td align="center" width="50%">
      <img src="assets/screenshots/02-disk-footprint-6gb.png" alt="Tiny11 Core-Gaming disk footprint"><br>
      <sub><b>~7 GB install footprint</b> — Tiny11 Core-Gaming, 111 GB free on a 118 GB drive</sub>
    </td>
  </tr>
  <tr>
    <td align="center" width="50%">
      <img src="assets/screenshots/03-disk-footprint-10gb.png" alt="Tiny11 disk footprint with apps installed"><br>
      <sub><b>~10 GB with apps installed</b> — still 107 GB free</sub>
    </td>
    <td align="center" width="50%">
      <img src="assets/screenshots/04-idle-resources.jpg" alt="Tiny11 idle CPU and memory usage in Task Manager"><br>
      <sub><b>Near-idle resources</b> — 3% CPU, 1.8 GB RAM, no background bloat</sub>
    </td>
  </tr>
</table>

> 💡 Footprint varies by variant and edition — **Standard** keeps more, **Core** and **Nano** go lower still. See the **Choose Your Variant** section below.

---

## 📊 Project Stats

- **Current Windows release:** detected live from Microsoft's official download page.
- **Build status:** see the live GitHub Actions badges at the top of this README.
- **Downloads and repository activity:** see the live counters in [Community Stats](#community-stats).

## 🆕 What's New (January 2026)

**🎮 Tiny11 Core-Gaming — new variant:**
- ⚡ **AtlasOS-style power scheme**: no core parking, no USB/PCIe power saving, 100% min processor state (C-State 0 is available as an opt-in toggle, off by default because it caps the boost clock on some hardware)
- 🎯 **Latency-first tweaks**: Game Mode off, Fullscreen Optimizations off, MPO off, mouse acceleration off
- 🔓 **Security mitigations off**: VBS / Memory Integrity / Credential Guard / Spectre-Meltdown
- 🔁 **Reversible**: ships an undo script and a per-build manifest inside the ISO
- 📖 Full details in **[GAMING.md](GAMING.md)**

**🧩 Tiny11 Standard-Gaming — new variant:**
- 🛡️ **Compatibility first**: keeps WinSxS servicing, WebView2, Bluetooth, the Xbox stack, printing and Defender
- ⚡ **Same latency engine**: power scheme, FSO off, MPO off, input/network latency and instant windows
- 🔁 **Reversible**: the compatible preset removes no packages or features, and ships the undo script
- 📖 Full details in **[GAMING.md](GAMING.md#standard-gaming-variant)**

**Windows 11 26H2 Optimizations:**
- ✨ **AI/Recall Removal**: Complete removal of Copilot, Recall, and AI Fabric (~220 MB saved)
- 🛡️ **Enhanced Telemetry Blocking**: Stronger privacy protection with additional registry tweaks
- 🎮 **VRAM Gaming Optimization**: Improved graphics performance through DirectX registry optimizations
- ⚡ **Build-Specific Service Removal**: 4 services (Standard), 13 services (Core), 14 services (Nano)
- 🔄 **Windows Update by variant**: plain Core can pause the intact update stack; Core-Gaming leaves it enabled with stock policies and scheduled tasks; Nano removes the update client binaries

**Total Additional Savings:**
- Standard: ~120 MB
- Core: ~320 MB
- Nano: ~320 MB

---

## 📋 Overview

Tiny11 Automated Builder provides **production-ready PowerShell scripts** to create minimized Windows 11 ISO images by:

✨ **Removing bloatware** (40+ unnecessary apps)  
🔒 **Disabling telemetry** (complete privacy protection)  
⚡ **Optimizing performance** (faster boot, less resource usage)  
🤖 **Full CI/CD automation** (GitHub Actions workflows)  
🛠️ **System requirement bypass** (TPM, CPU, RAM checks removed)

**Three base variants** available: **Standard** (daily use), **Core** (ultra-minimal),
**Nano** (VM testing)

**Two gaming builds** layer the same engine on top: **Core-Gaming** for competitive
esports, and **Standard-Gaming** for a serviceable daily driver that keeps WebView2,
Bluetooth, the Xbox stack and printing. See **[GAMING.md](GAMING.md)**.

### 🙏 Attribution

This project is based on the original [tiny11 builder by ntdevlabs](https://github.com/ntdevlabs/tiny11builder). The headless versions were created by **Sensei002** to enable automated CI/CD builds while preserving all original functionality.

### 📥 Downloads

<a href="https://sourceforge.net/p/tiny11-automated/"><img alt="Download Tiny 11 Releases" src="https://sourceforge.net/sflogo.php?type=18&amp;group_id=3937094" width=200></a>
- **Pre-built ISOs**: [SourceForge](https://sourceforge.net/projects/tiny11-automated/files/) (Primary source)
- **Sensei's Pre Built ISO**: [SourceForge](https://sourceforge.net/projects/tiny11-automated/files/)
- **Release Notes**: [GitHub Releases](https://github.com/Sensei002/tiny11-automated/releases)
- **Source Code**: [GitHub Repository](https://github.com/Sensei002/tiny11-automated)

> ⚠️ **ISO files are hosted on SourceForge only.** GitHub Releases contains release notes and checksums.


### ⚖️ Legal Notice

> **IMPORTANT**: These scripts are for educational and testing purposes only. You **must** have a valid Windows license. Using modified Windows images may violate Microsoft's terms of service. See [LICENSE](LICENSE) and [SECURITY.md](SECURITY.md) for details.

---

## 🚀 Quick Start

### Option 1: Automated Build (GitHub Actions) - Recommended

Perfect for beginners and automated deployments:

1. **Fork** this repository
2. Go to **Actions** tab
3. Choose your workflow:
   - `Build Tiny11` → Standard trimmed Windows 11
   - `Build Tiny11 Core` → Ultra-minimal variant
   - `Build Nano11` → EXTREME minimal (VM only)
   - `Build Tiny11 Core-Gaming` → Core + latency-first gaming profile
   - `Build Tiny11 Standard-Gaming` → Standard + compatible gaming profile
4. Click **"Run workflow"** and configure:
   - Windows ISO URL
   - Edition (Home/Pro/Education)
   - Optional parameters
5. **Download** ISO from Artifacts or [SourceForge](https://sourceforge.net/projects/tiny11-automated/)

**Build time**: 30-80 minutes depending on variant

### Option 2: One-Line Install (Local Builder GUI)

The quickest local build. One command downloads the Tiny11 Local Builder GUI and launches it — no clone, no manual setup:

```powershell
irm https://github.com/Sensei002/tiny11-automated/releases/latest/download/tiny11.ps1 | iex
```

The GUI relaunches itself elevated (only the DISM imaging needs an admin token — the ISO download does not), then walks the build end to end: it **auto-downloads a fresh Windows 11 ISO from Microsoft**, **downloads and injects the latest cumulative update**, applies the Tiny11 treatment, and writes the finished ISO to the folder you pick.

**Requires**: Windows 10/11, PowerShell 5.1+, ~30 GB free disk, an internet connection.

### Option 3: Manual Build (PowerShell)

For advanced users and local builds:

```powershell
# 1. Download or mount Windows 11 ISO
# 2. Note the drive letter (e.g., E:)
# 3. Run PowerShell as Administrator
# 4. Set execution policy
Set-ExecutionPolicy Bypass -Scope Process

# 5. Choose your variant:

# Standard Tiny11 (Recommended for daily use)
.\scripts\tiny11maker-headless.ps1 -ISO E -INDEX 1

# Tiny11 Core (Ultra-minimal, VM/testing only)
.\scripts\tiny11coremaker-headless.ps1 -ISO E -INDEX 6

# Nano11 (EXTREME minimal, VM testing ONLY)
.\scripts\nano11builder-headless.ps1 -ISO E -INDEX 1

# With .NET 3.5 (Core variant only)
.\scripts\tiny11coremaker-headless.ps1 -ISO E -INDEX 1 -ENABLE_DOTNET35
```

**System Requirements**: Windows 10/11, PowerShell 5.1+, 30GB+ free space, Admin rights

---

## ⚠️ Choose Your Variant

<table>
<thead>
  <tr>
    <th>Feature</th>
    <th>🟢 Standard</th>
    <th>🟡 Core</th>
    <th>🔴 Nano</th>
  </tr>
</thead>
<tbody>
  <tr>
    <td><strong>Use Case</strong></td>
    <td>Daily use (with caution)</td>
    <td>Testing, disposable VMs</td>
    <td>VM testing ONLY</td>
  </tr>
  <tr>
    <td><strong>ISO Size</strong></td>
    <td>~3.5-5.5GB</td>
    <td>~3-3.5GB</td>
    <td>~2.5GB</td>
  </tr>
  <tr>
    <td><strong>Bloatware Removal</strong></td>
    <td>✅ 40+ apps</td>
    <td>✅ 40+ apps</td>
    <td>✅ 50+ apps</td>
  </tr>
  <tr>
    <td><strong>Telemetry Disabled</strong></td>
    <td>✅ Complete</td>
    <td>✅ Complete</td>
    <td>✅ Complete</td>
  </tr>
  <tr>
    <td><strong>WinSxS Component Store</strong></td>
    <td>✅ Full</td>
    <td>❌ Minimized</td>
    <td>❌ Minimized</td>
  </tr>
  <tr>
    <td><strong>Windows Recovery</strong></td>
    <td>✅ Intact</td>
    <td>✅ Intact (always kept)</td>
    <td>✅ Intact (always kept)</td>
  </tr>
  <tr>
    <td><strong>Windows Defender</strong></td>
    <td>✅ Included</td>
    <td>⚙️ Disabled (removable via <code>-RemoveDefender</code>)</td>
    <td>❌ Removed</td>
  </tr>
  <tr>
    <td><strong>Serviceability</strong></td>
    <td>✅ Can add features/updates</td>
    <td>❌ Cannot service</td>
    <td>❌ Cannot service</td>
  </tr>
  <tr>
    <td><strong>Printing Support</strong></td>
    <td>✅ Yes</td>
    <td>✅ Yes</td>
    <td>❌ No</td>
  </tr>
  <tr>
    <td><strong>Basic Apps (Notepad, Paint)</strong></td>
    <td>✅ Included</td>
    <td>✅ Included</td>
    <td>❌ Removed</td>
  </tr>
  <tr>
    <td><strong>Build Time</strong></td>
    <td>45-80 min</td>
    <td>30-45 min</td>
    <td>&lt;40 min</td>
  </tr>
</tbody>
</table>

### 💡 Which Should You Choose?

- **🟢 Standard**: Best for most users. Balanced bloat removal with system stability
- **🟡 Core**: Perfect for development VMs, testing environments, disposable systems
- **🔴 Nano**: Absolute minimal testing only. Expect broken features. VM use ONLY.
- **🎮 Core-Gaming**: Core plus a latency-first gaming profile. Built for competitive
  esports on older hardware — see the section below before you use it.
- **🧩 Standard-Gaming**: Standard plus a conservative gaming layer. Keeps WinSxS
  servicing, WebView2, Bluetooth, the Xbox stack, printing and Defender — see the
  section below.
- **🏢 LTSC**: Standard or Core on Windows 11 / Windows 10 Enterprise LTSC media.
  Separate workflows, edition picked by name — see [LTSC.md](LTSC.md).

---

## 🎮 Tiny11 Core-Gaming

An opt-in profile that turns Core into a latency-first gaming build, modelled on what
[AtlasOS](https://github.com/Atlas-OS/Atlas) does. The reference workload is Rainbow Six
Siege on a CPU-bound machine.

> ⚠️ **This is not a safe daily-driver configuration.** It disables VBS, Memory
> Integrity, Credential Guard and the Spectre/Meltdown kernel mitigations, and it
> removes the Xbox stack. That is a deliberate performance trade-off. An undo script
> and a per-build manifest ship inside the image.

### What it applies

| Area | Changes |
|------|---------|
| **Power** | The **Atlas Power Scheme**, reproduced exactly. Verified against the live Atlas scheme, which turns out to be Ultimate Performance plus exactly two overrides. Adds the energy-performance preference and boost policy that HWP/CPPC CPUs actually act on, and no storage-link power saving. A C-State 0 tweak Atlas does *not* do is available behind its own toggle and is **off by default** — it caps the boost clock on some hardware |
| **CPU** | Power throttling off, `SystemResponsiveness` = 10 (AtlasOS value) |
| **Security** | VBS off · HVCI / Memory Integrity off · Credential Guard off · Spectre/Meltdown mitigations off · `hypervisorlaunchtype off` |
| **Latency** | Nagle off · QoS reserved bandwidth 0 · MPO off · mouse acceleration off · DXGI flip model on with VRR optimisation on · USB 3 link power management off |
| **Device latency** | At first boot, on the live machine: **MSI interrupts** with high priority for GPU and NIC, NIC interrupt moderation off, RSS on, EEE / flow control / RSC / LSO off, USB and HID power management off. This is the layer that moves **1% lows** rather than average FPS — see [GAMING.md](GAMING.md#device-latency-and-1-lows) |
| **Display** | Fullscreen Optimizations **off** (true fullscreen exclusive) |
| **Window response** | Animations off, menu/hover delays 400 ms → 0, acrylic transparency off, and the app-close timeouts cut (20 s → 2 s) so windows open and close instantly |
| **Behaviour** | Game Mode **off** (AtlasOS default) · Fast Startup off · Search indexing off · Bluetooth off · printing removed · background apps denied · visual effects off |
| **Xbox** | Xbox Live Auth, Game Save, Networking, Accessory Management, Gaming Services removed |
| **Essentials** | The post-install debloat pass, **baked in and always on**: activity history, BitLocker auto-encryption, location, telemetry, WPBT, OneDrive, Windows AI, Widgets, Store recommendations, device companion apps, the classic right-click and Start layouts, plus **58 services** moved to manual or disabled. Takes a fresh install from ~100–115 processes to **50–65**. No toggle — see [GAMING.md](GAMING.md#the-essentials-pass) |
| **Defender & Update** | Windows Defender / Security **removed outright** — always on for Core-Gaming, not a group toggle. Windows Update and Delivery Optimization stay enabled with stock policies; the workflow applies no pause, service/task lockdown or automatic-restart suppression. See [GAMING.md](GAMING.md#defender-is-removed-core-gaming-leaves-windows-update-enabled) |

Game runtimes (VC++, DirectX 9.0c, .NET Desktop) are deliberately **not** bundled — see
[GAMING.md](GAMING.md#game-runtimes) for why and what to install yourself.

### How to build it

**GitHub Actions** → run the **Build and Release Tiny11 Core-Gaming** workflow. It exposes
the common media/account/build controls plus the gaming preset, C-State exception and
HAGS choice. Windows Update is always left active with stock policies.

**Locally:**

```powershell
# Full Core-Gaming build (Defender removed; Windows Update remains stock/live)
.\scripts\tiny11coremaker-headless.ps1 -ISO E -INDEX 6 -GamingProfile -WindowsUpdateMode live

# Dial specific groups back
.\scripts\tiny11coremaker-headless.ps1 -ISO E -INDEX 6 -GamingProfile -HagsMode off `
    -GamingGroups @{ disable_security_mitigations = $false; disable_mpo = $false }
```

### Customising it

Every tweak lives in [`config/gaming_profile.json`](config/gaming_profile.json) as a
group-tagged data entry — no PowerShell editing required. Adding a registry value is one
JSON object.

### Reverting it

```powershell
# Elevated PowerShell, inside the installed OS
powershell -ExecutionPolicy Bypass -File C:\Windows\Tiny11Gaming\Undo-GamingTweaks.ps1
```

Restores Game Mode, FSO, VBS / Memory Integrity, mitigations, Fast Startup, mouse
acceleration, background apps and the Search / Bluetooth services, and switches the power
plan back to Balanced. Defender removal, the printing features and the removed Xbox
packages are not restorable from inside Windows — the script says so explicitly.

### Read this before using it

- **Frame-time consistency improves more than average FPS.** The biggest single lever is
  disabling VBS/HVCI (commonly quoted at 5–15% on affected titles); the rest is mostly
  1% lows and input latency.
- **Some tweaks are hardware-specific.** HPET / timer settings in particular help some
  rigs and regress others. Benchmark your own machine.
- **BattlEye is unaffected.** R6 Siege via Steam or Ubisoft Connect does not care about
  any of this. Game Pass and Microsoft Store games, however, **will** break.

Full write-up, per-setting rationale and trade-offs: **[GAMING.md](GAMING.md)**.

---

## 🧩 Tiny11 Standard-Gaming

> **Status: implemented.** Run the **Build and Release Tiny11 Standard-Gaming** workflow
> (`.github/workflows/build-tiny11-standard-gaming.yml`), or pass the switches to the
> Standard builder locally. Existing workflows, presets and defaults are untouched.

Standard is the serviceable, daily-driver base. Core-Gaming is the latency-first build
that strips WebView2, WinSxS servicing and Bluetooth. **Standard-Gaming** combines them:
the Standard base plus the existing `gaming-profile.ps1` engine and a conservative preset
(`config/gaming_profile_compatible.json`).

| | Standard | Core-Gaming | Standard-Gaming |
|---|---|---|---|
| Base | Standard | Core | Standard |
| WinSxS servicing | ✅ | ❌ | ✅ |
| WebView2 runtime | ❌ removed | ❌ removed | ✅ kept |
| Bluetooth | ✅ | ❌ | ✅ kept (compatible preset) |
| Xbox stack | ❌ removed | ❌ removed | ✅ kept (compatible preset) |
| Printing | ✅ | ❌ removed | ✅ kept (compatible preset) |
| Defender | ✅ | ❌ | ✅ |
| Windows Update | ✅ serviceable | ✅ enabled (Core not fully serviceable) | ✅ serviceable |
| Gaming tweaks | — | full aggressive set | compatible preset |

The compatible preset leaves VBS/HVCI enabled, keeps the Xbox stack, Bluetooth, printing
and Windows Update serviceable, and enables the low-risk latency tweaks: power scheme,
Fullscreen Optimizations off, MPO off, input latency, network latency and instant window
response. HAGS defaults to `leave` instead of `on`, and Fast Startup/hibernation stay
enabled (see [GAMING.md](GAMING.md#fast-startup-and-hibernation)).

### How to build it

**GitHub Actions** → run **Build and Release Tiny11 Standard-Gaming**. It keeps the
Standard inputs and adds three gaming ones:

```yaml
gaming_preset:       # compatible (default) | aggressive
disable_cpu_idle:    # default false
hags:                # on | off | leave (default)
```

**Locally:**

```powershell
# Compatible preset (the workflow default)
.\scripts\tiny11maker-headless.ps1 -ISO E -INDEX 6 -GamingProfile `
    -GamingProfileFile .\config\gaming_profile_compatible.json `
    -PreserveWebView2 -PreserveXbox

# Aggressive preset on the Standard base
.\scripts\tiny11maker-headless.ps1 -ISO E -INDEX 6 -GamingProfile `
    -PreserveWebView2 -PreserveXbox
```

`-PreserveWebView2` keeps the Edge WebView2 runtime while Edge itself and OneDrive are
still removed. `-PreserveXbox` keeps the Xbox AppX packages so the preset can decide
whether to remove them. The workflow always passes both.

Every tweak lives in the same group-tagged JSON as Core-Gaming, and the revert script is
staged at `C:\Windows\Tiny11Gaming\Undo-GamingTweaks.ps1`.

Full write-up, group-by-group defaults and limitations:
**[GAMING.md → Standard-Gaming variant](GAMING.md#standard-gaming-variant)**.

---

## 🏢 Tiny11 LTSC

Two extra workflows build the same variants on Windows 11 / Windows 10 Enterprise
LTSC media. LTSC is not on Microsoft's public download page, so both take a pasted
ISO URL:

| Workflow | Builder | Serviceable |
|----------|---------|-------------|
| **Build and Release Tiny11 LTSC** | `tiny11maker-headless.ps1` | ✅ Yes |
| **Build and Release Tiny11 Core LTSC** | `tiny11coremaker-headless.ps1` | ❌ No |

**There is no image-index dropdown.** LTSC media carries three images on Windows 11
(Enterprise, IoT Enterprise, IoT Enterprise Subscription) and two on Windows 10, and
the numbers mean different things per ISO. So you pick the edition by name, the
workflow reads the real image table off the mounted ISO, and the builder re-checks the
name before it mounts — a mismatch stops the run instead of shipping the wrong SKU.

```yaml
ltsc_edition: 'Windows 11 IoT Enterprise LTSC'
windows_iso_url: 'https://…'   # direct link, required
```

Editions, indexes, servicing caveats and troubleshooting: **[LTSC.md](LTSC.md)**.

---

## 📁 Repository Structure

```
tiny11-automated/
├── .github/
│   ├── workflows/              # GitHub Actions CI/CD
│   │   ├── build-tiny11.yml
│   │   ├── build-tiny11-core.yml
│   │   ├── build-tiny11-core-gaming.yml   # 🎮 Core + gaming profile
│   │   ├── build-tiny11-standard-gaming.yml # 🧩 Standard + compatible gaming profile
│   │   ├── build-tiny11-ltsc.yml          # 🏢 Standard on LTSC media
│   │   ├── build-tiny11-core-ltsc.yml     # 🏢 Core on LTSC media
│   │   └── build-nano11.yml
│   ├── ISSUE_TEMPLATE/         # Issue templates
│   └── PULL_REQUEST_TEMPLATE.md
├── assets/
│   └── screenshots/            # 📸 Build screenshots shown in the README
├── config/
│   ├── matrix_config.json              # Release-detection / trigger config
│   ├── gaming_profile.json             # 🎮 Every gaming tweak, group-tagged
│   ├── gaming_profile_compatible.json  # 🧩 Compatibility-first preset
│   ├── gaming_power_settings.json      # 🎮 Power scheme + bcdedit definition
│   └── essentials_profile.json         # 🎮 Debloat pass, one entry per checkbox
├── local/                     # WPF GUI, profiles and testable helpers
├── tests/                     # Pester and pytest suites
├── scripts/
│   ├── image-common.ps1                  # 🧱 Shared logging, cleanup and ISO checks
│   ├── tiny11maker-headless.ps1          # ✨ Automated Standard (+ -GamingProfile)
│   ├── tiny11coremaker-headless.ps1      # ✨ Automated Core (+ -GamingProfile)
│   ├── nano11builder-headless.ps1        # ✨ Automated Nano
│   ├── ltsc-edition-catalog.ps1          # 🏢 LTSC editions, indexes and slugs
│   ├── apply-latest-lcu.ps1              # 🔄 Newest cumulative update, from the catalog
│   ├── gaming-profile.ps1                # 🎮 Profile engine (dot-sourced)
│   ├── essentials-profile.ps1            # 🎮 Debloat engine (always on for Core-Gaming)
│   ├── gaming-firstboot.ps1              # 🎮 Runs once as SYSTEM on the target
│   ├── Tiny11-Report.ps1                 # 🎮 Post-install report, ships in the image
│   └── Undo-GamingTweaks.ps1             # 🎮 Revert, shipped inside the image
├── autounattend.xml            # Offline local account + OOBE bypass (Standard/Core)
├── autounattend-nano.xml       # Offline local account + OOBE bypass (Nano)
├── GAMING.md                   # 🎮 Core-Gaming and Standard-Gaming documentation
├── LTSC.md                     # 🏢 LTSC documentation
├── CONTRIBUTING.md             # Contributor guidelines
├── CODE_OF_CONDUCT.md          # Community standards
├── SECURITY.md                 # Security policy
├── ROADMAP.md                  # Project roadmap
├── README.md                   # This file
├── requirements.txt            # Python dependencies for the release tooling
└── LICENSE                     # MIT License
```

---

## 🔧 Script Parameters

### Standard & Core Variants

```powershell
.\tiny11maker-headless.ps1
    -ISO <string>              # Drive letter of mounted ISO (e.g., "E")
    -INDEX <int>               # Image index (1=Home, 4=Education, 6=Pro, 7=Pro N)
    [-ExpectedEdition <string>]# 🏢 Resolve the index by image name instead (LTSC media)
    [-UpdateToLatest]          # 🔄 Install the newest cumulative update before debloating
    [-SCRATCH <string>]        # Optional: Scratch disk (default: script directory)
    [-SkipCleanup]             # Optional: Keep temp files for debugging
    [-AccountSetup <string>]   # Optional: "classic" (default) | "auto-admin"
```

`-ExpectedEdition` turns `-INDEX` into a hint: the image is located by name on the ISO
and the index is corrected to match, so a reordered LTSC release still builds the
edition you asked for. If the name is not on the media at all, the build stops and
prints every image it found. Consumer builds are unaffected — the parameter is
optional and defaults to the old fixed-index behaviour. See [LTSC.md](LTSC.md).

### Core-Only Parameter

```powershell
.\tiny11coremaker-headless.ps1
    [-ENABLE_DOTNET35]         # Enable .NET Framework 3.5 support
    [-RemoveDefender]          # Completely remove Windows Defender / Security (no Antimalware service)
```

`winre.wim` is always kept — there is no parameter to remove it. See
*Install dies at ~10%* below for why.

### 🔄 Staying on the latest build

Microsoft's download page serves a static ISO: build 26300.9457 while Windows Update is
already at 26300.9807. Every image built from that media ships weeks behind, missing the
security fixes and the feature bits that arrive inside cumulative updates.

`-UpdateToLatest` closes that gap without replacing the ISO pipeline. After the image is
mounted, and before anything is removed, `scripts/apply-latest-lcu.ps1`:

1. maps the image build to the catalog's product name (`26300` → `Windows 11, version 26H2`)
2. asks the Microsoft Update Catalog for the newest cumulative update
3. downloads it, plus the checkpoint prerequisite when the catalog lists one
4. applies it with `DISM /Add-Package`
5. re-reads the kernel version to prove the build actually moved

It runs **before** the debloat passes, so the removals act on the final payload, and
**before** `Optimize-WinSxS`, which deletes the servicing stack that `Add-Package` needs.
All six build workflows expose it as `update_to_latest`, a tri-state
(`required` / `best-effort` / `off`) that defaults to `required`.

- `required` (default) — the build fails if the update cannot be applied, so a published
  image is always the current build.
- `best-effort` — same download and apply, but a failed update publishes the image at its
  base build instead of failing.
- `off` — skip the cumulative update entirely.

Cost: roughly 5 GB of download and 20–40 minutes per build (except `off`). That is not a
small delta —
Microsoft has shipped full-payload cumulative updates since 2023, so the `.msu` is
around 4.5 GB on its own.

`required` makes a missing update, a failed download, insufficient disk or a package the
image rejects fatal. `best-effort` logs a warning and the build continues at its base
build. Calling the script directly with `-RequireUpdate` is the same as `required`.

Two honest caveats:

- **Core is non-serviceable either way.** Patching freezes 9807 into the image instead of
  9457 — worth having, but it is a one-shot improvement, not ongoing servicing. Standard
  and LTSC gain more, because those images stay serviceable.
- **Not every build has a catalog entry.** Windows 10 LTSC 2021 updates are titled
  "Windows 10 Version 21H2" and carry no build number, which the parser handles. An
  unmapped build family is skipped with a warning rather than guessed at.

### Core-Gaming Parameters

```powershell
.\tiny11coremaker-headless.ps1
    -GamingProfile             # Enable the Core-Gaming profile
    [-GamingProfileFile <path>]# Profile JSON (default: config/gaming_profile.json)
    [-GamingGroups <hashtable>]# Per-group overrides, e.g. @{ disable_mpo = $false }
    [-HagsMode <on|off|leave>] # HAGS. Default: on
```

`-GamingGroups` accepts any of these keys (they match the workflow inputs):

```
atlas_power_scheme            disable_cpu_idle          disable_security_mitigations
remove_xbox_gaming_stack      strip_background_noise    disable_fast_startup
network_latency_tweaks        disable_mpo               latency_input_tweaks
disable_fso                   disable_game_mode         disable_printing
```

See **[GAMING.md](GAMING.md)** for what each group does and what it breaks.

### Standard-Gaming Parameters

The Standard builder takes the same gaming switches as Core, plus two preservation
switches. They are opt-in, so an existing Standard invocation is unchanged:

```powershell
.\tiny11maker-headless.ps1
    -GamingProfile                # Enable the gaming layer on the Standard base
    [-GamingProfileFile <path>]   # Default: config/gaming_profile.json
    [-GamingGroups <hashtable>]   # Per-group overrides
    [-HagsMode <on|off|leave>]    # Default: leave (Core defaults to on)
    [-PreserveWebView2]           # Keep Edge WebView2; Edge and OneDrive still go
    [-PreserveXbox]               # Keep Xbox AppX so the profile decides
```

The **Build and Release Tiny11 Standard-Gaming** workflow always passes
`-GamingProfileFile config/gaming_profile_compatible.json`, `-PreserveWebView2` and
`-PreserveXbox` unless you pick the `aggressive` preset. The image keeps WinSxS servicing,
Bluetooth, Defender and Windows Update throughout; the compatible preset adds only the
low-risk latency groups.

### Account Setup (Standard, Core & Nano)

`-AccountSetup` controls how the local account is created on first boot, and
applies to Standard, Core and Nano builders:

| Value | Behaviour |
|-------|-----------|
| `classic` *(default)* | OOBE runs offline so you create your own local account. No Microsoft account or network is required. |
| `auto-admin` | Pre-creates a local administrator called `Admin` with a blank password, auto-logon on first boot, OOBE skipped entirely. |

Either way the install stays fully offline: `DynamicUpdate` is disabled and
`BypassNRO` / `DisableOnline` are set, so Setup never reaches a Microsoft
account screen.


### Nano Variant

```powershell
.\nano11builder-headless.ps1
    -ISO <string>              # Drive letter of mounted ISO
    -INDEX <int>               # Image index
    [-SCRATCH <string>]        # Optional: Scratch disk
    [-SkipCleanup]             # Optional: Keep temp files
```

`winre.wim` is always kept here too — the Nano builder has no removal path.

### Examples

```powershell
# Basic build - Windows 11 Home Standard
.\scripts\tiny11maker-headless.ps1 -ISO E -INDEX 1

# Professional Edition Core with .NET 3.5
.\scripts\tiny11coremaker-headless.ps1 -ISO E -INDEX 6 -ENABLE_DOTNET35

# Core build targeting real hardware (WinRE is always preserved, so 24H2/25H2/26H2 install cleanly)
.\scripts\tiny11coremaker-headless.ps1 -ISO E -INDEX 6

# Core build with Windows Defender / Security completely removed (no Antimalware service)
.\scripts\tiny11coremaker-headless.ps1 -ISO E -INDEX 6 -RemoveDefender

# Classic setup: create your own local account with your own name during OOBE
.\scripts\tiny11maker-headless.ps1 -ISO E -INDEX 1 -AccountSetup classic

# Nano build (WinRE is preserved here too - no switch exists)
.\scripts\nano11builder-headless.ps1 -ISO E -INDEX 1

# Custom scratch drive (useful for limited C:\ space)
.\scripts\tiny11maker-headless.ps1 -ISO E -INDEX 1 -SCRATCH D

# Debug mode (keeps temporary files)
.\scripts\tiny11maker-headless.ps1 -ISO E -INDEX 1 -SkipCleanup
```

---

## 📦 What Gets Removed?

### 🗑️ Bloatware Apps (40-50+ removed)

<details>
<summary><strong>Click to expand full list</strong></summary>

**Productivity & Entertainment:**
- Microsoft Teams
- OneDrive
- Microsoft Edge
- Xbox Game Bar & Gaming Services
- Clipchamp Video Editor
- Paint 3D
- 3D Viewer
- Mixed Reality Portal

**Information & News:**
- Weather
- News
- Maps
- Bing Search

**Communication:**
- Skype
- Cortana
- People App
- Your Phone (Phone Link)
- Outlook for Windows (new)

**AI Features (Windows 11 25H2+):**
- Windows Copilot (AI Assistant)
- Windows Recall (AI Snapshots)
- AI Fabric Service
- CoreAI Components

**Office & Productivity:**
- Office Hub
- Power Automate
- Solitaire Collection
- Sticky Notes
- To Do

**Utilities:**
- Get Help
- Get Started (Tips)
- Feedback Hub
- Quick Assist
- DevHome

**Media:**
- Media Player
- Sound Recorder
- Photos
- Camera (Nano only)

**Additional (Nano only):**
- Notepad
- Paint
- Windows Terminal

</details>

### 🔧 System Components Removed

- Internet Explorer (legacy package)
- Windows Media Player (legacy)
- WordPad
- Math Input Panel
- Steps Recorder
- LA57 CPU compatibility layer
- Language features (OCR, Speech, Handwriting)
- Windows Defender (Nano by default; Core via `-RemoveDefender` / the `remove_defender` workflow input; always removed on Core-Gaming)
- Windows Update — **not removed by default**. Plain Core can ship the stack paused using `pause_windows_update`; Core-Gaming leaves it enabled with stock policies and automatic restarts. `-WindowsUpdateMode removed` remains an explicit non-serviceable option on the Core builder
- Printer drivers (Nano only)
- Scanner/MFD drivers (Nano only)

### ⚙️ Registry Optimizations Applied

<details>
<summary><strong>Click to expand optimizations</strong></summary>

**System Requirements:**
- TPM 2.0 requirement bypass
- Secure Boot requirement bypass
- CPU compatibility check bypass
- RAM requirement bypass (allows <4GB)

**Privacy & Telemetry:**
- All telemetry endpoints disabled
- Enhanced diagnostic data blocking
- Activity history disabled
- Location services disabled
- Advertising ID disabled
- Device name excluded from telemetry
- Feedback notifications disabled

**AI & Privacy (NEW - Windows 11 25H2):**
- Windows AI data analysis completely disabled
- Copilot AI assistant fully removed
- Recall snapshot feature blocked
- AI Fabric service disabled

**User Experience:**
- Sponsored apps blocked
- Consumer features disabled
- Reserved storage disabled
- BitLocker encryption disabled
- Windows Search indexing optimized
- Chat icon removed from taskbar
- Widgets disabled
- Cortana startup disabled

**Performance (NEW):**
- VRAM allocation optimized for gaming
- Non-essential services disabled (4-13 depending on variant)
- Diagnostic services removed
- Telemetry services disabled

**Update & Cloud:**
- Windows Update is **paused on plain Core by default**; Core-Gaming leaves it active and unpaused. Both retain the update stack, but Core's minimized WinSxS can prevent later servicing
- Windows Update binaries removed on Nano only (NON-SERVICEABLE)
- OneDrive backup prompts disabled
- Teams auto-install blocked
- New Outlook installation blocked

</details>

---

## 💾 System Requirements

### For Building ISOs

| Requirement | Minimum | Recommended |
|------------|---------|-------------|
| **Operating System** | Windows 10 | Windows 11 |
| **PowerShell** | 5.1 | 7.0+ |
| **RAM** | 8GB | 16GB+ |
| **Free Disk Space** | 20GB | 40GB+ |
| **Processor** | Dual-core | Quad-core+ |
| **Permissions** | Administrator | Administrator |
| **Network** | For oscdimg.exe download | Stable connection |

**Additional Requirements:**
- Windows ADK (optional, oscdimg.exe auto-downloaded if missing)
- Valid Windows 11 ISO file
- Antivirus temporarily disabled (optional, may interfere)

### For Running Built ISOs

**✅ System requirements are bypassed!** Tiny11 can run on:

- **CPU**: Any x64/ARM64 processor (Pentium, Core 2 Duo, etc.)
- **RAM**: 1GB minimum (2GB+ recommended)
- **Storage**: 10GB minimum (20GB+ recommended)
- **TPM**: Not required (completely bypassed)
- **Secure Boot**: Not required (bypassed)
- **UEFI/BIOS**: Both supported

**✨ Perfect for:**
- Old laptops (2010+)
- Low-spec hardware
- Virtual machines
- Testing environments
- Educational purposes

---

## 💿 Ventoy Support & Offline Setup

### 🖥️ Booting a Tiny11 ISO from Ventoy

ISOs built by this project boot straight from Ventoy in its **default (non-wimboot)
mode** — no Rufus, no extracted USB stick, no manual patching. Verified booting into
Windows Setup on Windows 11 26H2, for both Standard and Core.

If you are on an older build and see:

> *"A media driver your computer needs is missing. This could be a DVD, USB, or Hard disk driver."*

…that was a bug in this project, and it is fixed. **Rebuild your ISO** (or grab a fresh
release) — nothing about your Ventoy stick needs to change.

#### What the bug was

The wording is misleading: it is **not** a missing disk driver. It means the
**virtual optical drive never came up**.

Ventoy does not extract a Windows ISO. It boots the ISO's own `boot.wim` and injects
`vtoyjump.exe` into that Windows PE. `vtoyjump` mounts the ISO as a virtual drive, and
only then does `setup.exe` start and read `\sources\install.wim` from it. If `vtoyjump`
never runs, Setup finds no media and reports a missing driver.

Because that injection rides on the WinPE setup launch chain, changes a builder makes
inside `boot.wim` can break it. Two did:

| Change | Why it broke Ventoy |
|--------|---------------------|
| `HKLM\SYSTEM\Setup\CmdLine` was overwritten with a bare `X:\sources\setup.exe` | That registry value is the hook Ventoy's patcher matches. Overwriting it stopped `vtoyjump` from running, so no virtual drive appeared. **Core-only** — which is why Standard kept working. |
| A `ReAgent.xml` was created inside `boot.wim` where the stock image has none | Adding files to `boot.wim` makes it diverge from Microsoft's boot media — exactly what Ventoy inspects and patches. Only pre-existing files are patched now. |

Fixed in commit
[`8ae6bd9`](https://github.com/Sensei002/tiny11-automated/commit/8ae6bd9).

#### If it ever stops working again

Press **`Shift+F10`** at the error and run:

```
diskpart
list volume
exit
type X:\Windows\System32\ventoy\vtoype.log
```

* **No virtual DVD drive in `list volume`** → `vtoyjump` never ran, so the problem is
  the `boot.wim` patch rather than the ISO contents.
* **`vtoype.log`** records what `vtoyjump` did and why a mount failed. It is the log
  the Ventoy author asks for in bug reports — please attach it to any issue.
* **`Ctrl+W`** at the Ventoy menu switches to **wimboot** mode, a completely different
  boot path worth trying as a workaround.

Also worth checking:

| Check | Why it matters |
|-------|----------------|
| Ventoy **1.1.07 or newer** | Older releases have known virtual-drive bugs |
| Data partition is **NTFS**, not exFAT | exFAT is a documented cause of this error |
| The ISO is **not** on the 32 MB `VTOYEFI` partition | Ventoy only scans the first, large partition |
| Core/Nano on real hardware: nothing to set | WinRE is always kept. Removing `winre.wim` breaks real-hardware installs on 24H2+ at ~10%, so the builders no longer offer a way to remove it — see *Install dies at ~10%* below |

The build now also refuses to emit an ISO whose `sources\` has no usable
`install.wim`/`install.esd`, because that failure looks identical to this one. If a
build stops with *"Refusing to build an ISO…"*, the image export step failed — attach
the build log (`scripts/*.log`, kept by running the workflow with `skip_cleanup: true`).

#### Install dies at ~10% with `0x80070003`

Setup got past "Copying Windows files", reached roughly 10%, then failed. That is
SetupHost trying to stage the recovery environment while it applies the image.

SetupHost stages SafeOS out of the install image it is applying. A build with no
`winre.wim` has nothing to stage, and the install aborts at ~10%.

Two workarounds were tried, and both failed on real hardware:

* delete `winre.wim` and leave the stock `ReAgent.xml` — Setup chased a file that was
  not on the media (`0x80070003`);
* delete `winre.wim` and zero `ReAgent.xml` — still died at 10%.

So WinRE removal was deleted from the builders entirely. There is no `-PreserveWinRE`
switch, no `preserve_winre` workflow input, and no removal code left:

* `winre.wim` stays in the image, with Microsoft's own `ReAgent.xml` beside it;
* both builders refuse to export an image that has no `winre.wim`;
* the Core builder mounts the exported image read-only before the ISO is assembled and
  fails the build if `winre.wim` is missing or truncated.

If you are holding an ISO built before this change, rebuild it — the old one cannot be
patched after the fact without re-exporting the image.


### 🪟 Local Account — Offline, Out of the Box

Every ISO built here installs **with no internet connection and no Microsoft
account**. There is nothing to type at `Shift+F10` and no `BYPASSNRO` dance.

Two account modes are available — pick one with the `account_setup` workflow
input, or `-AccountSetup` on the builders:

- **`classic`** *(default)* — OOBE runs offline and you create your own local account.
- **`auto-admin`** — the account described below is created for you and OOBE is skipped entirely.
The table below describes the optional `auto-admin` mode:

| Setting | Value |
|---------|-------|
| Account name | `Admin` |
| Type | Local administrator |
| Password | *(blank)* |
| Auto-logon | On for the first boot, then turns itself off |
| Network during setup | Not required — `DynamicUpdate` is disabled, so Setup never contacts Windows Update |

This works on 24H2, 25H2 and 26H2, where Microsoft has progressively removed the old
`OOBE\BYPASSNRO` shortcut. The mechanism is a **pre-created local account** declared
in the answer file (`oobeSystem` → `LocalAccounts`), backed up by `BypassNRO=1` and
`DisableOnline=1` written into the image registry. The OOBE wizard is skipped
entirely.

**Changing the account name or password.** Edit `autounattend.xml` (Standard/Core) or
`autounattend-nano.xml` (Nano). Keep these values in sync:

```xml
<Name>Admin</Name>
<DisplayName>Admin</DisplayName>
...
<Username>Admin</Username>   <!-- inside <AutoLogon> -->
```

To set a password, put it in `<Password><Value>` and leave `<PlainText>true</PlainText>`,
then delete the `<AutoLogon>` block.

> **Note:** the builders rewrite `/IMAGE/INDEX` inside the answer file to match the
> `-INDEX` you selected, so a Pro or Education build installs that edition unattended
> instead of silently falling back to Home.

---

## 🏗️ GitHub Actions Workflows

### Automated Builds via CI/CD

Every variant supports automated building through GitHub Actions:

#### 1. Build Tiny11 (Standard)
**File**: `.github/workflows/build-tiny11.yml`

**Inputs:**
```yaml
windows_iso_url:        # Windows 11 ISO download URL
  required: true
  
image_index:            # Windows edition
  type: choice
  options: [1, 4, 6, 7]  # Home, Education, Pro, Pro N
  
skip_cleanup:           # Debug mode (keep artifacts)
  type: boolean
  default: false

account_setup:          # 🆕 Local account setup
  type: choice
  options: [classic, auto-admin]
  # auto-admin = automatically create the local account "Admin" (OOBE skipped)
  # classic    = you create your own local account with your name during setup
  default: classic
```

#### 2. Build Tiny11 Core (Ultra-Minimal)
**File**: `.github/workflows/build-tiny11-core.yml`

**Inputs:**
```yaml
windows_iso_url:        # Same as Standard
image_index:            # Same as Standard
skip_cleanup:           # Same as Standard
enable_dotnet35:        # 🆕 Enable .NET Framework 3.5
  type: boolean
  default: false
# WinRE is always preserved. There is no preserve_winre input any more: every build
# that removed it failed to install at ~10% with 0x80070003.

remove_defender:        # 🆕 Completely remove Windows Defender / Security
  type: boolean
  default: false
  # No Antimalware service will be present in the finished image
  # Redundant on Core-Gaming, which always removes Defender

account_setup:          # 🆕 Local account setup
  type: choice
  options: [classic, auto-admin]
  # auto-admin = automatically create the local account "Admin" (OOBE skipped)
  # classic    = you create your own local account with your name during setup
  default: classic
```

#### 3. Build Nano11 (EXTREME Minimal)
**File**: `.github/workflows/build-nano11.yml`

**Inputs:**
```yaml
windows_version:        # Version string (24H2, 25H2, etc.)
  required: true
  
windows_iso_url:        # Same as above
image_index:            # Same as above
language:               # Language name (English, etc.)
  default: "English"
  
skip_cleanup:           # Same as above
# WinRE is always preserved. There is no preserve_winre input any more.
```

#### 4. Build Tiny11 Standard-Gaming 🧩
**File**: `.github/workflows/build-tiny11-standard-gaming.yml`

Accepts the same core inputs as **Build Tiny11** (`windows_version`, `windows_iso_url`,
`windows_build`, `image_index`, `language`, `skip_cleanup`, `account_setup`,
`update_to_latest`) plus three gaming inputs:

```yaml
gaming_preset:        # type: choice
  options: [compatible, aggressive]
  default: compatible # aggressive reuses config/gaming_profile.json

disable_cpu_idle:     # type: boolean, default: false
hags:                 # type: choice
  options: [on, off, leave]
  default: leave      # Standard already ships HwSchMode=2
```

The workflow always passes `-PreserveWebView2` and `-PreserveXbox`, and verifies
`scripts/tiny11-standard-gaming-buildinfo.json` so a build that silently skipped the
gaming layer fails instead of publishing a plain Standard ISO under a gaming name.

Full details: **[GAMING.md → Standard-Gaming variant](GAMING.md#standard-gaming-variant)**

#### 5. Build Tiny11 Core-Gaming 🎮
**File**: `.github/workflows/build-tiny11-core-gaming.yml`

Accepts **every input from Build Tiny11 Core** (`windows_version`, `windows_iso_url`,
`windows_build`, `image_index`, `language`, `skip_cleanup`, `enable_dotnet35`,
`remove_defender`, `account_setup`) plus one toggle per gaming group:

```yaml
hags:                       # type: choice
  options: [on, off, leave] # default: on

# Each of these is a boolean, default: true - except disable_cpu_idle, default: false
atlas_power_scheme:         # AtlasOS-style power scheme
disable_cpu_idle:           # Force C-State 0 (default FALSE - caps boost clock on some CPUs)
disable_security_mitigations: # VBS / HVCI / Credential Guard / Spectre-Meltdown off
remove_xbox_gaming_stack:   # Removes Xbox + Gaming Services (breaks Game Pass)
strip_background_noise:     # Search indexing, Bluetooth, background apps, ...
instant_windows:            # Fastest window open/close: animations + delays off, close timeouts cut
disable_fast_startup:       # Hibernation + Fast Startup off
network_latency_tweaks:     # Nagle off, QoS reserved bandwidth 0
disable_mpo:                # Multi-Plane Overlay off
latency_input_tweaks:       # Mouse acceleration off, DXGI flip model on
disable_fso:                # Fullscreen Optimizations off
disable_game_mode:          # Game Mode off (AtlasOS default)
disable_printing:           # Print services + features removed
```

The build also validates `config/gaming_profile.json` and `config/essentials_profile.json`,
and parses both profile engines, **before** downloading the ISO, so a typo fails in
seconds instead of after an hour. The essentials profile is validated against a
boot-critical service list, so a bad edit cannot produce an unbootable image.

Full details: **[GAMING.md](GAMING.md)**

#### 6. Build Tiny11 LTSC 🏢
**File**: `.github/workflows/build-tiny11-ltsc.yml`

The Standard pipeline on Windows 11 / Windows 10 Enterprise LTSC media.

```yaml
ltsc_edition:           # type: choice, required
  options:
    - Windows 11 Enterprise LTSC
    - Windows 11 IoT Enterprise LTSC
    - Windows 11 IoT Enterprise Subscription LTSC
    - Windows 10 Enterprise LTSC
    - Windows 10 IoT Enterprise LTSC

windows_iso_url:        # Paste a direct LTSC ISO link - required, no default
windows_build:          # Optional fallback build number
language:               # File-name language (default: English)
skip_cleanup:           # Debug mode
account_setup:          # classic (default) | auto-admin
```

There is **no `image_index` input**. LTSC media carries three images on Windows 11
and two on Windows 10, and the numbers mean different things per ISO, so the index is
read from the mounted ISO instead of being typed. See [LTSC.md](LTSC.md).

#### 7. Build Tiny11 Core LTSC 🏢
**File**: `.github/workflows/build-tiny11-core-ltsc.yml`

The Core pipeline on the same media. Same inputs as Build Tiny11 LTSC, plus
`enable_dotnet35` and `remove_defender`. Note that Core strips WinSxS, so an LTSC base
loses the long-term servicing that LTSC exists for — use the serviceable workflow if
that matters.

### Workflow Features

✨ **Automated download** - Fetches ISO automatically  
🔄 **Latest build** - Installs the newest cumulative update before debloating  
🔐 **Checksum verification** - Validates ISO integrity  
📢 **Discord notifications** - Real-time build status  
📦 **Artifact upload** - ISO + checksums are kept for 7 days, even when SourceForge is configured  
🚀 **SourceForge deployment** - Automatic release distribution  
📊 **Build statistics** - Performance metrics tracked

### 🔑 SourceForge upload setup

Every build workflow uploads its finished ISO straight to SourceForge once these
repository secrets exist (**Settings → Secrets and variables → Actions**):

| Secret | Value |
|--------|-------|
| `SF_USERNAME` | Your SourceForge login name |
| `SF_SSH_KEY` | **Base64** of the private SSH key registered on SourceForge |
| `SF_PROJECT` | SourceForge project unixname, e.g. `tiny11-automated` (defaults to the repository name) |

SourceForge accepts **either your account password or an SSH key** for SCP/SFTP — a
password is fine for a desktop client like FileZilla. The workflows use a key, so that
no password has to live in a repository secret. Create one and register it:

```bash
ssh-keygen -t ed25519 -C "github-actions-tiny11" -f sf_key -N ""
# Add the PUBLIC key at https://sourceforge.net/auth/shell_services
# Then encode the PRIVATE key as one line for the SF_SSH_KEY secret:
base64 -w0 sf_key            # Linux
base64 -i sf_key             # macOS
```

On Windows PowerShell:

```powershell
[Convert]::ToBase64String([IO.File]::ReadAllBytes("sf_key"))
```

Paste that single line into `SF_SSH_KEY`. Never commit `sf_key` or its Base64 form.

To push the ISO from a run that already finished, without rebuilding it, run
**Actions → Upload ISO to SourceForge** and enter that run's ID (or leave it blank to
take the latest successful build of the selected workflow). GitHub keeps build
artifacts for 7 days.

#### Where releases land

Each variant gets one folder, and every build of that variant is added to it. The
folder is `<variant>-<edition>-<version>`; the ISO inside carries build, language and
date, so a folder reads newest-last:

| Workflow | Folder |
|----------|--------|
| Standard | `Tiny11-Pro-26H2` |
| Core | `Tiny11Core-Pro-26H2` |
| Core-Gaming | `Tiny11CoreGaming-Pro-26H2` |
| Standard-Gaming | `Tiny11StandardGaming-Pro-26H2` |
| Nano | `Nano11-Pro-26H2` |
| LTSC | `Tiny11-LTSC-<edition>-<year>` |
| Core LTSC | `Tiny11Core-LTSC-<edition>-<year>` |

The build writes that folder name into the `<iso>.txt` verification file, and the
backfill workflow reads it back. That is why a backfilled release lands in the same
folder as a freshly built one instead of a folder named after the ISO.

A folder holds **the ISO and `SOURCEFORGE_README.md`, nothing else**. The `.sha256`,
`.md5` and `.txt` files are still generated and still published — as GitHub release
assets and inside the workflow artifact — they are just not copied into the download
folder, so a release folder reads as a plain list of images.

---

## 📊 Build Performance

| Variant | Download Time | Build Time | Total Time | Output Size |
|---------|--------------|------------|------------|-------------|
| **Standard** | 5-15 min | 45-80 min | **50-95 min** | ~4-5GB |
| **Core** | 5-15 min | 30-45 min | **35-60 min** | ~3-4GB |
| **Nano** | 5-15 min | <40 min | **~45-55 min** | ~2-2.9GB |

*Build times measured on GitHub Actions standard runners (2-core, 7GB RAM)*

**Factors affecting build time:**
- ISO download speed
- Number of apps to remove (more apps = longer compression)
- WinSxS optimization (Core/Nano)
- Runner performance
- Concurrent builds

---

## 🐛 Troubleshooting

### Common Issues & Solutions

<details>
<summary><strong>"Script must run as Administrator"</strong></summary>

**Problem**: PowerShell not running with elevated privileges

**Solutions:**
1. Right-click PowerShell → "Run as Administrator"
2. Let script auto-elevate (it will restart automatically)
3. In VS Code: Run as admin before opening

</details>

<details>
<summary><strong>"Insufficient disk space"</strong></summary>

**Problem**: Not enough free space on C:\ drive

**Solutions:**
1. Free up at least 30GB on C:\
2. Use `-SCRATCH` parameter to specify different drive:
   ```powershell
   .\tiny11maker-headless.ps1 -ISO E -INDEX 1 -SCRATCH D
   ```
3. Clean Windows temp files: `cleanmgr`
4. Check disk space: `Get-PSDrive C`

</details>

<details>
<summary><strong>"ISO creation fails" / "oscdimg.exe error"</strong></summary>

**Problem**: Missing oscdimg.exe or corrupted installation

**Solutions:**
1. Install Windows ADK:
   - Download: https://learn.microsoft.com/en-us/windows-hardware/get-started/adk-install
   - Install "Deployment Tools" only
2. Let script download oscdimg.exe automatically (requires internet)
3. Verify antivirus isn't blocking the script
4. Check file permissions on script directory

</details>

<details>
<summary><strong>"Build failures in GitHub Actions"</strong></summary>

**Problem**: Workflow fails during automated build

**Solutions:**
1. Check workflow logs for specific error
2. Enable `skip_cleanup: true` to preserve artifacts
3. Verify ISO URL is accessible and correct
4. Check if SourceForge credentials are configured (for upload)
5. Ensure GitHub Actions has sufficient runner space

**Common causes:**
- Invalid ISO URL (404 error)
- Network timeout during download
- Insufficient runner disk space
- SourceForge API rate limiting

</details>

<details>
<summary><strong>"A media driver your computer needs is missing" (Ventoy)</strong></summary>

**Problem**: Booting the built ISO from Ventoy stops at the very start of Setup with a
missing media driver.

**Cause (fixed)**: The wording is misleading — it is not a missing disk driver, it means
Setup could not see its installation media. Ventoy boots the ISO's own `boot.wim` and
injects `vtoyjump.exe` so it can mount the ISO as a virtual drive before `setup.exe`
runs. Core was overwriting `HKLM\SYSTEM\Setup\CmdLine` inside `boot.wim` with a bare
`X:\sources\setup.exe`, which stopped that injection from running. See **Booting a
Tiny11 ISO from Ventoy** above for the full write-up.

**Solution:** rebuild the ISO — fixed in commit
[`8ae6bd9`](https://github.com/Sensei002/tiny11-automated/commit/8ae6bd9). Nothing about
your Ventoy stick needs to change.

**If a rebuilt ISO still fails**, check in this order:
1. Ventoy **1.1.07 or newer**
2. Data partition formatted **NTFS**, not exFAT
3. The ISO sits in the first, large Ventoy partition — not the 32 MB `VTOYEFI` one
4. Press `Shift+F10` at the error and read `X:\Windows\System32\ventoy\vtoype.log`

**Workaround if you are stuck**: install from a PE environment (WinNTSetup, Dism++)
instead of booting the ISO directly, and open an issue with the build log attached.

</details>

<details>
<summary><strong>"ISO boots but shows errors"</strong></summary>

**Problem**: Generated ISO boots but has missing features

**Solutions:**
1. Verify you used the correct variant:
   - Standard: Most features intact
   - Core: Some features unavailable
   - Nano: Many features broken (expected)
2. Check if you need .NET 3.5 (Core only):
   ```powershell
   -ENABLE_DOTNET35
   ```
3. For printing issues: Don't use Nano variant
4. For Windows Defender: Use Standard variant
5. Rebuild with Standard variant if Core/Nano too aggressive

</details>

<details>
<summary><strong>"Checksums don't match"</strong></summary>

**Problem**: Downloaded ISO checksum verification fails

**Solutions:**
1. Re-download ISO from official source
2. Verify download completed fully (check file size)
3. Scan for disk errors: `chkdsk /f`
4. Try different download mirror
5. Compare with official checksums from Microsoft

**Verify checksum:**
```powershell
Get-FileHash -Path "tiny11.iso" -Algorithm SHA256
```

</details>

---

## 🔐 Security Considerations

### ⚠️ Important Security Information

**Before using Tiny11:**

1. **Modified Windows Images** → May have security implications
   - No official Microsoft support
   - Potential compatibility issues
   - Use at your own risk

2. **Windows Defender Removed** (Core/Nano)
   - Install third-party antivirus (Avast, Kaspersky, etc.)
   - Keep antivirus updated
   - Consider using Standard variant for better security

3. **Windows Update Depends on the Core Variant**
   - Plain Core can ship with Windows Update paused until 3000; Core-Gaming leaves the update client and its policies enabled as in normal Windows.
   - Core's `Optimize-WinSxS` pass removes most of the component store, so later cumulative updates and feature servicing may fail even when the update client is enabled.
   - Standard and Standard-Gaming retain normal servicing support; use one of those for ongoing security updates.

4. **Privacy vs. Functionality Trade-off**
   - Telemetry disabled → Better privacy
   - Some features may not work without telemetry
   - Cloud features limited/disabled

5. **Production Use NOT Recommended**
   - Use for testing/development only
   - Not suitable for business-critical systems
   - Consider official Windows for production

### 🔒 Security Best Practices

✅ **Download from official sources only**
  - SourceForge: https://sourceforge.net/projects/tiny11-automated/
  - GitHub: https://github.com/Sensei002/tiny11-automated

✅ **Verify checksums before installation**
  ```powershell
  Get-FileHash -Path "tiny11.iso" -Algorithm SHA256
  # Compare with official checksum
  ```

✅ **Test in VM before bare-metal installation**
  - Use VirtualBox, Hyper-V, or VMware
  - Verify functionality meets your needs
  - Check for compatibility issues

✅ **Backup important data before installing**
  - Full system backup recommended
  - Document current configuration
  - Have recovery media ready

✅ **Use valid Windows license**
  - Tiny11 is NOT a Windows activator
  - Legal Windows license required
  - Respect Microsoft's terms of service

### 🚨 Vulnerability Reporting

Found a security issue? **DO NOT create a public GitHub issue!**

🔒 **Report**: [GitHub Security Advisory](https://github.com/Sensei002/tiny11-automated/security/advisories/new)  
🔒 **Subject**: `[SECURITY] Tiny11 Vulnerability Report`  
📋 **See**: [SECURITY.md](SECURITY.md) for full disclosure policy

---

## 📖 Documentation

### 📚 Available Documentation

- **[README.md](README.md)** - This file (overview & quick start)
- **[GAMING.md](GAMING.md)** - 🎮 Tiny11 Core-Gaming and Standard-Gaming: every tweak, its risk, and how to revert
- **[CONTRIBUTING.md](CONTRIBUTING.md)** - How to contribute
- **[CODE_OF_CONDUCT.md](CODE_OF_CONDUCT.md)** - Community guidelines
- **[SECURITY.md](SECURITY.md)** - Security policy & reporting
- **[LICENSE](LICENSE)** - MIT License terms
- **[SOURCEFORGE_README.md](SOURCEFORGE_README.md)** - SourceForge-specific info

### 🎓 Tutorials & Guides

- **Windows Edition Index Numbers**:
  - `1` = Windows 11 Home
  - `4` = Windows 11 Education
  - `6` = Windows 11 Pro
  - `7` = Windows 11 Pro N (without media features)

- **Finding Edition Index**:
  ```powershell
  # Mount ISO first, then:
  dism /Get-WimInfo /WimFile:E:\sources\install.wim
  ```

- **Manual OOBE Bypass**: Edit `autounattend.xml` for custom configurations

---

## 🤝 Contributing

We welcome contributions from the community! Tiny11 Automated welcomes users and contributors worldwide.

### Ways to Contribute

- 🐛 [Report bugs](https://github.com/Sensei002/tiny11-automated/issues/new?template=bug_report.yml)
- ✨ [Request features](https://github.com/Sensei002/tiny11-automated/issues/new?template=feature_request.yml)
- 📝 Improve documentation
- 🧪 Test new builds
- 💻 Submit pull requests
- 🌍 Translate documentation
- ⭐ Star the repository

### Contribution Guidelines

1. Read [CONTRIBUTING.md](CONTRIBUTING.md)
2. Fork the repository
3. Create a feature branch (`git checkout -b feature/amazing-feature`)
4. Test your changes locally (see testing section below)
5. Commit with clear messages (`git commit -m 'feat: add amazing feature'`)
6. Push to your fork (`git push origin feature/amazing-feature`)
7. Open a Pull Request

### 🧪 Scraper Unit Testing

For Python automation components (such as `scripts/microsoft_direct_downloader.py`), a robust unit and integration test suite is located in the `tests/` directory.

To run the test suite in an isolated environment:
```bash
# 1. Set up a local virtual environment
python3 -m venv .venv
source .venv/bin/activate

# 2. Install dependencies & test requirements
pip install -r requirements.txt pytest pytest-asyncio

# 3. Execute the test suite
pytest tests/test_microsoft_downloader.py
```
This test suite uses complete mock coverage of Playwright page locators and user-agent rotations to validate scraper behavior without performing live requests.

### Contributor Recognition

All contributors are recognized in:
- Release notes
- CONTRIBUTORS.md file
- Project README
- Special Discord role (if applicable)

**By contributing, you agree to our [Code of Conduct](CODE_OF_CONDUCT.md) and [MIT License](LICENSE).**

---

## 💬 Community

### Connect With Us

- **💬 Discord**: [Join our server](https://discord.gg/xy6uRHvrrN) - Real-time chat & support
- **🗨️ GitHub Discussions**: [Ask questions](https://github.com/Sensei002/tiny11-automated/discussions) - Q&A and ideas
- **🐛 Issue Tracker**: [Report bugs](https://github.com/Sensei002/tiny11-automated/issues) - Bug reports only
- **📥 SourceForge**: [Download releases](https://sourceforge.net/projects/tiny11-automated/) - Official ISOs
- **🔔 Release Notifications**: Watch repository → Custom → Releases

### Community Stats

- 📥 **SourceForge downloads:** [![Downloads](https://img.shields.io/sourceforge/dt/tiny11-automated.svg)](https://sourceforge.net/projects/tiny11-automated/files/latest/download)
- ⭐ **GitHub stars:** [![Stars](https://img.shields.io/github/stars/Sensei002/tiny11-automated?style=social)](https://github.com/Sensei002/tiny11-automated/stargazers)
- 🍴 **GitHub forks:** [![Forks](https://img.shields.io/github/forks/Sensei002/tiny11-automated?style=social)](https://github.com/Sensei002/tiny11-automated/network/members)

Active-user, weekly-download and build-success figures are not published because the repository does not have a reliable public source for those metrics.

### Get Help

1. **Read the docs** - Check README and wiki first
2. **Search issues** - Someone may have asked before
3. **Ask in Discord** - Fastest real-time help
4. **Create discussion** - For general questions
5. **File issue** - For confirmed bugs only

---

## 📝 License

### Licensing Information

- **Tiny11 Automated** (headless scripts, CI/CD): MIT License © 2025 Sensei002
- **Inspired by tiny11builder**: Original concept and interactive scripts by [ntdevlabs](https://github.com/ntdevlabs/tiny11builder), MIT License — the headless automation in this project was built on top of that foundation
- **Individual files**: See copyright notices in each file

### MIT License Summary

✅ **Permitted**:
- Commercial use
- Modification
- Distribution
- Private use

❌ **Limitations**:
- No warranty
- No liability

📋 **Conditions**:
- License and copyright notice must be included
- Proper attribution required

**Full license**: [LICENSE](LICENSE)

---

## ⚖️ Disclaimer

### Legal Disclaimer

**This tool is provided "as is" without warranty of any kind, express or implied.**

The authors (Sensei002, ntdevlabs) are **NOT responsible** for:

❌ System damage from using modified Windows images  
❌ Data loss or corruption  
❌ Violation of Microsoft's terms of service  
❌ Legal issues from improper use  
❌ Compatibility problems  
❌ Security vulnerabilities  
❌ Performance issues  

### Your Responsibilities

✅ **You must** have a valid Windows license  
✅ **You must** understand the risks  
✅ **You must** backup your data  
✅ **You must** comply with applicable laws  
✅ **You must** use responsibly and ethically  

**Use at your own risk.** See [LICENSE](LICENSE) and [SECURITY.md](SECURITY.md) for details.

---

## 🔗 Important Links

### Official Resources

- **📦 GitHub Repository**: https://github.com/Sensei002/tiny11-automated
- **📥 SourceForge Downloads**: https://sourceforge.net/projects/tiny11-automated/files/
- **🐛 Issue Tracker**: https://github.com/Sensei002/tiny11-automated/issues
- **📋 Releases**: https://github.com/Sensei002/tiny11-automated/releases (notes only)
- **💬 Discussions**: https://github.com/Sensei002/tiny11-automated/discussions

### Related Projects

- **🔧 Original tiny11builder**: https://github.com/ntdevlabs/tiny11builder
- **🪟 Microsoft Windows 11**: https://www.microsoft.com/software-download/windows11
- **🛠️ Windows ADK**: https://learn.microsoft.com/windows-hardware/get-started/adk-install

### Author

- **👨‍💻 Sensei002**: [GitHub](https://github.com/Sensei002)

---

## 🙏 Acknowledgments

### Special Thanks

- **ntdevlabs** - Creator of original tiny11builder
- **Microsoft** - Windows 11 operating system
- **Community contributors** - Bug reports, feature requests, and PRs
- **The Tiny11 Automated community** - Your feedback drives improvement

### Support the Project

If Tiny11 Automated has helped you:

- ⭐ **Star the repository** - Show your support
- 🍴 **Fork and contribute** - Help improve it
- 📢 **Share with others** - Spread the word
- 💖 **Sponsor development** - Fund new features (optional)
