# Handoff 003: menú Inicio estilo Windows 7 (sub-proyecto 2) y sonidos v3

> Fecha: 2026-12-06 · Autor: Claude (Opus 5.5) con Alonso · Continúa: `handoff-002-cierre-fase1-y-fase2.md` ·
> Sesión **en curso** (guardado a mitad de sesión, al ~40 % de contexto; se completa al cerrar)

## Abrir primero (para retomar)
1. Plan: `../specs/2026-12-06-plan-fase2-2-menu.md` (línea «Avance» arriba). Tareas 1–3 hechas y con commit;
   Tarea 4 en el paso 2 (revisión adversaria); Tareas 5 y 6 con archivos **escritos sin probar y sin commit**:
   `openshell/settings.xml`, sección 6 de `install.ps1`, `tools/test-menu.ps1`, `tools/install-openshell.ps1`.
2. Siguiente paso: leer el informe del revisor Opus (`a84e2dfcd2f95e2c8`; si se cortó, `SendMessage`), corregir
   `install-openshell.ps1`, **ofrecer a Alonso la segunda opinión con otro modelo** (Codex/Gemini/manual/saltar, lo
   exige `doubt-driven-development`), comprobar que no juega y avisarle del **único UAC**:
   `Start-Process powershell -Verb RunAs -Wait -ArgumentList '-ExecutionPolicy Bypass -File C:\Users\Usuario\Documents\dev\star-trek-interface\tools\install-openshell.ps1'`.
   Luego `Get-Process explorer` (si no está: `Win32_Process.Create explorer.exe`), leer `backup/install-openshell.log`,
   `install.ps1` (reinicia el Explorador una vez), `install-openshell.ps1 -Check`, `tools/test-menu.ps1`, captura y
   crítica visual (`impeccable`), Peek y clic derecho, `medir.ps1`, Tarea 7 (docs y cierre).
3. Push: `git fetch queue; git log queue/lcars..main` y **solo** `git push queue main:lcars`.

## Pendiente para Alonso
- **Un UAC** (Open-Shell 4.4.198 + skin + `StartMenuL10N.ini` + mods de Windhawk). Avisarle antes.
- Elegir si quiere segunda opinión de otro modelo sobre el instalador.
- Conectar los audífonos Tune 770NC para la prueba en frío del audio (sub-proyecto 1, Tarea 2 pasos 2–5).
- Reiniciar el PC al final de la sesión; en la 004 verificar autoarranque: Rainmeter, Windhawk (rótulo «01 ACCESS»,
  Peek), Sound Keeper, `StartMenu.exe` (HKLM Run).

## Estado
- **Hecho:**
  - Skills de la sesión decididas (`decisions/log.md`, sesión 003). Sin skills externas (no existen para esto).
  - **Sonidos v3** adoptados por Alonso tras oír los pares; `working` va **dentro de `boot.wav`** (450 ms, ganancia
    0,3). `make_sounds.py` con un solo set; sin `--preview`. Commit `07f4e64`.
  - **Diseño fino del menú aprobado** (spec, sección 2, «Detalle aprobado»): banda en bloques numerados, título
    LIBRARY COMPUTER, rótulos de nave + número en la columna 2, píldoras dorado/lila, ENTER QUERY, POWER DOWN,
    sonidos click/hover/confirm, sin animación ni sombra, fijados + recientes, sin fijados de entrada.
  - Investigación del botón (`../sources/investigacion-boton-inicio.md`, Fable) y auditoría de Aero Peek
    (`../sources/auditoria-aero-peek.md`, Opus, condicional).
  - Tarea 1: `tools/make_menu_art.py` (+ `--selftest`) → `openshell/skin/*.png` y
    `windhawk/assets/start-01-access-v1.png`. Commit `6bb0f6f`.
  - Tarea 2: `openshell/skin/skin.txt`, `skin.rc`, `openshell/build-skin.ps1` → `openshell/LCARS.skin7` (22 528 B,
    reproducible, sha256 `717212…11e0`). Commit `fb079da`.
  - Tarea 3: `taskbar-styler.json` (constante `startLabel`, 3 reglas al final, regla vieja de hover quitada),
    `install-mods.ps1` (reescribe `startLabel` desde `$PSScriptRoot`; Aero Peek 1.0.2 con `hoverDelay=500`),
    `mods.md`. `-Check` correcto. Commit `b56f5a1`.
- **En curso:** Tarea 4 (revisión adversaria del instalador antes del UAC).
- **Falta:** UAC e instalación; Tareas 5–7; audio con los Tune 770NC; reinicio.

## Agentes de la sesión
| Agente | Modelo | Escribió | Estado |
|---|---|---|---|
| `aeae6b8263e1e6a69` | Opus | `../sources/auditoria-aero-peek.md` | terminado |
| `aff2dae6889bd1ace` | Fable | `../sources/investigacion-boton-inicio.md` | terminado |
| `a84e2dfcd2f95e2c8` | Opus | nada (revisión adversaria de `tools/install-openshell.ps1`, solo informe) | en curso |

Ventana de 5 h al 63 % cuando se lanzó el revisor (reinicio 04:10): no lanzar más agentes hasta bajar de ~60 %.

---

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
