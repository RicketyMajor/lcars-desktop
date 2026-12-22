# Windhawk setup

Pinned versions, audited on 2026-12-05 (details: `context/sources/auditoria-windhawk.md`).

| Piece | Version | Why |
|---|---|---|
| Windhawk | 1.7.3 | Latest stable on winget. 2.0 is still alpha. |
| `windows-11-taskbar-styler` | 1.11.2 | The LCARS taskbar: paste `taskbar-styler.json` into the mod's **Advanced** tab (fix the `startLabel` path to `windhawk\assets\start-01-access-v1.png` in your copy; `install-mods.ps1` does it for you). Leave `theme` empty: the built-in themes send daily stats. |
| `taskbar-icon-size` | 1.3.11 | A taller taskbar (StartAllBack's "fat taskbar"). |
| `taskbar-show-desktop-button-aero-peek` | 1.0.2 | Windows 7 Aero Peek: hovering the Show desktop corner for 500 ms previews the desktop. Needs Peek on in Windows (`install.ps1` sets it). |
| `windows-11-notification-center-styler` | 1.8 | Phase 2: LCARS notification center. |

## Install (elevated PowerShell)

```powershell
winget install --id RamenSoftware.Windhawk --exact --version 1.7.3 --source winget --accept-package-agreements --accept-source-agreements
winget pin add --id RamenSoftware.Windhawk --exact --blocking
# The daily update check runs as SYSTEM and posts a persistent id and your mod list: disable the task, the registry value alone is not enough.
schtasks /change /tn WindhawkUpdateTask /disable
reg add "HKLM\SOFTWARE\Windhawk\Settings" /v DisableUpdateCheck /t REG_DWORD /d 1 /f
# Compile mods from their source instead of downloading unsigned prebuilt DLLs.
reg add "HKLM\SOFTWARE\Windhawk\Settings" /v AlwaysCompileModsLocally /t REG_DWORD /d 1 /f
```

Then install the mods with `install-mods.ps1` (elevated): it downloads the prebuilt DLLs of the versions above from
`mods.windhawk.net`, checks their sha256 against the audit, and writes the mod and its settings to the registry the
way the Windhawk UI does (`-Check` prints the settings without touching anything). Doing it from the Windhawk
window instead also works: mod page → *Other versions*, then paste `taskbar-styler.json` in the **Advanced** tab.
Keep the window closed afterwards: it runs as administrator and the mods do not need it.

Do not update Windhawk from inside the app (its updater runs the new installer without verifying it); update
with winget after removing the pin.
