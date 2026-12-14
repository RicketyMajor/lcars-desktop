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
