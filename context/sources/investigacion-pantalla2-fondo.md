# Investigación: pantalla secundaria y fondo de escritorio

Fecha: 2026-12-06. Sigue en `investigacion-centro-y-pantalla2.md` (centro del principal, diseños para dos pantallas). Solo lectura: no se instaló ni cambió nada. Sirve para que la sesión proponga 2–3 opciones a Alonso.
Marcas: **[doc]** citado de la documentación · **[código]** leído en el código de Rainmeter, tag `v4.5.28.3936` ·
**[medido]** leído hoy en este PC · **[estimado]** cálculo mío, sin medir · **[memoria]** lo recuerdo, no lo abrí hoy.

## 0. Estado del PC [medido]

| Dato | Valor |
|---|---|
| `\\.\DISPLAY1` | primario, área (0,0) 1920×1080, área de trabajo 1920×1024 |
| `\\.\DISPLAY2` | área (−1920, 84) 1920×1080, área de trabajo 1920×1024 (la barra de 56 px también está ahí) |
| Fondo | sin imagen (`WallPaper` vacío), color `0 0 0` |
| Rainmeter con las 6 skins | 85,7 MB de *working set*, 14,5 MB privados |

El *working set* ya pasa los 60 MB del presupuesto de la spec (métrica aún sin decidir). Todo lo que se agregue suma.
`overview.md` y la spec dicen «varios monitores: fuera de alcance»: si se hace, hay que cambiarlo y anotarlo en
`decisions/log.md`.

## 1. Técnica Rainmeter multimonitor

**Posicionar en un monitor concreto.** `WindowX`/`WindowY` en la sección de la skin en `Rainmeter.ini` (o en el
layout) [doc: [Skin sections](https://docs.rainmeter.net/manual/settings/skin-sections/)]:
- «By default the position is relative to the primary screen. You can override this with `@N` where N is 0 to 32
  and denotes which screen to position the skin on (1-32) or the virtual desktop (0).»
- «The screen selection will apply to both WindowX and WindowY if the value is set on only one of them.»
- Sufijos: `%` (porcentaje del ancho de esa pantalla), `R` y `B` (desde el borde derecho o inferior). Ejemplo:
  `WindowX=0@2`, `WindowY=0@2`; o `WindowX=150R@2` para pegar algo al borde derecho del monitor 2.
- `AnchorX`/`AnchorY` cambian el punto de la skin que se ancla (útil con `R` y `%`).

**Variables de monitor** [doc: [Built-in variables](https://docs.rainmeter.net/manual/variables/built-in-variables/)]:
`#SCREENAREAX@2#`, `#SCREENAREAY@2#`, `#SCREENAREAWIDTH@2#`, `#SCREENAREAHEIGHT@2#` y las mismas con `WORKAREA`
(descuenta la barra). `#PSCREENAREA…#`/`#PWORKAREA…#` son las del primario; `#VSCREENAREA…#`, las del escritorio
virtual. Sin `@N` valen para el primario, salvo con `AutoSelectScreen=1`. «Monitor variables are dynamic, and
DynamicVariables=1 will be required to detect changes when used in a skin.» Dentro de `[Rainmeter]` son estáticas.
Sirven para dimensionar la skin (p. ej. alto = `#WORKAREAHEIGHT@2#`), no para posicionarla: eso lo hace `@2`.

**Qué número es cada monitor** [código: `Library/System.cpp`]. Rainmeter numera en el orden de
`EnumDisplayDevices`, es decir el de los nombres `\\.\DISPLAYn` de Windows; el primario se detecta aparte por su
bandera. Aquí DISPLAY1 = `@1` (primario) y DISPLAY2 = `@2`. Se confirma en Rainmeter con *Manage → Display monitor*,
que lista `@1`, `@2`… con su nombre [doc: [Manage](https://docs.rainmeter.net/manual/user-interface/manage/)].

**Si cambia el orden o se desconecta un monitor** [código: `Library/Skin.cpp`, `ConfigParser.cpp`]:
- `@N` solo se acepta si ese monitor existe y está activo (`screenIndex <= numOfMonitors && monitors[i].active`).
  Si no, se ignora y la posición se calcula **sobre el primario**: una skin en `0@2` caería en (0,0), encima del
  marco principal. Lo mismo pasa con `#SCREENAREAX@2#` de un monitor inactivo: devuelve los valores del primario.
- Ante `WM_DISPLAYCHANGE` Rainmeter recalcula variables y reposiciona todas las skins sin recargar; al volver el
  monitor, la skin vuelve. Coincide con lo observado en el foro
  ([t=43984](https://forum.rainmeter.net/viewtopic.php?t=43984), fuente secundaria).
- Si Windows intercambia los números (cambio de cable o de puerto), `@2` apuntará al otro monitor. `@N` no fija un
  monitor físico. Si el primario pasa a ser el otro, también se invierte el marco principal (va «relativo al primario»).
- Alternativa sin `@`: coordenadas absolutas del escritorio virtual (`WindowX=-1920`, `WindowY=84`). No depende
  de la numeración, pero sí de la disposición, y deja la skin fuera de pantalla si el monitor falta. `@2` es mejor.
- Guarda recomendada dentro de la skin de la pantalla 2: un `Calc` con `DynamicVariables=1` que compare
  `#VSCREENAREAWIDTH#` con `#PSCREENAREAWIDTH#` y haga `!Hide`/`!Show` (hay un solo monitor si son iguales).
  Necesita que esa medida se actualice (no sirve con `Update=-1`). **Sin probar.**

**Opciones relacionadas** [doc: Skin sections, [Bangs](https://docs.rainmeter.net/manual/bangs/)]:
- `KeepOnScreen`: «If set to 1, the skin will be kept within the bounds of the screen.» Su valor por defecto es 1
  [código]; el layout del repo ya lo pone en 0 y así debe seguir (con 1, una skin puede saltar de monitor).
- `AutoSelectScreen=1`: el `@N` se reescribe según dónde esté la ventana. Dejarlo en 0: con `Draggable=0` no aporta.
- `!SetWindowPosition` acepta los mismos sufijos `@N`; `!Move` usa coordenadas absolutas.

**Cargarlas en el mismo layout.** Un layout es una copia de `Rainmeter.ini`: guarda «the positions of active and
inactive skins» [doc: Manage]. Basta agregar secciones a `rainmeter/Layouts/LCARS/Rainmeter.ini`:

```ini
[LCARS\Aux]
Active=1
WindowX=0@2
WindowY=0@2
AlwaysOnTop=-2
ClickThrough=1
Draggable=0
SnapEdges=0
KeepOnScreen=0
LoadOrder=5
```

Como ambos monitores son 1920×1080 y la barra mide lo mismo, `Variables.inc` (ColW, BarH, R, Ri…) se reutiliza tal
cual. Para un marco espejado (columna a la derecha, contra el monitor principal) hace falta una variante de los
codos, no solo mover la skin.

## 2. Contenido LCARS para la pantalla secundaria

Referencia de fondo: en TNG cada estación muestra algo distinto con el mismo lenguaje (mismo marco, otra
disposición), así que «otro diseño» es lo canónico. Los paneles eran transparencias sobre película negra
retroiluminadas con geles de color y casi sin animación real
([Ex Astris Scientia](https://www.ex-astris-scientia.org/observations/11001001.htm),
[LCARS en Wikipedia](https://en.wikipedia.org/wiki/LCARS),
[Memory Alpha: LCARS](https://memory-alpha.fandom.com/wiki/Library_Computer_Access_and_Retrieval_System)).
Lo estático es fiel y además es gratis.

Costos [estimado]: una skin con `Update=-1` no gasta CPU tras dibujarse («will update the skin only once on load»,
[doc](https://docs.rainmeter.net/manual/skins/rainmeter-section/)). La memoria la manda el tamaño de la ventana:
ancho × alto × 4 bytes por skin como mínimo (1920×1024 ≈ 7,9 MB; un panel de 400×300 ≈ 0,5 MB). Por eso conviene
partir en skins pequeñas, como ya se hizo con `Frame` + `Column`, y no una skin a pantalla completa.

| Idea | Referencia TNG | Datos | Rainmeter | CPU / memoria [estimado] |
|---|---|---|---|---|
| Marco propio (espejado o de otra forma) | Cada consola tiene su disposición | Ninguno | Nativo: `Shape`, `Update=-1` | 0 % · 1–3 MB si se parte |
| Esquema de sistemas del propio PC (bloques CPU, GPU, discos, red, etiquetados como «decks») | *Master systems display* de ingeniería ([Memory Alpha](https://memory-alpha.fandom.com/wiki/Master_systems_display)) | Ninguno si es estático; los de `Telemetry` si los bloques cambian de color | Nativo: `Shape` + `String` | 0 % estático · 1–2 MB |
| Cronómetro de misión | Lecturas de tiempo en Ops | Tiempo encendido o cuenta desde una fecha fija | Nativo: [`Uptime`](https://docs.rainmeter.net/manual/measures/uptime/), `Time` | ≈ 0 a 1 Hz · < 0,5 MB |
| Reloj de varias zonas | Paneles de estado con varias lecturas | Desfase de cada zona | Nativo: `Time` con `TimeZone` ([doc](https://docs.rainmeter.net/manual/measures/time/)). El desfase es fijo: el horario de verano de otra zona se ajusta a mano | ≈ 0 · < 0,5 MB |
| Lista de tareas o agenda | *Mission Ops*, listas de bitácora | Archivo de texto local | Nativo: script [Lua](https://docs.rainmeter.net/manual/lua-scripting/) (viene integrado) que lee el archivo cada 1–5 min | ≈ 0 · +0,5–1 MB por el estado Lua |
| Agenda desde calendario | Ídem | URL iCal privada (es un secreto: fuera del repo) | Nativo: [`WebParser`](https://docs.rainmeter.net/manual/measures/webparser/) cada 15–30 min + Lua para ordenar | ≈ 0 con picos al descargar · +1–2 MB |
| Red y disco con historial | Gráficas de las estaciones de ciencias | Bytes de red, espacio en disco | Nativo: [`NetIn/NetOut`](https://docs.rainmeter.net/manual/measures/net/), [`FreeDiskSpace`](https://docs.rainmeter.net/manual/measures/freediskspace/), meters `Line`/`Histogram` | bajo a 1 Hz · 1–2 MB |
| CPU por núcleo | Barras de distribución de energía | Uso por núcleo | Nativo: [`CPU`](https://docs.rainmeter.net/manual/measures/cpu/) con `Processor=N` | bajo a 1 Hz |
| Estado de enlaces («subspace relay») | Comunicaciones en Ops/Tactical | Latencia a 2–3 hosts | Plugin incluido: [`PingPlugin`](https://docs.rainmeter.net/manual/plugins/ping/), cada 30–60 s | ≈ 0 |
| *Sensor sweep* (arco o barra que barre) | Barridos de sensores, pantallas de ciencias | Ninguno | Nativo: `Shape`/`Roundline` + [`ActionTimer`](https://docs.rainmeter.net/manual/plugins/actiontimer/) (incluido) | **El caro**: fluido pide `Update` ≤ 50 ms y redibuja siempre. A pasos de 1 s cuesta casi nada y se parece más a la serie |
| Reproductor (fase 2) | — | Sesión de medios de Windows | Plugin de terceros (a elegir y auditar en fase 2) | por medir |
| Procesos que más consumen | Listas de diagnóstico | Contadores por proceso | Plugin incluido [`UsageMonitor`](https://docs.rainmeter.net/manual/plugins/usagemonitor/): **descartado**, ya se vio que carga el CLR de .NET (spec, desviaciones) | alto en memoria |
| Mover `Telemetry` y `Ambient` a la pantalla 2 | Estación de ingeniería aparte | Los actuales | Solo cambiar `WindowX/Y` en el layout | 0 adicional |

Nativo = medidas y meters de Rainmeter o plugins que vienen en el instalador (no se instala nada). De terceros solo
habría el del reproductor.

Límite de publicación: no dibujar la silueta ni el corte del Enterprise-D ni copiar pantallas de la serie (diseños
de Paramount). El esquema debe ser original: el del propio PC resuelve eso y además dice algo cierto.

## 3. Fondo de escritorio

**Qué hacen los temas LCARS conocidos.** Los dos principales de Rainmeter piden fondo negro e íconos ocultos:
Jefson v2.5.1 y [LCARS System 3](https://sourceforge.net/projects/lcars-system-3/files/) (este además trae cientos
de fondos opcionales). Los montajes con imagen ([idahoprime](https://www.deviantart.com/idahoprime/art/LCARS-Rainmeter-screenshot-489115950),
[T-Coder](https://www.deviantart.com/t-coder/art/LCARS-Desktop-With-Wallpaper-149750499)) usan un fondo que ya es el
marco LCARS pintado. En la serie el panel es negro; las estrellas se ven en el visor principal
([Memory Alpha: Main viewer](https://memory-alpha.fandom.com/wiki/Main_viewer)), no detrás de los controles.
Respuesta corta a Alonso: negro es lo canónico; «algo ahí» tiene sentido si la pantalla hace de visor.

| Opción | Cómo | Costo | Publicable |
|---|---|---|---|
| Negro sólido (hoy) | Nada | 0 | Sí |
| Rejilla tenue o viñeta | Mejor como imagen de fondo de Windows generada por script. Como skin de Rainmeter costaría ≈ 8 MB por monitor | 0 en Rainmeter | Sí, original |
| Campo de estrellas procedural | Script nuevo al estilo de `tools/make_sounds.py`: PNG 1920×1080 con solo stdlib (`zlib`, `struct`, `random` con semilla fija). Estrellas escasas y tenues para no competir con el texto | 0 en Rainmeter; Windows guarda el mapa de bits (≈ 8 MB por monitor en `explorer`/`dwm` [estimado]); 0 CPU. PNG < 200 KB | Sí, original, MIT, reproducible |
| Imagen distinta por monitor | `IDesktopWallpaper::SetWallpaper(monitorID, ruta)`; el ID sale de `GetMonitorDevicePathAt`; `NULL` = todos ([SetWallpaper](https://learn.microsoft.com/en-us/windows/win32/api/shobjidl_core/nf-shobjidl_core-idesktopwallpaper-setwallpaper), [interfaz](https://learn.microsoft.com/en-us/windows/win32/api/shobjidl_core/nn-shobjidl_core-idesktopwallpaper)); desde Windows 8. En `install.ps1` se llama con `Add-Type` (C# con la interfaz COM) una sola vez, sin nada residente. A mano: Configuración → Personalización → Fondo → clic derecho en la imagen → «Establecer para el monitor N» [memoria] | Igual que arriba | Sí |
| Foto astronómica | [images.nasa.gov](https://images.nasa.gov/), [NASA SVS Deep Star Maps 2020](https://svs.gsfc.nasa.gov/4851) | Igual; el archivo pesa MB en el repo | Con cuidado, ver abajo |

Licencias de imágenes: el material de NASA «generally [is] not subject to copyright in the United States», pide
reconocer a NASA como fuente, prohíbe usar sus logos y sugerir respaldo, y advierte que lo de terceros dentro de su
sitio conserva su copyright ([guía de NASA](https://www.nasa.gov/nasa-brand-center/images-and-media/)). No es CC0
formal. *Deep Star Maps* pide crédito a «NASA/Goddard Space Flight Center Scientific Visualization Studio» y a
«ESA/Gaia/DPAC» por los datos de Gaia, que tienen [licencia propia](https://www.cosmos.esa.int/web/gaia-users/license)
(no leída). ESO y ESA/Hubble publican con CC BY 4.0 [memoria]: exigen atribución. Lo procedural evita todo esto.

Rainmeter no pone fondos por monitor: su bang de fondo es uno solo para todo el escritorio. Por monitor, solo vía
`IDesktopWallpaper` o a mano.

## 4. Recomendación

Hacer de la pantalla 2 una **estación auxiliar estática**: un marco propio espejado (columna a la derecha, contra
el monitor principal, para que las dos pantallas se lean como una sola consola), un esquema de sistemas del propio
PC, cronómetro de misión y reloj de zonas, todo con `Shape` y `String`, en skins pequeñas y con `Update` lento o
`-1`; y dejar el fondo **negro en el principal**, con un **campo de estrellas procedural muy tenue solo en la
pantalla 2** como opción a mostrarle a Alonso (si no convence, negro en ambas). Razones: es lo más fiel a la serie
(paneles negros y casi inmóviles), cuesta casi nada de CPU y pocos MB, no agrega plugins ni terceros, es original y
publicable, y se versiona como texto más un script. La agenda desde archivo de texto es el mejor segundo paso si
quiere que la pantalla sirva para algo además de verse bien. Dejaría fuera el barrido fluido y `UsageMonitor`.

Opciones para presentar: **A** estación auxiliar estática (la recomendada) · **B** «visor principal»: estrellas y
un marco mínimo con fecha estelar, casi sin paneles · **C** «ingeniería»: mover `Telemetry` y `Ambient` a la
pantalla 2, ampliarlas con historial de red y CPU por núcleo, y despejar el principal.

Riesgos:
- Si el monitor 2 se apaga o Windows renumera, las skins `@2` caen sobre el principal o en el otro monitor. Hace
  falta la guarda de la sección 1, y probarla.
- Memoria: cada skin suma al *working set*, que ya está en 85,7 MB. Medir con `tools/medir.ps1` antes y después.
- Una ventana maximizada tapa las skins «en el escritorio»: lo que se ponga ahí solo se ve con la pantalla libre.
- Estrellas detrás de texto `#FF9900` restan legibilidad si son densas o brillantes; el negro puro además apaga
  píxeles en paneles VA (el Samsung C32R50x lo es [memoria]) y no deja ver bandas.
- `install.ps1` crece con COM vía `Add-Type` (compila C# al instalar); si falla, debe quedar el negro actual.
- El alcance cambia: actualizar overview, spec y `decisions/log.md`.

## No comprobado

- Nada se probó en Rainmeter: ni `0@2`, ni la guarda, ni el reposicionamiento al desconectar (sale del código).
- Los costos de memoria y CPU son estimaciones; el factor real por skin puede ser mayor que ancho × alto × 4.
- Que Rainmeter muestre DISPLAY2 como `@2` en este PC (se deduce del código, no se miró en *Manage*).
- Escala de pantalla (se asume 100 % en ambos monitores) y cuál monitor físico es cada uno.
- Las páginas de Memory Alpha y el hilo del foro no se abrieron (responden 403 a clientes automáticos); el hilo
  se conoce por el resumen de un buscador.
- El menú «Establecer para el monitor N» de Windows 11, los GUID de `IDesktopWallpaper` (tomarlos de
  `shobjidl_core.h`) y si Windows recomprime el PNG al usarlo de fondo.
- Licencias exactas de Gaia, ESO y ESA/Hubble; licencia de las skins de Jefson y pashaak respecto de sus fondos.
