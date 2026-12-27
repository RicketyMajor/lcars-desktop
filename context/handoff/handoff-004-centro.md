# Handoff 004: centro de la pantalla principal (sub-proyecto 3)

> Fecha: 2026-12-06 · Autor: Claude (Opus 5.5) con Alonso · Continúa: `handoff-003-menu-inicio.md` ·
> Sesión **en curso** (guardado al ~40 % de contexto, a pedido de Alonso; la sesión sigue)

## Abrir primero (si se retoma tras una compactación)
1. **Bug abierto: el fundido de arranque deja skins a media opacidad** (`Launchers`, `Bay`, a veces `Core`) cuando
   varias cargan juntas (`!LoadLayout`; seguramente también al iniciar sesión). Se reproduce sin sonido con
   `reload4.ps1` (scratchpad: desactiva y activa Launchers, Bay, Core y Ambient) + `px.py` (muestrea píxeles de una
   captura). Opaco = `launcher1 FF9966`, `bay 9999CC`, `core tab FF9966`. Ver «Lo que no funcionó» y «Datos».
   Cambio **sin commit**: `FadeDuration=0` en las 7 secciones de `rainmeter/Layouts/LCARS/Rainmeter.ini` (sin
   verificar). Siguiente paso: comprobar si el ajuste llega al `Rainmeter.ini` vivo (leerlo con PowerShell: es
   UTF-16) o probarlo con un `!LoadLayout` (suena el arranque: mirar antes `fg.ps1`). Si no alcanza, la salida
   simple es una guarda en `@Resources/Boot.inc`: repetir `T8` tras `Wait 1500` (y otra a los ~3 s).
2. Después: **Tarea 5** del plan (crítica visual con `impeccable`, visto bueno estético de Alonso con la captura,
   `medir.ps1` en reposo) y **Tarea 6** (README, `docs/screenshot.png`, contexto, `verify-and-stop`, `code-review`,
   push a la cola).
3. Al cerrar: Alonso **reinicia el PC**; la sesión 005 verifica el arranque (lo de «Abrir primero» del handoff 003
   más `tools/test-core.ps1` y que ninguna skin quede a media opacidad).

## Pendiente para Alonso
- Visto bueno estético de la captura del centro (Tarea 5).
- Reiniciar el PC al terminar la sesión.
- Opcional: borrar la carpeta local `preview/` (sigue ahí).

## Estado
- **Hecho:** brainstorming en 5 rondas → spec fina (`../specs/2026-12-06-fase2-design.md`, sección 3, «Detalle
  aprobado, sesión 004») → plan (`../specs/2026-12-06-plan-fase2-3-centro.md`) → **tareas 1–4**:
  `tools/test-core.ps1` (22 chequeos), `Bay` (corchete estático), `Core` (placa con todas las medidas, pistas,
  alertas, clic), `Telemetry` borrada, `Ambient` arriba con DATA STREAM 03, layout nuevo cargado.
  **`test-core.ps1`: 22/22 PASS** (valores contra Windows y `nvidia-smi`, alerta forzada con sonido y parpadeo,
  clic en DATA STORAGE abre Este equipo).
- Commits: `469aaad` (spec), `a30a88c` (prueba), `568d0dd` (Bay), `3e5c268` (Core), `95561fd` (retirar Telemetry).
  Sin push todavía (la cola estaba vacía al empezar).
- **Presupuesto** (medido durante pruebas): capa **33,4 MB privados** (Rainmeter 23,3; antes 15,1: +8,2, el doble
  de lo estimado) y 0,09 % de CPU. Dentro de 40, pero queda poco margen para la pantalla 2. Repetir en reposo.
- `explorer.exe` midió **532,9 MB privados** (344,7 en la sesión 003): no cuenta en el presupuesto; vigilar.

## Agentes de la sesión
Ninguno.

---

## Meta
Sub-proyecto 3: llenar el centro con una bahía LCARS (corchete de dos codos) y un esquema tipo placa del propio PC
con valores reales; retirar `Telemetry` sin duplicar medidas; dentro del presupuesto.

## Lo que funcionó
- Preguntas con vista previa ASCII de a 3–4 por ronda: el diseño fino quedó en 5 rondas.
- **Probar antes de planificar** con una skin oculta y temporal (`Documents\Rainmeter\Skins\_probe`, ya borrada):
  resolvió lo que la documentación no dice (ver «Datos»).
- Código escrito una sola vez en el plan y sacado con `extract.py` (scratchpad), como en la sesión 003.
- Gancho de prueba `mDump` (medida deshabilitada que `test-core.ps1` habilita): valores vivos sin capturas.
- Leer el código de Rainmeter 4.5.28 (`gh api … ?ref=v4.5.28.3936`, copia en `scratchpad/rm-src/`).

## Lo que no funcionó (y por qué)
- **Barras de GPU llenas:** en Rainmeter los nombres de sección **no distinguen mayúsculas**; `mGPUs`, `mVRAMs`,
  `mTemps` eran las mismas secciones que `mGpuS`, `mVramS`, `mTempS`. Se renombraron todas las medidas de pasos
  a `…Step` y se dejó la advertencia en `Core.ini`.
- **Contar procesos** para la barra inferior: no hay medida nativa (PDH mete el CLR; `tasklist` periódico cuesta
  más que la capa). Claude lo había llamado «barato»; se corrigió antes de aprobar (quedó LINK ONLINE/OFFLINE).
- **Órdenes a Rainmeter desde Git Bash** fallaron sin aviso; desde PowerShell funcionan.
- **Fundido cortado** al mover una skin justo después de activarla (`!Move`/`!ZPos`): se arregla con `!Refresh`.
- **Fundido congelado al cargar varias skins** (bug abierto): `!FadeDuration 0` y `!WriteKeyValue … FadeDuration 0`
  en el `Rainmeter.ini` vivo **no dejaron rastro** al leerlo, así que la prueba de la hipótesis no fue válida aún.
- Barras invertidas en heredocs de Python (trampa de la sesión 003) otra vez: salió bien por suerte; usar Edit/Write.

## Datos para seguir (verificados)
- `!WriteKeyValue` **no crea** el archivo (crearlo antes); escribe en `#SETTINGSPATH#`.
- `FreeDiskSpace` de una unidad ausente: libre 0, total 0, etiqueta vacía. H: = «Google Drive», 400 GB.
- `Calc` puede leerse a sí mismo (histéresis, parpadeo). `Uptime` con días: `13D 15:28:58`. `[\x00B7]` funciona.
- Carpetas de skin nuevas: Rainmeter no las ve hasta `!RefreshApp`. El `Rainmeter.ini` vivo es **UTF-16**
  (`grep` de Bash no lo lee; usar PowerShell o `live.ps1` del scratchpad).
- `ActionTimer` 4.5.28 (`Plugins/PluginActionTimer/PluginActionTimer.cpp:286`) manda cada paso con
  `SendNotifyMessage`; el receptor (`Rainmeter.cpp:766`) lo descarta si `HasSkin` falla. Rainmeter además hace su
  propio fundido al cargar (`Skin.cpp:318`, `FadeWindow`, 250 ms por defecto, ajuste `FadeDuration` por skin,
  `Skin.cpp:2257`), y `ShowWindowIfAppropriate` (`Skin.cpp:3646`) lo relanza hacia el alfa **actual** si ve la
  ventana en 0. Hipótesis: con el hilo principal atascado cargando `Core`, ese fundido interno termina fijando el
  alfa del paso en que iba el nuestro (160, 128, 64).
- Herramientas del scratchpad: `extract.py`, `live.ps1`, `fg.ps1` (primer plano y juegos), `px.py`, `reload4.ps1`.

## Decisiones clave
`../decisions/log.md`: «Sesión 004, arranque…» y «Sub-proyecto 3: tareas 1–4».

## Verificación (hasta aquí)
- `tools/test-core.ps1` 22/22; capturas del centro revisadas (render correcto tras el arreglo de nombres).
- No verificado: el fundido al cargar el layout o al iniciar sesión; `medir.ps1` en reposo; la crítica visual.

## Arranque rápido
```
powershell -ExecutionPolicy Bypass -File tools\test-core.ps1          # mueve el mouse: escritorio libre (o -NoClick)
powershell -ExecutionPolicy Bypass -File tools\medir.ps1 -Seconds 60
& "$env:ProgramFiles\Rainmeter\Rainmeter.exe" '!Refresh' 'LCARS\Core'  # desde PowerShell, no Git Bash
git push queue main:lcars                                              # NUNCA a origin
```
