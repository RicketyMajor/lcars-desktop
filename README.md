# lcars-desktop

An LCARS (Star Trek: The Next Generation) interface for Windows 11: a desktop frame with elbows, a stardate
clock, launchers and live telemetry, an LCARS taskbar and original synthesized computer sounds. Built on free
tools and kept light: the whole layer targets **≤ 60 MB of RAM and < 1 % CPU at rest**.

> Fan project. Star Trek and LCARS are trademarks of CBS Studios / Paramount; this project is not affiliated
> with them and ships no audio, images, logos or fonts from the franchise. Every sound here is synthesized by
> `tools/make_sounds.py`.

## What's inside

| Layer | Tool | Files |
|---|---|---|
| Desktop frame: elbows, header with stardate, 9 launchers, telemetry, ambient readouts | [Rainmeter](https://www.rainmeter.net/) | `rainmeter/LCARS/`, `rainmeter/Layouts/LCARS/` |
| Taskbar: black bar, orange elbow block under Start, pill buttons, Antonio clock | [Windhawk](https://windhawk.net/) + *Windows 11 Taskbar Styler* | `windhawk/` |
| Start menu with an LCARS skin (phase 2) | [Open-Shell](https://github.com/Open-Shell/Open-Shell-Menu) | `openshell/` |
| Sound scheme, font, black wallpaper, left-aligned taskbar | Windows | `install.ps1` |

Stardates use the TNG era shifted by 338 years (2026 → 2364 → 41000.0, plus 1000 per year), so today reads
like an episode. `tools/stardate.py` is the reference implementation.

## Requirements

Windows 11 (built and tested on 25H2, build 26200) at 1920×1080. Other resolutions work, but the bars and the
taskbar's elbow block are tuned for 1920 px wide (see `ColW` in `Variables.inc` and the gradient offset in
`windhawk/taskbar-styler.json`).

## Install

1. Uninstall other taskbar replacements first (StartAllBack, ExplorerPatcher): the Taskbar Styler only works on
   the native Windows 11 taskbar.
2. Install the tools (pinned versions, see `windhawk/mods.md`).
3. Run the installer from the repo folder. It is idempotent and needs no admin rights:
   ```powershell
   powershell -ExecutionPolicy Bypass -File install.ps1
   ```
   It installs the Antonio font for your user, applies the *LCARS* sound scheme, links
   `Documents\Rainmeter\Skins\LCARS` to this repo, loads the *LCARS* Rainmeter layout, aligns the taskbar left and
   sets a solid black wallpaper. Your previous sound scheme and wallpaper are saved in `backup\` first.
4. In Windhawk, install *Windows 11 Taskbar Styler*, open its **Advanced** tab and paste the contents of
   `windhawk/taskbar-styler.json` into the mod settings.

## Customize

- **Launchers:** edit `rainmeter/LCARS/@Resources/Launchers.inc` (label and command for each of the 9 buttons).
- **Hover chirps off:** set `HoverPlay=` (empty) in `rainmeter/LCARS/@Resources/Variables.inc`.
- **Ambient readouts off:** set `Ambient=0` in the same file.
- **Sounds:** tweak `SOUNDS` in `tools/make_sounds.py` and run `python tools/make_sounds.py`.

## Uninstall

Unload the LCARS layout in Rainmeter, disable the Taskbar Styler mod in Windhawk, re-import
`backup\sounds-before.reg` and pick your wallpaper again.

## Credits and licenses

- Code and sounds: MIT (`LICENSE`).
- Font: [Antonio](https://github.com/googlefonts/antonioFont), SIL Open Font License 1.1
  (`rainmeter/LCARS/@Resources/Fonts/OFL.txt`).
- TNG palette: [joernweissenborn/lcars](https://github.com/joernweissenborn/lcars) (MIT).
- Technique references (nothing copied): the
  [Windows 11 taskbar styling guide](https://github.com/ramensoftware/windows-11-taskbar-styling-guide) and
  [LCARS-Door-Rainmeter-Skin](https://github.com/2bndy5/LCARS-Door-Rainmeter-Skin).
