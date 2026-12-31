# Punto de partida (máquina de Alonso, 2026-12-05)

- Windows 11 Pro 25H2, build 26200.7171 · i5-12400 · 16 GB RAM · RTX 3060 · 1 monitor 1920×1080 @ 74 Hz (Samsung).
  **Corrección (2026-12-06):** son dos monitores 1920×1080, Samsung C32R50x y CHL C22X3F; el principal en (0,0) y
  el secundario a la izquierda, en (−1920, 84).
- Modo oscuro (apps y sistema), transparencia desactivada, color de acento sin aplicar a la barra.
- Instalado: **StartAllBack 3.9.29** (a desinstalar), **Wallpaper Engine**. No instalados: Windhawk, Rainmeter, Open-Shell.
- `winget` v1.29 disponible. Sin scoop.

## Configuración de StartAllBack (`HKCU\Software\StartIsBack`)

Casi todo por defecto: sin estilos ni orbe custom.

| Valor | Dato | Lectura |
|---|---|---|
| `FatTaskbar` | 1 | barra gruesa |
| `TaskbarCenterIcons` | 2 | íconos centrados |
| `TaskbarGrouping` | 1 | agrupar botones |
| `TaskbarLargerIcons` / `TaskbarSpacierIcons` | 0 / 0 | tamaño normal |
| `TaskbarTranslucentEffect` | 0 | sin translucidez |
| `Start_MinMFU` | 3 | pocos "más usados" en Inicio |
| `TaskbarStyle`, `OrbBitmap`, `AlterStyle` | vacío | estilo por defecto |

Respaldo: `reg export HKCU\Software\StartIsBack` antes de desinstalar (pendiente).

## Estado tras la sesión 001 (2026-12-06)

- **StartAllBack desinstalado** (respaldo en `backup/startallback.reg`, fuera de git).
- **Rainmeter 4.5.28** (`winget pin`; autoactualización apagada en `Rainmeter.ini`), autoarranque por
  `Rainmeter.lnk` en la carpeta Inicio del usuario; layout `LCARS` cargado; skins enlazadas al repo por junction.
- **Windhawk 1.7.3** (`winget pin`), tarea `WindhawkUpdateTask` deshabilitada, `DisableUpdateCheck=1`,
  `AlwaysCompileModsLocally=1`. Mods: `windows-11-taskbar-styler` 1.11.2 y `taskbar-icon-size` 1.3.11. Restos de
  Windhawk 1.6 limpiados (mod `taskbar-volume-control` y su DLL).
- Barra de 56 px (zona de trabajo 1920×1024), íconos a la izquierda, fondo negro sólido, esquema de sonidos «LCARS»,
  Antonio instalada por usuario. Wallpaper Engine sigue instalado (no corre).
- Respaldos en `backup/`: `startallback.reg`, `sounds-before.reg`, `wallpaper-before.txt`, `rainmeter-before.ini`,
  más los logs `migrate.log` e `install-mods*.log`.

## Estado tras la sesión 002 (2026-12-06)

- **Dos monitores** (ver la corrección arriba). La pantalla 2 aún sin skins (diseño aprobado en la fase 2).
- **10 lanzadores** (Steam agregado); la skin `Column` en y=704.
- **Sound Keeper 1.3.6** en `%USERPROFILE%\.cache\finalistas\soundkeeper\`, con acceso directo «Sound Keeper» en la
  carpeta Inicio del usuario (`sleepy`).
- **Wallpaper Engine desinstalado** por Alonso.
- Salidas de audio: JBL Go 3 (parlante) y JBL Tune 770NC (audífonos), ambos Bluetooth (adaptador Barrot 5.4).
- Strawberry Perl trae `windres` 2.40 y `gcc` 13.1 (para compilar la skin de Open-Shell).

## Estado tras la sesión 003 (2026-12-06)

- **Open-Shell 4.4.198** (solo el menú; `winget pin`; `HKLM\SOFTWARE\OpenShell\OpenShell` `Update=0`), autoarranque por
  `HKLM\...\Run` y el *hook* COM del instalador. Skin `C:\Program Files\Open-Shell\Skins\LCARS.skin7` (escribible por
  Usuario); `StartMenuL10N.ini` con `Menu.Shutdown = POWER DOWN` (original en `backup/StartMenuL10N.ini.orig`).
  Ajustes de `openshell/settings.xml` en `HKCU\Software\OpenShell\StartMenu\Settings`; sin fijados de entrada.
- **Windhawk**: tres mods (`windows-11-taskbar-styler` 1.11.2 con el rótulo «01 ACCESS», `taskbar-icon-size` 1.3.11,
  `taskbar-show-desktop-button-aero-peek` 1.0.2); ACL de sus DLL reseteada a la de la carpeta.
- **HKCU**: menú contextual clásico (`Classes\CLSID\{86ca1aa0-…}\InprocServer32` con valor vacío) y
  `Software\Microsoft\Windows\DWM` `EnableAeroPeek=1`.
- **Sonidos v3** en `rainmeter/LCARS/@Resources/Sounds` (mismo esquema «LCARS»). Carpeta local `preview/` sobrante
  (ignorada por git; se puede borrar).
- Presupuesto de la capa: 25,0 MB privados, 0,03 % de CPU. Último arranque del PC antes del reinicio: 2026-11-22.

## Estado tras la sesión 004 (2026-12-06)

- **Rainmeter**: skins nuevas `Bay` (190,192) y `Core` (300,182); `Telemetry` retirada; `Ambient` en (1520,188), con
  pestaña DATA STREAM 03 y 28 filas que llenan el panel (`Ambient.lua`). Layout con `FadeDuration=0` en las 7 skins.
  `Core` es dueña de todas las medidas (`nvidia-smi` cada 10 s, ahora con `memory.total`).
- Presupuesto de la capa en reposo: **34,4 MB privados** (Rainmeter 24,6), **0,14 % de CPU**.
- `explorer.exe` creció de 345 a **886 MB privados** en la sesión (no cuenta en el presupuesto): medirlo tras el
  reinicio y con el tiempo.
- **Reinicio el 2026-12-09 a las 05:44** (el anterior, 2026-11-22): la capa arrancó sola (Rainmeter, Sound Keeper,
  StartMenu, Windhawk), `install-openshell.ps1 -Check` y `install-soundkeeper.ps1 -Check` en 0; capa 33,2 MB
  privados; `explorer.exe` 319 MB a las 9,4 h. Falta la verificación visual y con mouse (sesión 005).
- Carpeta local `preview/` (sobrante de la sesión 002) borrada por Alonso el 2026-12-09.
