# Handoff 003: menú Inicio estilo Windows 7 (sub-proyecto 2) y sonidos v3

> Fecha: 2026-12-06 · Autor: Claude (Opus 5.5) con Alonso · Continúa: `handoff-002-cierre-fase1-y-fase2.md` ·
> Sesión **cerrada** (falta solo el reinicio, que Alonso hace al terminar)

## Abrir primero (sesión 004)
1. **Verificar el arranque tras el reinicio** (sin preguntar, con herramientas): `Get-Process Rainmeter, windhawk,
   SoundKeeper64, StartMenu`; `tools/install-openshell.ps1 -Check` y `tools/install-soundkeeper.ps1 -Check` en 0;
   `tools/test-menu.ps1` 6/6 (escritorio libre, ver `pausar-ui-si-juega`); captura con `tools/captura.ps1`: marco,
   rótulo «01 ACCESS» completo y menú LCARS. Si `StartMenu.exe -autorun` mostró un aviso de actualización de Windows
   (`StartMenu.cpp:451`), anotarlo. Peek y menú contextual clásico deberían seguir (claves en HKCU).
2. Siguiente sub-proyecto: **3, centro de la pantalla principal** (`../specs/2026-12-06-fase2-design.md`, sección 3):
   brainstorming fino si hace falta → `writing-plans` → ejecutar. Absorbe `Telemetry` en `Core`.
3. Cola: `git fetch queue; git log queue/lcars..main` y **solo** `git push queue main:lcars`.

## Pendiente para Alonso
- Reiniciar el PC al terminar esta sesión.
- Opcional: borrar la carpeta local `preview/` del repo (sobrante de la vista previa v3; a Claude se lo bloqueó el permiso).
- Al volver del viaje (~2027-01-17): «Al volver» del README de `Documents/dev/commit-queue`.

## Estado
- **Hecho:**
  - **Sub-proyecto 1 (audio) cerrado:** Sound Keeper `sleepy`/Fluctuate sirve en los dos JBL (Go 3 y Tune 770NC,
    prueba en frío de 2 min); **sonidos v3** adoptados, `working` dentro de `boot.wav` (`07f4e64`).
  - **Sub-proyecto 2 (menú Inicio Win7) cerrado:** Open-Shell 4.4.198 (solo menú, pin, `Update=0`), skin
    `LCARS.skin7` (arte de `tools/make_menu_art.py`), `openshell/settings.xml`, rótulo «01 ACCESS», POWER DOWN,
    Aero Peek 1.0.2, menú contextual clásico. `tools/test-menu.ps1` 6/6; presupuesto **25,0 MB privados, 0,03 % CPU**.
  - **Arreglo de seguridad** en `install-mods.ps1` (ACL de las DLL de los mods; `ce30ae2`).
  - Commits de la sesión: `07f4e64` … `b039a91` (sonidos, arte, skin, styler, instalador, ajustes, prueba, arreglos).
- **Falta (fase 2):** sub-proyectos 3 (centro), 4 (pantalla 2), 5 (notificaciones), 6 (Player, espera Rainmeter 5.0).
- **Observación:** `explorer.exe` midió 344,7 MB privados en la medición final (140 MB justo tras reiniciarlo); no
  cuenta en el presupuesto, pero vigilarlo tras el reinicio.

## Agentes de la sesión
| Agente | Modelo | Escribió | Estado |
|---|---|---|---|
| `aeae6b8263e1e6a69` | Opus | `../sources/auditoria-aero-peek.md` | terminado |
| `aff2dae6889bd1ace` | Fable | `../sources/investigacion-boton-inicio.md` | terminado |
| `a84e2dfcd2f95e2c8` | Opus | nada (revisión adversaria de `tools/install-openshell.ps1`, solo informe) | terminado |


---

## Meta
Cerrar el audio de la fase 2 (Sound Keeper y la elección v2/v3) y construir el sub-proyecto 2: menú Inicio estilo
Windows 7 con skin LCARS, botón «01 ACCESS», menú contextual clásico y Aero Peek, con un solo UAC y dentro del
presupuesto. Las dos metas se cumplieron; el UAC terminaron siendo tres (ver «Lo que no funcionó»).

## Lo que funcionó
- Reproducir los pares v2→v3 con un script (`pares.ps1` en el scratchpad) anunciando cada grupo en el chat antes de
  tocarlo: Alonso eligió en una sola pregunta.
- Brainstorming con vistas previas ASCII en `AskUserQuestion`, de a 1–3 preguntas: diseño fino cerrado en 6 rondas.
- Leer el **código de Open-Shell** (clon disperso del tag en el scratchpad, `os/`) en vez de suponer: dio el formato
  exacto de `settings.xml`, los nombres de radios, la clase de ventana y el origen del rótulo de apagado.
- Una **vista previa estirada** del arte (`preview_menu.py` en el scratchpad, imita el 9-slice) mostró un hueco que
  la prueba no veía.
- Escribir el código en el plan con «Archivo: `ruta`» y sacarlo con `extract.py` (scratchpad): no se escribe dos veces.

## Lo que no funcionó (y por qué)
- **Reescalar con LANCZOS** teñía la fila de 1 px que Open-Shell estira (mezcla con vecinos): `--selftest` lo
  atrapó. Se usa `Image.BOX` (promedia solo cada bloque 4×4).
- El primer arte dejó un **hueco negro** bajo la barra (x 40–150, y 28–40): la banda empezaba en y=40. Se vio en la
  vista previa, no en la prueba.
- **`\\` dentro de un heredoc de Python en Bash llegó como `\`**: en `mods.md` apareció un carácter BEL (`\a`). Para
  texto con barras invertidas usar la herramienta Edit/Write o `chr(92)`.
- `rm -rf preview` lo bloqueó el clasificador de permisos: la carpeta `preview/` (local, ignorada) quedó.
- `gcc` mete la hora en el PE: cada compilación cambiaba `LCARS.skin7`. Se agregó `--no-insert-timestamp`.

- **Primer UAC perdido:** `IsInRole('Administrators')` da falso en Windows en español; el script salió con 2 sin
  instalar nada y hubo que pedir otro UAC. Usar `[Security.Principal.WindowsBuiltInRole]::Administrator`.
- **Menú contextual clásico sin efecto** la primera vez: `Set-Value` no escribía el valor vacío (compara `"$a" -ne "$b"`).
- **Shift+Win no se detectaba:** en 25H2 el menú nativo es una `CoreWindow` de `SearchHost`, no de
  `StartMenuExperienceHost`, y el filtro de ventanas visibles/no *cloaked* la descartaba: se mira el primer plano.
- **Peek no saltaba con `SetCursorPos`:** XAML necesita movimiento real (`mouse_event` MOVE|ABSOLUTE).
- **POWER DOWN cortado:** tres intentos de relleno sin efecto antes de leer `MenuPaint.cpp:2311`: al dibujar se resta
  el relleno del ícono, que al medir no se cuenta. Leer el código antes de probar a ciegas.

## Datos para seguir (verificados en el código de Open-Shell v4.4.198)
- `StartMenu.exe -xml <ruta>` importa, pide recargar al menú si corre y sale; **corta la ruta en el primer espacio**
  (`StartMenu.cpp:571`). `-autorun` puede mostrar un aviso de actualización de Windows (`:451`): arrancar sin
  argumentos. `-exit` lo cierra. Con Shift apretado al arrancar abre la configuración (`:610`).
- `settings.xml`: `<Settings component="StartMenu" version="4.4.198">`, `<Nombre value="…"/>`, radios por nombre,
  multilínea como hijos `<Line>`; `-xml` **resetea** lo que no venga (por eso solo van los valores no por defecto).
- Rótulo de apagado: `Menu.Shutdown` en `C:\Program Files\Open-Shell\StartMenuL10N.ini`, sección `[en-US]` (UTF-8
  con BOM); con `Language=en-US` se lee esa sección. El instalador lo cambia a `POWER DOWN` con copia `.bak`.
- Ventana del menú: clase `OpenShell.CMenuContainer`; ventana oculta: `OpenShellMenu.CStartHookWindow`.
- Styler: gana la **última** regla por propiedad (`styler:17095`, verificado); los estados piden `@Grupo` en el target.
- Arte: cortes `main` `174,1,4,4,1,24` / `84,1,196`; `main3` `174,1,24`; píldoras `12,1,12`; partidas `12,1,4,4,1,12`.

## Decisiones clave
`../decisions/log.md`, entrada «2026-12-06: Sesión 003, arranque…» (skills, sonidos v3, `working` en `boot`, botón
estático, skin con arte embebido y archivo escribible).

## Verificación de cierre
- `git status` limpio; `git log queue/lcars..main` vacío tras el push (`d6a83fa` y este cierre).
- `tools/test-menu.ps1` 6/6; `tools/install-openshell.ps1 -Check` 0; `tools/install-soundkeeper.ps1 -Check` 0;
  `make_sounds.py --selftest` y `make_menu_art.py --selftest` ok; `build-skin.ps1` reproduce los mismos bytes.
- Nada colgado de la terminal: `StartMenu.exe` lo arrancó el *hook* COM del Explorador (sobrevivió al segundo
  reinicio del Explorador); los UAC fueron procesos aparte. Ventanas de prueba (Bloc de notas, Explorador) cerradas.
- No verificado aún: el arranque tras reiniciar el PC (sesión 004).

## Arranque rápido
```
cd C:\Users\Usuario\Documents\dev\star-trek-interface
powershell -ExecutionPolicy Bypass -File tools\install-openshell.ps1 -Check   # Open-Shell, skin, pin, Update=0, corriendo
powershell -ExecutionPolicy Bypass -File tools\install-soundkeeper.ps1 -Check
powershell -ExecutionPolicy Bypass -File tools\test-menu.ps1                  # mueve el mouse y teclea: escritorio libre
powershell -ExecutionPolicy Bypass -File tools\medir.ps1 -Seconds 60          # <= 40 MB privados, < 1 % CPU
python tools\make_menu_art.py; powershell -File openshell\build-skin.ps1 -Deploy   # retocar la skin sin UAC
git push queue main:lcars                                                     # NUNCA a origin
```

## Hoja de ruta
- **Fase 2, en orden** (`../specs/2026-12-06-fase2-design.md`): ~~1 audio~~ · ~~2 menú Inicio~~ · **3 centro** (`Bay` +
  `Core` con el esquema del PC; absorbe `Telemetry`) · 4 pantalla 2 ambiental (grupo `LCARS\Aux` en `@2`, guarda de
  monitor, estrellas solo en la 2) · 5 notificaciones LCARS (`windows-11-notification-center-styler` 1.8; pide UAC por
  HKLM) · 6 Player (cuando salga Rainmeter 5.0 estable; hoy RC2).
- **Pulido pendiente de esta sesión:** captura nueva para `docs/screenshot.png` del README (la actual tiene 9
  lanzadores y no muestra el menú; tomarla con el escritorio libre); borrar la carpeta local `preview/`.
- **Para el futuro** (spec, «Para el futuro»): Alt+Tab estilo Windows 7 (`win-7-8-alt-tab-recreation`, auditar y
  medir), barrido de arranque, independencia de resolución, GIF del arranque para el README, hover en el botón Inicio
  (solo con el botón propio de Open-Shell; Open-Shell #1676).
- **Al volver del viaje (~2027-01-17):** «Al volver» del README de `Documents/dev/commit-queue`.

## Enlaces
- https://github.com/RicketyMajor/lcars-desktop (público; se llena por la cola)
- https://github.com/Open-Shell/Open-Shell-Menu/tree/v4.4.198 (código leído: `Src/StartMenu/StartMenu.cpp`,
  `StartMenuDLL/{MenuContainer,MenuPaint,SettingsUI,SkinManager}.cpp`, `Lib/Settings.cpp`, `StartMenuL10N.ini`)
- https://github.com/ramensoftware/windhawk-mods (`mods/windows-11-taskbar-styler.wh.cpp` @ `6f3d1264` = 1.11.2)
- https://github.com/rainmeter/rainmeter/releases (vigilar la 5.0 estable para el Player)
- `Documents/dev/commit-queue/README.md` (cola y «Al volver»)
