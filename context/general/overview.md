# Overview: lcars-desktop (star-trek-interface)

> El brief estable. Qué es el proyecto y sus reglas. Cambia poco; el estado vive en el último handoff.

## Qué es
Una capa de interfaz estilo **LCARS de Star Trek: TNG** sobre Windows 11 que reemplaza a StartAllBack (de pago).
Se arma con herramientas libres, cada una dueña de una capa:
- **Windhawk**: la barra de tareas (rótulo «01 ACCESS» en Inicio, Aero Peek) y, más adelante, las notificaciones;
- **Rainmeter**: el marco del escritorio con codos, la cabecera con fecha estelar, los lanzadores, la bahía del centro
  con la placa del PC (`Bay` + `Core`, dueña de todas las medidas; sesión 004) y el ambiente;
- **Open-Shell** 4.4.198: el menú Inicio estilo Windows 7 con skin LCARS propia (`openshell/`, sesión 003);
- **Windows**: el esquema de sonidos sintetizados propios, la fuente Antonio y el fondo negro;
- **Sound Keeper** 1.3.6: mantiene despierta la salida de audio Bluetooth para que no se pierdan los sonidos cortos.
La fase 2 (`../specs/2026-12-06-fase2-design.md`) ya sumó el audio, el menú Windows 7 y el esquema del PC en el
centro; faltan la **segunda pantalla** ambiental, las notificaciones LCARS y el Player (espera Rainmeter 5.0).

Repo público: `RicketyMajor/lcars-desktop`. Carpeta local: `Documents/dev/star-trek-interface`.

## Meta
Tener un escritorio "lo más Star Trek posible" que **arranque solo al iniciar sesión**, con estética precisa,
animaciones por evento, ambiente sutil y sonidos LCARS, consumiendo muy poco (lo contrario de Wallpaper Engine).

## A qué apuntar
1. Fidelidad LCARS TNG: paleta naranja/durazno/lila/azul sobre negro, codos con radio interior = mitad del
   exterior, Antonio en mayúsculas, textos en inglés in-universe.
2. Consumo mínimo: presupuesto en la spec (CPU < 1 % en reposo; ≤ 40 MB de memoria privada para toda la capa).
3. Todo lo que sea texto, versionado y reproducible (`install.ps1`, `tools/migrate.ps1`, `windhawk/install-mods.ps1`).

## Reglas y restricciones
- Nada de audio, logos ni fuentes de Paramount o de terceros sin licencia libre: el repo es público.
- Herramientas de terceros: auditar con `~/.claude/recetas/auditar-terceros.md` y fijar versión (`winget pin`).
- Commits sin firma ni trailer de Claude; **push solo** con `git push queue main:lcars` (commit-queue, hasta
  2027-01-16; un hook `pre-push` bloquea `origin`).
- Procesos que deben sobrevivir a la sesión (Rainmeter, Explorer) se lanzan con `Win32_Process.Create` (T120).
- Antes de un UAC, reiniciar el Explorador o hacer capturas: comprobar que Alonso no esté jugando.
- Documentación del proyecto en español (`context/`); README y código del repo en inglés.

## Partes interesadas
- Alonso (RicketyMajor): dueño, usuario único, decide estética y desinstalaciones.

## Fuera de alcance
Reemplazar `explorer.exe`; voz. (Varios monitores entró en la fase 2, como pantalla 2 ambiental: ver
`../specs/2026-12-06-fase2-design.md`. **Desde la sesión 005 entra todo Windows que se pueda** —bandeja, Configuración,
Explorador de archivos, íconos, cursores…— como fase 3, tras la pantalla 2: ver `../decisions/log.md`, 2026-12-09.)
