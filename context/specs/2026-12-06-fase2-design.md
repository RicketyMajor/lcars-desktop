# Spec: fase 2 de lcars-desktop (diseño)

> Estado: **aprobado** por Alonso el 2026-12-06 (brainstorming, sesión 002) · Dueño: Alonso
> Avance (sesión 004, 2026-12-06): **sub-proyectos 1 (audio), 2 (menú Inicio) y 3 (centro) hechos y verificados**;
> 4–6 pendientes; el 6 espera Rainmeter 5.0 estable. Evidencia: `../handoff/handoff-004-centro.md`. Cambios al 3 tras
> la crítica visual y el pedido de Alonso (`Ambient` llena el panel derecho): `../decisions/log.md`.
> Reemplaza a `fase-2-borrador.md` (queda como historia). Base: `2026-12-05-lcars-desktop-design.md` (fase 1).
> Investigación: `../sources/investigacion-{pantalla2-fondo,centro-y-pantalla2,openshell-win7}.md`,
> `../sources/auditoria-soundkeeper.md`, `../sources/sonidos-star-trek.md`. Decisiones: `../decisions/log.md`.

## Qué y por qué

Completar la capa LCARS con lo que pidió Alonso al ver la fase 1: un menú Inicio «más Windows 7» con piel LCARS,
algo en el **centro vacío** de la pantalla principal, una **segunda pantalla** con diseño propio y sonidos que no
se pierdan por Bluetooth. Se mantienen las reglas de la fase 1: consumo mínimo, todo versionado y publicable, nada
de Paramount.

## Reglas transversales (valen para cada sub-proyecto)

- **Presupuesto**: toda la capa (Rainmeter, Windhawk, Open-Shell, Sound Keeper) ≤ **40 MB de memoria privada** y
  < **1 % de CPU** en 60 s de reposo, medido con `tools/medir.ps1` al cerrar cada sub-proyecto.
- **Publicable**: nada de emblemas, naves, cortes, audio ni fuentes de Paramount. Textos propios en inglés de la nave.
- **Terceros**: cada pieza nueva se audita con `~/.claude/recetas/auditar-terceros.md` y se fija a una versión con
  sha256. Ya auditados: Open-Shell 4.4.198, `windows-11-notification-center-styler` 1.8, Sound Keeper 1.3.6.
- **Prueba automática**: cada sub-proyecto deja un chequeo ejecutable (como `tools/test-launchers.ps1`) y se
  cierra con `verify-and-stop` contra sus criterios.
- **Animación**: lo que cambia va a pasos (≥ 1 s); nada fluido. Las skins grandes se parten (≈ ancho × alto × 4 B).
- **Alonso** interviene solo en los UAC (Open-Shell, la skin en `Program Files`, mods de Windhawk) y en lo estético.

## Sub-proyectos, en orden

Cada uno tiene su plan propio (`writing-plans`) y su verificación. El orden lo eligió Alonso («menú primero»).

### 1. Audio
- **Sound Keeper 1.3.6** portable en `%USERPROFILE%\.cache\finalistas\soundkeeper\`, con el comando de la
  auditoría (dos sha256 y firma), sin UAC. Autoarranque: acceso directo en la carpeta Inicio con `sleepy`. Modo
  `Primary`. Escalera de modos hasta que el primer sonido tras ≥ 2 min de silencio se oiga en los dos JBL:
  `Fluctuate` (por defecto) → `sine -f 5 -a 1` → `pink -a 0.1`. Se suma a la lista de `medir.ps1`.
- **Vista previa de sonidos v3**: `tools/make_sounds.py --preview <carpeta>` genera la versión con las cinco
  propuestas de `sonidos-star-trek.md` (cola sin clic final, timbre «par» 11/12, tono fijo y quintas, `working`)
  en una carpeta fuera de lo que usa Rainmeter. Los sonidos actuales no cambian hasta que Alonso elija.
- **Criterios**: Sound Keeper corre al iniciar sesión, verificado por hash y firma; el primer sonido tras silencio se
  oye (lo confirma Alonso una vez por dispositivo); la vista previa existe y `--selftest` pasa; presupuesto ok.

### 2. Menú Inicio estilo Windows 7
- **Open-Shell 4.4.198** (`ADDLOCAL=StartMenu`, `winget pin`, `Update=0` en HKLM, `CustomTaskbar=0`).
- **Skin `LCARS.skin7`** (`openshell/skin/`): estilo Win7 de dos columnas, banda neon-carrot de **150 px** con codo
  arriba a la izquierda (alineada con el bloque de la barra y la columna del marco), barra superior, opacidad
  `solid` sobre negro, píldoras con alfa (un color por columna), Antonio (SemiBold), etiquetas LCARS en la columna 2
  (`MenuItems7`). Se compila **una vez** con `windres` + `gcc -shared -nostdlib -s -Wl,--entry=0` y lee imágenes y
  colores del repo con `OPTION_IMAGE`/`OPTION_COLOR`. Arte generado por script (original).
- **Ajustes** en `openshell/settings.xml` **completo** (`-xml` resetea lo que falte): `MenuStyle=Win7`, skin LCARS,
  `WinKey`/`MouseClick=ClassicMenu`, `ShiftWin`/`ShiftClick=WindowsMenu`, `EnableStartButton=0`, `MenuShadow=0`,
  sonidos de la suite en `SoundMain`/`SoundCommand`.
- **Botón Inicio**: el nativo estilizado por Windhawk, sin logo y con el rótulo **«01 ACCESS»** en Antonio (regla
  nueva en `windhawk/taskbar-styler.json`; selector XAML a confirmar).
- **Más Windows 7**: menú contextual clásico (clave `HKCU\Software\Classes\CLSID\{86ca1aa0-34aa-4e8b-a509-50c905bae2a2}\InprocServer32`
  vacía, en `install.ps1`, reversible) y **Aero Peek** (mod `taskbar-show-desktop-button-aero-peek`, a auditar y
  fijar, en `install-mods.ps1`).
- **Criterios**: la tecla Win y el clic en todo el bloque naranja abren el menú LCARS; Shift+Win abre el nativo; la
  búsqueda encuentra apps y archivos; se ve Antonio; el rótulo reemplaza al logo; clic derecho clásico en el
  escritorio; Aero Peek funciona; convive con el Taskbar Styler (hover incluido o desviación anotada); presupuesto ok.
- **Detalle aprobado (brainstorming, sesión 003, 2026-12-06)**:
  - **Banda** de 150 px en **bloques de color numerados** (como la columna de lanzadores), codo arriba a la izquierda
    (R 40 / Ri 20) y barra superior con el título **LIBRARY COMPUTER**.
  - **Columna 1**: fijados + más usados (como Win7); sin fijados de entrada. Texto `#FF9900`, píldora **dorada**
    `#FFCC66` con texto negro.
  - **Columna 2** (todas las entradas, rótulo de nave + número), texto `#9999FF`, píldora **lila** `#CC99CC`:
    CREW QUARTERS 10 (carpeta personal), PERSONAL LOGS 11 (Documentos), INCOMING DATA 12 (Descargas), VISUAL
    RECORDS 13 (Imágenes), AUDIO ARCHIVE 14 (Música), HOLO RECORDS 15 (Vídeos), MAIN COMPUTER 20 (Este equipo),
    ENGINEERING 30 (Configuración), SYSTEMS CONTROL 31 (Panel de control), RECENT ENTRIES 40 (Recientes), DIRECT
    COMMAND 41 (Ejecutar). Abajo, **POWER DOWN** partido (vía `Menu.Shutdown` en `StartMenuL10N.ini`; si no se
    puede, queda el rótulo de Windows).
  - Búsqueda **ENTER QUERY** (`SearchHintText`). Sin foto de usuario, sin sombra, sin animación (`MainMenuAnimation`
    None: regla «nada fluido»).
  - Sonidos: abrir `click`, submenú `hover`, ejecutar `confirm`.
  - **Botón**: logo colapsado y PNG estático «01 ACCESS» (Antonio) en el `TaskListButtonPanel`; sin hover (Open-Shell
    roba los mensajes del ratón: Open-Shell #1676). Las reglas de Inicio van **al final** de `controlStyles` (gana la
    última regla, `styler:17095`) y se corrige el `Background@PointerOver` sin grupo, que nunca se aplicó.
    Investigación: `../sources/investigacion-boton-inicio.md`.
  - **Aero Peek** 1.0.2 (`../sources/auditoria-aero-peek.md`, condicional): `hoverDelay=500` explícito y Peek
    activado en Windows (`EnableAeroPeek=1`).
  - **Armado**: arte por `tools/make_menu_art.py` (Pillow, ya instalado, y la Antonio del repo; PNG versionados);
    skin compilada una vez que lee el arte del repo (`OPTION_IMAGE`); `openshell/settings.xml` completo. Lo que pide
    administrador va en **un solo UAC** (Open-Shell, `Update=0`, pin, skin, `StartMenuL10N.ini`, mods de Windhawk).
  - **Prueba**: `tools/test-menu.ps1` (Win, clic en el bloque, Shift+Win nativo, búsqueda) + captura con crítica
    visual + `medir.ps1`.

### 3. Centro de la pantalla principal
- **`Bay`** (estática, `Update=-1`): un codo interior abre una bahía con título propio («MAIN COMPUTER · ACCESS
  4471») y bloques numerados.
- **`Core`** (cada 1 s): esquema original del propio PC dentro de la bahía: bloques CPU, GPU (uso, VRAM, °C),
  memoria, discos y red, unidos por líneas a un nodo central. **Absorbe la telemetría**: las medidas de `Telemetry`
  (incluido `nvidia-smi` cada 10 s) pasan a `Core` y `Telemetry` se retira. El panel derecho queda para `Ambient`
  y el futuro Player.
- **Criterios**: el centro deja de estar vacío; los valores coinciden con los de hoy (CPU, RAM, disco, red, GPU);
  no hay medidas duplicadas; skins partidas; presupuesto ok.
- **Detalle aprobado (brainstorming, sesión 004, 2026-12-06)**:
  - **Bahía en corchete** (x 190–1480, y 180–1000): columna de ~90 px a la izquierda con **dos codos** (arriba y
    abajo; R 30 / Ri 15, barras de ~20 px), bloques numerados en la columna (`01-0472`…), abierta a la derecha.
    Barra superior en segmentos que termina en el título **MAIN COMPUTER · ACCESS 4471** (Antonio, a la derecha).
    Barra inferior con dos píldoras de datos reales: **UPTIME** `13:04:22` (medida `Uptime`, días si los hay) y
    **LINK ONLINE / OFFLINE** (`SysInfo INTERNET_CONNECTIVITY`; OFFLINE en rojo). Contar procesos se descartó: no
    hay medida nativa y las salidas (PDH → CLR, o `tasklist` periódico) rompen el presupuesto.
  - **Esquema tipo placa** (disposición física, vista de arriba), en **contorno fino + pestaña LCARS de color** con
    el nombre en negro. Pestañas con nombre de la nave y el hardware real en chico debajo:
    PRIMARY PROCESSOR (durazno; `I5-12400 · 12 THREADS`), MEMORY BANKS (lila; `DIMM 1-2 · 16 GB`, con los dos
    módulos dibujados), VISUAL PROCESSOR (dorado; `RTX 3060 · 12 GB`), DATA STORAGE (`Bell`), COMM LINK
    (`Hopbush`; `ETHERNET · 1 GBPS`). Arriba CPU y memoria; en medio el bus **OPTICAL DATA NETWORK**; abajo GPU,
    discos y red. El bus reemplaza al «nodo central» de arriba (desviación aceptada: lo pide la placa).
  - **Valores en barras segmentadas** (10 segmentos, a pasos), encendidos en celeste sobre el riel oscuro, cifra a
    la derecha. **CPU**: 12 columnas verticales (una por hilo, `Processor=1..12`) más el total. **Memoria**: barra
    + `usado/16 GB`. **GPU**: LOAD, VRAM y TEMP. **Discos**: C, D y la unidad de **Google Drive buscada por su
    etiqueta** entre G: y H: (la letra cambia); un disco ausente dice OFFLINE. **Red**: historial de 60 s (entrada
    y salida, un paso por segundo) + cifras.
  - **Pistas** de cada componente al bus: tenues en reposo, **encendidas con actividad real** (CPU ≥ 20 %, GPU ≥
    20 %, memoria ≥ 75 %, red ≥ 100 KB/s). Los discos no tienen medida de actividad sin PDH: su pista solo cambia en
    alerta.
  - **Alertas** con histéresis: CPU o memoria > 90 % (apaga < 85 %), disco > 90 % lleno, GPU > 85 °C (apaga
    < 80). Segmentos en rojo, la pestaña **parpadea a pasos de 1 s** y `alert.wav` **suena una vez por cruce**
    (también al arrancar si ya está sobre el umbral).
  - **Clic** en las pestañas (sonido de clic y hover como los lanzadores): PROCESSOR, MEMORY y VISUAL → Administrador
    de tareas; DATA STORAGE → Este equipo; COMM LINK → Conexiones de red. Solo las pestañas reciben el clic; el
    resto de la bahía deja pasar el clic al escritorio.
  - **Panel derecho**: el `Ambient` sube a donde estaba la telemetría (y 176) con una pestaña **DATA STREAM 03**;
    abajo queda libre para el Player.
  - **Arquitectura**: dos skins nuevas. **`Bay`** estática (`Update=-1`: columna, codos y bloques numerados; ventana
    angosta) y **`Core`** (`Update=1000`: placa, barras de la bahía, título y **todas** las medidas). `Telemetry` se
    borra del repo y del layout. `nvidia-smi` sigue cada 10 s, discos cada 60 s. Estimado +4 MB privados.
    Rechazado: una skin por componente (menos memoria, pero pistas y alertas exigen órdenes entre skins) y la placa
    como PNG generado (misma memoria, más pasos por ajuste).
  - **Prueba**: `tools/test-core.ps1` (skins activas y `Telemetry` fuera, sin medidas duplicadas, valores contra
    Windows y `nvidia-smi`, alertas forzadas bajando los umbrales, clic en una pestaña) + captura con crítica visual
    (`impeccable`) + `medir.ps1`.

### 4. Pantalla 2 ambiental
- Grupo **`LCARS\Aux`** posicionado con `@2` en el layout: marco **espejado** (columna a la derecha, pegada a la
  principal), **cronómetro orbital** (órbitas que marcan hora, minuto y día; cada 60 s), **Okudagrama** generado
  (cifras, barras, curva; cada pocos segundos) y **barrido de sensores** (anillo de segmentos, a pasos de 1–5 s).
  Sin datos que vigilar.
- **Guarda** en `Header` (ya actualiza cada 1 s): `SysInfo` `NUM_MONITORS` cada 5 s; con > 1 activa el grupo, con
  1 lo desactiva (`!ActivateConfig` / `!DeactivateConfig`: desactivado no gasta).
- **Fondo**: `tools/make_starfield.py` (solo stdlib, semilla fija) genera un PNG de estrellas tenues; `install.ps1`
  lo pone **solo** en la pantalla 2 con `IDesktopWallpaper`; la principal queda negra. Si falla, queda el negro.
- **Criterios**: con dos monitores, la pantalla 2 muestra el grupo y las estrellas; con uno, el grupo no está
  cargado y nada cae sobre la principal; presupuesto ok.
- **Presupuesto (nota de la sesión 004):** la capa quedó en **34,4 de 40 MB** privados (0,14 % de CPU) y esta
  pantalla se estimó en +3–6 MB: el diseño fino debe decir de dónde sale la memoria (p. ej. menos filas del
  `Ambient`, una ventana de `Core` más chica, piezas estáticas o partidas en ventanas angostas como `Bay`).
- **Detalle aprobado (brainstorming, sesión 005, 2026-12-09)** — reemplaza lo de arriba donde choque:
  - **Título STELLAR CARTOGRAPHY** (sala de la Enterprise-D en TNG; *Astrometrics* es de Voyager), subtítulo
    `NCC-1701-D · SCIENCE`, codo con `LCARS 48` y bloques `48-xxxx`.
  - **Composición A** (maqueta elegida entre tres): marco espejado (columna de 150 px a la **derecha**, pegada a la
    principal, mismos codos, barras y medidas que `Frame`), cronómetro orbital **al centro** (protagonista, radio
    ~360), Okudagrama a la izquierda, barrido de sensores a la derecha.
  - **Arquitectura: el marco va en el fondo de pantalla.** `tools/make_stellar.py` (Pillow + Antonio, semilla fija;
    reemplaza a `make_starfield.py`) genera un PNG de 1920×1080 con todo lo estático: estrellas tenues, **rejilla**
    lila muy oscura (un poco visible), marco, títulos, órbitas con marcas y rótulos (HOUR, MINUTE, DAY), sol, anillo
    apagado del barrido y el Okudagrama (cifras, barras, curva). `install.ps1` lo pone **solo** en el monitor no
    principal con `IDesktopWallpaper` (por ruta de dispositivo); la principal queda negra.
  - **Rainmeter dibuja solo lo que se mueve, en ventanas diminutas que se desplazan** (menos memoria de sistema,
    menos área que redibujar y componer; la memoria **privada** no cuenta el mapa de bits de la ventana: ver
    `../decisions/log.md`, sonda del 2026-12-09): grupo `Stellar` con `LCARS\Stellar\{Clock,Hour,Minute,Day,Sweep,Scan}`
    (no `Aux`: es nombre reservado de Windows). `Clock`: píldora con hora y fecha (`1527 · 09 DEC`); cada minuto
    mueve los tres cuerpos con `!Move`. `Hour`/`Minute`/`Day`: cuerpos estáticos (`Update=-1`) en sus órbitas (hora
    sobre 24, minuto sobre 60, día del mes sobre 31). `Sweep`: segmento encendido + dos de estela, **avanza cada 2 s**
    (36 segmentos, vuelta en 72 s). `Scan`: una fila resaltada del Okudagrama baja cada 3 s con cifras nuevas.
  - **Una sola fuente de geometría**: `@Resources/Stellar.inc` (centros, radios, filas), leída por el script y las
    skins.
  - **Guarda** en `Header` (`NUM_MONITORS` cada 5 s) activa o desactiva el grupo. Sin segundo monitor no carga nada
    y el fondo no se ve.
  - **Presupuesto**: base medida de una skin diminuta 0,04 MB privados → estimado **+0,3 MB** para las seis.
  - **Prueba** `tools/test-stellar.ps1`: skins activas y dentro de la pantalla 2, cuerpos en el ángulo de la hora real,
    barrido que avanza, fondo solo en la 2, guarda; `medir.ps1`; captura de la pantalla 2 y crítica con `impeccable`.
  - **Para después**: órbita de segundos (redibujo cada 1 s) y fecha estelar en la píldora.

### 5. Notificaciones LCARS
- Mod `windows-11-notification-center-styler` **1.8** (sha256 en `../sources/auditoria-windhawk.md`) en
  `install-mods.ps1`, con un JSON de tema propio (colores y Antonio; sin `theme` incluido, que manda estadísticas).
- **Criterios**: el centro de notificaciones y el calendario se ven LCARS; presupuesto ok.

### 6. Player (cuando salga Rainmeter 5.0 estable)
- Hoy 5.0 está en RC2 (2026-11-16; sigue así el 2026-12-09: hay tags `v5.0.0.5369`/`5371` sin release). Al salir: auditar, subir de versión a mano (la autoactualización está apagada),
  y usar `NowPlaying` con la sesión de medios de Windows en el panel derecho: título y artista en Antonio,
  reproducir/pausa/siguiente con sonido, sin costo en reposo. Va en la mitad de abajo del panel derecho: bajar `Rows`
  del `Ambient` (`rainmeter/LCARS/Ambient/Ambient.ini`) para hacerle lugar.

## Alcance

- **Entra** (cambio respecto de la fase 1): **varios monitores**, en la forma de la pantalla 2 ambiental.
- **Sigue fuera**: reemplazar `explorer.exe`; estilizar el Explorador de archivos; cursores e íconos; voz.
- **Para el futuro**: Alt+Tab estilo Windows 7 (`win-7-8-alt-tab-recreation`, corre en su propio proceso: auditar y
  medir antes); el resto del pulido del borrador (barrido de arranque, independencia de resolución, GIF del
  arranque para el README). De la sesión 004: hover visual en las pestañas de la placa (choca con el color de alerta:
  hace falta otro indicador); pestañas en una skin propia si se quiere que el resto de la placa deje pasar el clic al
  escritorio (hoy `Core` tiene `ClickThrough=0`); investigar el crecimiento de memoria de `explorer.exe`.

## Riesgos

1. El clic en Inicio depende de que Explorer mantenga la ventana oculta `Start` en 150 px (hoy calza). Salidas: el
   botón propio de Open-Shell o bloquear `StartMenuExperienceHost`.
2. Open-Shell (IAT y *hooks* de mensajes) y Windhawk (*hooks* inline) en el mismo `explorer.exe`, sin probar juntos.
3. La tecla Win depende de un ordinal no documentado de `user32`; frágil ante actualizaciones de Windows.
4. Si Windows renumera los monitores, `@2` apunta al otro; si el principal cambia, todo se invierte.
5. Sound Keeper mantiene el enlace Bluetooth despierto: algo más de batería en los JBL.
6. Antonio dentro de `explorer.exe` (instalada por usuario) sin probar; salida: instalarla para todo el equipo.
