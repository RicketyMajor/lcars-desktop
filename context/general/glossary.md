# Glosario

- **LCARS**: *Library Computer Access/Retrieval System*, la interfaz de las computadoras de la Flota Estelar en
  TNG/DS9/VOY/Picard/Lower Decks. Diseño de Michael Okuda: bloques de color redondeados ("codos", *elbows*),
  fondo negro, tipografía condensada en mayúsculas, paleta naranja/durazno/lila/azul.
- **Codo (elbow)**: pieza en L con esquina redondeada que enmarca los paneles LCARS.
- **Stardate (fecha estelar)**: fecha ficticia; no hay fórmula canónica única, se elige una convención.
- **Windhawk**: plataforma de mods que inyecta código en procesos de Windows (aquí `explorer.exe`).
- **Mod (Windhawk)**: archivo `.wh.cpp` compilado por Windhawk; sus ajustes viven en el registro/INI de Windhawk.
- **Styler**: mods de Windhawk que cambian propiedades XAML de la barra, el menú Inicio, etc. Un *tema* es una lista de estilos.
- **Skin (Rainmeter)**: carpeta con `.ini` + recursos que dibuja widgets en el escritorio.
- **Skin (Open-Shell)**: archivo `.skin7` (DLL de recursos) con bitmaps y un descriptor de texto.
- **commit-queue**: repo privado de Alonso que publica commits retenidos de a 1–3 por día.
- **Okudagram**: jerga de producción para los paneles LCARS (por Michael Okuda).
- **Layout (Rainmeter)**: un `Rainmeter.ini` guardado con las skins activas y sus posiciones; `!LoadLayout LCARS`
  lo aplica. El nuestro también lleva `DisableVersionCheck=1` y `DisableAutoUpdate=1`.
- **Junction**: enlace de carpeta de Windows; `Documentos\Rainmeter\Skins\LCARS` apunta al repo.
- **ActionTimer**: plugin de Rainmeter que ejecuta listas de acciones con esperas (lo usa el fundido de arranque).
- **SMTC**: *System Media Transport Controls*, la sesión de medios de Windows (lo que suena y sus controles).
- **UAC**: el aviso de elevación de Windows; aparece en un escritorio seguro que ningún programa puede pulsar.
- **Working set vs memoria privada**: el *working set* incluye páginas de DLL compartidas con otros procesos; la
  privada es la que el proceso usa solo para sí.
- **commit-queue**: ver arriba; la rama de este proyecto es `lcars` y el remoto local se llama `queue`.
- **audiodg**: el proceso del motor de audio de Windows; arranca con el primer sonido y se detiene en reposo.
- **A2DP**: el perfil Bluetooth de audio estéreo; al despertar el enlace se pierden los primeros cientos de ms.
- **Sound Keeper**: programa portable que mantiene despierta la salida de audio con un flujo inaudible (modos
  Fluctuate, Sine, ruido; `sleepy` lo duerme con la sesión bloqueada o la pantalla apagada).
- **`@N` (Rainmeter)**: sufijo de `WindowX`/`WindowY` que posiciona una skin en el monitor N (`0@2`); si ese
  monitor falta, la skin cae sobre el principal.
- **Guarda de monitor**: medida `SysInfo` `NUM_MONITORS` que activa o desactiva el grupo de skins de la pantalla 2.
- **Bahía (bay)**: zona del centro enmarcada por un codo interior, con título; quita el vacío sin dibujos ajenos.
  La nuestra es un corchete (skin `Bay`: columna con dos codos) y la llena la skin `Core`.
- **Placa (board)**: el esquema del PC visto de arriba dentro de la bahía: cinco componentes con contorno y pestaña,
  unidos por el bus OPTICAL DATA NETWORK.
- **Pista (trace)**: la línea de cada componente al bus; tenue en reposo, celeste con actividad real, roja en alerta.
- **Medida de pasos (`…Step`)**: `Calc` que redondea un valor a decenas para que las barras de 10 segmentos avancen
  de a uno. El sufijo evita choques: Rainmeter no distingue mayúsculas en los nombres de sección (`mTemps` = `mTempS`).
- **`mDump`**: medida deshabilitada de `Core`; `tools/test-core.ps1` la habilita un par de segundos para que escriba
  los valores vivos en `%APPDATA%\Rainmeter\lcars-core-dump.ini` (gancho de prueba).
- **`FadeDuration`**: ajuste por skin del `Rainmeter.ini`: el fundido propio de Rainmeter al mostrar una skin. Va en 0
  porque las skins hacen su fundido a pasos (`Boot.inc`).
- **Okudagrama**: panel seudocientífico de la serie (cifras, barras, curvas) sin datos reales.
- **Cronómetro orbital**: reloj en forma de sistema estelar (cada órbita marca hora, minuto o día).
- **`.skin7`**: skin de Open-Shell para el estilo Windows 7 (dos columnas); DLL de recursos compilado con `windres` + `gcc`.
- **`!ZPos`**: bang de Rainmeter que cambia la posición Z de una skin (2 = siempre encima; −2 = en el escritorio); se guarda.
- **Cortes (9-slice)**: un fondo de skin se divide en 3×3 (o 6×3 en dos columnas); las esquinas no se estiran y las
  filas/columnas de 1 px sí. El arte de `tools/make_menu_art.py` se dibuja con esos cortes.
- **Emblema (Open-Shell)**: imagen fija que la skin pinta sobre el fondo, alineada a un borde (el título LIBRARY COMPUTER).
- **`StartMenuL10N.ini`**: textos del menú por idioma en `Program Files\Open-Shell`; de ahí sale el rótulo del botón de apagado.
- **Aero Peek**: al dejar el mouse en la esquina «Mostrar escritorio», las ventanas se ocultan y se ve el escritorio.
- **Menú contextual clásico**: el clic derecho completo de Windows 10, sin el «Mostrar más opciones» de Windows 11.
- **SearchHost**: proceso dueño de la ventana del menú Inicio nativo en Windows 11 25H2.
