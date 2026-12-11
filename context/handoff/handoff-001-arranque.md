# Handoff 001: arranque, diseño y fase 1

> Fecha: 2026-12-05/06 · Autor: Claude (Opus 5.5) con Alonso · Continúa: —

## Abrir primero (próxima sesión)
0. **Siguiente paso concreto:** con Alonso en el escritorio y sin jugar (un UAC le saca del juego), correr en
   PowerShell elevado `powershell -ExecutionPolicy Bypass -File tools\migrate.ps1` (desinstala StartAllBack,
   instala Windhawk 1.7.3 fijado, apaga su telemetría). Luego en Windhawk: desinstalar el mod viejo
   `taskbar-volume-control` (decisión de Alonso), instalar `windows-11-taskbar-styler` 1.11.2 y `taskbar-icon-size`
   1.3.11 («Other versions»), pegar `windhawk/taskbar-styler.json` en la pestaña Advanced, cerrar la ventana.
   Después: captura del marco y la barra, ajustes, `tools\medir.ps1`, captura para el README.
1. `git log --oneline` y `git status`: ver qué quedó sin commitear y si `git push queue main:lcars` está al día
   (`git log queue/lcars..main` vacío = al día; antes `git fetch queue`).
2. Revisar el estado del PC (sección «Estado»): qué está instalado/desinstalado y qué falta de la tarea 11 del plan.
3. Si la fase 1 está cerrada: plan de la fase 2 (Open-Shell, Player, notificaciones), con `writing-plans`.

## Pendiente para Alonso
- StartAllBack: desinstalación **aprobada** (va en `tools/migrate.ps1`). Wallpaper Engine: **se queda instalado** por ahora.
- Residuos de Windhawk 1.6: **decidido** quitar el mod `taskbar-volume-control` desde la UI después de instalar.
- Al volver del viaje (~2027-01-17): quitar el hook `pre-push` según el README de commit-queue.

## Estado
- **Hecho:** brainstorming y spec aprobada; plan de fase 1; repo público `RicketyMajor/lcars-desktop` (vacío) +
  rama `lcars` en commit-queue (desde 2026-12-06, `until_empty`); sonidos sintetizados (suavizados tras escucharlos);
  fecha estelar; fuente Antonio; suite Rainmeter (Frame, Column, Header, Launchers, Telemetry, Ambient) + layout;
  `install.ps1`; `tools/medir.ps1`, `tools/captura.ps1`; tema JSON del Taskbar Styler; README; 3 auditorías.
  **Rainmeter 4.5.28 instalado** (fijado con `winget pin`, autoactualización apagada) e `install.ps1` corrido:
  fuente, esquema de sonidos LCARS, junction de skins, fondo negro.
- **En curso:** revisar el marco en pantalla (aún no se ha visto: las capturas mostraron juegos abiertos).
  Rainmeter ya corre con el marco partido y sin UsageMonitor: **40,2 MB, 0,00 % CPU** (60 s).
- **Falta:** Windhawk (instalar, condiciones, mods, pegar `windhawk/taskbar-styler.json`), desinstalar StartAllBack
  y Wallpaper Engine, medir el después, captura para el README, push a la cola.
- **Bloqueado:** nada técnico; lo visual espera a Alonso.

---

## Meta
Reemplazar StartAllBack por una capa LCARS (TNG) liviana sobre Windows 11: Windhawk (barra), Rainmeter (marco),
Open-Shell (menú, fase 2), sonidos propios. Spec: `../specs/2026-12-05-lcars-desktop-design.md`.

## Lo que funcionó
- Brainstorming con preguntas de opción múltiple y vistas previas ASCII: 4 rondas bastaron para decidir todo.
- Auditar las tres herramientas en paralelo (Opus) antes de instalar: encontraron la autoactualización silenciosa de
  Rainmeter y la telemetría de Windhawk, que se apagan con ajustes concretos.
- Arrancar Rainmeter con `Win32_Process.Create` (T120): no muere al cerrar la terminal de Claude.

## Lo que no funcionó (y por qué)
- **Rainmeter a 94 MB** con el primer diseño: (1) `UsageMonitor` consulta contadores PDH y Windows carga el
  proveedor de contadores de .NET (`perfcounter.dll`), que mete el CLR entero (~50 MB de imágenes) en Rainmeter;
  (2) el marco era una sola ventana de pantalla completa (bitmap de ~8 MB). Arreglo: GPU vía una sola llamada a
  `nvidia-smi` cada 10 s, y el marco partido en `Frame` (1920×260) + `Column` (150 px). Falta medir el efecto.
- Sonidos v1 (dos parciales a razón 11/12, pico 0,8): a Alonso le sonaron muy "beep electrónico" y fuertes.
  v2: barridos de tono (chirps), armónicos débiles, pico 0,5. `normalize()` anulaba la ganancia por sonido: se
  agregó `LEVEL` (hover al 35 %).
- Probar el hook con un `git push origin` real: el clasificador lo bloqueó (bien: si el hook fallaba, rompía la
  cola). Se prueba ejecutando el hook a mano: `sh .git/hooks/pre-push origin x` debe salir con 1.

## Decisiones clave
Ver `../decisions/log.md` (visión, pila, contenido del marco, fecha estelar, repo).

## Evidencia y datos
- Antes (StartAllBack, sin Wallpaper Engine abierto): explorer 255,6 MB, 0,14 % CPU (60 s).
- Rainmeter v1: 94,4 MB WS / 48,2 MB privados, 0,29 % CPU (45 s, con un juego abierto).
- Rainmeter v2 (sin CLR, marco partido): 39,7 MB WS / 10,8 MB privados; 40,2 MB y 0,00 % CPU en 60 s.
- `nvidia-smi --query-gpu=temperature.gpu,utilization.gpu,memory.used --format=csv,noheader,nounits` → `52.69, 21, 1287`.
- Fecha estelar 2026-12-05 12:00 = 41927,4 (`python tools/stardate.py`).

## Verificación de cierre
(Completar al cerrar: commits empujados a la cola, nada corriendo desde la terminal de Claude salvo Rainmeter vía WMI.)

## Arranque rápido
```
cd C:\Users\Usuario\Documents\dev\star-trek-interface
python tools/make_sounds.py --selftest ; python tools/stardate.py
powershell -ExecutionPolicy Bypass -File install.ps1        # idempotente
powershell -ExecutionPolicy Bypass -File tools\medir.ps1 -Seconds 60
"C:\Program Files\Rainmeter\Rainmeter.exe" !RefreshApp       # recarga skins (suena el arranque)
git push queue main:lcars                                    # NUNCA a origin
```

## Hoja de ruta
`../specs/2026-12-05-lcars-desktop-plan-fase1.md` (tareas 1–12) y la fase 2 en la spec.

## Enlaces
- https://github.com/RicketyMajor/lcars-desktop (público, se llena por la cola)
- `Documents/dev/commit-queue/README.md`
