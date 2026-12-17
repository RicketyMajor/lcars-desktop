# Investigación: menú Open-Shell en estilo Windows 7 con skin LCARS

Fecha: 2026-12-06. Solo lectura: no se instaló nada ni se tocó el registro. Lo único que se ejecutó fue un DLL de
prueba propio, compilado en el scratchpad, y tres consultas de lectura (fuentes GDI, ventanas de la barra).
Pedido de partida: «quiero que hagas más bonita la interfaz de Windows (ojalá volver al Windows 7)». Se lee como el
menú de Open-Shell 4.4.198 en estilo **Windows 7 (dos columnas)** con skin LCARS, en vez del clásico de una columna.

Marcas: **[doc]** documentación del repo · **[código]** leído en el código · **[medido]** comprobado hoy en este PC ·
**[estimado]** deducción mía, sin probar.
Citas: `Src/…:N` = `https://github.com/Open-Shell/Open-Shell-Menu/blob/v4.4.198/Src/…#LN` (commit `b2070640`).
Rutas cortas: los `.cpp` sin carpeta (`SkinManager`, `MenuContainer`, `MenuPaint`, `SettingsUI`, `StartMenuDLL`,
`StartButton`, `CustomMenu`, `SearchManager`) están en `Src/StartMenu/StartMenuDLL/`. `Lib/…` está en `Src/Lib/`,
`Skins/…` en `Src/Skins/`, los `.html` en `Src/Localization/English/` y `StartMenu.cpp` en `Src/StartMenu/`.
Los mods de Windhawk se citan como `<id>` = `ramensoftware/windhawk-mods/blob/main/mods/<id>.wh.cpp`, leídos hoy en
`main`: son versiones del día, sin fijar ni auditar.

## 0. Lo esencial

- **El estilo Win7 sirve y encaja con LCARS.** El fondo es una imagen de 6×3 cortes, así que el codo, la banda
  lateral y la barra superior caben en las esquinas sin estirar. Las selecciones pueden ser píldoras (BMP o PNG de
  32 bits con alfa), y Antonio se puede usar porque GDI lo ve.
- **Dos correcciones al borrador.** (1) `fullalpha` y `fullglass` **sí** funcionan en `.skin7`: el tutorial está
  desactualizado, el código los acepta y la skin incluida Midnight7 usa `fullglass`. Igual no hacen falta para LCARS.
  (2) Sobre los huecos interiores: la región de la ventana se arma fila por fila (del primer al último píxel no
  transparente), así que no puede tener huecos. Con el escritorio negro, basta con pintarlos negros.
- **Compilar funciona en este PC [medido].** Strawberry trae `windres` 2.40 y `gcc` 13.1. Se compiló un `.skin7` de
  prueba que carga como datos y del que salen sus recursos (`SKIN`, `BITMAP`, `IMAGE`). El flag `--no-entry` falla:
  hay que usar `-Wl,--entry=0`.
- **Se puede iterar sin volver a compilar.** Hay dos caminos: la skin «Custom» (`1.txt` + bitmaps sueltos) o una
  skin compilada una vez con `OPTION_IMAGE`, `OPTION_COLOR` y `OPTION_STRING`, cuyas imágenes y colores se leen de
  rutas del repo.
- **Botón Inicio: conviene el nativo, estilizado por el styler.** Open-Shell detecta el clic con el rectángulo de la
  ventana oculta `Start` de la barra, y en este PC esa ventana ya mide **150 px** (L=0, R=150), igual que el bloque
  naranja [medido]. El botón propio de Open-Shell queda como pulido opcional (animado, con sonido al pasar el ratón).
- **«Más Windows 7» compatible con la barra LCARS**: el menú contextual clásico y Aero Peek valen la pena. Los mods
  que devuelven los flyouts de bandeja de Win7 (reloj, red, sonido, Centro de actividades) piden la barra de
  Windows 10 y chocan con el styler.

## 1. Formato de skin del estilo Windows 7 (`.skin7`)

### 1.1 Qué es
- Es un DLL de solo recursos. El único recurso obligatorio es el de tipo `SKIN` con ID=1 (el texto descriptor). Los
  bitmaps van como `BITMAP` (BMP) o `IMAGE` (PNG/JPG) y se buscan primero en `BITMAP` (`SkinTutorial.html:66`, `:95`) [doc].
  Open-Shell lo carga como datos (`LoadLibraryEx` con `LOAD_LIBRARY_AS_DATAFILE|AS_IMAGE_RESOURCE`) y lo libera
  enseguida, así que el archivo no queda bloqueado (`SkinManager.cpp:3137`, `:3153`) [código].
- La codificación del texto puede ser ASCII, UTF-8 con BOM o UTF-16LE con BOM. Sin BOM, mide con la página ANSI y
  convierte como UTF-8, así que conviene ASCII puro (`Lib/SettingsParser.cpp:45-72`) [código].
- Mínimo viable: ClassicSkin7 no tiene `Main_bitmap`. Usa colores sólidos y solo dos o tres bitmaps
  (`Skins/ClassicSkin7/SkinDescription.txt`) [código]. Los valores por defecto de una skin vacía están en
  `Src/StartMenu/StartMenuDLL/SkinDescription7.txt:1-32`.
- La skin se recarga sola cuando cambia la fecha del archivo, al abrir el menú (`SkinManager.cpp:3115-3135`;
  `MenuContainer.cpp:7674` dentro de `ToggleStartMenu`) [código].

### 1.2 Qué dibuja la skin en el estilo Win7
- **Columna 1**: programas fijados y recientes, el botón «Todos los programas» (que se abre como árbol en la misma
  columna) y el cuadro de búsqueda abajo. **Columna 2**: carpetas y comandos (`MenuItems7`), con la imagen de
  usuario opcional y el botón de apagado abajo. Hay dos modos más: búsqueda (una sola columna de resultados) y lista
  de saltos (*jumplist*) (`SkinTutorial.html:639-648`) [doc].
- La columna 2 no lleva iconos en Win7: `Main2_icon_size=ICON_SIZE_NONE` (`SkinManager.cpp:2129-2130`) [código].
- Las etiquetas de la columna 2 son editables (`ItemN.Label=`, `CustomMenu.cpp:258`), así que pueden ir
  en inglés de la nave y en mayúsculas («PERSONAL LOGS»). Los nombres de los programas de la columna 1 no se pueden
  cambiar [código].

### 1.3 Fondos y 9-slice
- Corte en 3×3: las esquinas no se estiran, los bordes se estiran en un solo eje y el centro en ambos
  (`SkinTutorial.html:166-184`) [doc]. Cada fondo es `<name>`, `_mask`, `_slices_X`, `_slices_Y` y `_tint1..3`
  (`:189-205`, `:1002-1068`).
- Hacen falta **tres fondos** en Win7, y conviene que tengan el mismo padding arriba y abajo para que los ítems no
  salten (`:642`). `Main_bitmap` lleva 6 cortes X (tres por columna) y 3 Y (`:364`, `:1369-1373`).
  `Main_bitmap_search` lleva 3 cortes X (una columna) y `Main_bitmap_jump` lleva 6. El código exige que los tres
  carguen (`SkinManager.cpp:2365-2371`). Midnight7 sirve de ejemplo (`Skins/Midnight7/SkinDescription.txt:24-61`).
- Padding: `Main_padding`, `Main2_padding`, `Main_search_padding`, `Main_jump_padding`, `*_text_padding` e
  `*_icon_padding`, con escala opcional por DPI («`,100%`») (`SkinTutorial.html:525-531`, `:830-857`) [doc]. Este
  PC está a 96 DPI [medido], así que por ahora no hacen falta variantes `HIGH_DPI` (`:873-875`).

### 1.4 Bitmaps para una skin LCARS (todos opcionales; sin ellos se usan colores del sistema)

| Ajuste | Forma | Uso LCARS | Ref. |
|---|---|---|---|
| `Main_bitmap` | 6×3 | Banda lateral (corte izquierdo, estirado solo en vertical), **codo** en la esquina superior izquierda, barra superior en el corte de arriba, división entre columnas | `SkinTutorial.html:1369-1373` |
| `Main_bitmap_search` / `_jump` | 3×3 / 6×3 | Lo mismo en modo búsqueda y en modo lista de saltos | `:1574-1599` |
| `Main_selection`, `Main_split_selection` | 3×3 / 6×3 | **Píldora** de la columna 1. La versión partida tiene la zona de la flecha de la lista de saltos | `:222`, `:262-269` |
| `Main2_selection` (+ `_split`) | 3×3 / 6×3 | Píldora de la columna 2, en otro color | `:1535-1557` |
| `Main_new_selection` | 3×3 o color | Programa nuevo, por ejemplo en golden-tanoi | `:1427` |
| `Main_separator`, `Main2_separator`, `List_separator` | 3×1 | Barras horizontales. Su alto es el del bitmap | `:392`, `:1443`, `:1562`, `:1704` |
| `Shutdown_selection` (+ `_search`, `_jump`) | 6×3 | Botón de apagado partido (acción y flecha), por ejemplo en chestnut-rose | `:1642-1672`; Midnight7 `:159-176` |
| `Search_background` (+ `_search`, `_jump`) | cortes | Marco del cuadro de búsqueda. El cuadro es un `EDIT` rectangular con `Search_text_color`/`Search_text_background` y la fuente de la columna | `:1785-1825`; `MenuContainer.cpp:4111-4126` |
| `Search_bitmap`, `Search_arrow` | 8 iconos de 16 y 20 px / 2 estados | Lupa y flechas de las categorías | `:625-633`, `:1750-1763` |
| `Programs_icon`, `Pin_bitmap`, `More_bitmap`, `Shutdown_bitmap` | 2 o 2×2 estados | «Todos los programas», chincheta, «más resultados» (`none` lo oculta) y aviso de actualizaciones | `:1723-1890` |
| `Main_pager(_arrows)`, `Submenu_*`, `Scrollbar_*` | varios | Paginador, submenús (cascadas de la columna 2) y barra de scroll del árbol de programas. `Scrollbar_*` no está en el tutorial; ver Midnight7 `:198-209` (requiere `Version=3`, `:14-18`) | `:1459-1472`, `:2068-2194` |
| `User_bitmap` | ≥ 64×64 | Marco de la foto de usuario. Es una **ventana aparte** que puede sobresalir del menú (`User_bitmap_outside=1`). Sin `User_bitmap` no se muestra foto | `:576-588`, `:1976-2006`; `MenuContainer.cpp:8222` |
| `Main_emblem1..10` | sin estirar | Rótulos y números LCARS fijos, alineados con `left1`, `right2`, `corner`… | `:452-480` |
| `Pattern1..4` | mosaico | Texturas (poco útiles aquí) | `:401-449` |

### 1.5 Fuentes y colores
- Formato: `"<familia>",normal|bold|italic|bold_italic,<puntos>[,<escala %>]`. Un tamaño negativo mide la altura
  del carácter. Es `CreateFont` de GDI con `FW_NORMAL` o `FW_BOLD` (`SkinManager.cpp:517-565`) [código]. No hay
  pesos intermedios por número.
- **Antonio [medido]**: GDI+ ve en esta sesión las familias `Antonio`, `Antonio Light`, `Antonio SemiBold` y
  `Antonio Thin` (instancias con nombre del TTF variable instalado por usuario). Así que vale
  `Main_font="Antonio SemiBold",normal,-11`. Falta confirmarlo dentro de `explorer.exe`.
- Hay fuentes por elemento: `Main_font`, `Main2_font`, `List_*`, `Programs_*`, `Shutdown_*`, `Submenu_font` y
  `Search_hint_font` (`SkinTutorial.html:212-245`) [doc]. El suavizado es un ajuste del menú, no de la skin
  (`FontSmoothing`, `SettingsUI.cpp:4420`).
- Colores: `<item>_text_color` lleva 4 valores (normal, seleccionado, deshabilitado, deshabilitado y seleccionado) y
  `_arrow_color` lleva 2 (`SkinTutorial.html:216-224`). Se admiten `#RRGGBB` o colores con nombre (`$SystemAccent…`,
  `:135-162`). Con esto alcanza para texto `#FF9900` sobre negro y texto negro sobre la píldora seleccionada.

### 1.6 Opacidad, alfa y formas
- `Main_opacity` puede ser `solid`, `region`, `alpha`, `glass`, `fullalpha` o `fullglass` (`SkinTutorial.html:297`)
  [doc]. Solo se aplica si hay `Main_bitmap`; si no, queda en `solid` (`SkinManager.cpp:2005-2014`) [código].
- **`fullalpha`/`fullglass` en `.skin7`**: el tutorial dice que no se admiten (`SkinTutorial.html:312`), pero el
  código los lee igual (`SkinManager.cpp:2012-2013`, `:2960`) y Midnight7, que es `.skin7`, trae
  `Main_opacity=fullglass` (`Skins/Midnight7/SkinDescription.txt:40-41`). Si `EnableGlass` está apagado, el vidrio
  pasa a alfa (`SkinManager.cpp:2880-2898`) [código].
- **Formas**: en `region`, `glass` y `fullglass`, la región se arma por filas desde el primer hasta el último píxel
  con alfa > 0 (`MenuPaint.cpp:1386-1419`). Sirve para bordes curvos a izquierda y derecha (el exterior del codo,
  la punta redonda de la barra), pero no para huecos interiores. En `alpha`/`fullalpha` la región es el rectángulo
  entero y la mezcla va por píxel (`:1420-1421`; `MenuContainer.cpp:4423-4431`) [código]. El tutorial pide además
  que la zona de los ítems sea opaca salvo con `full*` (`SkinTutorial.html:303-310`) [doc].
- Para LCARS basta `solid` (o `region`), con `Main_background=#000000` y los «huecos» de 4 px pintados negros
  [estimado]. La sombra se apaga con `MenuShadow=0` (`SettingsUI.cpp:4425`).

### 1.7 Opciones y variaciones
- **Variaciones**: `VariationN=<id SKIN>, "Nombre"`, y cada variación es otro recurso `SKIN` que solo pisa algunos
  valores (`SkinTutorial.html:697-707`). Por ejemplo, «Columna completa (150 px)» y «Banda angosta».
- **Opciones**: `OPTION NOMBRE="Etiqueta",<0|1>[,condición,valor_si_falsa]`, con secciones `[CONDICIÓN]` al final
  del archivo, que admiten AND, OR y NOT (`:711-747`). Hay grupos de radio (`:805-825`). Las opciones con valor son
  `OPTION_COLOR`, `OPTION_NUMBER`, `OPTION_STRING` y `OPTION_IMAGE`, y se usan como `@NOMBRE@` (`:750-771`). Ese
  reemplazo es de texto puro, así que sirve para colores, tamaños y también para el nombre de la fuente
  (`Lib/SettingsParser.cpp:376-398`) [código].
- `OPTION_IMAGE` carga un PNG o BMP desde una **ruta del disco con variables de entorno**
  (`SkinManager.cpp:1615-1634`) y lo recarga si cambia la fecha (`:3125-3135`). Ejemplo en
  `Skins/Metallic7/SkinDescription.txt:303-304`, `:494-498` [código].
- El sistema define opciones propias: `HIGH_DPI`, `120_DPI`…`240_DPI`, `TOUCH_ENABLED` y `SEARCHBOX`
  (`SkinManager.cpp:1505-1530`). Mientras se desarrolla, conviene `ReportSkinErrors=1`: si la skin falla, el menú
  vuelve a la skin por defecto en silencio. Hay que probar cada combinación de opciones (`SkinTutorial.html:915-924`).

### 1.8 Qué se puede y qué no

| Se puede | No se puede (o no conviene) |
|---|---|
| Codo, banda y barra superior en las esquinas y bordes del fondo; rótulos fijos como emblemas o dentro del bitmap | Huecos reales dentro de la ventana, o piezas fuera del rectángulo del menú (salvo la foto de usuario, que es otra ventana) |
| Píldoras con alfa para la selección; un color por columna y por estado (normal, nuevo, lista, apagado) | Un color distinto por ítem (todos los de una columna comparten el bitmap de selección) |
| Antonio (GDI: Regular, Bold, Light, SemiBold, Thin), colores propios, 4 estados de texto | Pasar a mayúsculas o alinear a la derecha los nombres de programas (la convención LCARS) |
| Bordes curvos en los extremos con `region`; vidrio o alfa si se quisiera | Animar el hover por ítem: la selección es instantánea y solo se anima la apertura del menú (`MainMenuAnimation`: fade o slide, `SettingsUI.cpp:4400-4406`) |
| Sonidos propios al abrir el menú, al ejecutar y al arrastrar (`.wav` con ruta; ver la sección 4) | Glow del texto (solo en Windows 7 con Aero, `SkinTutorial.html:214`) |

## 2. Compilar e instalar

- **Herramientas [medido]**: `where windres gcc` devuelve `C:\Strawberry\c\bin\windres.exe` (GNU windres 2.40) y
  `C:\Strawberry\c\bin\gcc.exe` (MinGW-W64 x86_64, 13.1.0).
- **Receta probada en el scratchpad [medido]**, con archivos propios:
  ```
  # skin.rc:   1 SKIN "skin.txt"   ·   1 BITMAP "sel.bmp"   ·   2 IMAGE "sel.png"
  windres -i skin.rc -o skin.o -O coff
  gcc -shared -nostdlib -s -Wl,--entry=0 -o LCARS.skin7 skin.o
  ```
  Resultado: un PE x86-64 de 7 KB con `.rsrc`. `LoadLibraryEx(…, 0x22)` (los mismos flags que Open-Shell) encuentra
  `SKIN` 1, `BITMAP` 1 y `IMAGE` 2, y `LoadImage` abre el BMP de 32 bits. `-Wl,--no-entry` falla con este `ld`.
  Las skins oficiales se enlazan también sin punto de entrada (`Skins/Skin.props:16`), y su `.rc` es igual de
  simple (`Skins/Midnight7/Midnight7.rc:64-113`). Falta probarlo dentro de Open-Shell.
- **Bitmaps**: BMP de 24 bits, o de 32 bits con alfa **sin premultiplicar** (`SkinTutorial.html:303-304`). El BMP
  de 32 bits con cabecera `BITMAPINFOHEADER` funcionó en la prueba.
- **Instalación**: copiar `LCARS.skin7` a `C:\Program Files\Open-Shell\Skins\`, en una consola elevada. Es la única
  carpeta que se lee (auditoría: `SkinManager.cpp:3245-3257`; `SettingsUI.cpp:221-240`). Como el archivo no queda
  bloqueado, se puede reemplazar y el menú lo recarga al abrirse.
- **Sin compilar en cada cambio**:
  1. **Skin «Custom»**: `1.txt` más `<id>.bmp` o `.png` sueltos en la misma carpeta `Skins\`. Aparece como «Custom»
     en ambos estilos (`SettingsUI.cpp:221-228`; `SkinManager.cpp:1733-1743`; `SkinTutorial.html:890-911`). Sigue
     pidiendo administrador para escribir y solo admite una skin «Custom». Sirve para desarrollar.
  2. **Skin compilada una vez y parametrizada** con `OPTION_IMAGE`, `OPTION_COLOR` y `OPTION_STRING`, con rutas como
     `%USERPROFILE%\Documents\dev\star-trek-interface\openshell\skin\main.png`. El arte y la paleta viven en el
     repo, sin administrador, y los valores quedan en `SkinOptionsW7`, que se exporta en el XML [código; sin probar].
  3. Editar con Resource Hacker una copia de una skin incluida: **no**, porque es una herramienta ajena sin auditar
     y por la cláusula de *assets* de la licencia (auditoría, condición 6).

## 3. Botón Inicio, tecla Win y convivencia con el Taskbar Styler

- **Cómo intercepta Open-Shell el clic (con `EnableStartButton=0`)**: un *hook* `WH_MOUSE` en el hilo de la barra
  le roba a XAML los mensajes del ratón de la zona del botón (`StartMenuDLL.cpp:3050-3052`, `:3590-3613`). La zona
  es el rectángulo de la ventana oculta de clase `Start`, hija de `Shell_TrayWnd` (`:2283`, `:3110`), más 1 px de
  ajuste en Win11 (`PointAroundStartButton`, `:679-722`, `:699-708`) [código].
- **[medido]** En este PC, con el styler activo, `Start` existe (invisible) con L=0, R=150, T=1024 y B=1080. Eso
  calza con el `Width=150` del styler, así que todo el bloque naranja debería abrir Open-Shell. Riesgo: como se
  roban los mensajes, el `Background@PointerOver` del styler sobre Inicio quizá deje de verse [estimado].
- **Tecla Win**: en Win11, Open-Shell parchea en la IAT de `twinui.dll` la función `ShellRegisterHotKey` (ordinal
  2671 de user32) y quita los atajos ya registrados con una APC (`StartMenuDLL.cpp:3054-3075`). Ajustes:
  `WinKey=ClassicMenu`, que ya es el valor por defecto (`SettingsUI.cpp:4179-4186`), y `ShiftWin=WindowsMenu` como
  salida al menú nativo (`:4187`). El único conflicto documentado es con ExplorerPatcher (#2325), que no se usa.
- **Opción A (recomendada): el botón nativo con el styler.** No suma componentes. Para quitar el logo de Windows,
  agregar al `taskbar-styler.json` una regla sobre el icono del `StartButton` (`Visibility=Collapsed` o un
  `ImageBrush` con un rótulo LCARS). El selector exacto hay que confirmarlo con la inspección XAML del styler
  [estimado].
- **Opción B: el botón propio de Open-Shell.** `EnableStartButton=1`, `StartButtonType=CustomButton`,
  `StartButtonPath=<png>` y `StartButtonSize`. La imagen lleva 3 estados apilados (normal, hover, presionado) y el
  alto del botón es un tercio del alto de la imagen: 150×168 para la barra de 56 px. Admite **animación** entre
  normal y hover (`ButtonTutorial.html:28-37`, `:55-140`) [doc]. `SoundButtonHover` solo suena
  con este botón (`StartButton.cpp:314`). Sigue la posición del botón nativo desde 4.4.190 (comentario en #2136).
  En Win8.1+ viene apagado por defecto, pero **no es un valor forzado**: `UpdateSetting(…,false)` solo cambia el
  valor por defecto (`SettingsUI.cpp:4902-4903`; `Lib/Settings.cpp:2099-2111`), lo que corrige la redacción de la
  auditoría. En contra: es otra ventana en capas encima de la barra XAML; con la barra de 56 px no está probado; en
  25H2 el selector de imagen no abre (#2390), así que la ruta va en el XML; y no se combina con
  `start-button-replacer` ni `taskbar-start-button-position` (auditoría).
- **Conflictos con Windhawk**: no hay issues de choque con `windows-11-taskbar-styler` (#2348, #2526 y #2280 usan
  ambos; detalle en la auditoría). #2441 trata de `CustomTaskbar=1` con el styler, así que hay que dejarlo en 0.
- **Si algún clic se escapa al menú nativo**: el mod `block-windows-startmenu-and-hosts` 1.4.1 mata y bloquea
  `StartMenuExperienceHost.exe` (se inyecta en `explorer`, `svchost` y `ShellHost`; habría que auditarlo). Con eso,
  `ShiftWin`/`ShiftClick` ya no abren nada.

## 4. Ajustes exportables (`StartMenu.exe -backup <xml>` / `-xml <xml>`)

- CLI: `StartMenu.cpp:568-594`. Formato: `<Settings component="StartMenu" version="4.4.198">` con un elemento por
  ajuste, `value="…"` (`Lib/Settings.cpp:845-849`). Los radios se guardan **por nombre** (`value="Win7"`, `:815-826`),
  los booleanos como 0 o 1, y las multilínea como líneas hijas (`:768-792`).
- **Al importar se resetea todo lo que no venga en el archivo** (`ResetSettings()`, `Lib/Settings.cpp:752`). No se
  exportan los valores por defecto, los bloqueados ni los compartidos (`:893`). `Update=0` va aparte, en HKLM
  (auditoría, condición 1).

| Clave | Valor para LCARS-Win7 | Ref. (`SettingsUI.cpp`) |
|---|---|---|
| `MenuStyle` | `Win7` | `:4137-4140` |
| `SkinW7` / `SkinVariationW7` / `SkinOptionsW7` | `LCARS` / variación / líneas `NOMBRE=valor` (`SkinManager.cpp:1464-1476`) | `:4444-4447` |
| `MouseClick` / `WinKey` | `ClassicMenu` (son los valores por defecto) | `:4163-4186` |
| `ShiftClick` / `ShiftWin` | `WindowsMenu` (salida al menú nativo) | `:4170`, `:4187` |
| `EnableStartButton` / `StartButtonType` / `StartButtonPath` / `StartButtonSize` | A: `0`. B: `1`, `CustomButton`, ruta al PNG, ancho | `:4449-4462` |
| `CustomTaskbar` | `0` | `:4465` |
| `ProgramsStyle` / `AllProgramsMetro` | `Inline` (como Win7) / 1 | `:4273-4277` |
| `PinnedPrograms` / `RecentPrograms` / `MaxRecentPrograms` / `EnableJumplists` | a gusto | `:4282-4300` |
| `MenuItems7` | columna 2 con etiquetas LCARS (`ItemN.Command`, `.Label`, `.Settings`) | `:4499-4500`; por defecto `:1371` (Win8.1+) |
| `ShutdownCommand` | `CommandShutdown` u otro | `:4305-4315` |
| `ProgramsWidth` / `JumplistWidth` / `MinMainHeight` | ancho en caracteres / alto mínimo en filas de resultados | `:4320-4322` |
| `SearchBox` / `SearchInternet` / `SearchHint(Text)` | `Normal` / `0` / rótulo propio | `:4367-4388` |
| `MainMenuAnimation` / `MenuShadow` / `FontSmoothing` / `EnableGlass` | `Slide` o `None` / `0` / `ClearType` / da igual con `solid` | `:4400-4427` |
| `SoundMain` / `SoundPopup` / `SoundCommand` / `SoundButtonHover` | rutas `.wav` con `%VAR%` (por ejemplo `click.wav` de la suite) o un alias del esquema; `none` lo silencia (`MenuContainer.cpp:6987-7020`) | `:4524-4529` |
| `ReportSkinErrors` | `1` mientras se desarrolla | `:4362` |
| `AutoStart` | `1` | `:4334` |

- La búsqueda de archivos usa Windows Search (`SystemIndex` vía `Search.CollatorDSO`, `SearchManager.cpp:800`,
  `:1113`). El servicio `WSearch` está en marcha en este PC [medido].

## 5. «Volver a Windows 7» más allá del menú

| Opción | Compatible con la barra LCARS | Costo y riesgo | Veredicto |
|---|---|---|---|
| Listas de saltos, árbol «Todos los programas» y columna de carpetas (vienen con el menú Win7) | Sí | Ninguno extra | **Incluido** |
| Menú contextual clásico (escritorio y Explorador): mod `explorer-context-menu-classic` 1.0.2 (`explorer.exe`, Ctrl abre el nuevo) o la clave conocida `HKCU\Software\Classes\CLSID\{86ca1aa0-34aa-4e8b-a509-50c905bae2a2}\InprocServer32` (vacía) | Sí; no toca la barra | Muy bajo. La clave no inyecta nada y se revierte borrándola [estimado: no se probó en 25H2] | **Recomendado** (cambia el comportamiento, no el estilo del Explorador) |
| Aero Peek al pasar por «Mostrar escritorio»: `taskbar-show-desktop-button-aero-peek` 1.0.2 (solo Win11) | Sí | Bajo; un mod más en `explorer.exe` (auditar) | Opcional |
| Alt+Tab de Win7: `win-7-8-alt-tab-recreation` 1.1.0 (corre en su propio proceso `windhawk.exe`) | Sí | Suma memoria privada al presupuesto de ≤ 40 MB; auditar | Opcional, si sobra presupuesto |
| Alt+Tab real de Win7: `win7-alttab-loader` 2.1.1 | — | Pide copiar `AltTab.dll` de Windows 7 y un msstyles con la clase `AltTab` | **No** (binarios de Microsoft) |
| Flip 3D: `aero-flip3d-recreation` 1.2.0 (Win+Tab) | Sí | Pisa la vista de tareas; otro proceso | No por ahora |
| Animaciones de ventana de Win7: `win7-window-animations-restorer` 1.0.0 | Sí | `@include *`: se inyecta en **todos** los procesos | **No** |
| Flyouts Win32 de reloj, red, sonido, energía y Centro de actividades (`legacy-clock-flyout`, `win32-tray-clock-experience`, `win7-network-flyout-recreation`, `legacy-sound-flyout`, `legacy-power-flyout`, `win7-action-center-recreation`) | **No**: sus README piden la barra de Windows 10 (nativa o con ExplorerPatcher) | — | Chocan con el styler |
| Barra de Windows 10 en Win11 (`win10-taskbar-on-win11-24h2`…) | **No**: deja sin efecto `taskbar-styler.json` | Rehacer la barra entera | Fuera |
| Globos de notificación de Win7 (`win7-balloon-notifications-restorer`) | Pide una bandeja compatible; choca con el styler de notificaciones (fase 2, punto 3) | — | No |
| UAC de Win7 (`win7-uac-recreation`, `win7-style-uac-dim`) | Sí | Toca `consent.exe` (escritorio seguro) y no es LCARS | No |
| Gadgets de Win7 (`win7-desktop-widgets`) | Sí | Duplica Rainmeter y rompe la estética | No |
| Tema clásico o Basic (`classic-theme-*`, `basic-themer`), vidrio Aero en ventanas | Chocan con DWM y el styler | Alto | Fuera |
| Explorador estilo Win7 (Classic Explorer de Open-Shell, `aerexplorer`, `classic-explorer-*`, `win7-command-bar`) | — | — | **Fuera de alcance** según la spec |
| Clic derecho «clásico» en los botones de la barra (`taskbar-classic-menu`) | Sí | Muestra el menú de ventana en vez de la lista de saltos: eso es de XP, no de Win7 | No |

## 6. Recomendación y riesgos

**Recomendación.** Usar Open-Shell 4.4.198 en estilo Windows 7 con una skin propia `LCARS.skin7`, compilada con
`windres` y `gcc` de Strawberry (la receta ya funciona aquí). Conviene opacidad `solid` con fondo negro y una banda
lateral neon-carrot con codo arriba a la izquierda y barra superior en el corte de arriba. Si la banda mide 150 px,
queda alineada con el bloque naranja de la barra y con la columna de Rainmeter; si mide unos 40 px, el menú es más
angosto (lo decide Alonso). Además: píldoras con alfa de un color por columna, Antonio SemiBold, sonidos de la suite
en `SoundMain` y `SoundCommand`, `MenuShadow=0` y etiquetas LCARS en la columna 2. Conviene compilar la skin una sola
vez con `OPTION_IMAGE` y `OPTION_COLOR` para iterar el arte desde el repo sin administrador. Dejar el botón nativo
estilizado por el styler (sin el logo), porque la zona de clic ya mide 150 px. El botón animado de Open-Shell queda
como pulido opcional. Del resto de «Windows 7», sumar solo el menú contextual clásico (mejor la clave del registro) y,
si se quiere, Aero Peek; no tocar la barra ni el Explorador.

**Riesgos.**
1. La detección del clic depende de que Explorer siga ajustando la ventana oculta `Start` al ancho XAML. Hoy calza
   (150 px), pero una actualización de Windows o un cambio del styler pueden romperlo. Salidas: el botón propio de
   Open-Shell o bloquear `StartMenuExperienceHost`.
2. Hay dos inyectores en `explorer.exe`: Open-Shell parchea la IAT y pone *hooks* de mensajes, y Windhawk pone
   *hooks inline*. No se probó juntos en este PC. El hover del styler sobre Inicio puede perderse.
3. La tecla Win depende de un ordinal no documentado de `user32` y de `twinui.dll`, frágil ante actualizaciones.
4. Antonio en `explorer.exe`: la fuente está instalada por usuario. GDI+ la ve en esta sesión, pero no se probó
   dentro del menú. Salida: instalarla para todo el equipo (admin).
5. Una skin con error cae en silencio a la skin por defecto: hay que usar `ReportSkinErrors=1` y probar cada
   combinación de opciones.
6. Cada cambio del `.skin7` pide administrador. Se mitiga con `OPTION_IMAGE` o con la skin «Custom».
7. El tutorial está desactualizado (`fullglass`), así que manda el código.
8. LCARS queda a medias en la columna 1: los nombres de programas no van en mayúsculas ni alineados a la derecha.
9. `-xml` resetea todo lo que no esté en el archivo: el `settings.xml` del repo tiene que estar completo.
10. Problemas abiertos de 4.4.198 en 25H2: la configuración no abre (#2470; atajo Shift+clic derecho), el selector
    del botón custom no abre (#2390) y el setup puede dejar Explorer detenido (#2070). Detalle en la auditoría.
11. Licencias: no derivar arte de las skins incluidas (cláusula de *assets*); «LCARS» es marca de Paramount si se
    publica la skin.
12. Memoria: falta medir lo que suma `StartMenu.exe` frente al presupuesto de ≤ 40 MB privados. Cada mod de
    Windhawk que corre en su propio proceso suma aparte.

## No comprobado

- Que el `.skin7` compilado aquí lo cargue Open-Shell (no está instalado). Solo se comprobó la carga de recursos
  con la API de Windows.
- Antonio dentro de `explorer.exe`; la región fila por fila con el codo real; el aspecto con `solid` frente a `region`.
- Que el bloque de 150 px entero abra Open-Shell. Solo se midió el rectángulo de `Start`, sin Open-Shell.
- El hover del styler con Open-Shell activo; el botón propio de Open-Shell con la barra de 56 px.
- La clave del menú contextual clásico en 25H2 build 26200; los mods de la sección 5 no se auditaron (se leyó su
  cabecera en `main`).
- El formato exacto que escribe `-backup` para `SkinOptionsW7` y `MenuItems7` (se dedujo del código).
- El consumo de memoria de Open-Shell en reposo.
