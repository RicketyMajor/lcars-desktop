# Fuentes: punteros, no volcados

> Cada entrada: identificador + por qué importa. El detalle se busca al momento de usarlo.

## Las cuatro del TXT original (`repositorios-ideas.txt`, aquí mismo)

| Fuente | Licencia · versión (2026-12-05) | Por qué importa | Veredicto inicial |
|---|---|---|---|
| [Windhawk](https://windhawk.net/) · `ramensoftware/windhawk` | GPL-3.0 · v1.7.3 · 10k★ | Inyecta mods en `explorer.exe`: estiliza la barra de tareas y el menú Inicio nativos de Win11 casi sin costo | **Núcleo**: reemplaza a StartAllBack |
| [Rainmeter](https://www.rainmeter.net/) · `rainmeter/rainmeter` | GPL-2.0 · v4.5.28 · 6k★ | Widgets de escritorio en `.ini` (texto → versionable). Reloj, telemetría, lanzadores, sonidos | **Capa de escritorio** LCARS |
| [Open-Shell](https://github.com/Open-Shell/Open-Shell-Menu) | MIT · v4.4.198 · 9.5k★ | Menú Inicio clásico con *skins* propias y botón de Inicio custom | Opcional: alternativa al menú de Win11 |
| [LCARS-Command-Interface](https://github.com/HUHman416/LCARS-Command-Interface) | **Sin licencia** · v26 · 0★ | App Electron + Next.js "hecha con ChatGPT"; `page.tsx` de 337 KB | **Solo referencia visual**. Electron = 150–400 MB RAM; sin licencia no se puede reutilizar código |

## Mods de Windhawk relevantes (`ramensoftware/windhawk-mods/mods/<id>.wh.cpp`)

- `windows-11-taskbar-styler` (v1.11.2): temas = colecciones de estilos XAML. Hay ~40 temas; ninguno LCARS (ni para YASB, Zebar o Seelen).
  Guía y formato de temas: `ramensoftware/windows-11-taskbar-styling-guide` (carpeta `Themes/`).
- `windows-11-start-menu-styler`, `windows-11-notification-center-styler`, `windows-11-file-explorer-styler`.
- `taskbar-clock-customization` (formato del reloj), `taskbar-grouping`, `taskbar-labels`, `taskbar-icon-size`,
  `start-button-replacer`, `taskbar-start-button-position`, `taskbar-on-top`, `taskbar-vertical`.

## Otras

- Fuente LCARS libre: **Antonio** (Google Fonts, OFL). La canónica (Swiss 911 Ultra Compressed) es comercial.
- Rainmeter 5.0 (para el Player de la fase 2): [releases](https://github.com/rainmeter/rainmeter/releases);
  el 2026-12-06 iba en **RC2** (2026-11-16), con 4.5.28 como estable; el 2026-12-09, igual (tags `5369`/`5371` sin
  release). Al salir la estable: auditar y subir a mano.
- `RicketyMajor/commit-queue` (local: `Documents/dev/commit-queue/README.md`): publicación por goteo de commits
  del 2026-12-06 al 2027-01-16. Cómo agregar un destino: sección «Agregar un destino» del README.

## Investigación ampliada

`repos-referencia.md` (agente Fable, 2026-12-05): ~75 entradas en 9 categorías, paleta TNG en hex, fórmulas de
fecha estelar, receta de sonido y Top 5. Lo clave: la única skin LCARS de Rainmeter reutilizable es
`2bndy5/LCARS-Door-Rainmeter-Skin` (MIT); la paleta, de `joernweissenborn/lcars` (MIT); las guías de Windhawk no
tienen licencia (se usan como técnica, no se copian).

## Auditorías antes de instalar (2026-12-05, receta `~/.claude/recetas/auditar-terceros.md`)

| Archivo | Veredicto | Lo esencial |
|---|---|---|
| `auditoria-rainmeter.md` | condicional | 4.5.28 firmada; **se autoactualiza en silencio**: `DisableVersionCheck=1` y `DisableAutoUpdate=1` en `Rainmeter.ini` antes del primer arranque (y en el layout). Instalado y fijado con `winget pin`. |
| `auditoria-windhawk.md` | condicional | 1.7.3; deshabilitar `WindhawkUpdateTask` (manda id + lista de mods), compilar mods en local, UI cerrada. Hay residuos de Windhawk 1.6 con `taskbar-volume-control` activo. |
| `auditoria-openshell.md` | condicional | 4.4.198 sin firmar; solo `ADDLOCAL=StartMenu`; apagar el chequeo semanal (`Update=0`). Skins solo en `Program Files`. Fase 2. |

## Investigación de la sesión 002 (2026-12-06)

| Archivo | Lo esencial |
|---|---|
| `investigacion-pantalla2-fondo.md` (Fable) | Rainmeter multimonitor (`WindowX=0@2`; si el monitor falta, la skin cae sobre el principal: hace falta guarda), 13 ideas de contenido con costo, fondo (negro es canónico; estrellas procedurales o imagen por monitor con `IDesktopWallpaper`). Opciones A/B/C. |
| `investigacion-openshell-win7.md` (Opus) | Estilo Win7 `.skin7` sirve para LCARS (fondo 6×3 con codo y banda, píldoras con alfa, Antonio por GDI). Compila aquí con `windres` + `gcc -shared -nostdlib -s -Wl,--entry=0`. Iterar sin admin con `OPTION_IMAGE`. Botón: el nativo estilizado (la ventana `Start` ya mide 150 px). «Más Win7» compatible: menú contextual clásico y Aero Peek; los flyouts de Win7 chocan con el styler. Corrige la auditoría: `fullalpha` sí va en `.skin7`; `EnableStartButton` no está forzado. |
| `investigacion-centro-y-pantalla2.md` (Fable) | 15 capturas vistas: ninguna deja el centro vacío; 9/15 lo llenan con material de Paramount. Lo que quita el vacío es el **marco anidado** (codo interior + bahía titulada, 8/15); lo mejor, dibujo + líneas a datos reales. Diseños U (idea de Alonso), N, P, V; recomienda U + N y luego P. Guarda de segundo monitor: `SysInfo NUM_MONITORS` + `!ActivateConfig`/`!DeactivateConfig`. |
| `auditoria-soundkeeper.md` (Opus) | Sound Keeper 1.3.6 (MIT, firmado, 624★, sin red ni registro): **condicional**. Comando con dos sha256 y firma; modo `Primary` + `sleepy`; probar Fluctuate → sine → pink. Ojo: `winget install SoundKeeper` es otro proyecto. |
| `sonidos-star-trek.md` (Opus) | Rasgos TNG (par 11/12, tono fijo, quintas, blips de 14 ms) y 5 cambios a `make_sounds.py` (cola sin clic final, timbre «par», pentatónica, sonido `working`, eventos que aguanten Bluetooth). Ningún CC0 se parece. |
| Skill externa `windhawk-theming` ([miketolhurst/windows-11-themes-and-wallpapers](https://github.com/miketolhurst/windows-11-themes-and-wallpapers), `skills/windhawk-theming/SKILL.md`) | No instalada (sin licencia, 0★). Solo referencia: selectores `Grid#NotificationCenterGrid` y `Grid#CalendarCenterGrid` del centro de notificaciones. |

## Cómo instala mods la UI de Windhawk (para `windhawk/install-mods.ps1`)

Código de `ramensoftware/windhawk` en el tag v1.7.3, carpeta `src/vscode-windhawk/src/utils/`:
- `modFilesUtils.ts:125-135`: nombre `<id>_<versión>_<6 dígitos>.dll` y URL `https://mods.windhawk.net/mods/<id>/<versión>_64.dll`.
- `compilerUtils.ts:357-400`: copia `libc++.dll`→`libc++.whl`, `libunwind.dll`→`libunwind.whl` y `windhawk-mod-shim.dll`
  a `C:\ProgramData\Windhawk\Engine\Mods\64`.
- `modConfigUtils.ts`: campos del registro (`LibraryFileName`, `Disabled`, `Include`, `Exclude`, `Architecture`,
  `Version`, `SettingsChangeTime`) en `HKLM\SOFTWARE\Windhawk\Engine\Mods\<id>`; ajustes aplanados
  (`controlStyles[0].styles[0]`) en la subclave `Settings` (formato confirmado en `ModDetailsSettings.spec.ts`).
- `src/windhawk/app/service.cpp:262`: el servicio lanza `windhawk.exe -tray-only` en cada inicio de sesión.

Los clones y descargas de las auditorías quedaron en el scratchpad de la sesión 001 (efímero): para volver a
mirarlos, clonar el tag de nuevo.

## Investigación de la sesión 003 (2026-12-06)

| Archivo | Lo esencial |
|---|---|
| `investigacion-boton-inicio.md` (Fable) | Selector del ícono de Inicio (con y sin `Grid`); texto solo con PNG (`ImageBrush` en el `TaskListButtonPanel`, con `Width=150`); gana la última regla del styler; con Open-Shell el hover sobre Inicio se pierde (#1676). |
| `auditoria-aero-peek.md` (Opus) | `taskbar-show-desktop-button-aero-peek` 1.0.2, **condicional**: DLL sha256 `e8a30ab9…28431`, solo `explorer.exe`, sin red; `hoverDelay` explícito; Peek activado en Windows (`EnableAeroPeek=1`). |
| Código de Open-Shell v4.4.198 (clon disperso en el scratchpad de la sesión 003, efímero) | Formato de `settings.xml` (`Lib/Settings.cpp`), argumentos de `StartMenu.exe`, `StartMenuL10N.ini`, medición del botón de apagado (`MenuPaint.cpp:2311`). Para volver a mirarlo: clonar el tag. |

## Investigación de la sesión 004 (2026-12-06)

| Fuente | Lo esencial |
|---|---|
| Código de Rainmeter **4.5.28** (`gh api -H "Accept: application/vnd.github.raw" "repos/rainmeter/rainmeter/contents/<ruta>?ref=v4.5.28.3936"`) | `Library/Skin.cpp:318` (fundido propio al mostrar una skin), `:2257` (`FadeDuration` por skin, 250 por defecto), `:3646` (`ShowWindowIfAppropriate` lo relanza hacia el alfa actual); `Plugins/PluginActionTimer/PluginActionTimer.cpp:286` (`SendNotifyMessage` por paso); `Library/Rainmeter.cpp:766` (descarta la orden si `HasSkin` falla); `Library/CommandHandler.cpp:~905` (`!WriteKeyValue`: solo carpeta de skins o de ajustes, el archivo debe existir). En la 5.0, `ActionTimer` pasó a `Library/MeasureActionTimer.cpp`. |
| Docs de Rainmeter: [Uptime](https://docs.rainmeter.net/manual/measures/uptime/), [FreeDiskSpace](https://docs.rainmeter.net/manual/measures/freediskspace/), [Histogram](https://docs.rainmeter.net/manual/meters/histogram/), [SysInfo](https://docs.rainmeter.net/manual/measures/sysinfo/) | Formato `%1..%4` y `AddDaysToHours`; `Label=1`/`Total=1` (una unidad ausente da 0 y etiqueta vacía, probado); el histograma guarda una muestra por píxel de ancho; `INTERNET_CONNECTIVITY` da 1/−1. |
| Crítica visual con `impeccable` (revisor Opus aparte) y revisión de código en dos ejes (estándares y spec, Opus) | Informes efímeros en el scratchpad de la sesión; lo aplicado y lo aceptado como desviación está en `../decisions/log.md` (entradas del sub-proyecto 3). |
