# Handoff 004: centro de la pantalla principal (sub-proyecto 3)

> Fecha: 2026-12-06 · Autor: Claude (Opus 5.5) con Alonso · Continúa: `handoff-003-menu-inicio.md` ·
> Sesión **cerrada**. El PC **se reinició** el 2026-12-09 a las 05:44 (comprobado al cerrar, 15:09 del mismo día)

## Abrir primero (sesión 005)
1. **Terminar de verificar el arranque** (sin preguntar, con herramientas; escritorio libre, ver `pausar-ui-si-juega`).
   **Ya comprobado** al cerrar (2026-12-09): la capa arrancó sola (Rainmeter, Sound Keeper, StartMenu, 2 × windhawk),
   `install-openshell.ps1 -Check` y `install-soundkeeper.ps1 -Check` en 0, capa 33,2 MB privados. **Falta:**
   `tools/test-menu.ps1` 6/6; `tools/test-core.ps1` **con clic** (tras los últimos cambios solo corrió con `-NoClick`
   porque el PC estaba bloqueado; con el mismo código del clic pasó antes); captura con `tools/captura.ps1`:
   **ninguna skin a media opacidad** (arreglo `FadeDuration=0`), rótulo «01 ACCESS», menú LCARS. Si
   `StartMenu.exe -autorun` mostró un aviso de actualización de Windows, anotarlo.
2. **Seguir `explorer.exe`**: 345 MB privados al empezar la sesión 004, **886** antes del reinicio, **319** a las
   9,4 h del arranque (2026-12-09 15:09). Medir de nuevo en la 005: si sigue creciendo sin pruebas de por medio, es
   una fuga dentro del Explorador (sospechosos: mods de Windhawk, Open-Shell); si no, eran las ventanas de las pruebas.
3. Siguiente: **sub-proyecto 4, pantalla 2 ambiental** (`../specs/2026-12-06-fase2-design.md`, sección 4):
   brainstorming → plan → ejecutar. **Presupuesto justo:** la capa está en 34,4 de 40 MB y la pantalla 2 se estimó
   en +3–6 MB: el diseño tiene que decir de dónde sale la memoria (p. ej. menos filas de `Ambient`, ventana de
   `Core` más chica o pantalla 2 muy estática).
4. Cola: `git fetch queue; git log queue/lcars..main` y **solo** `git push queue main:lcars`.

## Pendiente para Alonso
- Opcional: borrar la carpeta local `preview/` (`! rm -rf preview`; a Claude se lo bloqueó el permiso en la 003).
- Observación (no es de este proyecto): al cerrar, con el PC bloqueado, la GPU iba al 96 % y la memoria al 91 %
  (la alerta MEMORY BANKS de la placa está encendida por eso, y es correcta), y un proceso `node` acumula muchísimas
  horas de CPU. Vale mirarlo.
- Al volver del viaje (~2027-01-17): «Al volver» del README de `Documents/dev/commit-queue`.

## Estado
- **Hecho:** sub-proyecto 3 completo. Brainstorming en 5 rondas → spec fina → plan → 6 tareas: `Bay` (corchete
  estático), `Core` (placa con todas las medidas, pistas, alertas con histéresis, sonido y parpadeo, clic en las
  pestañas, gancho de prueba `mDump`), `Telemetry` borrada, `Ambient` llenando el panel derecho (Lua), crítica visual
  aplicada y aprobada por Alonso, README con glosario de rótulos y captura nueva, revisión de código en dos ejes.
- **Arreglo de raíz de la fase 1:** el fundido de arranque podía dejar skins a media opacidad al cargar varias
  juntas (`FadeDuration=0` en el layout; ver «Datos»). También habría pasado al iniciar sesión.
- **Prueba:** `tools/test-core.ps1` todo PASS (24 chequeos con clic; el clic, verificado antes del bloqueo).
- **Presupuesto en reposo:** **34,4 MB privados** (Rainmeter 24,6) y **0,14 % de CPU** (el `Ambient` grande
  redibuja 380×800 cada segundo).
- Commits de la sesión: `469aaad` … `f18aac1` más el cierre de contexto (ver `git log ca99228..HEAD`); todos en la cola.

## Agentes de la sesión
| Agente | Modelo | Escribió | Estado |
|---|---|---|---|
| `a6dcc114540aca917` | Opus | crítica visual (Assessment A de `impeccable`), `scratchpad/critica-centro.md` | terminado |
| `a635f5cf968a81e87` | Opus | revisión de estándares, `scratchpad/review-standards.md` | terminado |
| `ad0b3bb174409b2c8` | Opus | revisión contra la spec, `scratchpad/review-spec.md` | terminado |
(El scratchpad es efímero: lo que importa de los tres está en `../decisions/log.md`.)

---

## Meta
Llenar el centro con una bahía LCARS en corchete y un esquema tipo placa del propio PC con valores reales; retirar
`Telemetry` sin duplicar medidas; dentro del presupuesto. Cumplida.

## Lo que funcionó
- Preguntas con vista previa ASCII de a 3–4 por ronda: diseño fino en 5 rondas.
- **Probar antes de planificar** con una skin oculta y temporal: resolvió lo que la documentación no dice.
- Código escrito una vez en el plan y sacado con `extract.py`; luego un generador desechable (`gen_meters.py`) para
  reacomodar los ~150 medidores tras la crítica sin escribirlos a mano.
- Gancho `mDump` (medida deshabilitada que la prueba habilita): valores vivos sin capturas.
- **Leer el código de Rainmeter 4.5.28** (`gh api …?ref=v4.5.28.3936`) en vez de adivinar: encontró la causa del
  fundido congelado. Reproducción sin sonido (`reload4.ps1`) y contraprueba (250 ms vuelve a fallar).
- Revisor de diseño y revisores de código en contexto limpio (Opus): hallazgos concretos con valores, aplicados.
- Avanzar docs y README mientras corrían los agentes (pedido de Alonso; memoria `avanzar-en-paralelo`).

## Lo que no funcionó (y por qué)
- **Barras de GPU llenas:** los nombres de sección de Rainmeter no distinguen mayúsculas (`mTemps` = `mTempS`). Se
  renombraron las medidas de pasos a `…Step`.
- **Contar procesos**: no hay medida nativa; Claude lo había llamado «barato» y se corrigió antes de aprobar.
- **Órdenes a Rainmeter desde Git Bash** fallaron sin aviso, y **comillas anidadas Bash → PowerShell** vaciaron una
  variable (`$c`): dos «pruebas» de `FadeDuration` escribieron en una sección `[LCARS\]` inexistente y parecieron
  refutar la hipótesis correcta. Usar scripts `.ps1` en vez de `-Command` con comillas anidadas.
- **Barras invertidas en heredocs de Python** (trampa de la 003): un `\t` se volvió tabulador en el README. Usar
  Edit/Write para texto con `\`.
- **Mover una skin justo tras activarla** corta su fundido (se arregla con `!Refresh`).
- **El clic de la prueba esperaba 3 s fijos**: el Explorador a veces tarda más; ahora sondea hasta 8 s.
- **`alert-off` suponía una máquina en reposo**: con la memoria al 91 % la alerta real seguía encendida. Ahora
  compara cada alerta con su valor real.
- **Captura del README con una ventana privada encima**: se borró al instante; se capturó con Win+D (permiso de
  Alonso) y se restauraron las ventanas. Mirar siempre la captura antes de usarla.

## Datos para seguir (verificados)
- `!WriteKeyValue` **no crea** el archivo; escribe en `#SETTINGSPATH#` (también en el `Rainmeter.ini` vivo).
- `FreeDiskSpace` de una unidad ausente: libre 0, total 0, etiqueta vacía. Google Drive se busca por etiqueta.
- `Calc` puede leerse a sí mismo (histéresis, parpadeo). `Uptime` con días: `13D 15:28:58`. `[\x00B7]` funciona.
- Carpetas de skin nuevas: Rainmeter no las ve hasta `!RefreshApp`. El `Rainmeter.ini` vivo es **UTF-16**.
- **Fundido:** Rainmeter hace su propio fundido al mostrar una skin (`Skin.cpp:318`, `FadeDuration` 250 por
  defecto, ajuste por skin en `Rainmeter.ini`, `Skin.cpp:2257`) y `ShowWindowIfAppropriate` (`Skin.cpp:3646`) lo
  relanza hacia el alfa actual si la ve en 0. Con un fundido propio a pasos, `FadeDuration=0`.
- `ActionTimer` 4.5.28 (`PluginActionTimer.cpp:286`) manda cada paso con `SendNotifyMessage`.
- Lua viene con Rainmeter (`Measure=Script`); `!SetOption … Text` con `\n` en el texto da varias líneas.
- Herramientas del scratchpad (efímeras): `extract.py`, `gen_meters.py`, `live.ps1`, `fg.ps1`, `px.py`,
  `reload4.ps1`, `fade0.ps1`, `click1.ps1`, `rm-src/` (fuentes de Rainmeter 4.5.28).

## Decisiones clave
`../decisions/log.md`: «Sesión 004, arranque…», «Sub-proyecto 3: tareas 1–4» y «Sub-proyecto 3: fundido, crítica
aplicada y panel derecho». Desviaciones aceptadas en la revisión de código: `Core` con `ClickThrough=0` (los píxeles
pintados de la placa no dejan pasar el clic al escritorio; cumplirlo exigiría una sexta skin para las pestañas), TEMP
en durazno, banda de 1 % del disco sin segmento rojo, título a 18 pt, interop de C# copiada de `test-launchers.ps1`.

## Verificación de cierre
- `tools/test-core.ps1 -NoClick` todo PASS tras los últimos cambios; con clic, PASS antes del bloqueo del PC.
- `medir.ps1` en reposo: 34,4 MB privados, 0,14 % de CPU.
- Captura revisada y aprobada por Alonso; `docs/screenshot.png` nueva.
- Tras el reinicio (2026-12-09): la capa arrancó sola y los dos `-Check` dan 0. Falta lo visual y con mouse (sesión 005).

## Arranque rápido
```
powershell -ExecutionPolicy Bypass -File tools\test-core.ps1          # mueve el mouse: escritorio libre (o -NoClick)
powershell -ExecutionPolicy Bypass -File tools\medir.ps1 -Seconds 60
& "$env:ProgramFiles\Rainmeter\Rainmeter.exe" '!Refresh' 'LCARS\Core'  # desde PowerShell, no Git Bash
git push queue main:lcars                                              # NUNCA a origin
```

## Hoja de ruta
- **Fase 2, en orden:** ~~1 audio~~ · ~~2 menú Inicio~~ · ~~3 centro~~ · **4 pantalla 2 ambiental** · 5 notificaciones
  LCARS · 6 Player (espera Rainmeter 5.0 estable; al llegar, acortar `Rows` del `Ambient`).
- **Para el futuro:** Alt+Tab estilo Windows 7, barrido de arranque, independencia de resolución, GIF del arranque,
  hover visual en las pestañas de la placa (choca con el color de alerta: resolver con otro indicador).
