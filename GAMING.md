# Tiny11 Core-Gaming

A latency-first build of Tiny11 Core, modelled on what [AtlasOS](https://github.com/Atlas-OS/Atlas)
does. It targets competitive esports on older hardware — the reference workload is
Rainbow Six Siege on a CPU-bound machine.

> **Read this first.** This profile disables VBS, Memory Integrity (HVCI), Credential
> Guard and the Spectre/Meltdown kernel mitigations, and it removes the Xbox stack.
> That is a deliberate, measurable performance trade-off, not a free win. It is **not**
> a safe daily-driver configuration. A revert script ships inside the image.
>
> **Looking for a daily driver?** The
> [Standard-Gaming variant](#standard-gaming-variant) starts from Standard and keeps
> WebView2, Bluetooth, servicing, the Xbox stack, printing and Defender intact while
> applying a conservative subset of this profile. It ships as its own workflow and preset.

---

## Contents

- [Building it](#building-it)
- [What gets applied](#what-get-applied)
- [The essentials pass](#the-essentials-pass)
- [The power scheme](#the-power-scheme)
- [Device latency and 1% lows](#device-latency-and-1-lows)
- [Instant window response](#instant-window-response)
- [Game runtimes](#game-runtimes)
- [What breaks](#what-breaks)
- [Reverting](#reverting)
- [Customising without editing PowerShell](#customising-without-editing-powershell)
- [Honest expectations](#honest-expectations)
- [Rainbow Six Siege notes](#rainbow-six-siege-notes)
- [How it is wired into the builder](#how-it-is-wired-into-the-builder)
- [Standard-Gaming variant](#standard-gaming-variant)

---

## Building it

### GitHub Actions

Run the **Build and Release Tiny11 Core-Gaming** workflow. It is a copy of
*Build and Release Tiny11 Core* with the same inputs plus a small gaming surface: one
master toggle (`gaming_tweaks`), plus `disable_cpu_idle` and `hags`. The workflow is at
GitHub's 25-input cap, so the 14 per-group toggles live in
`config/gaming_profile.json`, the local group editor and `-GamingGroups` rather than in
the workflow form.

Each group is applied whole. Turning it off skips it entirely; it does not half-apply.

### Locally

```powershell
# Full Core-Gaming build for competitive esports
# (Defender is removed automatically; Windows Update stays active and stock)
.\scripts\tiny11coremaker-headless.ps1 -ISO E -INDEX 6 -GamingProfile -WindowsUpdateMode live

# Dial a few groups back
.\scripts\tiny11coremaker-headless.ps1 -ISO E -INDEX 6 -GamingProfile -HagsMode off `
    -GamingGroups @{ disable_security_mitigations = $false; disable_mpo = $false }

# Use a different profile file
.\scripts\tiny11coremaker-headless.ps1 -ISO E -INDEX 6 -GamingProfile -GamingProfileFile .\my-profile.json
```

`-GamingProfile` is opt-in. A plain Core build is completely unaffected — the profile
engine is only dot-sourced when the switch is present.

---

## What gets applied

Everything below lives in [`config/gaming_profile.json`](config/gaming_profile.json).
Group names match the workflow input names exactly.

> **Input budget.** `build-tiny11-core-gaming.yml` declares 14 inputs. The per-group
> toggles are composed into a single `gaming_groups` input, so adding a group does not
> add another workflow input. Keep the declared surface small; GitHub's hard limit is 25.

### Power & CPU

| Group | What it does |
|---|---|
| `atlas_power_scheme` | Creates and activates a new power scheme (see [below](#the-power-scheme)), disables hibernation and power throttling, keeps the storage link out of low-power states, and sets MMCSS `SystemResponsiveness` to 10 |
| `disable_cpu_idle` | **Off by default.** Forces the CPU to stay in C-State 0 — no idle states, so there is no C-State wake penalty on a frame spike. Costs idle power, and on a lot of platforms it stops the processor power engine offering turbo, so the CPU parks at its highest non-boost P-state (a 3.6 GHz part then reads a constant 3.4 GHz). Enable it only if you have measured a wake-latency win on your own hardware |

### Security (the aggressive part)

| Group | What it does |
|---|---|
| `disable_security_mitigations` | VBS off, HVCI / Memory Integrity off, Credential Guard off, System Guard off, `FeatureSettingsOverride=3` (Spectre/Meltdown mitigations off), plus `bcdedit /set hypervisorlaunchtype off` at first boot |

### Latency

| Group | What it does |
|---|---|
| `network_latency_tweaks` | Nagle's algorithm off (global + per-adapter at first boot), QoS reserved bandwidth set to 0 |
| `disable_mpo` | Disables Multi-Plane Overlay (`Dwm\OverlayTestMode=5`) — the standard fix for flicker and micro-stutter on some NVIDIA/AMD drivers |
| `latency_input_tweaks` | Mouse acceleration off, Sticky Keys / Toggle Keys hotkeys off, DXGI flip model enabled with VRR optimisation on, USB 3 link power management off |
| `interrupt_latency` | Per-device work that only exists on a live machine: MSI interrupts with high priority, NIC interrupt moderation off / RSS on / EEE and flow control off, USB and HID power management off — see [Device latency](#device-latency-and-1-lows) |
| `disable_fso` | Forces true fullscreen exclusive instead of Fullscreen Optimizations |

### Behaviour

| Group | What it does |
|---|---|
| `disable_game_mode` | Turns Windows Game Mode **off** — see the note below |
| `strip_background_noise` | Windows Search indexing off, Bluetooth off, background apps globally denied, visual effects off, scripted diagnostics off, memory compression off on 16 GB+ machines |
| `instant_windows` | Removes window/menu/hover animations and shell delays, and shortens the app-close timeouts — see [Instant window response](#instant-window-response) |
| `disable_fast_startup` | Hibernation and Fast Startup off |
| `disable_printing` | Print services disabled **and** the printing optional features removed from the image |
| `remove_xbox_gaming_stack` | Xbox Live Auth, Xbox Game Save, Xbox Networking, Xbox Accessory Management, Gaming Services and Gaming Services Network all disabled; Xbox AppX packages removed |

Plus `-HagsMode on|off|leave` for Hardware Accelerated GPU Scheduling.

### Why Game Mode is off

Windows Game Mode's useful work is: block Windows Update driver installs and reboots,
suppress notifications, deprioritise background processes, and prioritise game threads.
On this build, background apps are denied and Game Bar is gone, but Windows Update is
left enabled with its normal driver-update and automatic-restart behaviour. What remains
is runtime thread-priority juggling, which on a CPU-bound esports title can add frame-time
variance rather than remove it.

AtlasOS ships it off for the same reason. It is a one-line change if you disagree —
see [Customising](#customising-without-editing-powershell).

### Overrides of the Core defaults

The Core builder already applies an aggressive performance profile. Core-Gaming
deliberately overrides six of its choices:

| Setting | Core default | Core-Gaming |
|---|---|---|
| Game Mode | on | **off** |
| `SystemResponsiveness` | 0 | **10** (AtlasOS value) |
| Fullscreen Optimizations | on | **off** |
| HAGS | forced on | **toggleable** |
| `useplatformtick` | `yes` (RunOnce) | **deleted** — it is slower than the invariant TSC |
| Memory compression | on | **off** on machines with 16 GB or more |

### Defender is removed; Core-Gaming leaves Windows Update enabled

Core-Gaming always removes Defender. This is **not** a group toggle — `-GamingGroups` cannot
turn it off. Build a plain Core image if you want it kept.

**Windows Defender / Security.** A plain Core build only *disables* the Defender services,
which is worse than it sounds: Security Center notices antivirus is off and starts nagging
with "Turn on Windows Security". Core-Gaming instead removes the Defender feature package,
the Windows Security app, the on-disk definition store and the Security Health tray agent,
and deletes the `WinDefend` / `WdNisSvc` / `WdFilter` / `Sense` / `SecurityHealthService`
service keys outright. `wscsvc` (Security Center) and the System Guard services are disabled
rather than deleted, because they are shared Windows plumbing.

**Windows Update.** The Core-Gaming GitHub Actions workflow always passes
`-WindowsUpdateMode live`: it leaves Windows Update services, scheduled tasks, policy
settings and the Settings page untouched. It does not set a pause window or disable
automatic-restart behaviour. The plain Core/Core LTSC workflows retain their
`pause_windows_update` checkbox. For direct builder use, `-GamingProfile` also defaults
to `live`; pass `-WindowsUpdateMode paused` explicitly only when you want a pause.

| Mode | Selected by | What the image does |
|---|---|---|
| `paused` (plain Core default) | `pause_windows_update` checked on the plain Core workflow, or explicit CLI option | Stack fully intact. A pause window is written that expires in the year 3000. Settings shows a real paused state. |
| `live` | Core-Gaming workflow and `-GamingProfile` default, or explicit CLI option | No update policy, pause window, service/task lockdown or auto-restart suppression is applied. Windows Update is left in its stock configuration. |
| `removed` | `-WindowsUpdateMode removed` on the builder, or the local GUI | Services disabled, client binaries deleted, scheduling tasks stripped, page hidden. Irreversible. |

#### Why plain Core defaults to pause

Removal is an **unsupported** state, so Windows actively repairs it. `WaaSMedicSvc` exists to
notice a disabled Windows Update and put it back, `UsoSvc` runs the servicing pass at boot, and
that pass re-registers inbox service start types from the component manifests. That is why
removal needed a permanent guard firing ten times per boot — and why it still lost the race,
with a shipped image observed booting with `wuauserv` back at `Start=3`.

Pause is a **supported** state. A paused device is healthy, so nothing tries to repair it: no
medic, no re-arm, no guard, no scheduled task. It can also be undone later by deleting six
registry values instead of reinstalling Windows, which `Undo-GamingTweaks.ps1` does.

#### The pause window

Written to `HKLM\SOFTWARE\Microsoft\WindowsUpdate\UX\Settings`:

| Value | Written |
|---|---|
| `FlightSettingsMaxPauseDays` | `3650000` (days, i.e. 10,000 years) |
| `PauseUpdatesStartTime` | build date |
| `PauseUpdatesExpiryTime` | `3000-01-01T00:00:00Z` |
| `PauseFeatureUpdatesStartTime` / `PauseFeatureUpdatesEndTime` | build date → `3000-01-01T00:00:00Z` |
| `PauseQualityUpdatesStartTime` / `PauseQualityUpdatesEndTime` | build date → `3000-01-01T00:00:00Z` |

`FlightSettingsMaxPauseDays` is the value the whole feature turns on. The window is enforced by
the client and **clamped to the 35-day Settings maximum** unless that DWORD is raised, and a
clamped window looks identical in Settings while the client keeps scanning. A recipe that sets
only `PauseUpdatesExpiryTime` therefore produces an image that is paused in appearance and not
in fact. 2026 → 3000 is about 355,700 days; the cap is set to 10,000 years so the target sits
far inside it rather than merely inside it.

Nothing else is touched in this mode. Services keep their stock start types, the task folders
stay, `usoclient.exe` stays, and the Windows Update page is **not** hidden — it is the only
place the pause is visible and the only way back. Only the Windows Security page is hidden.

`Assert-WindowsUpdateState -Mode paused` reads the pause values and `FlightSettingsMaxPauseDays`
back out of the mounted image, checks that none of the three services is `Start=4`, and fails
the build if any of it did not land.

> **Windows Update being enabled does not make Core fully serviceable.** `Optimize-WinSxS`
> removes almost the entire component store. The Core-Gaming client and its update services
> remain enabled, but later cumulative updates, feature updates or optional component installs
> may fail because the component store needed to service them is missing. Use Standard or
> Standard-Gaming for normal ongoing Windows servicing.

#### If you build with `removed`

Disabling `wuauserv` alone does not hold on modern Windows, and it is
why a Core image can still show *"Updates are underway, do not turn off your PC"* on restart:

- `WaaSMedicSvc` (Windows Update Medic) exists specifically to detect a disabled or broken
  Windows Update and **put it back**.
- `UsoSvc` (Update Orchestrator) runs the servicing pass at boot.

`removed` mode **disables** all three services (`Start=4`, the keys stay), removes the Update
Orchestrator / InstallService / WindowsUpdate / WaaSMedic scheduled tasks, sets `NoAutoUpdate`,
and hides the Windows Update and Windows Security pages in Settings via the
`SettingsPageVisibility` policy (`hide:windowsupdate;windowsdefender`).

The keys are disabled rather than deleted on purpose. Deleting them does not survive: the
servicing stack restores missing inbox service registrations on the first online boot, and the
delete/restore cycle is itself the pending servicing operation that produces the back-to-back
double restart. `Start=4` on a key that still exists survives the boot — **but only if the
service control manager is told about it.**

The SCM caches each service's start type in memory and does not watch the registry. A value
written with `Set-ItemProperty` is visible to `reg query`, to `Get-Service` and to `sc qc`, and
still leaves the service startable for the rest of the session. On a 26H1 guest a stopped
`wuauserv` with `Start=0x4` reached RUNNING from `Start-Service`; it returned `1058` only after
an `sc config`. Anything that disables a service on a *running* system has to go through
`ChangeServiceConfig` — `Set-Service -StartupType Disabled` or `sc.exe config <svc> start=
disabled`. Writing the hive directly is only correct offline, where no SCM is running to cache
the old value.

> **The offline pass is not the last word.** Everything above is written into the mounted image,
> and the first online boot runs a servicing pass that re-registers inbox service start types
> from the component manifests. A shipped Core-Gaming image has been observed booting with
> `wuauserv` back at `Start=3` and `InstallService\ScanForUpdates` live, while `UsoSvc` and
> `WaaSMedicSvc` stayed at `4` — a half-disabled stack that still scans, because `wuauserv` is
> startable on demand by the client. `UsoSvc` being off is not a barrier.
>
> That is why `gaming-firstboot.ps1` re-asserts the same state on the target, immediately after
> the essentials pass and before anything slow runs. It disables through `Set-Service`, not
> through the hive, and it verifies by behaviour: every service must be `Stopped` **and** must
> refuse a start attempt with `1058`. A registry read is not accepted as evidence — it was `4`
> for the entire time `wuauserv` was running on that guest. If you are reading a first-boot log
> and the `Windows Update lockdown` section is missing, you are on an image from before that fix.
>
> In the Core-Gaming live/default path, `DoSvc` and Delivery Optimization policy values are
> left untouched. Only the explicit legacy `removed` mode adds `DoSvc` to its update
> lockdown when the `strip_background_noise` group is selected.

**A single re-assert is still not enough**, and the reference install shows why. That payload is
wired through `SetupComplete.cmd`, which runs once, before the first logon — at 00:49 on that
machine, while the Windows Update client scanned at 00:59 and online package staging began at
02:02. The one-shot fires *before* the events it guards against, and the revert is recurring: any
servicing of the Windows Update Agent component can re-register `wuauserv`, so there is no single
moment after which the image is safe.

So in `removed` mode the lockdown is enforced in two places:

1. **A permanent boot guard.** The first-boot payload registers `\Tiny11\WindowsUpdateGuard`, a
   SYSTEM startup task that runs `gaming-firstboot.ps1 -WuGuard` two minutes after boot and then
   every two minutes for the first twenty minutes of that boot. It re-asserts and re-verifies,
   and it never removes itself.
2. **A build-time gate.** `Assert-WindowsUpdateState -Mode removed` reads the state back out of the mounted
   image after every service and task pass, while the hives are still loaded. If `wuauserv`,
   `UsoSvc` or `WaaSMedicSvc` is not `Start=4`, or any of the four task folders survives, the
   build **fails**. This exists because the removal passes are best-effort against a system-owned
   hive and task tree — `Remove-Item -ErrorAction SilentlyContinue` makes "denied" and "deleted"
   log identically. A build that cannot remove them needs the ownership problem fixed, not a
   warning that scrolls past in CI.

> **Why the guard is permanent, and why it repeats.** It used to unregister itself after three
> clean boots. A fresh install of the fixed image disproved the assumption behind that: the boot
> servicing pass re-registered `wuauserv` to `Manual` and started it again **on boot 2**, about
> three minutes in, before the guard's first run. Nothing suggests boot 3 is the last time that
> happens, and a later LCU or feature update can do it again at any point. A guard that stops
> watching fails silently, which is the failure mode this whole mechanism exists to remove.
>
> The repetition covers the window the delay opens. With a single run per boot there is a gap
> between "servicing re-enables the service" and "the guard notices" — measured at roughly three
> minutes on a fast VM, longer on the hardware this image targets. Repeating every two minutes
> keeps that gap under one interval and catches re-enables that happen later in the boot.
>
> Measured cost: about a second per run when the state is already correct, six seconds when it
> has to stop a service. Runs are logged to `C:\Windows\Tiny11Gaming\gaming-firstboot.log`.

> **What is still not a guarantee.** Nothing stops Windows from re-registering `wuauserv` *during*
> the guard's interval, and nothing blocks the update endpoints at the network layer. If a scan
> starts inside that window it can complete. The guard converges the state; it does not make the
> machine unreachable to Microsoft. And updating the ISO to the latest LCU does not change any of
> this: `Invoke-ImageUpdate` runs offline before the debloat, so the ordering is right, but the
> revert happens online at boot, long after the ISO is sealed.

> **What hiding the Settings pages does and does not do.** `SettingsPageVisibility` is a
> *navigation-level* hide — it removes the pages from the Settings list. It is not a removal, so
> a leftover tile, an `ms-settings:windowsupdate` link or a notification can still open the page.
> The page will then show the managed state, because the access policies are in place.
>
> It is also the first thing a debloat playbook rewrites. The ReviOS playbook replaces it with
> its own list (`aicomponents`, `cortana`, …) that does not mention `windowsupdate` — a blind
> overwrite in either direction loses the other side's ids. The first-boot pass therefore
> **merges** its page ids into whatever value it finds instead of overwriting it.
>
> Do not read too much into this page. On the reference install the page was reported visible
> again *before* the playbook ran, while `wuauserv` had already been scanning for hours. Treat a
> visible page as a symptom; the service state is the actual control, and it is the only thing
> worth verifying.

> **Do not stack a third-party playbook on top of this image.** AME Wizard / ReviOS / Atlas
> playbooks install their own removal CABs with `Add-WindowsPackage`. On a Core-Gaming image that
> fails with `0x80073712 ERROR_SXS_COMPONENT_STORE_CORRUPT` and then `0x8007007e` at the reboot,
> because the build has already run `StartComponentCleanup /ResetBase` — the component store is
> not serviceable by design. The pending transactions that fail are what force the extra
> restarts and the "Windows Module Installer" CPU spike. The playbook half-applies and leaves
> the image in a mixed state.

`wuaueng.dll` and `wuapi.dll` are deliberately **left in place** — other inbox components
link them, and a missing DLL fails hard rather than degrading. With the services gone,
Windows Update cannot run regardless.

---

## The essentials pass

The gaming groups above are about latency. This layer is about the other thing people
do to a fresh install: the debloat pass. It reproduces the "Essential Tweaks" and
"Advanced Tweaks" list that would otherwise be clicked through by hand after every
install, and bakes the result into the image.

**It has no toggle.** There is no group flag, no `-GamingGroups` key and no workflow
input — a Core-Gaming build always applies it, the same way it always removes Defender.
That is deliberate: this is meant to be part of what Core-Gaming *is*, not an
option, and every extra toggle costs a workflow input.

Everything lives in [`config/essentials_profile.json`](config/essentials_profile.json).
Every entry carries the name of the checkbox it implements, so the file can be diffed
against the source list item by item.

### What it applies

| Source item | Implementation |
|---|---|
| Activity History — Disable | `EnableActivityFeed`, `PublishUserActivities`, `UploadUserActivities` = 0 |
| BitLocker — Disable | `PreventDeviceEncryption` = 1 (stops 24H2 auto-encrypting on its own) + `BDESVC` disabled |
| End Task With Right Click — Enable | `TaskbarEndTask` = 1 |
| File Explorer Automatic Folder Discovery — Disable | `FolderType` = `NotSpecified` |
| Hibernation — Disable | `HibernateEnabled` = 0, plus `powercfg -hibernate off` at first boot |
| Location Tracking — Disable | `DisableLocation` / `DisableLocationScripting` / `DisableWindowsLocationProvider` + `lfsvc` disabled |
| Microsoft Store Recommended Search Results — Disable | `SilentInstalledAppsEnabled`, `PreInstalledAppsEnabled`, `SystemPaneSuggestionsEnabled` and the `SubscribedContent-*` set = 0 |
| Prevent Device Companion Apps | `PreventDeviceCompanionAppInstall` = 1 |
| Services — Set to Manual | 58 services across the layer: 40 moved to Manual, 18 disabled (see below) |
| Start Menu Previous Layout — Enable | `Start_Layout` = 1 |
| Telemetry — Disable | `AllowTelemetry` (Core) + `DoNotShowFeedbackNotifications`, `AllowDeviceNameInTelemetry`, `DiagTrack` |
| Widgets — Remove | `AllowNewsAndInterests` = 0, `TaskbarDa` = 0, WebExperience package (Core) |
| Windows Platform Binary Table — Disable | `DisableWpbtExecution` = 1 |
| Microsoft OneDrive — Remove | `DisableFileSyncNGSC` = 1, nav-pane `NameSpace` key deleted, `OneDriveSetup.exe` deleted (Core) |
| Right-Click Menu Previous Layout — Enable | Empty default value on the `{86ca1aa0-…}` `InprocServer32` key |
| Windows AI — Disable And Remove | `DisableAIDataAnalysis`, `AllowRecallEnablement` = 0, AI/Recall packages (Core) |

That is **20 boxes: 17 Essential Tweaks and 3 Advanced Tweaks**, all ticked in the source
list. **17 are implemented here** and **3 are handled elsewhere** — recorded in the
`handledElsewhere` block of the JSON rather than in prose, so the file accounts for all
20 and a test can assert the total:

| Item | Handled by | Why not here |
|---|---|---|
| ConsumerFeatures — Disable | Core `Apply-RegistryTweaks` | `DisableWindowsConsumerFeatures=1` is already set for every image; repeating it would be two sources of truth |
| Temporary Files — Remove | first boot | There is no populated `%TEMP%` inside `install.wim` |
| Restore Point — Create | first boot | Needs a running VSS and a real system volume |

`ESSENTIALS_PROFILE.md` in the image opens with a 20-row coverage table showing, for each
box, which mechanism handles it and where.

### Services: manual vs disabled

The distinction matters, and it is the main reason the process count drops.

- **Manual (40)** — demand-start. The service does not run at boot and no process
  exists until something asks for it. This is safe for the long tail: `AJRouter`,
  `ALG`, `AppReadiness`, `AppXSvc`, `camsvc`, `CDPSvc`, `ClipSVC`, `WdiServiceHost`,
  `WpnService`, `TokenBroker`, `VSS` and friends. `CDPSvc` in particular stays
  **Manual, not Disabled**, because Bluetooth pairing and nearby sharing start it on
  demand.
- **Disabled (18)** — nothing is left to demand it: `BDESVC`, `lfsvc`, `WMPNetworkSvc`,
  `RemoteRegistry`, `WpcMonSvc`, `SEMgrSvc`, `SDRSVC`, `wisvc`, `SharedAccess`,
  `SNMPTRAP`, `RetailDemo`, plus the per-user services behind the removed apps
  (`OneSyncSvc`, `CDPUserSvc`, `UnistoreSvc`, `UserDataSvc`, `PimIndexMaintenanceSvc`,
  `ContactData`, `WalletService`).

The per-user services are the ones that matter for process count. Each of
`UnistoreSvc`, `UserDataSvc`, `PimIndexMaintenanceSvc`, `ContactData`, `CDPUserSvc` and
`OneSyncSvc` normally spawns its own `svchost` at logon. They back Mail, Calendar,
People, Phone Link and clipboard sync — all removed by this build — so disabling them
costs nothing here.

### The safety guard

`essentials-profile.ps1` refuses to touch a hardcoded list of boot-critical services
(`RpcSs`, `DcomLaunch`, `LSM`, `Power`, `PlugPlay`, `EventLog`, `Schedule`, `Winmgmt`,
`AudioSrv`, `BFE`, `mpssvc`, …). A profile edit that tries to disable one is **rejected
at validation time** — before the ISO is downloaded — rather than producing an
unbootable image. Services that do not exist in the image are skipped, never created.

### Process count

The whole point of the list is that a fresh install idles around **100–115** processes
and this lands it at **50–65**. That number is not asserted, it is measurable:

```powershell
powershell -ExecutionPolicy Bypass -File C:\Windows\Tiny11Gaming\Tiny11-Report.ps1
```

The report prints the process count, the service breakdown, every essentials registry
value with an OK/MISS mark, and the startup entries. `-Detailed` adds the full process
and service lists. The build log also records the count during the SetupComplete
session, which reads lower than an interactive desktop — compare like with like.

If you are still above ~70 after logon, the usual causes are a vendor utility
(iCUE, Armoury Crate, Synapse) reinstalled itself, or a driver package that brought its
own tray service.

### First-boot half

Four things cannot be done offline and run from `gaming-firstboot.ps1`, unconditionally,
before the power scheme (because `powercfg -hibernate off` can reset the active scheme):

| Action | Why not offline |
|---|---|
| `powercfg -hibernate off` | Deletes `hiberfil.sys`; the file only exists on an installed system |
| Temp cleanup | `install.wim` ships an empty `%TEMP%`, but setup fills it while laying the image down |
| Restore point | Needs a running VSS and a real system volume. Best-effort — it logs a warning and continues if System Restore is unavailable |
| Process count | Only meaningful on the target machine |

### Deliberately not implemented

- **The Customize Preferences column.** Dark theme, taskbar alignment, scrollbars,
  num lock, S3 sleep and the rest are cosmetic. The two settings from that column that
  actually affect performance — Game Mode and mouse acceleration — are already handled
  by the gaming profile, which stays the single source of truth for those.
- **Disk Cleanup / WinSxS cleanup.** Not ticked in the source list, and `Optimize-WinSxS`
  already handles the WinSxS side.
- **Scheduled defrag/trim, Teredo, IPv6, Visual Effects, Xbox Game Bar, Edge removal.**
  All present in the tool but not ticked, so not carried over. Several are already
  covered by Core anyway (Edge and the Xbox stack are removed unconditionally).

### Things that will feel different

- **OneDrive is gone**, including the Explorer nav-pane entry. Files already in
  `%USERPROFILE%\OneDrive` are untouched, but the client will not start.
- **The Windows 10 right-click menu is back** (no "Show more options" step). Delete
  `HKCU\Software\Classes\CLSID\{86ca1aa0-34aa-4e8b-a509-50c905bae2a2}` to restore the
  Windows 11 menu.
- **BitLocker is off and cannot be re-enabled without turning the service back on.**
  On a machine that will hold real data, re-enable `BDESVC` first.
- **A restore point exists but System Restore is not otherwise managed.** It is one
  known-good baseline, not a backup strategy.

---

## The power scheme

This is **verified against the real thing**, not approximated. The scheme active on the
maintainer's machine was read with `powercfg -query`, and the result is worth knowing:

> **AtlasOS's power scheme is Ultimate Performance plus exactly two overrides.**
>
> Of its 27 visible settings, **25 are byte-identical to the built-in Ultimate
> Performance scheme.** The only differences are:
>
> | Setting | Ultimate Performance | Atlas |
> |---|---|---|
> | USB selective suspend (AC) | enabled (1) | **disabled (0)** |
> | Turn off display after (AC) | 900 s | **never (0)** |

That has one important consequence: **the base template must be Ultimate Performance**,
not High performance. Duplicating any other base cannot reproduce the scheme. Earlier
versions of this profile duplicated High performance and layered values on top — close,
but not a match.

So `config/gaming_power_settings.json` now:

- duplicates the **Ultimate Performance** template
  (`e9a42b02-d5df-448d-aa00-03f14749eb61`), falling back to High performance then
  Balanced if it is unavailable;
- renames the result to **"Atlas Power Scheme"**;
- writes all **27** settings explicitly, so the outcome matches whichever template was
  actually available;
- then applies the same BCD tuning as before.

### The two Atlas overrides

| Setting | AC | DC |
|---|---|---|
| USB selective suspend | 0 — disabled | 1 |
| Turn off display after | 0 — never | 180 s |

### Where this profile deliberately diverges from Atlas

Atlas leaves **CPU idle enabled**. This profile *can* disable it, forcing C-State 0 and
removing the C-State wake penalty — but that toggle, `disable_cpu_idle`, is **off by
default**, because it is not free:

- With C-states disabled the processor power engine stops offering turbo on a lot of
  platforms. The CPU then parks at its highest non-boost P-state, so a 3.6 GHz part
  reports a constant 3.4 GHz. Nothing errors and nothing logs a warning — the machine
  just runs below its rating, which is why the default is now off.
- It also raises idle power and temperatures. AtlasOS itself warns against it on laptops
  or poorly-cooled machines.

Turn it on only if you have measured a wake-latency win on your own hardware. With it
off, the scheme is an exact Atlas match.

Three further CPU settings are written **unconditionally**, because they can only widen
the clock ceiling and never narrow it: energy-performance preference (0 = max
performance), boost policy (100 = do not trim boost for efficiency), and boost mode
(Enabled). They are deliberately *not* part of `disable_cpu_idle` — gating them behind it
was how a build could end up with both a capped clock and no idle states. Core parking
(disabled) and the 15 ms performance time-check interval are written as well; on the
Ultimate Performance base they are redundant, but they guarantee the same behaviour if the
base template ever falls back to High performance.

> **Power cost.** C-State 0 means higher idle power and higher temperatures. Fine on a
> desktop gaming rig; think twice on a laptop.

### Getting a constant max clock

C-State 0 is **not** the lever for a high, steady clock — it is the thing that was
holding it down. If you want a 3.6 GHz part to read 3.6 GHz instead of 3.4 GHz, leave
`disable_cpu_idle` off and work down this list:

| # | Lever | Wanted | Where it comes from |
|---|---|---|---|
| 1 | Minimum processor state (AC) | `100` | written by this scheme — **this is the one that pins the clock** |
| 2 | Maximum processor state (AC) | `100` | written |
| 3 | Processor performance boost mode | `1` (Enabled) | written |
| 4 | Processor performance boost policy | `100` | written |
| 5 | Energy-performance preference | `0` | written |
| 6 | Core parking min cores | `100` | written |
| 7 | Processor idle disable | `0` — idle **enabled** | default; do not turn it on |
| 8 | `disabledynamictick` / `useplatformtick` in BCD | **absent** | deleted by the builder |
| 9 | BIOS Turbo Boost / Core Performance Boost | enabled | firmware — not Windows |
| 10 | Power and thermal limits (PL1/PL2, PROCHOT) | not throttling | firmware — not Windows |

Items 1–8 are all handled by the build, and `gaming-firstboot.ps1` now reads 1–4 back out
of the activated scheme and logs a `MISMATCH` line if any of them did not stick. If the
clock is still capped after a clean install, the cause is 9 or 10, and nothing in Windows
can override those.

Verify on a live install rather than trusting the log:

```powershell
powercfg /getactivescheme
powercfg /q SCHEME_CURRENT SUB_PROCESSOR
```

`Current AC Power Setting Index` must read `0x00000064` for both `893dee8e…` (minimum
state) and `bc5038f7…` (maximum state). Then watch **HWiNFO64 → Core Clocks** under load:
if the clock never exceeds base while *Turbo Boost* reports as supported, the firmware is
refusing turbo, not Windows.

> **"Always" has a limit.** Turbo is opportunistic by design. Windows can remove the
> brakes, but it cannot promise a *sustained* clock — an all-core load on a power-limited
> part will drop below the single-core turbo figure no matter what the power scheme says.
> The scheme guarantees the clock never falls below base and that boost is available; the
> rest is the CPU's power budget and your cooler.

The scheme is exported to `C:\Windows\Tiny11Gaming\Atlas-Power-Scheme.pow` so you can
move it to another machine.

---

## Device latency and 1% lows

Average FPS is set by the GPU and the CPU clock. **1% lows are set by waiting**: a frame
that arrives late is usually a frame that was held up by something else finishing — a
DPC, an interrupt shared with another device, a NIC that batched its packets, a storage
link that had to wake up, a USB port that suspended the mouse.

The Core builder works on `install.wim`, where none of that exists yet: there is no PnP
tree, no adapter, no device instance. So this layer is applied at first boot by
`gaming-firstboot.ps1`, gated by the `interrupt_latency` group.

| Applied | Why it moves 1% lows |
|---|---|
| **MSI mode** (`MSISupported=1`) on display, network, USB and audio devices | A line-based interrupt shares an IRQ line with whatever the firmware put there, so one device's ISR delays another's. MSI is a memory write: no sharing, no line to release. |
| **`DevicePriority=High`** on the GPU and NIC | When two ISRs are ready at once, the kernel services the high-priority one first. |
| **NIC interrupt moderation off** | Moderation batches interrupts to save CPU. Batching means the last packet of a burst waits for the timer — directly a late frame in an online game. |
| **RSS on** | Receive queues spread across cores instead of serialising on one. |
| **EEE, flow control, RSC, LSO off** | Each one is a batching or sleep mechanism on the wire. All four trade latency for throughput or power. |
| **USB/HID power management off** (`EnhancedPowerManagementEnabled`, `SelectiveSuspendEnabled`, `AllowIdleIrpInD3`, `DeviceIdleEnabled`) | A suspended port has to wake before it can report. That is not input lag on average — it is an occasional late frame. |
| **Memory compression off** on 16 GB+ | The compression worker is a CPU spike that lands exactly when the game is streaming assets. Below 16 GB the RAM saving is worth more than the spike, so it stays on. |

### What is deliberately not done

Being explicit about the rejected tweaks is more useful than the list above.

- **Interrupt affinity (`DevicePolicy`) is left at the machine default.** Pinning GPU
  interrupts to specific cores is a per-machine experiment; the right answer depends on
  the core topology, and a wrong default is worse than what Windows picks.
- **`useplatformtick` is removed, not set.** Earlier revisions set
  `bcdedit /set useplatformtick yes`. That forces the platform timer (HPET-class) as the
  tick source, which makes every timer read more expensive than the invariant TSC — it
  *raises* DPC cost. It is now deleted at first boot and no longer written by the Core
  builder, so older images get corrected.
- **`useplatformclock true` is not used.** Same class of myth, larger effect. The
  invariant TSC is the correct clock on every CPU this profile targets.
- **`disabledynamictick yes` is not used, and is deleted if an older image left it.** It
  stops the timer going tickless while idle. On a lot of platforms that also stops the
  processor power engine offering turbo — the CPU parks at its highest non-boost P-state —
  and it raises idle power. The latency it buys does not pay for a capped clock.
- **No standby-list "cleaners".** Emptying the standby list on a timer throws away the
  file cache and causes the stutter it claims to fix.
- **No per-vendor GPU registry edits.** Power-management mode belongs in the driver
  profile (NVIDIA Control Panel / AMD Software), where it is supported and reversible.

MSI is the one setting here with a real (if small) hardware risk. It is written **only**
where the driver has already published `MessageSignaledInterruptProperties` — that key
means the driver claims MSI support. A device that rejects the flag keeps its line
interrupt and still boots; nothing here can prevent boot.

---

## Instant window response

The `instant_windows` group makes windows open, close and respond as fast as the
hardware allows.

It is a separate group because the "adjust for best performance" preset
(`VisualFXSetting=2`, set by `strip_background_noise`) is **not sufficient on its own**.
The preset does not reliably override `MinAnimate`, and it does not touch any of the
shell delays or the close-path timeouts at all.

### Animations and delays

| Value | Default | Set to |
|---|---|---|
| `MinAnimate` | 1 | **0** — the actual minimize/maximize animation toggle |
| `MenuShowDelay` | **400 ms** | **0** — delay before any menu appears |
| `MouseHoverTime` | **400 ms** | **0** |
| `ExtendedUIHoverTime` | 400 ms | **0** — taskbar thumbnail hover |
| `ThumbnailLivePreviewHoverTime` | 400 ms | **0** — live preview hover |
| `TaskbarAnimations` | 1 | 0 |
| `ListviewAlphaSelect` | 1 | 0 — selection fade in Explorer |
| `ListviewShadow` | 1 | 0 — icon label drop shadow |
| `EnableTransparency` | 1 | **0** — Windows 11 acrylic/blur, costs work on every window draw |
| `EnableAeroPeek` | 1 | 0 |
| `DisallowShaking` | 0 | 1 — disables Aero Shake |

### Close-path timeouts

This is the part that actually governs how fast a window **closes** when the app is
slow to exit. Windows is very patient by default.

| Value | Default | Set to | Effect |
|---|---|---|---|
| `WaitToKillAppTimeout` | **20 000 ms** | **2000 ms** | How long a slow app may linger on exit |
| `HungAppTimeout` | 5000 ms | 1000 ms | How long before Windows calls a window unresponsive |
| `WaitToKillServiceTimeout` | 5000 ms | 2000 ms | Same, for services |
| `AutoEndTasks` | 0 | 1 | End hung tasks instead of waiting for a prompt |

### Shell bookkeeping

| Value | Set to | Effect |
|---|---|---|
| `Start_TrackProgs` | 0 | Stop the shell maintaining a most-used-programs list on every launch |
| `Start_TrackDocs` | 0 | Stop the recent-documents list |

### What is deliberately *not* changed

- **`UserPreferencesMask`** — the master binary bitmask that `VisualFXSetting` writes.
  It is left alone because hand-crafting the hex is error-prone and it also controls
  ClearType font smoothing; getting it wrong makes text render worse for no speed gain.
  The granular values above cover the effects that matter.
- **`DragFullWindows`** — dragging a window still redraws its contents. Turning it off
  makes a window collapse to a wireframe while dragged, which looks broken on modern
  hardware and has nothing to do with opening or closing.
- **`ForegroundLockTimeout`** — left at its default. Setting it to 0 lets background
  windows steal focus, which is worse than the responsiveness it claims to add.
- **Prefetch / SysMain** — still disabled, consistent with AtlasOS. Worth knowing:
  this does slow *cold app launches*. Re-enabling it properly means re-enabling the
  SysMain service, which is the opposite of what a stripped gaming build wants. If you
  care more about launch speed than background footprint, see
  [Customising](#customising-without-editing-powershell) — but note that
  `EnablePrefetcher` alone does little while SysMain is off.

---

## Game runtimes

**Not bundled, on purpose.** VC++ 2015–2022, DirectX 9.0c and the .NET Desktop Runtime
are deliberately left out. Install them yourself after setup, or let your game launcher
do it.

They could not be integrated into the image at build time anyway: DISM's `/Add-Package`
accepts only `.cab`, `.msu` and `.appx`, and Microsoft does not ship these runtimes in
those formats. The only alternatives were "run the installers during Setup" or
"hand-roll image surgery on the mounted WIM" — neither is worth the ISO size, the build
time, and the untestable failure modes for something most launchers handle themselves.

If a game complains about a missing `VCRUNTIME140.dll`, `d3dx9_43.dll`, or a .NET
runtime, install the redistributable once:

| Runtime | Where to get it |
|---|---|
| Visual C++ 2015–2022 | `https://aka.ms/vs/17/release/vc_redist.x64.exe` — and `vc_redist.x86.exe` for 32-bit games |
| DirectX 9.0c (June 2010) | Microsoft's "DirectX End-User Runtime" download |
| .NET Desktop Runtime | `https://dotnet.microsoft.com/download/dotnet` |

---

## What breaks

| Broken | Because |
|---|---|
| Game Pass, Microsoft Store games, Xbox Play Anywhere | `remove_xbox_gaming_stack` |
| Printing of any kind | `disable_printing` |
| Windows Search indexing (Start-menu search quality drops) | `strip_background_noise` |
| Bluetooth devices | `strip_background_noise` |
| Windows Update — service, Update Medic (`WaaSMedicSvc`), Update Orchestrator (`UsoSvc`) and the Settings page | Left enabled and unpaused by Core-Gaming; no update/restart policy override. The Core image is still not fully serviceable because WinSxS is minimized |
| Windows Defender / Windows Security Center | Always removed on a Core-Gaming build |
| Memory Integrity / Core Isolation UI | `disable_security_mitigations` |

Steam, Ubisoft Connect and Epic titles are unaffected by the Xbox removal.

---

## Reverting

Two files are written into the image:

| File | Purpose |
|---|---|
| `C:\Windows\Tiny11Gaming\Undo-GamingTweaks.ps1` | Restores the reversible settings |
| `C:\Windows\Tiny11Gaming\GAMING_PROFILE.md` | The exact list of what was changed in *your* build |
| `C:\Windows\Tiny11Gaming\ESSENTIALS_PROFILE.md` | The essentials pass, item by item |
| `C:\Windows\Tiny11Gaming\Tiny11-Report.ps1` | Read-only post-install report: process count, services, every essentials value |
| `C:\Windows\Tiny11Gaming\gaming-firstboot.log` | What the first-boot payload actually did |

```powershell
# Elevated PowerShell
powershell -ExecutionPolicy Bypass -File C:\Windows\Tiny11Gaming\Undo-GamingTweaks.ps1
```

It re-enables Game Mode, Fullscreen Optimizations, VBS / Memory Integrity, the
Spectre/Meltdown mitigations, Fast Startup, mouse acceleration, background apps, and
Windows Search / Bluetooth services, then switches the active power plan back to
Balanced.

**Not reversible from inside Windows** — the script tells you this too:

- Windows Defender — always removed on a Core-Gaming build, so there is nothing left to
  switch back on. Windows Update and Delivery Optimization are left untouched by the
  Core-Gaming workflow, so there is no update pause or Delivery Optimization tweak to undo.
- The printing optional features
- The removed Xbox AppX packages
- The `bcdedit` mitigation flags (changeable with `bcdedit`, but not by this script)
- The `interrupt_latency` device settings — MSI mode, interrupt priority and NIC
  advanced properties are written per device on the live machine. They are harmless to
  leave in place, and Device Manager / `Set-NetAdapterAdvancedProperty` is the supported
  way to change them back
- **The essentials pass is not touched by the undo script at all.** It is a separate
  layer with its own data file, and undoing it would mean re-enabling telemetry and
  reinstalling OneDrive — which is not what anyone running this build wants. The
  individual keys are listed in `ESSENTIALS_PROFILE.md` if you need to reverse one by
  hand

---

## Customising without editing PowerShell

`config/gaming_profile.json` is the single source of truth. Every registry value,
service, package and feature is a data entry tagged with a group. To change behaviour:

```jsonc
// Turn a group off by default
"defaultGroups": {
  "disable_mpo": false
}

// Or disable it per build
// .\scripts\tiny11coremaker-headless.ps1 ... -GamingGroups @{ disable_mpo = $false }
```

Adding a new tweak is one JSON object — no PowerShell edit:

```jsonc
{
  "group": "network_latency_tweaks",
  "hive": "SYSTEM",
  "path": "ControlSet001\\Services\\Tcpip\\Parameters",
  "name": "TcpMaxDataRetransmissions",
  "type": "REG_DWORD",
  "value": "5",
  "note": "Optional human-readable explanation, surfaced in the log and manifest"
}
```

Valid `hive` values are `SYSTEM`, `SOFTWARE`, `DEFAULT` and `NTUSER` — they map to the
offline hives the builder loads (`HKLM\zSYSTEM`, `zSOFTWARE`, `zDEFAULT`, `zNTUSER`).

---

## Honest expectations

This matters more than the tweak list.

- **Frame-time consistency improves more than average FPS.** The latency tweaks
  (no core parking, boost policy, mitigations off, MPO off, MSI mode) mostly show up in
  1% lows and input latency, not in a big average-FPS number.
- **Disabling VBS/HVCI is the largest single lever**, typically quoted at 5–15% on
  affected titles. It is also the biggest security cost.
- **The device layer is worth more on some machines than others.** MSI mode and
  interrupt moderation matter most when a machine has several devices on one IRQ line or
  a NIC with aggressive moderation — both are common on consumer boards and both are
  invisible in a benchmark average.
- **Some tweaks are marginal or hardware-specific.** Timer settings in particular help
  some rigs and do nothing — or regress — on others. That is why the profile now removes
  `useplatformtick` instead of setting it.
- **Benchmark your own machine.** No profile can tell you what your CPU/motherboard/
  GPU combination will do.

---

## Rainbow Six Siege notes

- R6 Siege is **CPU-bound**, so the 100% min processor state, boost policy,
  mitigations off and MPO off are the changes that matter most here. `disable_cpu_idle`
  is *not* on that list — it is off by default and it lowers the clock on most parts.
- **BattlEye is unaffected** by anything in this profile. It does not object to VBS
  being off, to Xbox services being removed, or to the network tweaks.
- **Disable fullscreen optimizations** (`disable_fso`, on by default here) is what most
  competitive R6 players want — true fullscreen exclusive.
- Xbox / Gaming Services removal does not touch R6 if you play it through Steam or
  Ubisoft Connect.
- Turn off in-game: V-Sync, and use a frame-rate cap below your refresh rate if your
  frame times are spiky.

---

## How it is wired into the builder

```
scripts/
├── gaming-profile.ps1        # profile engine (dot-sourced by the builder)
├── essentials-profile.ps1    # debloat engine (dot-sourced by the builder, always on)
├── gaming-firstboot.ps1      # runs once as SYSTEM on the target machine
├── Tiny11-Report.ps1         # read-only post-install report
└── Undo-GamingTweaks.ps1     # revert, shipped inside the image

config/
├── gaming_profile.json       # every tweak, grouped
├── gaming_power_settings.json# power scheme + bcdedit definition
└── essentials_profile.json   # the debloat pass, one entry per checkbox
```

Order of operations during a build:

1. **Image-level removals** — AppX packages, system packages and optional features,
   while the registry hives are still unloaded.
2. **Essentials registry** — between `Apply-RegistryTweaks` and
   `Apply-PerformanceTweaks`, so performance and gaming settings always outrank privacy
   and cosmetic ones if two ever collide.
3. **Registry tweaks** — after `Apply-PerformanceTweaks`, so Core-Gaming can override
   the Core defaults. Hives are `HKLM\zSYSTEM`, `zSOFTWARE`, `zDEFAULT`, `zNTUSER`.
4. **Service tweaks** — essentials first, then gaming. A service key that does not
   exist in the image is skipped rather than created.
5. **Payload injection** — before `Dismount-AndExport`, so files land inside
   `install.wim`. Only `install.wim` is touched; `boot.wim` is left alone because
   Ventoy inspects and patches it.

At first boot, `Windows\Setup\Scripts\SetupComplete.cmd` runs
`gaming-firstboot.ps1` **as SYSTEM, before the first logon**. That hook is used because
the power scheme GUID is machine-specific, the BCD store is not part of `install.wim`,
network adapters do not exist until drivers enumerate, and the PnP tree (MSI-capable
devices, USB instances) does not exist until the target machine boots. Per-user settings
do not go there — they are written into the Default user hive offline so every new
profile inherits them.

The essentials stage runs first inside that script, because `powercfg -hibernate off`
can reset the active power scheme and the scheme must be created last.

Everything is best-effort: a missing service or an unavailable DISM feature logs a
warning and continues. A half-applied gaming profile beats a failed 90-minute build.

---

## Standard-Gaming variant

> **Status: implemented.** It ships as the **Build and Release Tiny11 Standard-Gaming**
> workflow (`.github/workflows/build-tiny11-standard-gaming.yml`) with
> `config/gaming_profile_compatible.json` as the default preset. The existing Standard,
> Core, Core-Gaming, Nano and LTSC builds are unchanged.

### Why

Before Standard-Gaming, Core-Gaming was the only build that got the gaming layer, and it
starts from Core. Core removes or disables things that everyday software expects:

- the Edge WebView2 runtime, which Elgato Wave Link and many game launchers embed
- the WinSxS servicing stack, so updates, repair and some MSIX installs cannot work
- Bluetooth services
- the Xbox / Gaming Services stack
- Defender

That is the right trade for a disposable esports box and the wrong trade for a daily
driver. Standard keeps WinSxS servicing, Bluetooth, Defender and the MSIX dependency
chain, but it also strips Edge WebView2 and has no gaming layer at all. The concrete
report behind this variant was Wave Link failing on Core-Gaming with *"App Installer
failed to install package dependencies"* — the failure mode a WebView2-preserving build
is meant to avoid.

**Standard-Gaming** is the third option: the Standard base (serviceable, WebView2 and
Bluetooth intact) plus the same `gaming-profile.ps1` engine, driven by a conservative
preset.

### Shape of the build

| | Standard | Core-Gaming | Standard-Gaming |
|---|---|---|---|
| Base | Standard | Core | Standard |
| WinSxS servicing | kept | minimized | kept |
| WebView2 runtime | removed by the Edge cleanup | removed | **kept** (`-PreserveWebView2`) |
| Bluetooth | kept | disabled | kept (compatible preset) |
| MSIX / VCLibs dependencies | kept | kept | kept as shipped |
| Defender | kept | removed | kept |
| Windows Update | serviceable | enabled (Core not fully serviceable) | serviceable |
| Gaming tweaks | none | full aggressive set | same engine, compatible preset (aggressive opt-in) |
| Essentials pass | n/a | always on | **not run** (Standard already debloats) |

### The compatible preset

`config/gaming_profile_compatible.json` uses the same schema and the same group list as
`config/gaming_profile.json`. It changes only the default group set, drops the two
power-scheme hibernation values, and trims the revert block to what it actually changes.
The existing preset is not edited.

| Group | Core-Gaming | Compatible | Why |
|---|---|---|---|
| `atlas_power_scheme` | on | on | biggest latency win with no compatibility cost |
| `disable_cpu_idle` | off | off | already opt-in; caps boost on many CPUs |
| `disable_security_mitigations` | on | **off** | keeps VBS/HVCI/Credential Guard, and avoids the anti-cheat class of problem |
| `remove_xbox_gaming_stack` | on | **off** | Game Pass and some Store titles need it |
| `strip_background_noise` | on | **off** | the group is atomic and bundles Bluetooth; Standard already covers the safe parts |
| `instant_windows` | on | on | shell-only, no app compatibility impact |
| `disable_fast_startup` | on | **off** | the group also runs `powercfg -h off` at first boot, which deletes `hiberfil.sys`; leaving it off keeps hibernation available |
| `network_latency_tweaks` | on | on | Nagle/QoS/DoSvc; reversible |
| `disable_mpo` | on | on | fixes flicker on some GPUs; revert available |
| `latency_input_tweaks` | on | on | mouse acceleration and USB power saving |
| `interrupt_latency` | on | on | first-boot MSI/NIC work; best-effort |
| `disable_fso` | on | on | true fullscreen exclusive |
| `disable_game_mode` | on | on | shell behaviour only |
| `disable_printing` | on | **off** | printing is a normal daily-driver need |

HAGS defaults to `leave` rather than `on`, because forcing it is hardware-specific.
Standard already sets `HwSchMode=2`, so `leave` keeps Hardware Accelerated GPU Scheduling
on without re-writing the value. The preset keeps `disable_security_mitigations` off, so
a Standard-Gaming build stays closer to stock security than Core-Gaming — it is a
latency build, not a hardened build and not an AtlasOS clone.

### Fast Startup and hibernation

The Standard builder enables Fast Startup (`HiberbootEnabled = 1`). The
`disable_fast_startup` group sets that value to `0`, and at first boot the payload runs
`powercfg -h off`, which deletes `hiberfil.sys`. The two halves are coupled in the
existing engine, so the compatible preset leaves the whole group off.

The base `atlas_power_scheme` group also writes `HibernateEnabled = 0` and
`HibernateEnabledDefault = 0`. Those two entries are removed from the compatible preset,
because enabling the power scheme would otherwise disable hibernation without ever
calling `powercfg`. The scheme still sets "hibernate after" to never, which only stops
automatic hibernation - the feature remains available.

Disabling only Fast Startup without touching hibernation would need a new split group;
that is deliberately not part of this change.

### Building it

**GitHub Actions** → run **Build and Release Tiny11 Standard-Gaming**. It takes the same
core inputs as the Standard workflow, plus three gaming inputs:

| Input | Default | Notes |
|---|---|---|
| `gaming_preset` | `compatible` | `aggressive` reuses `config/gaming_profile.json` on the Standard base |
| `disable_cpu_idle` | `false` | per-build override; same caveat as Core-Gaming |
| `hags` | `leave` | `on` / `off` force `HwSchMode` |

The workflow always passes `-PreserveWebView2` and `-PreserveXbox`; the preset decides
whether the Xbox stack is later removed. It verifies
`scripts/tiny11-standard-gaming-buildinfo.json` after the build and fails the run if the
gaming layer did not execute.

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

`-HagsMode` defaults to `leave` on the Standard builder; Core defaults to `on`.

### What changes

Additive only:

1. `scripts/tiny11maker-headless.ps1` — new optional parameters:
   `-GamingProfile`, `-GamingProfileFile`, `-GamingGroups`, `-HagsMode` (default
   `leave`), `-PreserveWebView2` and `-PreserveXbox`. All default off, so an existing
   Standard invocation behaves exactly as it does today. The gaming engine is dot-sourced
   only when `-GamingProfile` is present, matching Core.
2. `config/gaming_profile_compatible.json` — the preset above.
3. `.github/workflows/build-tiny11-standard-gaming.yml` — a copy of the Standard workflow
   plus the three gaming inputs.
4. `scripts/gaming-profile.ps1` — `New-GamingFirstBootPayload` takes `-ProfilePath`, so
   the compatible preset is the profile bundled into the image for the revert script.
5. `README.md` and this file — the variant table and this implementation note.

No existing workflow file, preset or default is modified. `-PreserveWebView2` guards only
the WebView2 paths and the WinSxS WebView deletion, not the Edge or OneDrive removals;
without the switch the cleanup runs exactly as before. `-PreserveXbox` removes
`Microsoft.Xbox*` and `Microsoft.GamingApp` from Standard's AppX removal list, so the
profile can decide their fate.

### Implementation notes

The gaming engine is builder-agnostic: `Import-GamingProfile`, `Test-GamingProfile` and
the apply functions take a profile object and a staging directory. The Standard builder
uses the same four call sites Core uses:

- image-level package/feature removals, while the hives are unloaded
- registry tweaks after the Standard performance pass
- service tweaks after the Standard service pass
- payload staging before `Dismount-AndExport`

The essentials pass is **not** run. It is unconditional in Core-Gaming and turns
hibernation off in both the offline registry and first boot. Standard already removes 40+
apps, disables telemetry and applies its own service and privacy pass, so a second,
overlapping debloat layer adds risk without much gain. `gaming-firstboot.ps1` logs a
warning and continues when `essentials_profile.json` is absent.

The revert script is staged at `C:\Windows\Tiny11Gaming\Undo-GamingTweaks.ps1`. The
compatible preset's `serviceRestore` list is empty, so the script restores the registry
values it changed (Game Mode, FSO, MPO, mouse acceleration and so on) and switches the
power plan back to Balanced, without claiming that Bluetooth or Windows Search were
re-enabled.

### Known limitations

- **No dependency version check.** WebView2 is preserved, but the build does not validate
  `Microsoft.WindowsAppRuntime.2` or `Microsoft.VCLibs.140.00.UWPDesktop` versions. If a
  specific app rejects the runtime, install its dependencies after setup.
- **The aggressive preset is not Core-Gaming.** It applies Core-Gaming's group set to a
  Standard base; WinSxS servicing and Defender stay available by design. The
  `strip_background_noise` group still disables Bluetooth services, so use the default
  compatible preset if Bluetooth matters.
- **The revert script cannot restore removed packages or features.** An aggressive preset
  removes the Xbox stack and printing; the compatible preset removes neither.

### Non-goals

- Not replacing Core-Gaming, and not changing any of its defaults
- Not making Standard-Gaming the default download
- Not turning Standard into Core: WinSxS, WebView2, Bluetooth, Defender and Windows
  Update stay serviceable
- Not promising that every anti-cheat accepts every tweak; the compatible preset leaves
  VBS/HVCI on specifically to avoid that class of problem

---

## Attribution

The tweak set is modelled on [AtlasOS](https://github.com/Atlas-OS/Atlas), which is
GPLv3. No Atlas code or artifacts are redistributed here — the power scheme is
generated from Microsoft's own `powercfg` templates, and every setting is a documented
Windows registry value. Thanks to the Atlas team for documenting their reasoning
publicly.
