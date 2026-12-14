# Handoff 001: arranque, diseño y fase 1

> Fecha: 2026-12-05 → 2026-12-06 · Autor: Claude (Opus 5.5) con Alonso · Continúa: —

## Abrir primero (próxima sesión)
1. Leer `../specs/fase-2-borrador.md`, sección 0 («Cerrar la fase 1»): probar lanzadores y sonidos, reiniciar
   para verificar el autoarranque, y **pedir a Alonso la decisión del presupuesto de memoria**.
2. `git fetch queue` y `git log queue/lcars..main`: vacío = cola al día. Push siempre con `git push queue main:lcars`.
3. Luego, fase 2: `brainstorming` con Alonso sobre el borrador (Open-Shell primero) → `writing-plans`.

## Pendiente para Alonso
- **Decidir la métrica del presupuesto de memoria**: 72,8 MB de *working set* (objetivo 60) contra 16,5 MB privados.
- Responder las preguntas abiertas de `../specs/fase-2-borrador.md` (menú de una o dos columnas; Player).
- ¿Desinstalar Wallpaper Engine? (instalado, no corre).
- Al volver del viaje (~2027-01-17): «Al volver» del README de `Documents/dev/commit-queue` (quitar el hook
  `pre-push`, deshabilitar disparadores, revocar tokens). Esta rama tiene `until_empty`: sigue hasta vaciarse.

## Estado
- **Hecho:**
  - diseño aprobado (spec), plan de fase 1 y borrador de fase 2;
  - repo público `RicketyMajor/lcars-desktop` y su cola (todo empujado);
  - sonidos v2, fecha estelar y fuente Antonio;
  - suite Rainmeter de 6 skins, layout e `install.ps1`;
  - Rainmeter 4.5.28 y Windhawk 1.7.3 instalados, fijados y sin telemetría ni autoactualización;
  - StartAllBack desinstalado;
  - mods de barra instalados por script; barra LCARS y marco completo **verificados con captura**
    (`docs/screenshot.png`);
  - 3 auditorías e investigación de repos.
- **En curso:** nada a medias. El árbol de git está limpio y la cola al día.
- **Falta:** sección 0 del borrador de fase 2 (pruebas a mano y decisiones) y la fase 2 completa.
- **Bloqueado:** nada.

---

## Meta
Reemplazar StartAllBack por una capa LCARS (TNG) liviana sobre Windows 11: Windhawk (barra), Rainmeter (marco),
Open-Shell (menú, fase 2) y sonidos propios. Brief: `../general/overview.md`. Spec: `../specs/2026-12-05-lcars-desktop-design.md`.

## Lo que funcionó
- Brainstorming en 4 rondas de opción múltiple, con vistas previas ASCII: decidió visión, pila y contenido sin idas y vueltas.
- Auditorías en paralelo (Opus) antes de instalar: encontraron la autoactualización silenciosa de Rainmeter (se
  apaga en `Rainmeter.ini` antes del primer arranque) y la telemetría de Windhawk (tarea `WindhawkUpdateTask`).
- **Instalar los mods de Windhawk sin su UI** leyendo cómo lo hace la UI (punteros en `../sources/index.md`):
  DLL precompilada verificada por sha256, más registro y ajustes aplanados. `-Check` prueba el aplanado sin admin.
- Un solo UAC para todo lo elevado (`Start-Process -Verb RunAs -Wait` con varios scripts encadenados).
- Lanzar Rainmeter y el Explorador con `Win32_Process.Create` (T120): sobreviven al cierre de la sesión.
- Esperar a que Alonso termine de jugar con un vigilante en segundo plano (`tasklist` de `League of Legends.exe`).
- Revisar skins tapadas por ventanas maximizadas: subirlas con `!ZPos 2` unos segundos y bajarlas con `!ZPos -2`.
  Para una captura limpia (sin contenido privado): `Shell.Application.MinimizeAll()` → captura → `UndoMinimizeALL()`.

## Lo que no funcionó (y por qué)
- **Rainmeter a 94 MB**: `UsageMonitor` consulta PDH, y Windows carga `perfcounter.dll` de .NET, que mete el CLR
  entero (~50 MB). Además, el marco era una sola ventana de pantalla completa. Se cambió a `nvidia-smi` y se partió
  el marco. **Los DLL no se descargan al recargar: hay que reiniciar Rainmeter** (`!Quit` y arrancarlo de nuevo).
- **Todas las skins invisibles**: el fundido usaba `[!SetTransparency "#A#"]` con una variable que subía a cada
  paso, pero ActionTimer no relee la lista mientras corre, así que aplicó 0 nueve veces. Las ventanas existían
  (se vio enumerándolas) y se diagnosticó forzando `!SetTransparency 255`. Arreglo: pasos fijos T1..T8.
- **`!DeactivateConfig` persiste** `Active=0` en `Rainmeter.ini`: `Ambient` siguió apagada después de arreglar la
  variable que faltaba. Se reactiva con `!ActivateConfig "LCARS\Ambient" "Ambient.ini"`.
- **GPU 0 % y VRAM 0 B**: `nvidia-smi` da la temperatura con decimales («52.69, 21, 1287»); las regex esperaban `\d+,`.
- **Reloj sin estilo**: el selector `SystemTray.TextBlock#TimeInnerTextBlock` no calza en 25H2; sí calza `TextBlock#TimeInnerTextBlock`.
- **La DLL vieja no se borró al primer intento**: estaba cargada en el Explorador. Salió tras reiniciarlo y correr de nuevo con `-Remove`.
- **`ToggleDesktop()` para la captura**: no alcanzó a minimizar antes de capturar. Funcionó `MinimizeAll()` con 2,5 s de espera.
- Sonidos v1 (parcial a razón 11/12, pico 0,8): muy «beep electrónico» y fuertes. Además `normalize()` anulaba
  la ganancia por sonido; se agregó `LEVEL`.
- Probar el hook con un `git push origin` real: lo bloqueó el clasificador (bien hecho). Se prueba con
  `sh .git/hooks/pre-push origin x` (debe salir con 1).
- Varias capturas mostraron a Alonso en partida: **antes de UAC, reinicios del Explorador o capturas, comprobarlo**.

## Decisiones clave
`../decisions/log.md`: visión y pila (2026-12-05), decisiones de implementación (2026-12-06).

## Evidencia y datos
- Antes (StartAllBack, sin Wallpaper Engine abierto): Explorer 255,6 MB, 0,14 % CPU (60 s).
- Rainmeter v1: 94,4 MB WS / 48,2 MB privados. v2: 39,7 / 10,8.
- **Final** (Rainmeter + 2 procesos de Windhawk, 60 s): **72,8 MB WS, 0,02 % CPU, 16,5 MB privados**; Explorer 232,5 MB.
- Fecha estelar mostrada: 41928,9 el 2026-12-06 01:09, igual a `tools/stardate.py`.
- Zona de trabajo con la barra de 56 px: 1920×1024.
- Dry run de la cola: `[lcars] public 0/2 … release 1`. La cola tiene todos los commits locales.

## Verificación de cierre
- `git status` limpio; `git log queue/lcars..main` vacío tras el último push.
- Nada corre colgado de la terminal de Claude: Rainmeter y el Explorador se lanzaron por WMI; los vigilantes
  de segundo plano terminaron.
- `backup/` (fuera de git) contiene los respaldos y logs de la migración.

## Arranque rápido
```
cd C:\Users\Usuario\Documents\dev\star-trek-interface
python tools/make_sounds.py --selftest ; python tools/stardate.py
powershell -ExecutionPolicy Bypass -File install.ps1                      # idempotente, sin admin
powershell -ExecutionPolicy Bypass -File windhawk\install-mods.ps1 -Check # ajustes aplanados, sin admin
powershell -ExecutionPolicy Bypass -File tools\medir.ps1 -Seconds 60
"C:\Program Files\Rainmeter\Rainmeter.exe" !RefreshApp                    # recarga skins (suena el arranque)
git push queue main:lcars                                                 # NUNCA a origin
```

## Hoja de ruta
`../specs/fase-2-borrador.md` (cierre de fase 1, Open-Shell, Player, notificaciones, pulido, ideas).

## Enlaces
- https://github.com/RicketyMajor/lcars-desktop (público; se llena por la cola)
- `Documents/dev/commit-queue/README.md` (cola y «Al volver»)
