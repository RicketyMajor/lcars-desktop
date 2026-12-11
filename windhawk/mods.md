# Windhawk setup

Pinned versions, audited on 2026-12-05 (details: `context/sources/auditoria-windhawk.md`).

| Piece | Version | Why |
|---|---|---|
| Windhawk | 1.7.3 | Latest stable on winget. 2.0 is still alpha. |
| `windows-11-taskbar-styler` | 1.11.2 | The LCARS taskbar: paste `taskbar-styler.json` into the mod's **Advanced** tab. Leave `theme` empty: the built-in themes send daily stats. |
| `taskbar-icon-size` | 1.3.11 | A taller taskbar (StartAllBack's "fat taskbar"). |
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

Then, in the Windhawk window, install each mod at the version above (mod page → *Other versions*) and close
the window: it runs as administrator and does not need to stay open for the mods to work.

Do not update Windhawk from inside the app (its updater runs the new installer without verifying it); update
with winget after removing the pin.
