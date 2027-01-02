# Registro de decisiones (lo más nuevo arriba)

## 2026-12-09: Sub-proyecto 4 (pantalla 2): diseño fino y sonda de memoria (sesión 005)

**Decisión:**
- Diseño aprobado por Alonso en dos rondas (spec, sección 4, «Detalle aprobado… sesión 005»): marco en el fondo de
  pantalla de la pantalla 2, composición A (cronómetro al centro), STELLAR CARTOGRAPHY, barrido cada 2 s, rejilla un
  poco visible, cronómetro sin segundos ni fecha estelar (quedan para después).
- **Grupo `LCARS\Stellar`**, no `LCARS\Aux`: `AUX` es un nombre de dispositivo reservado de Windows (no se puede
  crear esa carpeta).
- **Sonda** (skin temporal `_probe`, borrada): una skin de 28×28 suma **0,04 MB** privados; una de **728×790, 0,13 MB**
  (y nada tras 10 s más); los contadores `GPU Process Memory` de Rainmeter dan 0. El mapa de bits de la ventana **no
  cae en la memoria privada** [estimado: sección DIB, cuenta en el *working set* y en la composición de DWM]. Los
  +8,2 MB de `Core` de la sesión 004 venían de sus ~150 medidores y medidas, no de la ventana (corrige lo anotado
  entonces). `#SCREENAREAX@2#` = −1920 (la CHL) y `!Move` acepta coordenadas negativas.
- Se mantienen las ventanas diminutas que se mueven: siguen siendo lo más liviano en memoria del sistema y en área a
  redibujar y componer (el redibujo cuesta CPU por píxel: el `Ambient` de 380×800 por segundo es lo que más gasta).

**Razón:** maquetas reales (Pillow + Antonio) elegidas por Alonso; sonda medida en vivo con `!ActivateConfig`.

**Rechazado:** una sola ventana para todo el cronómetro (más simple pero redibuja y compone 728×790 cada minuto);
tomar «8 B por píxel privados» como regla (la sonda la desmiente).

## 2026-12-09: Sesión 005, arranque: skills, orden, alcance y dos arreglos del menú

**Decisión:**
- **Skills**: fijas `context-manager`, `brainstorming`, `writing-plans`, `commit`, `verify-and-stop`; opcionales
  elegidas por Alonso: `impeccable`, `systematic-debugging`, `research`, `code-review`. En internet no hay skill de
  Rainmeter, Windhawk ni LCARS; no se instala nada.
- **Alcance ampliado** (Alonso): la interfaz LCARS debe abarcar **todo Windows que se pueda** (bandeja e íconos,
  Configuración, Explorador, íconos, etc.) con la mejor performance posible. Cambia «Fuera de alcance» de
  `../general/overview.md` (Explorador, íconos y cursores entran). Va como **fase 3, después del sub-proyecto 4**
  (pantalla 2), y absorbe el sub-proyecto 5 (notificaciones). Un agente Opus hace el inventario antes del diseño.
- **POWER DOWN**: el arte de selección de los botones partidos lleva los estados apilados que lee Open-Shell
  (3 para el apagado, 2 para los ítems con flecha). Colores del apagado según los lanzadores: rosa, blanco al hover,
  `#FF9900` presionado.
- **Fijado «Start Menu (Windows)»**: `StartScreenShortcut=0` en `openshell/settings.xml` en vez de borrarlo.

**Razón:** código de Open-Shell 4.4.198 (`MenuPaint.cpp`, «draw selection background»; `MenuContainer.cpp:8095`) y
capturas con el mouse antes y después; `test-menu.ps1` 6/6 tras los cambios.

**Rechazado:** dejar el estado 0 de los ítems partidos con la píldora atenuada (Open-Shell pinta el texto con el color
normal cuando la mitad izquierda no está activa: debe quedar transparente); probar el estado presionado de la mitad
izquierda de POWER DOWN (soltar el clic ahí apaga el PC; se probó el de la flecha, que abre el submenú).

## 2026-12-06 → 09: Cierre del sub-proyecto 3: revisión de código y reinicio (sesión 004)

**Decisión:**
- **Revisión de código en dos ejes** (Opus, contexto limpio). Estándares: sin violaciones de reglas documentadas.
  Spec: cumple casi todo. Se corrigió: GPU en OFFLINE ante **cualquier** salida no numérica de `nvidia-smi` (antes
  solo la vacía), temperatura con decimales (85,9 °C ya dispara), `mVRAM` directo en MB, la prueba fuerza las cuatro
  alertas, restaura los umbrales leyendo `Variables.inc` dentro de `try/finally`, tolera Google Drive sin montar y
  acepta una alerta real tras el forzado (al cerrar, la memoria estaba al 91 %: la alerta MEMORY BANKS era correcta).
- **Desviaciones aceptadas:** `Core` con `ClickThrough=0` (los píxeles pintados no dejan pasar el clic al escritorio;
  cumplirlo exige una sexta skin para las pestañas); TEMP en durazno (calor); banda de 1 % del disco (89–90) sin
  segmento rojo; título a 18 pt (alto de la barra); interop de C# copiada de `test-launchers.ps1`.
- **Reinicio** (Alonso, 2026-12-09 05:44): la capa arrancó sola y `install-openshell.ps1 -Check` e
  `install-soundkeeper.ps1 -Check` dan 0. Lo visual y con mouse queda para la sesión 005.

**Razón:** informes de los dos revisores contrastados con el código y con pruebas en vivo (`test-core.ps1 -NoClick`
todo PASS; el clic pasó antes de que el PC se bloqueara, sin cambios en su código después).

**Rechazado:** extraer la interop de C# a un módulo compartido (tocaría `test-launchers.ps1`, que funciona);
comparar CPU, carga de GPU y red contra Windows al decimal (cambian de un segundo a otro: se comprueban por rango).

## 2026-12-06: Sub-proyecto 3: fundido, crítica aplicada y panel derecho (sesión 004)

**Decisión:**
- **`FadeDuration=0` en las 7 skins del layout** (arreglo de raíz del fundido congelado): Rainmeter hace su propio
  fundido de 250 ms al mostrar una skin (`Skin.cpp:318`) y `ShowWindowIfAppropriate` (`Skin.cpp:3646`) lo relanza
  hacia el alfa *actual* si ve la ventana en 0; con el hilo principal ocupado cargando `Core`, ese fundido terminaba
  fijando el paso en que iba el nuestro (160, 128, 64). Con 0: 3/3 corridas opacas; con 250: 2/2 fallan.
- **Crítica visual** (revisor Opus aparte, 19/28 en heurísticas): aplicada casi entera. Escala 11/13/16/24 con los
  totales a 24; márgenes de 40 px y costuras de la bahía en el ritmo de los lanzadores (348, 480, 524, 700, 860) y
  del encabezado (560, 744); primeros segmentos de otro color (ya no parecen una barra rajada); `Dim` 555580 (3:1) y
  `Track` 26263F; bus continuo con rótulo encima y conectores centrados; placa recentrada; columnas de hilo con paso
  42; VRAM en celeste y en MB; códigos propios de la bahía (21-25xx); red en escala logarítmica; GPU con OFFLINE si
  `nvidia-smi` falla; título a 18 pt; remate redondo en LINK. Alonso aprobó la captura.
- **Panel derecho: el `Ambient` llena el panel** (Alonso: «si no vas a colocar nada más… podría extenderse»), 28
  filas en bloques de 4, ahora con un script Lua (`Ambient.lua`) en vez de una medida y un medidor por celda; `Rows`
  lo acorta cuando llegue el Player.
- **Prueba del clic** con sondeo de hasta 8 s (el Explorador a veces tarda más de 3 s en abrir Este equipo).
- Presupuesto final: **34,4 MB privados, 0,14 % de CPU** (el `Ambient` grande redibuja 380×800 cada segundo).

**Razón:** reproducción sin sonido (`reload4.ps1`) y lectura del código de Rainmeter 4.5.28; capturas antes y
después de la crítica; `test-core.ps1` 22/22.

**Rechazado:** una guarda en `Boot.inc` repitiendo el último paso (síntoma, no causa); el hover visual en las
pestañas (choca con el color de las alertas); cajas sólidas en vez de contorno (Alonso aprobó el contorno); bajar la
primera fila del `Ambient` a la línea de las pestañas (la pestaña DATA STREAM alineada con la barra de la bahía pesa
más); alinear IN/OUT de COMM LINK con las filas de la GPU (no cabe sin apretar los historiales).

## 2026-12-06: Sub-proyecto 3: tareas 1–4 (sesión 004, en curso)

**Decisión:**
- **Alerta de CPU sobre el promedio de 5 s** (`mCPUa`, `AverageSize=5`), no sobre la lectura de 1 s: abrir un
  programa sube la CPU al 100 % un instante y haría sonar `alert.wav` cada vez. Memoria, discos y temperatura cambian
  lento y usan la lectura directa.
- **Medidas de pasos con sufijo `Step`** (`mCPUStep`, `mT1Step`…): los nombres de sección de Rainmeter no distinguen
  mayúsculas y `mTemps` pisaba a `mTempS` (las barras de GPU salían llenas).
- **Rótulos de hardware y umbrales en `Variables.inc`** (repo público: quien lo use cambia sus etiquetas ahí).
- **Gancho de prueba `mDump`** en `Core` (deshabilitado; `test-core.ps1` lo habilita y lee
  `%APPDATA%\Rainmeter\lcars-core-dump.ini`). Tolerancia de `uptime` 15 s (el volcado es unos segundos anterior).
- **VRAM total desde `nvidia-smi`** (`memory.total` en la misma llamada), sin fijar 12 GB en el código.
- **Fundido congelado** (abierto): primer intento, `FadeDuration=0` en el layout para que Rainmeter no haga su propio
  fundido encima del nuestro; sin verificar.

**Razón:** `test-core.ps1` 22/22; las capturas mostraron el error de las barras de GPU y el fundido congelado, que
la prueba no veía. Capa 33,4 MB privados (Rainmeter +8,2 MB, el doble de lo estimado: la ventana de `Core` es de
1156×830).

**Rechazado:** partir `Core` para bajar memoria mientras el presupuesto alcance; renombrar solo las tres medidas que
chocaban (el problema volvería con otra).

## 2026-12-06: Sesión 004, arranque: skills y diseño fino del centro (sub-proyecto 3)

**Decisión:**
- **Sin reinicio todavía:** el PC no se reinició tras la sesión 003 (último arranque 2026-11-22); la verificación del
  arranque pasa a la sesión 005, tras el reinicio que Alonso hace al cerrar esta.
- **Skills:** fijas `context-manager`, `brainstorming`, `writing-plans`, `commit`, `verify-and-stop`; opcionales
  elegidas por Alonso: `impeccable` (crítica visual), `systematic-debugging`, `dataviz` (criterio para barras e
  historial) y `code-review` al cierre. Búsqueda en internet: sigue sin existir skill para Rainmeter ni LCARS; no se
  instala nada.
- **Centro:** bahía en corchete (dos codos), esquema tipo **placa** en contorno + pestaña, rótulos de la nave con el
  hardware real en chico, barras segmentadas, 12 columnas de CPU, pistas que se encienden con actividad real, red
  con historial de 60 s, discos C, D y Google Drive (por etiqueta), alertas con color + sonido una vez + parpadeo,
  clic en las pestañas, barra inferior UPTIME + LINK, `Ambient` arriba a la derecha. Arquitectura `Bay` + `Core`.
  Detalle en `../specs/2026-12-06-fase2-design.md`, sección 3.

**Razón:** cada punto lo eligió Alonso entre 2–4 opciones con vista previa ASCII (5 rondas). La arquitectura de dos
skins es la más simple que no duplica medidas; la columna de la bahía va en su propia ventana angosta para que el
corchete no se vuelva un mapa de bits de toda la bahía.

**Rechazado:** contar procesos en la barra inferior (sin medida nativa; PDH mete el CLR, `tasklist` periódico cuesta
más CPU que la capa entera; Claude lo había llamado «barato» y se corrigió antes de aprobar); una skin por
componente; la placa como PNG; actividad de disco (exige PDH); el nodo central de la spec (lo reemplaza el bus).

## 2026-12-06: Sub-proyectos 1 (audio) y 2 (menú Inicio) cerrados (sesión 003)

**Decisión:**
- **Audio:** Sound Keeper se queda en el modo por defecto (`sleepy`, Fluctuate): los Tune 770NC oyeron hover y click
  tras 2 min de silencio, igual que el Go 3. No se prueban `sine` ni `pink`.
- **Menú:** Open-Shell 4.4.198 instalado con un UAC (`tools/install-openshell.ps1`), skin `LCARS.skin7`, ajustes en
  `openshell/settings.xml` aplicados por `install.ps1`. Ajustes de la crítica visual: `MinMainHeight=12` (con 20 el
  menú subía hasta la cabecera y dejaba un hueco), texto de POWER DOWN en negro, `Shutdown_icon_padding=0,3,0,3`
  (Open-Shell resta el relleno del ícono al dibujar pero no al medir: cortaba «POWER DO…», como compensa Midnight7),
  sin el fijado de fábrica `startscreen.lnk`. Rótulo del botón con `Width=150` en el panel (medía 52 px y salía
  «01 AC»); costó un segundo UAC porque los ajustes del styler están en HKLM.
- **Seguridad (arreglo de algo de la sesión 001):** `install-mods.ps1` movía las DLL desde `TEMP` conservando su ACL,
  que daba Modificar al grupo `CodexSandboxUsers` y a un SID huérfano sobre DLL que corren en `explorer.exe`. Ahora
  resetea la ACL a la de la carpeta y vuelve a verificar el sha256 después; las DLL existentes se arreglaron.
- **Revisión adversaria** del instalador (Opus, contexto limpio): 11 hallazgos, 9 corregidos (log de errores, winget
  `--silent`, códigos de salida, parche del `.ini` atómico que conserva los LF, `2>$null` con `Stop`, `-Remove`),
  1 aceptado (install-mods reescribe los ajustes en cada corrida: el repo manda) y 1 ruido. Segunda opinión con otro
  modelo: ofrecida, Alonso la saltó.

**Razón:** prueba `tools/test-menu.ps1` 6/6; `install-openshell.ps1 -Check` 0; presupuesto 25,0 MB privados y
0,03 % de CPU (StartMenu 3,5 MB); capturas de menú, Peek (con movimiento real del mouse) y menú contextual clásico.

**Rechazado:** dejar el rótulo cortado hasta otra sesión; buscar un hover para el botón (Open-Shell #1676).

**Trampas nuevas:** `IsInRole('Administrators')` da falso en Windows en español (usar `WindowsBuiltInRole`); el
menú nativo de Inicio en 25H2 es una `CoreWindow` de `SearchHost`; `SetCursorPos` no dispara eventos de puntero
XAML (Peek): usar `mouse_event` con movimiento; `Set-Value` de `install.ps1` no distingue valor vacío de inexistente.

## 2026-12-06: Sesión 003, arranque: skills, sonidos v3 y detalle del menú Inicio

**Decisión:**
- **Skills:** fijas `context-manager`, `brainstorming`, `writing-plans`, `commit`, `verify-and-stop`; según haga falta
  `systematic-debugging`, `doubt-driven-development` (antes de instalar Open-Shell), `impeccable` (crítica visual) y
  `research`. Búsqueda en internet: **no existe** skill para Open-Shell/Rainmeter/Windhawk ni skin LCARS para
  Open-Shell; no se instala nada externo.
- **Orden:** menú primero; el audio al paso (los Tune 770NC cuando Alonso los conecte).
- **Sonidos: todos a v3** (Alonso, tras oír los pares). `make_sounds.py` queda con un solo set; se borró el código
  v2 y `--preview`. **`working` va dentro de `boot.wav`** desde los 450 ms (ganancia 0,3), no como sonido aparte.
- **Menú Inicio:** detalle en la spec (`../specs/2026-12-06-fase2-design.md`, sección 2, «Detalle aprobado»).
- **Botón Inicio:** rótulo estático en PNG; se acepta perder el hover.
- **Skin (desviación de la spec):** el arte va **embebido** en `LCARS.skin7` (no por `OPTION_IMAGE` desde el repo) y
  el instalador elevado deja **ese único archivo** escribible por el usuario (`icacls`), para recompilar con
  `build-skin.ps1 -Deploy` sin UAC. Compilación reproducible (`--no-insert-timestamp`). Arte con Pillow reescalado
  con `BOX` (LANCZOS teñía la fila de 1 px que Open-Shell estira).

**Razón:** `working` al abrir el menú sonaría cada vez que se aprieta Win y seguiría 1 s con el menú ya abierto; en
el arranque acompaña el fundido del marco (0–880 ms). Va en el mismo archivo porque el `Play` de Rainmeter corta el
sonido anterior: un segundo `Play` cortaría la cola del chirrido. El botón de Inicio no tiene `TextBlock` (solo
imagen) y Open-Shell roba los mensajes del ratón sobre él (#1676), así que un hover sería intermitente.

**Rechazado:** `working` en `SoundMain`; mantener `--preview` (ya cumplió); el botón propio de Open-Shell para tener
hover (otra ventana en capas, sin probar con la barra de 56 px); UWPSpy para inspeccionar el XAML (binario ajeno
inyectado; basta con el selector doble y una captura).

## 2026-12-06: Sound Keeper instalado (sub-proyecto 1 de la fase 2)

**Decisión:** Sound Keeper **1.3.6** portable en `%USERPROFILE%\.cache\finalistas\soundkeeper\`, instalado con
`tools/install-soundkeeper.ps1` (sha256 del `.7z` y del exe, firma de Evgenij Vrublevskij), autoarranque por acceso
directo en la carpeta Inicio con **`sleepy`** y el modo por defecto (**Fluctuate**, salida `Primary`). Cuenta en el
presupuesto (`medir.ps1`). Se usa `tar.exe` de Windows (el de Git no lee 7z con rutas `C:`).

**Razón:** con el motor de audio en reposo, el Bluetooth se come el inicio del primer sonido corto. En frío y con
Sound Keeper, el JBL Go 3 reprodujo `hover` (22 ms) y `click` (55 ms): Alonso los oyó. Cuesta 2,7 MB privados y
0 % de CPU. Ninguno de los JBL tiene la ecualización de sonoridad encendida (condición 6 de la auditoría).

**Rechazado:** `winget install SoundKeeper` (es otro proyecto, `Deimz.SoundKeeper`); modos `sine`/`pink` mientras
el por defecto alcance; silencio inicial en los `.wav` (ya rechazado). Pendiente: probar con los audífonos Tune 770NC.

## 2026-12-06: Diseño de la fase 2 (brainstorming, sesión 002)

**Decisión** (spec `../specs/2026-12-06-fase2-design.md`):
- **Dos pantallas**: la principal funcional; la 2 ambiental (marco espejado, cronómetro orbital, Okudagrama,
  barrido a pasos), activada solo si hay segundo monitor; **estrellas procedurales de fondo solo en la 2**, negro en
  la principal. Idea de Alonso.
- **Centro de la principal**: bahía con codo interior + **esquema del propio PC** con líneas a los valores; absorbe
  `Telemetry` (el panel derecho queda para el Player y el ambiente).
- **Menú Inicio**: Open-Shell estilo **Windows 7** (dos columnas), banda de 150 px; botón nativo con rótulo «01 ACCESS»;
  menú contextual clásico y Aero Peek. Alt+Tab Win7, para el futuro.
- **Audio**: instalar **Sound Keeper** 1.3.6 y probar modos; **vista previa** de sonidos v3 (TNG) sin tocar los actuales.
- **Orden**: audio → menú → centro → pantalla 2 → notificaciones → Player (espera Rainmeter 5.0 estable; hoy RC2).
- **Alcance**: varios monitores entra; Explorador de archivos, cursores, íconos y voz siguen fuera.

**Razón:** 15 capturas de escritorios LCARS: ninguna deja el centro vacío y 9 lo llenan con material de Paramount;
lo que quita el vacío sin copiar es el marco anidado, y lo mejor es dibujo + datos reales. El esquema del PC da el
efecto del corte de la nave siendo original. Estilo Win7 de Open-Shell admite codo, píldoras y Antonio.

**Rechazado:** pantalla 2 espejo de la principal (duplica sin aprovechar); pantalla 2 con datos (Alonso la quiere
ambiental); mover la telemetría a la 2 (agranda el vacío); cronómetro orbital u Okudagrama en el centro (ambiente
en la pantalla de trabajo); menú clásico de una columna; banda angosta; botón animado de Open-Shell; flyouts de
Win7 y barra de Win10 (chocan con el styler); emblemas o naves (Paramount).

## 2026-12-06: Presupuesto de memoria en memoria privada

**Decisión:** el presupuesto de la capa (Rainmeter + Windhawk + Open-Shell y lo que venga) es **≤ 40 MB de memoria
privada** (`PrivateMemorySize64`, lo que el Administrador de tareas llama «tamaño de confirmación») y < 1 % de CPU
en 60 s de reposo. `tools/medir.ps1` informa las dos memorias y compara con el presupuesto. Alonso pidió que lo
decidiera Claude.

**Razón:** el *working set* de Rainmeter midió 39,7, 50,4, 85,7 y 85,8 MB sin cambios en las skins (cuenta páginas
de DLL de Windows compartidas y crece con lo último que el proceso tocó, p. ej. la pila de audio); la privada se
mantuvo en 13,8–14,5 MB. 40 MB deja margen para Open-Shell y la pantalla 2 y obliga a partir las skins grandes
(una skin de 1920×1024 son ~8 MB).

**Rechazado:** subir el tope de *working set* (seguiría midiendo ruido); recortar el proceso `windhawk.exe
-tray-only` (lo relanza el servicio; ahorra ~2 MB privados).

## 2026-12-06: Sesión 002, arranque y cierre de la fase 1

**Decisión:**
- **Skills de la sesión:** `context-manager`, `brainstorming`, `writing-plans`, `commit`, `systematic-debugging`
  (fijas) más `verify-and-stop`, `research`, `doubt-driven-development` e `impeccable` (crítica visual).
  La skill externa `windhawk-theming` (miketolhurst/windows-11-themes-and-wallpapers) **no se instala**: sin licencia,
  0★, su MCP escribe en HKLM y mata el Explorador, y duplica `install-mods.ps1`. Queda como referencia de selectores
  del centro de notificaciones.
- **Sonidos sin cambios**: se probó anteponer 300 ms de silencio (`PAD_MS`) y se **revirtió**: el hover sonaba
  tarde. La pérdida del inicio pasa solo con el motor de audio en reposo y salida Bluetooth.
- **Lanzadores**: rutas entre comillas con las comillas **dobladas** (`""ruta""`), porque Rainmeter quita un par;
  Discord se lanza con `%LOCALAPPDATA%\Discord\Discord.exe`, como su acceso directo actual.
- **Alcance**: la **segunda pantalla** entra en la fase 2 (la spec la dejaba fuera de alcance; Alonso la pidió).
  También el fondo y el menú «estilo Windows 7». Alonso pide que Claude trabaje y pruebe solo, sin consultarle salvo
  avisos UAC; permite agentes Fable y Opus.

**Razón:** Alonso confirmó que antes de la sesión hover y clic sonaban bien por sus audífonos Bluetooth; las pruebas
que fallaban corrían en procesos nuevos con el motor de audio detenido. Rainmeter documenta que quita las comillas
de los extremos de un valor (docs de RunCommand; foro, jsmorley).

**Rechazado:** silencio inicial en los `.wav` (latencia audible); alargar los sonidos (cambia la estética);
seguir preguntando «¿lo oíste?» (lento y con conclusiones falsas).

## 2026-12-06: Decisiones de implementación (sesión 001)

**Decisión:**
- **GPU por `nvidia-smi`** (una llamada cada 10 s: temperatura, uso, VRAM), sin el plugin `UsageMonitor`.
- **Marco partido** en dos skins estáticas: `Frame` (1920×260) y `Column` (150 px de ancho).
- **Mods de Windhawk instalados sin su ventana** (`windhawk/install-mods.ps1`): DLL precompiladas de
  `mods.windhawk.net` verificadas por sha256 contra la auditoría, más registro y ajustes como los escribe la UI.
- **Barra de 56 px** (`taskbar-icon-size`: alto 56, íconos 26, botón 52) y bloque naranja de 150 px bajo Inicio
  (gradiente en `BackgroundFill`) alineado con la columna del marco.
- **Fundido de arranque con pasos fijos** (T1..T8), sin variables.
- **Fuente y sonidos dentro de `rainmeter/LCARS/@Resources`** (una sola copia; Rainmeter carga la fuente sola).
- Wallpaper Engine **se queda instalado** (no corre); el mod viejo `taskbar-volume-control` **se quitó**.
- README y código del repo en **inglés**; `context/` en español.

**Razón:** `UsageMonitor` consulta PDH y Windows carga el proveedor de contadores de .NET, que mete el CLR
entero (~50 MB) en Rainmeter. Un marco de pantalla completa era un bitmap de ~8 MB redibujado entero. Instalar
por script evita depender de clics en la UI (que corre como admin) y deja la instalación reproducible.
ActionTimer no relee variables mientras corre una lista: el fundido con variable dejó todas las skins invisibles.

**Rechazado:** compilar los mods en local a mano (exige el compilador de Windhawk con PCH y bibliotecas: frágil);
HWiNFO para la temperatura (otro residente); matar el proceso `windhawk.exe -tray-only` en cada inicio (parche con
su propio costo: el servicio lo lanza siempre, `service.cpp:262`).

## 2026-12-05: Pila y contenido (brainstorming, rondas 3–4)

**Decisión:**
- Pila: **Windhawk + Rainmeter + Open-Shell**. Alonso prefiere fidelidad LCARS en el menú Inicio a tener un programa menos.
  Open-Shell lleva una **skin LCARS propia** (`.skin7`).
- Marco: lanzadores, telemetría, reproductor, fecha estelar + reloj. **Todo arranca solo al iniciar sesión.**
- Animación: **por evento + ambiente sutil** (bloques de datos que cambian cada pocos segundos).
- Cabecera: **USS ENTERPRISE NCC-1701-D**.
- Fecha estelar: **era TNG desplazada** (año actual + 338 → 2364 = 41000; avanza 1000 por año).
- GPU: uso + VRAM (contadores de Windows) + **temperatura vía `nvidia-smi` cada ~10 s**.
- Repo público: **`RicketyMajor/lcars-desktop`**.
- Lanzadores: Chrome, Discord, Explorador, Terminal, Obsidian, Herdr, Claude Desktop, VS Code, Bloc de notas.

**Razón:** "lo más Star Trek posible"; el costo de Open-Shell (~10 MB, un proceso) es aceptable.

**Rechazado:** solo Windhawk + Rainmeter (menú de Win11 restyled, menos fiel); lanzador Rainmeter como menú Inicio;
fecha estelar Kelvin o trekguide; HWiNFO para la temperatura (otro programa residente).

## 2026-12-05: Visión (brainstorming, rondas 1–2)

**Decisión:**
- Inmersión: **marco LCARS** (Rainmeter): cabecera arriba + columna lateral con lanzadores y telemetría; la barra de tareas restyled cierra el marco abajo.
- Era: **TNG clásico** (naranja, durazno, lila, azul pálido sobre negro).
- Textos: **inglés in-universe** (OPS, ENGINEERING, STARDATE…).
- Wallpaper Engine: **se desinstala**; fondo estático nativo.
- Barra de tareas: íconos **a la izquierda** (hoy centrados en StartAllBack).
- Sonidos: clics en el marco, eventos de Windows, inicio de sesión y *hover* (desactivable). **Sintetizados propios**, originales, versionados en el repo público.

**Razón:** máxima estética Star Trek con consumo mínimo; los audios de la serie son de Paramount y no pueden ir a un repo público.

**Rechazado:** piel ligera (poco inmersiva); consola de puente a pantalla completa (más RAM y trabajo); mantener Wallpaper Engine (RAM/GPU constante); clips de la serie.

## 2026-12-05: Documentar con context-manager y publicar vía commit-queue

**Decisión:** el contexto vive en `context/`; los commits de este proyecto no van directo a GitHub sino a una
rama de `RicketyMajor/commit-queue`, que los publica de a 1–3 por día durante el viaje (hasta 2027-01-16).

**Razón:** Alonso viaja del 2026-12-06 a ~2027-01-16; mantiene el ritmo de commits sin estar.

**Rechazado:** push directo a `origin` (rompe la cola, que se ubica por árbol).
