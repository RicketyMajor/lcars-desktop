# lcars-desktop

An LCARS (Star Trek: The Next Generation) interface for Windows 11: a desktop frame with elbows, a stardate
clock, launchers and live telemetry, an LCARS taskbar and original synthesized computer sounds. Built on free
tools and kept light: measured at rest, the whole layer (Rainmeter + Windhawk) uses **0.02 % CPU and
18 MB of private memory** (the working set, 70–100 MB, is mostly Windows DLLs shared with other processes).

![LCARS desktop on Windows 11: elbows, stardate header, launcher column, sensor array and LCARS taskbar](docs/screenshot.png)

> Fan project. Star Trek and LCARS are trademarks of CBS Studios / Paramount; this project is not affiliated
> with them and ships no audio, images, logos or fonts from the franchise. Every sound here is synthesized by
> `tools/make_sounds.py`.

## What's inside

| Layer | Tool | Files |
|---|---|---|
| Desktop frame: elbows, header with stardate, 10 launchers, telemetry, ambient readouts | [Rainmeter](https://www.rainmeter.net/) | `rainmeter/LCARS/`, `rainmeter/Layouts/LCARS/` |
| Taskbar: black bar, orange elbow block with the «01 ACCESS» Start label, pill buttons, Antonio clock, Windows 7 Aero Peek | [Windhawk](https://windhawk.net/) + *Windows 11 Taskbar Styler* | `windhawk/` |
| Start menu: Windows 7 style (two columns, search), LCARS skin; Shift+Win still opens the Windows menu | [Open-Shell](https://github.com/Open-Shell/Open-Shell-Menu) 4.4.198 | `openshell/` |
| Sound scheme, font, black wallpaper, left-aligned taskbar | Windows | `install.ps1` |

Stardates use the TNG era shifted by 338 years (2026 → 2364 → 41000.0, plus 1000 per year), so today reads
like an episode. `tools/stardate.py` is the reference implementation.

## Requirements

Windows 11 (built and tested on 25H2, build 26200) at 1920×1080. Other resolutions work, but the bars and the
taskbar's elbow block are tuned for 1920 px wide (see `ColW` in `Variables.inc` and the gradient offset in
`windhawk/taskbar-styler.json`).

## Install

1. Back up and remove other taskbar replacements first: the Taskbar Styler only works on the native Windows 11
   taskbar. For StartAllBack, `tools/migrate.ps1` does it (step 3).
2. Install Rainmeter 4.5.28. Create `%APPDATA%\Rainmeter\Rainmeter.ini` with `DisableVersionCheck=1` and
   `DisableAutoUpdate=1` under `[Rainmeter]` **before** its first run: otherwise it silently updates itself.
   ```powershell
   winget install --id Rainmeter.Rainmeter --exact --version 4.5.28.3936 --silent --custom "/AUTOSTARTUP=1"
   winget pin add --id Rainmeter.Rainmeter --exact --blocking
   ```
3. From an **elevated** PowerShell in the repo folder:
   ```powershell
   powershell -ExecutionPolicy Bypass -File tools\migrate.ps1          # removes StartAllBack, installs Windhawk 1.7.3 pinned, turns off its update ping
   powershell -ExecutionPolicy Bypass -File tools\install-openshell.ps1  # Open-Shell 4.4.198 (Start menu only, pinned, no update check), the LCARS skin, then the Windhawk mods
   ```
   `install-openshell.ps1` ends by running `windhawk\install-mods.ps1` (LCARS taskbar mods, sha256-checked, no
   Windhawk window needed), which you can also run on its own. Its log goes to `backup\install-openshell.log`.
4. From a normal PowerShell in the repo folder (idempotent, no admin rights):
   ```powershell
   powershell -ExecutionPolicy Bypass -File install.ps1
   ```
   It installs the Antonio font for your user, applies the *LCARS* sound scheme, links
   `Documents\Rainmeter\Skins\LCARS` to this repo, loads the *LCARS* Rainmeter layout, aligns the taskbar left and
   sets a solid black wallpaper. Your previous sound scheme, wallpaper and Rainmeter settings are saved in `backup\` first.
   With Open-Shell installed it also imports `openshell\settings.xml`, turns on the classic right-click menu and
   Aero Peek (restarting Explorer once) and starts the menu.
5. Restart Explorer (or sign out and in) so the taskbar mods load cleanly.
6. Optional, for Bluetooth headphones or speakers that swallow the start of short sounds after a silence:
   `powershell -ExecutionPolicy Bypass -File tools\install-soundkeeper.ps1` installs
   [Sound Keeper](https://github.com/vrubleg/soundkeeper) 1.3.6 (sha256 and signature checked, no admin) and starts
   it with each sign-in. `-Check` verifies it, `-Remove` uninstalls it.

## Customize

- **Launchers:** edit `rainmeter/LCARS/@Resources/Launchers.inc` (label and command for each of the 10 buttons).
  A path in quotes needs them doubled (`""C:\Program Files\...""`): Rainmeter strips one pair. Check them all with
  `powershell -File tools\test-launchers.ps1` (it moves the mouse, clicks each button and closes what it opened).
- **Hover chirps off:** set `HoverPlay=` (empty) in `rainmeter/LCARS/@Resources/Variables.inc`.
- **Ambient readouts off:** set `Ambient=0` in the same file.
- **Sounds:** tweak `SOUNDS` in `tools/make_sounds.py` and run `python tools/make_sounds.py` (`--selftest` checks
  them without writing).
- **Start menu:** the art comes from `tools/make_menu_art.py` (colors, block codes, title, Start label), the skin
  from `openshell/skin/skin.txt`; run `python tools/make_menu_art.py` and then
  `powershell -File openshell\build-skin.ps1 -Deploy` (no admin: the installer leaves that one file writable).
  Labels, sounds and behavior live in `openshell/settings.xml`: re-run `install.ps1` to apply them. Check the menu
  with `powershell -File tools\test-menu.ps1` (it presses Win, clicks the Start block and searches for Notepad).

## Uninstall

Unload the LCARS layout in Rainmeter, disable the Taskbar Styler mod in Windhawk, re-import
`backup\sounds-before.reg` and pick your wallpaper again. For the Start menu, run
`tools\install-openshell.ps1 -Remove` elevated, delete
`HKCU\Software\Classes\CLSID\{86ca1aa0-34aa-4e8b-a509-50c905bae2a2}` (classic right-click menu) and restart Explorer.

## Credits and licenses

- Code and sounds: MIT (`LICENSE`).
- Font: [Antonio](https://github.com/googlefonts/antonioFont), SIL Open Font License 1.1
  (`rainmeter/LCARS/@Resources/Fonts/OFL.txt`).
- TNG palette: [joernweissenborn/lcars](https://github.com/joernweissenborn/lcars) (MIT).
- Technique references (nothing copied): the
  [Windows 11 taskbar styling guide](https://github.com/ramensoftware/windows-11-taskbar-styling-guide) and
  [LCARS-Door-Rainmeter-Skin](https://github.com/2bndy5/LCARS-Door-Rainmeter-Skin).
