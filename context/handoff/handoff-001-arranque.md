# Handoff 001: arranque, diseño y fase 1

> Fecha: 2026-12-05/06 · Autor: Claude (Opus 5.5) con Alonso · Continúa: —

## Abrir primero (próxima sesión)
1. Verificar que el marco se ve (commit `4fb6ef2` arregla el fundido que dejaba todas las skins en opacidad 0) y
   que el reloj de la barra sale en Antonio (selector `TextBlock#TimeInnerTextBlock`). Si los ajustes de Windhawk
   aún no tienen ese selector: `windhawk\install-mods.ps1 -Remove taskbar-volume-control` en PowerShell elevado
   (reescribe los ajustes y borra la DLL huérfana del mod viejo).
2. `git log queue/lcars..main` vacío = cola al día (antes `git fetch queue`).
3. Fase 2 con `writing-plans`: skin de Open-Shell, Player (SMTC), styler de notificaciones.

## Pendiente para Alonso
- StartAllBack: desinstalación **aprobada** (va en `tools/migrate.ps1`). Wallpaper Engine: **se queda instalado** por ahora.
- Residuos de Windhawk 1.6: **decidido** quitar el mod `taskbar-volume-control` desde la UI después de instalar.
- Al volver del viaje (~2027-01-17): quitar el hook `pre-push` según el README de commit-queue.

## Estado
- **Hecho:** spec y plan; repo + cola; sonidos v2; fecha estelar; Antonio; suite Rainmeter (Frame, Column, Header,
  Launchers, Telemetry, Ambient) + layout; `install.ps1` corrido; **Rainmeter 4.5.28** (fijado, sin autoupdate);
  **StartAllBack desinstalado**; **Windhawk 1.7.3** (fijado, tarea de actualización deshabilitada, compilar en local);
  mods `windows-11-taskbar-styler` 1.11.2 y `taskbar-icon-size` 1.3.11 instalados **sin la UI** con
  `windhawk/install-mods.ps1` (DLL de mods.windhawk.net verificadas por sha256); mod viejo `taskbar-volume-control`
  quitado del registro. La barra ya se ve LCARS (negra, bloque naranja de 150 px bajo Inicio, píldoras, 56 px).
- **En curso:** aplicar `4fb6ef2` (recargar Rainmeter + reescribir ajustes de Windhawk con UAC) cuando Alonso no
  esté jugando; revisar el marco completo con captura (subir las skins con `!ZPos 2` unos segundos).
- **Falta:** captura para el README; decidir la métrica del presupuesto (abajo); borrar la DLL huérfana
  `C:\ProgramData\Windhawk\Engine\Mods4	askbar-volume-control_1.2.2_688839.dll` (admin).
- **Bloqueado:** nada.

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
- **Fundido de arranque con variable** (`[!SetTransparency "#A#"]` + `!UpdateMeasure`): ActionTimer no relee la
  lista mientras corre, así que los 9 pasos aplicaron 0 y todas las skins quedaron invisibles (las ventanas existían).
  Se detectó forzando `!SetTransparency 255` + `!ZPos 2` en una skin. Arreglo: pasos fijos T1..T8.
- **Selector del reloj** `SystemTray.TextBlock#TimeInnerTextBlock` no calza en 25H2; los temas del mod usan
  `TextBlock#TimeInnerTextBlock`.
- `Ambient` se apagaba solo: la variable `Ambient` no estaba definida en `Variables.inc` (fórmula = 0).
- Probar el hook con un `git push origin` real: el clasificador lo bloqueó (bien: si el hook fallaba, rompía la
  cola). Se prueba ejecutando el hook a mano: `sh .git/hooks/pre-push origin x` debe salir con 1.

## Decisiones clave
Ver `../decisions/log.md` (visión, pila, contenido del marco, fecha estelar, repo).

## Evidencia y datos
- Antes (StartAllBack, sin Wallpaper Engine abierto): explorer 255,6 MB, 0,14 % CPU (60 s).
- Rainmeter v1: 94,4 MB WS / 48,2 MB privados, 0,29 % CPU (45 s, con un juego abierto).
- Rainmeter v2 (sin CLR, marco partido): 39,7 MB WS / 10,8 MB privados; 40,2 MB y 0,00 % CPU en 60 s.
- Capa completa (Rainmeter + 2 procesos de Windhawk), 60 s: **70,5 MB WS, 0,00 % CPU**; privados 12 + 2,2 + 1,9 =
  **16,1 MB**. Explorer pasó de 255,6 a 223,7 MB al irse StartAllBack. El proceso `windhawk.exe -tray-only` (14,8 MB
  WS) lo lanza el servicio en cada inicio de sesión (`service.cpp:262`, sin ajuste); `HideTrayIcon` solo oculta el icono.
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
