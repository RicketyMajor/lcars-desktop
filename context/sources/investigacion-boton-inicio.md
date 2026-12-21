# Investigación: rótulo «01 ACCESS» en el botón Inicio (Taskbar Styler 1.11.2)

Fecha: 2026-12-06. Solo lectura: no se instaló nada, no se tocó el registro ni el Explorador, no se ejecutó UWPSpy.
Pedido: quitar el logo de Windows del botón Inicio y poner «01 ACCESS» en Antonio, conviviendo con Open-Shell
4.4.198 (`EnableStartButton=0`).

Marcas: **[código]** leído en el código · **[doc]** documentación oficial del mod o de la guía · **[issue]** dicho en
un issue · **[medido]** visto en este PC (captura `docs/screenshot.png` o mediciones previas) · **[estimado]**
deducción mía, sin probar.
Citas:
- `styler:N` = `ramensoftware/windhawk-mods/blob/6f3d1264/mods/windows-11-taskbar-styler.wh.cpp#LN`. Ese commit
  («Windows 11 Taskbar Styler v1.11.2», 2026-11-17) es el último que toca el archivo: `main` hoy **es** la 1.11.2.
- `guía:N` = `ramensoftware/windows-11-taskbar-styling-guide/blob/8f1ae72/README.md#LN` (2026-12-04; sin licencia:
  se usa la técnica, no se copia texto).
- `xbf:N` = gist de m417z `ad0ab39351aca905f1d186b1f1c3d8c7`, archivo `01-TaskbarResources.xbf.xml`. **Es de 22H2
  (build 22621.1702)**: sirve para la plantilla y los nombres de estado, no prueba la disposición de 26200.
- `StartMenuDLL.cpp:N` = `Open-Shell/Open-Shell-Menu/blob/v4.4.198/Src/StartMenu/StartMenuDLL/StartMenuDLL.cpp#LN`.

## 0. Lo esencial

- **Selector del ícono** (lo usan igual la guía y los temas WinXP, SunValley, Windows7 y Plasma integrados al mod):
  `…[AutomationProperties.AutomationId=StartButton] > Taskbar.TaskListButtonPanel > Grid > Microsoft.UI.Xaml.Controls.AnimatedVisualPlayer#Icon`
  **y** la misma ruta sin `Grid`, las dos separadas por coma, con `Visibility=Collapsed` [doc][código]. El `Grid`
  intermedio es de las compilaciones nuevas de Win11; cuál de las dos calza en 26200.7171 no está comprobado, y por
  eso van ambas (la que no existe simplemente no calza).
- **Texto: solo con un PNG.** La plantilla del botón no tiene ningún `TextBlock` ni `ContentPresenter`: son un
  `Border#BackgroundElement`, el `AnimatedVisualPlayer#Icon` y una insignia diferida [código, 22H2]. La vía es un
  `ImageBrush` con el rótulo ya dibujado; el mod y la guía admiten **ruta local** (`ImageSource="C:\…\x.png"`) [doc].
- **Dónde poner la imagen: en el `Taskbar.TaskListButtonPanel`, no en `BackgroundElement`.** En la captura actual el
  `BackgroundElement` de Inicio es una píldora de ~45 px centrada en el bloque de 150 px [medido]: un rótulo de
  ~110 px ahí saldría recortado. El tema SunValley pone la imagen en el panel [código].
- **Dos errores en el `taskbar-styler.json` actual, ajenos a Open-Shell** [código]:
  1. `Background@PointerOver` sobre Inicio **nunca se aplica**: el target no nombra el grupo (`@CommonStates`) y el
     estado no se llama `PointerOver` sino `InactivePointerOver` / `ActivePointerOver`.
  2. Cuando dos reglas tocan la misma propiedad del mismo elemento **gana la última de la lista**. La regla genérica
     `Taskbar.TaskListButtonPanel@CommonStates > … Border#BackgroundElement` (posterior) también calza con Inicio y
     pisa el `Background:=Transparent` y el `CornerRadius=0` de la regla de Inicio. La captura lo confirma: Inicio
     tiene píldora redondeada con tinte [medido]. **Las reglas de Inicio deben ir al final de `controlStyles`.**
- **Con Open-Shell el hover sobre Inicio no es confiable, y está documentado.** Open-Shell #1676 (abierto): sin
  «Replace Start button», al llegar al botón directo desde el escritorio no hay hover ni tooltip; el mantenedor lo
  reproduce y lo atribuye al robo de mensajes del ratón. En el issue #153 de la guía un usuario con Open-Shell
  reporta que las imágenes por estado del styler no cambian (ni hover ni presionado con clic izquierdo). Conclusión:
  **rótulo estático, sin depender de estados.**
- **Inspeccionar no hace falta para pegar la regla.** Si se quiere confirmar el árbol: UWPSpy 1.5.4, que exige
  apagar el styler antes (un solo consumidor de XAML Diagnostics) y auditar un binario ajeno.

## 1. Selector del ícono y regla para ocultarlo

- Plantilla de `taskbar:ExperienceToggleButton` (22H2): raíz `TaskListButtonPanel#ExperienceToggleButtonRootPanel`
  con tres hijos: `Border#BackgroundElement` (`IsHitTestVisible=False`), `muxc:AnimatedVisualPlayer x:Name="Icon"` y
  un `DeferredElement` con `taskbar:Badge#BadgeControl` (`xbf:3794-3820`) [código].
- Grupo `CommonStates` del panel, con seis estados: `InactiveNormal`, `InactivePointerOver`, `InactivePressed`,
  `ActiveNormal`, `ActivePointerOver`, `ActivePressed` (`xbf:3822-3849`); los `Active*` valen mientras el menú
  Inicio nativo está abierto (`guía:523-525`) [código][doc]. Los setters de estado solo tocan
  `BackgroundElement.Background` y `.BorderBrush`.
- Regla publicada en la guía, sección «Start button image» (`guía:497-515`), y repetida en los temas integrados:
  WinXP (`styler:1088-1091`), SunValley (`styler:2094-2095`), Windows7 (`styler:2834-2835`), Plasma (`styler:3375-3376`).
  Todas usan `Visibility=Collapsed` sobre el target doble (con y sin `Grid`) [código]. Ninguna usa `Opacity=0`.
- El `Grid` intermedio: commit `9f5b6d26` de la guía (2026-08-26), «Adapt to new taskbar button panel layout»: en
  compilaciones nuevas el contenido de `Taskbar.TaskListButtonPanel` va envuelto en un `Grid` [doc]. En el issue
  #153 un usuario lo resolvió en abril de 2026 con la variante sin `Grid` y sin `#Icon` [issue].
- El mod documenta ocultar el botón entero con el mismo selector raíz que ya usa el repo (`styler:327-331`) [doc].
- Límite conocido: con imagen propia se pierde la animación del logo, que es parte del ícono original
  (`guía:182-194`) [doc]. Las reglas valen para la barra de **todos** los monitores (ídem): el rótulo saldrá también
  en la barra del monitor secundario.

## 2. Cómo poner el texto

### 2.1 Vías evaluadas
- **(a) `ImageBrush` con PNG: sí, es la vía.**
  - Sintaxis en 1.11.2: `Background:=<ImageBrush Stretch="None" ImageSource="…" />`. `:=` hace que el valor se lea
    como XAML (`styler:274-279`) [doc].
  - Ruta local: la guía lo dice dos veces («a local file path or a URL», `guía:516`, `guía:1649-1655`) y da la forma
    `ImageSource="C:\images\start.png"` (`guía:143`) [doc]. En el issue #153 (2026-04-20) un usuario lo tiene
    funcionando con `ImageSource="C:\Users\…\start_idle.png"` [issue].
  - `file:///C:/…` también carga dentro de `explorer.exe`: el propio mod, desde 1.11, guarda las imágenes remotas
    en disco y las asigna con un URI `file:` hecho con `UrlCreateFromPath` (`styler:14950-14970`); una imagen `file:`
    que no viene de su caché se deja tal cual, sin seguimiento ni reintentos (`styler:15900-15914`) [código]. No vi
    a nadie escribir `file:///` a mano en un tema: prefiero la forma `C:\…`, que es la documentada.
  - Una ruta local además evita la descarga: los temas con URL necesitan red al arrancar Explorer (`guía:1651-1655`).
  - Constantes: `styleConstants` admite `nombre=valor` y se usa como `$nombre` dentro del estilo, también dentro
    del XAML (`styler:463-481`, `styler:20655-20670`); el tema Windows7 lo hace con `ImageSource="$orbNormal"`
    (`styler:2826`) [código]. Sirve para tener la ruta absoluta en un solo lugar.
- **(b) `TextBlock` / `ContentPresenter` existente: no hay.** La plantilla no trae ninguno (`xbf:3794-3820`); el
  único texto es el de la insignia (`BadgeText`), que es diferida y no se crea para Inicio [código, 22H2]. Ningún
  tema de la guía pone texto en Inicio; los `Text=` que aparecen son selectores de la bandeja, no asignaciones.
- **(c) Otras.**
  - Crear un hijo (`Border.Child`, `Content`): el styler aplica propiedades con setters de estilo y no agrega
    elementos (`styler:235-279`); `Child` de `Border` no es propiedad de dependencia [estimado]. Descartada.
  - Botón propio de Open-Shell (`EnableStartButton=1`, PNG de 3 estados con el rótulo): es la única vía donde hover
    y presionado funcionan bien con Open-Shell, porque es una ventana propia (comentario del mantenedor en #1676)
    [issue]. Contras ya anotados en `investigacion-openshell-win7.md` §3 (otra ventana en capas, barra de 56 px sin
    probar, #2390). Queda como plan B **solo si se quiere hover**.
  - *Skin* de Rainmeter encima de la barra: la barra es *topmost* y habría que pelear el orden Z. Descartada.

### 2.2 Recomendación
Imagen estática en el panel + ícono colapsado + `BackgroundElement` transparente en todos los estados.

- **Por qué el panel.** El botón mide 150 px (la ventana `Start` da L=0, R=150 [medido]) y el panel es la raíz de su
  plantilla, así que debería ocupar los 150×56 [estimado]. El `BackgroundElement`, en cambio, se ve como píldora de
  ~45 px [medido]. Los temas fijan anchos justo en esos dos sitios: panel (`Width=60` WinXP, `styler:1081-1083`;
  `Width=48` + imagen de fondo SunValley, `styler:2091-2093`) o `BackgroundElement` (`Width=54` Windows7, `styler:2833`).
- **PNG**: 150×56 px, fondo transparente, texto negro (como los rótulos de la columna Rainmeter), con el texto ya
  ubicado dentro del lienzo (abajo a la derecha, con el margen de «04-7766»). Con `Stretch="None"` se pinta 1:1 y
  centrado; a escala 100 % queda nítido. El naranja lo sigue dando el gradiente de `BackgroundFill`.
- **Fuente**: al ir dibujado en el PNG no importa si XAML ve Antonio. Se genera con el TTF del repo
  (`rainmeter/LCARS/@Resources/Fonts/Antonio-VariableFont_wght.ttf`) o con GDI (`Antonio SemiBold`).
- **Dónde guardarlo**: `windhawk/assets/start-01-access-v1.png`, versionado junto al JSON. Explorer corre como el
  usuario y lee `Documents` sin problema; la ruta no tiene espacios. Costo: ruta absoluta en el JSON (si el repo se
  mueve, se rompe). Queda en una sola constante; `install-mods.ps1` podría reescribirla desde `$PSScriptRoot`.
  Sufijo `-v1` porque XAML suele cachear por URI: para cambiar el dibujo, cambiar el nombre [estimado].

Regla lista para pegar. La constante va en `styleConstants`; las tres reglas van **al final** de `controlStyles`, y
se borra la regla actual de Inicio con `Background@PointerOver` (la de `Width=150` se queda):

```json
{
  "styleConstants": [
    "startLabel=C:\\Users\\Usuario\\Documents\\dev\\star-trek-interface\\windhawk\\assets\\start-01-access-v1.png"
  ],
  "controlStyles": [
    {
      "target": "Taskbar.ExperienceToggleButton#LaunchListButton[AutomationProperties.AutomationId=StartButton] > Taskbar.TaskListButtonPanel",
      "styles": [
        "Background:=<ImageBrush Stretch=\"None\" ImageSource=\"$startLabel\" />"
      ]
    },
    {
      "target": "Taskbar.ExperienceToggleButton#LaunchListButton[AutomationProperties.AutomationId=StartButton] > Taskbar.TaskListButtonPanel > Grid > Microsoft.UI.Xaml.Controls.AnimatedVisualPlayer#Icon, Taskbar.ExperienceToggleButton#LaunchListButton[AutomationProperties.AutomationId=StartButton] > Taskbar.TaskListButtonPanel > Microsoft.UI.Xaml.Controls.AnimatedVisualPlayer#Icon",
      "styles": [
        "Visibility=Collapsed"
      ]
    },
    {
      "target": "Taskbar.ExperienceToggleButton#LaunchListButton[AutomationProperties.AutomationId=StartButton] > Taskbar.TaskListButtonPanel > Grid > Border#BackgroundElement, Taskbar.ExperienceToggleButton#LaunchListButton[AutomationProperties.AutomationId=StartButton] > Taskbar.TaskListButtonPanel > Border#BackgroundElement",
      "styles": [
        "Background:=Transparent",
        "BorderBrush:=Transparent",
        "CornerRadius=0"
      ]
    }
  ]
}
```

- Si el rótulo sale recortado, el panel no mide 150: agregar `"Width=150"` a la primera regla (los temas fijan
  `Width` en el panel) [estimado].
- La tercera regla, sin `@estado`, vale para todos los estados y se reaplica cuando la plantilla cambia el valor
  (`styler:18999-19017`, `styler:19040-19090`): así no aparece la píldora ni el borde cuando el hover sí se dispara.

### 2.3 Por qué fallan las reglas actuales de Inicio
- **Estado sin grupo.** Un estilo `Prop@Estado` solo se evalúa contra el grupo nombrado en el target con `@Grupo`
  (`styler:255-262`; `guía:147-149`). Sin grupo, el estado actual se toma como vacío y solo se aplican los estilos
  sin `@` (`styler:17071-17074`, `styler:18999-19017`) [código].
- **Gana la última regla.** `FindElementPropertyOverrides` recorre las reglas de atrás hacia adelante y, por cada
  propiedad, se queda con la primera que encuentra (`styler:17095-17096`, `styler:17182-17185`); las reglas se
  agregan en el orden del JSON (`styler:21062`) [código].

## 3. Convivencia con Open-Shell (`EnableStartButton=0`)

- **Qué roba.** `HookDesktopThreadMouse` devuelve 1 para **todo** mensaje de ratón (el `wParam` no se filtra, así
  que incluye `WM_MOUSEMOVE`) cuyo punto cae en el rectángulo de `Start` (+1 px), y lo reenvía a esa ventana oculta
  (`StartMenuDLL.cpp:3589-3613`, `:679-722`) [código]. XAML no ve entrar el puntero por ahí.
- **Open-Shell #1676** (abierto, 2023-08-23, v4.4.191, Win11 22H2): «taskbar hover animation disappears». El
  mantenedor ge0rdi lo reproduce: yendo directo del escritorio al botón no hay hover ni tooltip; si se llega desde
  el botón vecino de la barra, sí. Causa que da: el robo de eventos, necesario porque la barra es XAML. Con
  «Replace start button» no pasa (2025-05-16) [issue]. **Sigue sin arreglo en 4.4.198** [estimado: el código del
  *hook* es el mismo].
- **Guía #153** (abierto), comentarios de Caracarn del 2025-01-05: con Open-Shell y «Replace Start Button»
  desmarcado, las imágenes por estado del styler no cambian con el menú cerrado; solo al moverse del menú abierto al
  botón. El clic izquierdo (Open-Shell) no muestra el estado presionado; el clic central (menú nativo) sí [issue].
- **Open-Shell #1819** (abierto): el cursor queda con la forma equivocada sobre Inicio; misma causa según ge0rdi
  [issue]. **#2531** (abierto, 2026-09): tooltip «Start» fuera de lugar; no lo leí a fondo.
- **windhawk-mods**: no encontré ningún issue sobre el hover del styler con Open-Shell. #1342 (cerrado) era un
  recuadro blanco en Inicio con `taskbar-icon-size` + Open-Shell; lo arregló un parche de Windows de febrero de 2025.
- **Respuesta**: sí, el hover se pierde de forma intermitente (según por dónde entre el puntero), y hoy ni siquiera
  está bien escrito (§2.3). Con el rótulo estático no importa. Los estados `Active*` tampoco sirven de «menú
  abierto»: reflejan el menú nativo, no el de Open-Shell [estimado].

## 4. Inspeccionar el árbol XAML vivo (no se ejecutó)

- **Lo más barato: no inspeccionar.** Pegar el target doble y mirar el resultado con `tools/captura.ps1`. Un target
  que no calza no hace nada; así lo resuelven los temas.
- **UWPSpy** (m417z, GPL-3.0, v1.5.4 del 2026-06-05; `UWPSpy.zip` en los *releases* de `m417z/UWPSpy` o en
  ramensoftware.com/uwpspy). Se ejecuta `UWPSpy.exe`, se elige `explorer.exe` y abre una ventana por hilo de UI con
  el árbol; `Ctrl+D` salta al elemento bajo el cursor y muestra clase, nombre y estados visuales (README de UWPSpy;
  guía de bbmaster123 `FWFU/Guides/uwpspy.md`, enlazada en `guía:162-164`) [doc].
  - Usa la API de XAML Diagnostics, que admite **un solo consumidor**, igual que el styler (`styler:483-499`). La
    guía de bbmaster123 pide **desactivar el styler antes**; si no, UWPSpy no puede fijar estilos o reinicia
    Explorer [doc]. Con `xamlDiagnosticsHandling: alert` (lo que tiene el repo) saldría además un cuadro preguntando
    si bloquearlo.
  - Costo: binario ajeno que se inyecta en `explorer.exe` (pasa por `auditar-terceros.md` y se fija a 1.5.4);
    desactivar y reactivar el mod (Windhawk o registro en HKLM, elevado); la barra pierde el estilo mientras tanto;
    puede hacer falta reiniciar Explorer; necesita el escritorio libre para apuntar con el ratón.
- **Registro de depuración del styler.** Con el log del mod activo, cada elemento agregado al árbol escribe su tipo
  y su `x:Name` (`styler:11867-11915`) [código]. No escribe quién es el padre: da el inventario, no la jerarquía.
  Activarlo es un valor por mod en HKLM (`LoggingEnabled`) y leerlo sin la UI de Windhawk pide un visor de
  `OutputDebugString` (otra herramienta ajena) [estimado, visto en el repo de Windhawk en `main`, no en 1.7.3].
  Rinde menos que UWPSpy y cuesta parecido.
- **XBF del gist**: gratis, pero de 22H2; no dice si 26200 tiene el `Grid`.

## No comprobado

- Nada de esto se aplicó: la regla de §2.2 no está probada en este PC.
- Cuál variante calza en 26200.7171 (con o sin `Grid`), y que el panel mida 150×56 con el botón en `Width=150`.
- Que la plantilla de 26200 siga sin `TextBlock` (la evidencia es el XBF de 22H2 más la ausencia en los temas).
- `Stretch="None"` a 1:1 supone escala 100 % en ambos monitores.
- `ImageSource="C:\…"` leído desde `Documents` en este PC; si el archivo queda bloqueado mientras Explorer lo usa;
  el caché por URI al reemplazar el PNG.
- Que la regla genérica pise hoy a la de Inicio: se dedujo del código y calza con la captura, sin inspección en vivo.
- El hover con Open-Shell 4.4.198 en 25H2: los reportes son de 4.4.191–4.4.195 y de 22H2/24H2.
- La búsqueda de issues fue por palabras clave (`hover`, `windhawk`, `Open-Shell`, `taskbar styler`) y la cortó el
  límite de la API de GitHub en la guía de estilos: puede haber issues que no vi.
- Si UWPSpy necesita elevación; el nombre exacto del valor de log en Windhawk 1.7.3.
