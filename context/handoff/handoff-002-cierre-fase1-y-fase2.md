# Handoff 002: cierre de la fase 1 y diseño de la fase 2

> Fecha: 2026-12-06 · Autor: Claude (Opus 5.5) con Alonso · Continúa: `handoff-001-arranque.md` · Sesión **cerrada**

## Abrir primero (próxima sesión)
1. Leer las casillas de `../specs/2026-12-06-plan-fase2-1-audio.md`. El sub-proyecto 1 (audio) está a medias:
   falta la prueba en frío con los **audífonos JBL Tune 770NC** (Tarea 2, pasos 2–5; pedir a Alonso que los conecte)
   y la Tarea 4 (verificación final con `verify-and-stop` y anotar el modo). El parlante JBL Go 3 **ya pasó** con el
   modo por defecto.
2. Después, el **sub-proyecto 2 (menú Inicio estilo Windows 7)** de `../specs/2026-12-06-fase2-design.md`:
   `writing-plans` → plan en `../specs/` → ejecutar. Antes de instalarlo, auditar el mod de Aero Peek
   (`taskbar-show-desktop-button-aero-peek`). Lleva UAC: avisar a Alonso antes de cada uno.
3. `git fetch queue` y `git log queue/lcars..main`: vacío = cola al día. Push **solo** con `git push queue main:lcars`.

## Pendiente para Alonso
- Conectar los audífonos Tune 770NC para la prueba en frío (una pregunta: ¿oyó `hover` y `click`?).
- Escuchar `preview/sounds-v3/` (carpeta local, fuera de git): pares `<sonido>-v2.wav` / `<sonido>-v3.wav` más
  `working-v3.wav`; decir cuáles cambiar. Hasta entonces no cambia nada.
- Reiniciar el PC para verificar el autoarranque (marco, barra, Sound Keeper). Corta la sesión de Claude: hacerlo
  al final de una sesión y verificarlo al empezar la siguiente.
- Aprobar los UAC del sub-proyecto 2 (instalar Open-Shell, copiar la skin a `Program Files`, mods de Windhawk).
- Al volver del viaje (~2027-01-17): «Al volver» del README de `Documents/dev/commit-queue`.

## Estado
- **Hecho:**
  - **Fase 1 cerrada** salvo el reinicio: lanzadores (10/10 con `tools/test-launchers.ps1`), esquema de sonidos y
    presupuesto (**≤ 40 MB de memoria privada**; 20,9 MB con Sound Keeper, 0,01 % de CPU).
  - Arreglos: comillas dobladas en las rutas de lanzadores (Chrome y VS Code no abrían), Discord por su lanzador
    actual, `make_sounds.py` escribe por reemplazo. Steam como lanzador 10.
  - **Fase 2 investigada** (5 informes en `../sources/`), **diseñada en brainstorming y aprobada**
    (`../specs/2026-12-06-fase2-design.md`): 6 sub-proyectos en orden.
  - Sub-proyecto 1: Sound Keeper 1.3.6 instalado (`tools/install-soundkeeper.ps1`, `-Check` en 0) y vista previa v3
    (`make_sounds.py --preview`).
  - Wallpaper Engine desinstalado por Alonso.
- **En curso:** sub-proyecto 1. Tareas 1 y 3 hechas; Tarea 2 con el Go 3 hecha (modo `sleepy`, Fluctuate);
  Tarea 4 a medias (README hecho).
- **Falta:** terminar el audio; sub-proyectos 2 (menú), 3 (centro), 4 (pantalla 2), 5 (notificaciones) y 6 (Player).
- **Bloqueado:** Player, hasta que salga Rainmeter 5.0 estable (hoy RC2, 2026-11-16).

## Agentes de la sesión (todos terminados)
| Agente | Modelo | Escribió |
|---|---|---|
| `a362fd9cae4a0dafa` | Fable | `../sources/investigacion-pantalla2-fondo.md` y `../sources/investigacion-centro-y-pantalla2.md` (15 capturas vistas) |
| `aa6e9950c60a442e2` | Opus | `../sources/investigacion-openshell-win7.md` |
| `ae6d24559364cf3c8` | Opus | `../sources/auditoria-soundkeeper.md` y `../sources/sonidos-star-trek.md` |

---

## Meta
Cerrar la fase 1 y diseñar la fase 2, que creció con pedidos de Alonso: menú «más Windows 7», el centro vacío de la
pantalla principal, la segunda pantalla (antes fuera de alcance) y sonidos que no se pierdan por Bluetooth.

## Lo que funcionó
- **Probar sin Alonso**: `tools/test-launchers.ps1` mueve el mouse y hace clic con `SetCursorPos` + `mouse_event`,
  sube la columna con `!ZPos 2` (sin minimizar nada) y mira la sesión de audio de Rainmeter (`IAudioSessionManager2`,
  estado activo) como prueba de que el sonido salió. `PlaySound` síncrono con `SND_ALIAS|SND_NODEFAULT` confirma
  que Windows resuelve un alias del esquema.
- **Agentes en paralelo** para investigar (3 a la vez) y **retomar uno con `SendMessage`** para una segunda tarea:
  conservó el contexto. Pedirles **mirar imágenes reales** (descargar y abrir con Read) dio el hallazgo clave del centro.
- **Brainstorming con vistas previas ASCII** en `AskUserQuestion`, una pregunta a la vez: diseño cerrado en 9 preguntas.
- Leer la documentación antes de tocar (las comillas de Rainmeter: docs de RunCommand y foro).

## Lo que no funcionó (y por qué)
- **Diagnosticar el sonido preguntando «¿lo oíste?»**: cada prueba corría en un PowerShell nuevo y, con el motor de
  audio (`audiodg`) detenido y salida Bluetooth, se perdía el comienzo. Se concluyó mal y se agregaron 300 ms de
  silencio a los `.wav`: el hover sonó tarde. **Revertido.** Lo correcto fue medir la sesión de audio de Rainmeter.
- **`sed` con rutas de Windows**: se comió las `\`. Para rutas, usar Edit o Python (`r"..."` o escapes dobles).
- **`powershell -File script.ps1 -Only 9,10`** no pasa una lista: la leyó como 910, el clic cayó en el botón Inicio y
  dejó abierta la búsqueda (`SearchHost`), que tapó todo lo siguiente. Con listas, usar `-Command "& script -Only 9,10"`.
- **`MinimizeAll` en la prueba** dejaba Discord minimizado y luego oculto a la vez; su segunda instancia no lo
  restaura. Se cambió a `!ZPos 2`/`-2`. Restaurar Discord: `ShowWindow(h, 9)` y luego `WM_CLOSE` (vuelve a la bandeja).
- **`tar` desde Git Bash** es el de MSYS y lee `C:` como host remoto: usar `$env:SystemRoot\System32\tar.exe`.
- **Truncar un `.wav` que Windows acaba de reproducir** falla (Errno 22, archivo mapeado): escribir aparte y renombrar.
- Una notificación de prueba con el AUMID de PowerShell nunca apareció (sin causa; no afecta al esquema).
- Medir la ecualización de sonoridad por el nombre `{a45c…},14` no encontró los JBL: el nombre del dispositivo está
  en `{b3f8fa53-…},6`.

## Decisiones clave
`../decisions/log.md`, entradas del 2026-12-06: arranque de la sesión 002 (skills, lanzadores, sonidos), presupuesto
en memoria privada, diseño de la fase 2 y Sound Keeper.

## Evidencia y datos
- Pantallas: `DISPLAY1` principal 1920×1080 en (0,0); `DISPLAY2` 1920×1080 en (−1920, 84), vacía. Monitores Samsung
  C32R50x y CHL C22X3F.
- Memoria (60 s): capa **20,9 MB privados**, 100 MB de *working set*, 0,01 % CPU (Rainmeter 14,4; Sound Keeper 2,7;
  Windhawk 3,8). El *working set* de Rainmeter fue de 39,7 a 85,8 MB sin cambios: por eso se mide la privada.
- RAM del sistema: 66 % de 15,8 GB; Claude Desktop 3,7 GB privados, `node` 1,4 GB, Discord 0,8 GB. La capa LCARS ~0,1 %.
- `test-launchers.ps1` final: 10/10 con sonido de hover y clic y ventana al frente.
- Sound Keeper: `-Check` en 0 (hash, firma, acceso directo `sleepy`, proceso); prueba en frío con el Go 3: se oyeron
  `hover` (22 ms) y `click` (55 ms). Sin ecualización de sonoridad en los JBL.
- Columna: `Launchers` de y=264 a 701; `Column` en y=704 (`ColY=704`).

## Verificación de cierre
- `git status` limpio; `git log queue/lcars..main` vacío tras el push final.
- Nada colgado de la terminal: Rainmeter sigue con su proceso original; Sound Keeper se lanzó con `Win32_Process.Create`.
  Steam se cerró tras la prueba (no corría antes). Launchers volvió a `AlwaysOnTop=-2`.
- `preview/` está en `.gitignore` (solo local).

## Arranque rápido
```
cd C:\Users\Usuario\Documents\dev\star-trek-interface
python tools/make_sounds.py --selftest
powershell -ExecutionPolicy Bypass -File tools\install-soundkeeper.ps1 -Check
powershell -ExecutionPolicy Bypass -File tools\test-launchers.ps1        # mueve el mouse: escritorio libre
powershell -ExecutionPolicy Bypass -File tools\medir.ps1 -Seconds 60     # presupuesto: <= 40 MB privados, < 1 % CPU
git push queue main:lcars                                                # NUNCA a origin
```

## Hoja de ruta
`../specs/2026-12-06-fase2-design.md`: audio (terminar) → menú Inicio Win7 → centro con el esquema del PC →
pantalla 2 ambiental → notificaciones → Player (con Rainmeter 5.0). Para el futuro: Alt+Tab estilo Win7, barrido de
arranque, independencia de resolución, GIF del arranque para el README.

## Enlaces
- https://github.com/RicketyMajor/lcars-desktop (público; se llena por la cola)
- https://github.com/rainmeter/rainmeter/releases (vigilar la 5.0 estable para el Player)
- `Documents/dev/commit-queue/README.md` (cola y «Al volver»)
