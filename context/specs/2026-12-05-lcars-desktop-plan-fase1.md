# lcars-desktop: plan de implementación, fase 1

> Para agentes: ejecutar tarea por tarea; los pasos usan casillas (`- [ ]`). Se ejecuta en la misma sesión
> (2026-12-05), con Alonso presente para las pruebas visuales y las desinstalaciones.

**Meta:** dejar funcionando en el PC el marco LCARS de Rainmeter, la barra LCARS de Windhawk, los sonidos y la
migración desde StartAllBack, con todo versionado en `RicketyMajor/lcars-desktop` vía la cola.

**Arquitectura:** cinco skins pequeñas de Rainmeter (un marco estático y cuatro dinámicas, para que solo se
redibujen ventanas chicas), un tema JSON para el Taskbar Styler de Windhawk, sonidos generados por un script de
stdlib y un `install.ps1` idempotente sin administrador. Spec: `2026-12-05-lcars-desktop-design.md`.

**Stack:** Rainmeter 4.5.x (plugins incluidos: ActionTimer, RunCommand, UsageMonitor; se confirma en la auditoría),
Windhawk 1.7.x + `windows-11-taskbar-styler` 1.11.2, Python 3.12 (solo stdlib), PowerShell 5.1.

## Estado de ejecución (cierre de la sesión 001, 2026-12-06)

Las casillas de las tareas de abajo quedaron como en el plan original; esta tabla es la fuente de verdad.

| Tarea | Estado | Nota |
|---|---|---|
| 1. Sonidos | ✔ | v2 tras la prueba de escucha (barridos, pico 0,5, hover al 35 %) |
| 2. Fecha estelar | ✔ | `tools/stardate.py` con asserts; la skin coincide |
| 3. Fuente | ✔ | Ahora en `rainmeter/LCARS/@Resources/Fonts` |
| 4. Base + marco | ✔ | Partido en `Frame` + `Column` |
| 5. Cabecera | ✔ | Fundido arreglado con pasos fijos (`Boot.inc`) |
| 6. Lanzadores | ~ | Se ven; **clics y hover sin probar** |
| 7. Telemetría | ✔ | GPU vía `nvidia-smi` (sin `UsageMonitor`) |
| 8. Ambiente | ✔ | Faltaba definir `Ambient=1` |
| 9. Layout, instalador, medición | ✔ | `install.ps1` arranca Rainmeter vía WMI si no corre |
| 10. Barra Windhawk | ✔ | `windhawk/install-mods.ps1` (sin UI); barra de 56 px |
| 11. Migración | ✔ | `tools/migrate.ps1`: StartAllBack fuera, Windhawk 1.7.3 dentro. Wallpaper Engine se queda |
| 12. README y handoff | ✔ | README con captura; handoff 001 |

## Restricciones globales (copiadas de la spec)

- Presupuesto: los tres programas ≤ 60 MB de *working set* y < 1 % de CPU promedio en 60 s de reposo.
- Paleta TNG: marco `#FFCC66` `#FF9933` `#FF9966`; navegación `#CC99CC` `#9999FF` `#CC6699`; datos `#99CCFF` `#9999CC`; alerta `#CC6666` `#EE1100`; fondo `#000000`; texto `#FF9900` sobre negro.
- Antonio (OFL), mayúsculas, alineada a la derecha en los bloques. Inglés in-universe.
- Geometría a 1920×1080: barra de 28 px, columna de 150 px, separación de 4 px, radio interior = mitad del exterior.
- Fecha estelar: `1000 × (año + 338 − 2323) + 1000 × (día_del_año − 1 + fracción_del_día) / días_del_año`, un decimal.
- Sonidos originales y sintetizados; nada de audio, logos ni fuentes de Paramount.
- Commits sin firma ni trailer de Claude; push solo con `git push queue main:lcars`.

## Mapa de archivos

```
tools/make_sounds.py        genera sounds/*.wav (stdlib) + --selftest
tools/stardate.py           oráculo de la fecha estelar (asserts) para comparar con la skin
tools/medir.ps1             mide RAM y CPU de los procesos de la capa
sounds/*.wav                salida de make_sounds.py (versionada)
fonts/Antonio-VariableFont_wght.ttf, fonts/OFL.txt
rainmeter/LCARS/@Resources/Variables.inc   paleta, geometría, rutas, interruptores (HoverSound, Ambient)
rainmeter/LCARS/@Resources/Launchers.inc   9 lanzadores (etiqueta, ruta)
rainmeter/LCARS/@Resources/Fonts/          copia de Antonio (Rainmeter la carga sin instalar)
rainmeter/LCARS/@Resources/Sounds/         copia de sounds/*.wav
rainmeter/LCARS/Frame/Frame.ini            codos y barras (Update=-1, estático)
rainmeter/LCARS/Header/Header.ini          título, fecha estelar, hora, fecha; sonido de arranque
rainmeter/LCARS/Launchers/Launchers.ini    9 botones con hover/clic
rainmeter/LCARS/Telemetry/Telemetry.ini    CPU, RAM, disco, red, GPU (uso, VRAM, temperatura)
rainmeter/LCARS/Ambient/Ambient.ini        bloques de números al azar
rainmeter/Layouts/LCARS/Rainmeter.ini      posiciones de las cinco skins
windhawk/taskbar-styler.json               ajustes del mod (tema LCARS)
windhawk/mods.md                           mods y versiones
install.ps1                                fuente, sonidos y esquema, junction, layout, alineación, fondo
README.md                                  qué es, capturas, instalación, rollback
```

---

### Tarea 1: sonidos

**Archivos:** crear `tools/make_sounds.py`, `sounds/*.wav`.
**Produce:** `sounds/{click,hover,confirm,deny,alert,boot,notify,usb-in,usb-out}.wav`, 44,1 kHz, 16 bits, mono.

- [ ] Escribir `make_sounds.py`: `tone(freq, ms, partial=11/12, attack_ms=10, tau_s=0.06)` → muestras;
      `seq([(freq, ms, pause_ms), …])`; tabla `SOUNDS` con la receta de la spec (click 1760 Hz/60 ms; hover 2200 Hz/25 ms
      bajo volumen; confirm 1200→1800 Hz; deny 900→700 Hz; alert dos tonos 600/800 repetidos; boot secuencia ascendente
      de 4 notas 1046→1318→1568→2093 Hz; notify 1318→1975 Hz; usb-in 880→1760; usb-out 1760→880).
      Normalizar a pico 0,8.
- [ ] `--selftest`: por cada sonido, duración entre 20 y 1500 ms, pico ≤ 0,8 + ε, sin muestras NaN; falla con assert.
- [ ] Correr `python tools/make_sounds.py --selftest` (debe imprimir `selftest ok`) y `python tools/make_sounds.py`.
- [ ] Escuchar `click`, `boot` y `notify` con Alonso (`powershell (New-Object Media.SoundPlayer 'sounds\boot.wav').PlaySync()`).
- [ ] Commit `feat: add synthesized lcars sounds`.

### Tarea 2: fecha estelar (oráculo)

**Archivos:** crear `tools/stardate.py`.
**Produce:** `stardate(dt: datetime) -> float` y `python tools/stardate.py` imprime la de ahora.

- [ ] Asserts: `stardate(2026-12-05 12:00) ≈ 41927.4`; `stardate(2026-01-01 00:00) == 41000.0`;
      `stardate(2028-12-31 12:00)` usa 366 días (año bisiesto) y da ≈ 43998.6.
- [ ] Correr: `python tools/stardate.py` → `selftest ok` + el valor actual.
- [ ] Commit `feat: add stardate reference`.

### Tarea 3: fuente

**Archivos:** `fonts/Antonio-VariableFont_wght.ttf`, `fonts/OFL.txt` (de `google/fonts`, carpeta `ofl/antonio`, a un commit fijado).
- [ ] Descargar ambos con `gh api` a la carpeta; verificar que el `.ttf` empieza con la firma `00 01 00 00`.
- [ ] Commit `chore: vendor antonio font (ofl)`.

### Tarea 4: base de la suite Rainmeter + marco

**Archivos:** `Variables.inc`, `Frame/Frame.ini`, copias de la fuente y los sonidos en `@Resources`.
**Produce (interfaz para las demás skins):** variables `#Gold#`, `#Carrot#`, `#Peach#`, `#Lilac#`, `#Melrose#`,
`#Hopbush#`, `#Sky#`, `#Bell#`, `#Warn#`, `#Red#`, `#Text#`, `#Font#` (=Antonio), `#BarH#`=28, `#ColW#`=150,
`#Gap#`=4, `#R#`=40 (radio exterior), `#HoverSound#`=1, `#Ambient#`=1, `#Snd#`=`#@#Sounds\`.

- [ ] `Frame.ini`: `Update=-1`, meters `Shape` con `Path`: codo superior (columna + barra superior) y codo inferior
      (columna + barra que llega a la barra de tareas), barras segmentadas con huecos de `#Gap#`.
      Codo: `ArcTo` con radio exterior `#R#` y radio interior `#R#/2`.
- [ ] Cargar con `Rainmeter.exe [!ActivateConfig "LCARS\Frame" "Frame.ini"]` y tomar captura
      (`tools/captura.ps1` → PNG en el scratchpad) para revisar con Alonso.
- [ ] Commit `feat: add rainmeter frame skin`.

### Tarea 5: cabecera

**Archivos:** `Header/Header.ini`.
- [ ] Measures `Time` con `Format=%Y`, `%j`, `%H`, `%M`; `Calc` de la fecha estelar con `DynamicVariables=1`:
      `1000*([mY]+338-2323)+1000*([mD]-1+([mH]*60+[mM])/1440)/(([mY]%4=0)?366:365)`, mostrada con `NumOfDecimals=1`.
- [ ] Textos: «USS ENTERPRISE NCC-1701-D», «OPERATIONS», «STARDATE 41927.4», hora `%H:%M`, fecha `%Y.%m.%d`.
- [ ] `OnRefreshAction`: reproducir `boot.wav` y la animación de entrada (ActionTimer: opacidad de 0 a 255 en 8 pasos de 40 ms).
- [ ] Comparar el valor mostrado con `python tools/stardate.py` (diferencia ≤ 0,1).
- [ ] Commit `feat: add header with stardate`.

### Tarea 6: lanzadores

**Archivos:** `@Resources/Launchers.inc`, `Launchers/Launchers.ini`.
- [ ] `Launchers.inc`: `L1Name=CHROME`, `L1Path=…` … `L9`: Chrome, Discord, Explorer (`explorer.exe`), Terminal
      (`wt.exe`), Obsidian, Herdr (`%LOCALAPPDATA%\Programs\herdr-app\herdr-app.exe`), Claude (`claude-desktop.exe`),
      VS Code, Notepad. Rutas verificadas en el PC antes del commit.
- [ ] Botones-píldora de `#ColW#` × 36 px numerados («01-4471»): `MouseOverAction` cambia el color y, si
      `#HoverSound#=1`, reproduce `hover.wav`; `LeftMouseUpAction` reproduce `click.wav`, destella y abre la ruta.
- [ ] Probar los 9 clics con Alonso.
- [ ] Commit `feat: add launcher column`.

### Tarea 7: telemetría

**Archivos:** `Telemetry/Telemetry.ini`.
- [ ] `CPU`, `PhysicalMemory` (porcentaje), `FreeDiskSpace` C: (usado), `NetIn`/`NetOut` (autoescala),
      GPU con `UsageMonitor` (alias `GPU` y `VRAM`), temperatura con `RunCommand`
      (`nvidia-smi --query-gpu=temperature.gpu --format=csv,noheader,nounits`, `State=Hide`) cada 10 s.
- [ ] Barras LCARS horizontales con etiqueta y valor; temperatura en `#Warn#` sobre 75 °C y en `#Red#` sobre 85 °C.
- [ ] Comparar con el Administrador de tareas y con `nvidia-smi`.
- [ ] Commit `feat: add telemetry panel`.

### Tarea 8: ambiente

**Archivos:** `Ambient/Ambient.ini`.
- [ ] Rejilla de 6×4 números (`Calc` con `Random`, `UpdateRandom=1`) en colores de datos; la skin se actualiza cada 3 s;
      si `#Ambient#=0` no se carga (`OnRefreshAction=[!DeactivateConfig]` condicional).
- [ ] Commit `feat: add ambient data blocks`.

### Tarea 9: layout, instalación y medición

**Archivos:** `rainmeter/Layouts/LCARS/Rainmeter.ini`, `install.ps1`, `tools/medir.ps1`, `tools/captura.ps1`.
- [ ] Layout con las cinco skins en su posición (`AlwaysOnTop=-2`, en el escritorio), `ClickThrough` solo en Frame y Ambient.
- [ ] `install.ps1` (idempotente, sin admin): fuente por usuario (copia a `%LOCALAPPDATA%\Microsoft\Windows\Fonts` + registro HKCU);
      esquema de sonidos «LCARS» en `HKCU\AppEvents\Schemes\Apps\.Default\<evento>\.Current` para
      `Notification.Default`, `SystemHand`, `SystemExclamation`, `EmptyRecycleBin`, `DeviceConnect`, `DeviceDisconnect`;
      junction `Documents\Rainmeter\Skins\LCARS` → repo; copia del layout; `TaskbarAl=0`; fondo negro sólido.
- [ ] `medir.ps1`: suma el *working set* de `Rainmeter`, `windhawk`, `StartMenu` y muestrea CPU 60 s; imprime MB y %.
- [ ] Correr `install.ps1` dos veces (la segunda no cambia nada) y `medir.ps1`.
- [ ] Commit `feat: add installer and measurement tools`.

### Tarea 10: barra LCARS con Windhawk

**Archivos:** `windhawk/taskbar-styler.json`, `windhawk/mods.md`.
- [ ] Estilos (objetivos de la guía de Windhawk; se copian nombres de elementos XAML, no temas):
      fondo `Rectangle#BackgroundFill` negro; botones `TaskListButtonPanel`/`TaskListLabeledButtonPanel` > `BackgroundElement`
      en píldora (`CornerRadius` alto) con `#CC99CC` activo y `#9999CC` en reposo; indicador de ejecución en `#FF9933`;
      botón Inicio como bloque-codo `#FF9933` con radio solo a la izquierda; reloj `TimeInnerTextBlock` y fecha en Antonio, `#FF9900`.
- [ ] Pegar el JSON en los ajustes del mod (pestaña avanzada), revisar con captura, ajustar.
- [ ] `mods.md`: los mods, sus versiones y la nota de apagar las actualizaciones automáticas de mods si la auditoría lo pide.
- [ ] Commit `feat: add windhawk lcars taskbar theme`.

### Tarea 11: migración en el PC (con Alonso)

- [ ] Medir el antes (`tools/medir.ps1` con StartAllBack y Wallpaper Engine abiertos).
- [ ] `reg export HKCU\Software\StartIsBack backup\startallback.reg /y`.
- [ ] Instalar Windhawk y Rainmeter con el comando exacto de sus auditorías (`context/sources/auditoria-*.md`).
- [ ] Desinstalar StartAllBack (aprobación de Alonso) → reiniciar Explorer. Desinstalar Wallpaper Engine (aprobación).
- [ ] `install.ps1`, layout LCARS, tema de Windhawk; medir el después y anotarlo en la spec.

### Tarea 12: README y handoff

- [ ] `README.md`: qué es, captura, requisitos, instalación paso a paso, rollback, licencias (MIT + OFL), créditos de referencia.
- [ ] Handoff `context/handoff/handoff-001-arranque.md`; README de `context/` al día.
- [ ] Commit `docs: add readme` y `docs: add session 001 handoff`; `git push queue main:lcars`.

## Fase 2 (otro plan, al volver)
Skin de Open-Shell, Player (SMTC), styler de notificaciones, pulido de animaciones.
