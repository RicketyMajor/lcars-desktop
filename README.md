# lcars-desktop

An LCARS (Star Trek: The Next Generation) interface for Windows 11: a desktop frame with elbows, a stardate
clock, launchers, a live board of the PC in the center, an LCARS taskbar, a Windows 7 style Start menu and original
synthesized computer sounds. Built on free tools and kept light: measured at rest, the whole layer (Rainmeter,
Windhawk, Open-Shell and Sound Keeper) uses **0.07 % CPU and 34 MB of private memory** (the working set, about
110 MB, is mostly Windows DLLs shared with other processes).

![LCARS desktop on Windows 11: elbows, stardate header, launcher column, center board of the PC and LCARS taskbar](docs/screenshot.png)

> Fan project. Star Trek and LCARS are trademarks of CBS Studios / Paramount; this project is not affiliated
> with them and ships no audio, images, logos or fonts from the franchise. Every sound here is synthesized by
> `tools/make_sounds.py`.

## What's inside

| Layer | Tool | Files |
|---|---|---|
| Desktop frame: elbows, header with stardate, 10 launchers, a center bay with a live board of the PC (processor threads, memory, GPU, drives, network; traces light up with activity, alerts blink), ambient readouts | [Rainmeter](https://www.rainmeter.net/) | `rainmeter/LCARS/`, `rainmeter/Layouts/LCARS/` |
| Taskbar: black bar, orange elbow block with the «01 ACCESS» Start label, pill buttons, Antonio clock, Windows 7 Aero Peek | [Windhawk](https://windhawk.net/) + *Windows 11 Taskbar Styler* | `windhawk/` |
| Start menu: Windows 7 style (two columns, search), LCARS skin; Shift+Win still opens the Windows menu | [Open-Shell](https://github.com/Open-Shell/Open-Shell-Menu) 4.4.198 | `openshell/` |
| Sound scheme, font, black wallpaper, left-aligned taskbar | Windows | `install.ps1` |

Stardates use the TNG era shifted by 338 years (2026 → 2364 → 41000.0, plus 1000 per year), so today reads
like an episode. `tools/stardate.py` is the reference implementation.

## What the labels mean

Everything on screen speaks ship English. This is what each label stands for in Windows.

**Header and frame**

| Label | Meaning |
|---|---|
| STARDATE 41929.3 | Today's date and time as a TNG stardate (see above); the Earth date and weekday sit under it |
| USS ENTERPRISE, NCC-1701-D . OPERATIONS | Decoration: the ship's name and registry |
| LCARS 47, 01-4471, 03-1701… | Decoration: block codes, like the panels in the series |

**Launchers** (left column): each button carries the name of the app it opens, CHROME to STEAM
(`rainmeter/LCARS/@Resources/Launchers.inc`).

**Taskbar and Start menu**

| Label | Meaning |
|---|---|
| 01 ACCESS | The Start button (Win key or click; Shift+Win opens the Windows menu) |
| LIBRARY COMPUTER | Title of the Start menu |
| ENTER QUERY | Search box |
| CREW QUARTERS 10 | Your user folder |
| PERSONAL LOGS 11 | Documents |
| INCOMING DATA 12 | Downloads |
| VISUAL RECORDS 13 | Pictures |
| AUDIO ARCHIVE 14 | Music |
| HOLO RECORDS 15 | Videos |
| MAIN COMPUTER 20 | This PC |
| ENGINEERING 30 | Settings |
| SYSTEMS CONTROL 31 | Control Panel |
| RECENT ENTRIES 40 | Recent files |
| DIRECT COMMAND 41 | Run (Win+R) |
| POWER DOWN | Shut down; the arrow beside it opens the other power options |

**Center bay** (MAIN COMPUTER · ACCESS 4471): a live board of this PC, updated every second. Clicking a component's
colored tab opens the Windows tool in the last column.

| Label | Meaning | Click opens |
|---|---|---|
| PRIMARY PROCESSOR | CPU. The 12 columns are its logical processors (threads); TOTAL is the overall usage | Task Manager |
| MEMORY BANKS | RAM. DIMM 1 and 2 are the two modules; IN USE is used / total memory | Task Manager |
| VISUAL PROCESSOR | GPU. LOAD is its usage, VRAM the video memory in use, TEMP its temperature in °C (`nvidia-smi`, every 10 s) | Task Manager |
| DATA STORAGE | Drives: used space on C:, D: and the Google Drive volume. OFFLINE means the drive is not connected | This PC |
| COMM LINK | Network: IN is download, OUT is upload, with the last 60 seconds drawn as a graph | Network Connections |
| OPTICAL DATA NETWORK | The bus joining the components. A component's line to it lights up while it is busy (by default CPU or GPU at 20 % or more, memory at 75 %, network at 100 KB/s) | |
| UPTIME | Time since Windows started (days, then hours:minutes:seconds) | |
| LINK ONLINE / OFFLINE | Internet connection; red when offline | |
| A tab blinking red, with the alert sound | Alert, by default: CPU (5 s average) or memory above 90 %, a drive more than 90 % full, or the GPU above 85 °C. The sound plays once per alert; the tab calms down when the value drops back (85 %, 89 %, 80 °C) | |

The thresholds and the hardware labels under each tab are set in `rainmeter/LCARS/@Resources/Variables.inc`.

**Right panel:** DATA STREAM 03 is ambient decoration, random numbers that change every few seconds, not data
(`Ambient=0` in `Variables.inc` turns it off). It fills the panel for now; `Rows` in
`rainmeter/LCARS/Ambient/Ambient.ini` shortens it when a media player takes the lower half.

**Sounds** (the Windows sound scheme *LCARS* plus the skins)

| Sound | When it plays |
|---|---|
| boot | Rainmeter starts (at sign-in) |
| click | Windows' default beep; clicking a launcher, a center tab or the Start button |
| hover | Pointing at a launcher or a center tab; opening a Start submenu |
| confirm | Information dialogs (Asterisk); running something from the Start menu |
| deny | Warning dialogs (Exclamation) |
| alert | Error dialogs (Critical Stop) and the center bay's alerts |
| notify | Notifications |
| usb-in, usb-out | A device is connected or disconnected |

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
- **Center board:** the hardware labels (CPU, memory, GPU, network) and the trace and alert thresholds are in the
  same file. The board draws 12 processor threads and 2 memory modules: for other counts edit
  `rainmeter/LCARS/Core/Core.ini`. GPU readings come from `nvidia-smi` (NVIDIA cards). Check the board with
  `powershell -File tools\test-core.ps1`: values against Windows and `nvidia-smi`, a forced alert and one click
  (`-NoClick` leaves the mouse alone).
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
