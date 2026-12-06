# Repos y recursos de referencia — escritorio LCARS en Windows 11

Fecha de la búsqueda: 2026-12-05. Solo lectura: nada se clonó, descargó ni ejecutó.

**Cómo leer las tablas**

- **Licencia / ★ / actividad**: en repos de GitHub salen de `gh api repos/<owner>/<repo>` (campo `pushed_at`) consultado el día de la búsqueda. «Sin licencia» significa que el repo no declara ninguna: por defecto es *todos los derechos reservados* y no se puede copiar a un repo público.
- **Encaje**: «base reutilizable» (la licencia permite copiar o derivar), «solo referencia» (se mira, no se copia) o «descartar».
- Lo que viene de una página web y no de la API lleva la marca *(web)*; lo que no pude confirmar está en la sección final «No comprobado».
- Aviso general de marca: LCARS y Star Trek son propiedad de CBS/Paramount. Una licencia MIT sobre un repo de fans cubre el código del autor, no el diseño ni el audio de la serie.

---

## 1. Skins LCARS para Rainmeter y suites

| Recurso | Licencia | ★ / actividad | Qué ofrece | Encaje | Costo |
|---|---|---|---|---|---|
| [2bndy5/LCARS-Door-Rainmeter-Skin](https://github.com/2bndy5/LCARS-Door-Rainmeter-Skin) | MIT | ★4 · push 2026-07-28 · release v1.0.3 (2025-12-31) | Suite TNG: panel «puerta» que abre ventanas de clima/fecha, volumen, CPU, RAM, red y Bluetooth, discos, reproductor. `Colors.inc`, scripts Lua, CI que empaqueta el `.rmskin` y pasa antivirus. Pide Rainmeter ≥ 4.0. | **Base reutilizable**, con cuidado: el repo incluye piezas de terceros que el MIT no cubre (`lcars x32.ttf`, `BluetoothView.exe` de NirSoft, `identify.exe`, íconos VClouds). Reutilizar los `.ini`/`.lua`/`.inc`, no esos binarios ni la fuente. | Rainmeter; no medido |
| [LCARS for Rainmeter v2.5.1 (Jefson)](https://www.deviantart.com/jefson/art/LCARS-for-Rainmeter-v2-5-1-Reupload-Jan-29-2017-660304000) · espejo [VisualSkins «LCARS V2»](https://visualskins.com/skin/lcars-v2) | CC BY-NC-SA 3.0 *(web)* y además el autor pide «pregúntame antes de usarlo para hacer tu propia skin» | ~496 000 vistas · 2017-01-29 | La skin LCARS más conocida: marco TNG completo, resoluciones fijas de 1024×768 a 1920×1200. | **Solo referencia** (NC + permiso previo). Un comentario de junio de 2024 dice que el clima ya no actualiza; sin respuesta del autor. | — |
| [cjsmith015/Rainmeter_LCARS](https://github.com/cjsmith015/Rainmeter_LCARS) | Sin licencia (hereda la de Jefson) | ★0 · 2023-09-15 | Copia en GitHub del código de Jefson: sirve para leer los `.ini` sin descargar el `.rmskin`. | Solo referencia | — |
| [LCARS System 3 (pashaak, SourceForge)](https://sourceforge.net/projects/lcars-system-3/) | CC BY-SA 3.0 *(web)* | v3.0 (2023-03-10) · últ. actualización 2023-09-30 · 27 descargas/semana | Suite Rainmeter que busca reemplazar Explorer: menús, 63 botones programables, monitores, reproductores, 500+ fondos. 8 resoluciones fijas hasta 2560×1440. | **Solo referencia** (o base con atribución y ShareAlike, pero es pesada y de resoluciones fijas). En el foro de Rainmeter se reportó que trae un plugin desactualizado ([hilo t=40723](https://forum.rainmeter.net/viewtopic.php?t=40723)). | Alto para lo que se busca; no medido |
| [Avenger-210: LCARS-System](https://www.deviantart.com/avenger-210/art/LCARS-System-Rainmeter-Skin-562420571) y [LCARS-Network](https://www.deviantart.com/avenger-210/art/LCARS-Network-Rainmeter-Skin-565836613) | No comprobada | 2015 | Medidores sueltos de CPU/RAM y red, pequeños. | Solo referencia | — |
| [Verglii/LCARS_Control](https://github.com/Verglii/LCARS_Control) | Sin licencia | ★0 · 2017-11-24 | Panel de control LCARS para Rainmeter. | Solo referencia | — |
| [Droptop-Four/Droptop-Four](https://github.com/Droptop-Four/Droptop-Four) | Sin licencia declarada en el repo | ★262 · push 2026-04-29 | Barra desplegable + lanzador sobre Rainmeter, con temas y apps de comunidad ([Community-Themes](https://github.com/Droptop-Four/Droptop-Community-Themes), sin tema LCARS encontrado). | **Descartar como base** (licencia sin aclarar y suite pesada); mirar solo cómo estructura temas/variables. | Fuentes no primarias hablan de 200+ MB en montajes pesados con Droptop |
| [NSTechBytes/YourStart](https://github.com/NSTechBytes/YourStart) | Apache-2.0 | ★3 · 2024-11-24 | Menú Inicio hecho como skin de Rainmeter. No es LCARS. | Solo referencia (patrón «menú Inicio en Rainmeter» si Open-Shell no convence) | — |

**Hallazgo**: no existe ninguna skin LCARS para Rainmeter que sea a la vez libre, mantenida y adaptable a cualquier resolución. La única con licencia permisiva es la de 2bndy5. Las clásicas dibujan el marco con imágenes por resolución; para un marco ligero conviene dibujar codos y barras con medidores `Shape` vectoriales.

---

## 2. Stylers de Windhawk: temas LCARS o adaptables

No encontré **ningún tema LCARS** para los stylers: búsqueda de código «lcars» en los repos de `ramensoftware` y búsqueda de issues, ambas vacías; la búsqueda web tampoco dio hilos de Reddit.

| Recurso | Licencia | ★ / actividad | Qué ofrece | Encaje |
|---|---|---|---|---|
| [windows-11-taskbar-styling-guide](https://github.com/ramensoftware/windows-11-taskbar-styling-guide) | **Sin licencia** | ★802 · push 2026-12-04 | Guía oficial + 40 temas. Documenta `controlStyles` (target + estilos), `styleConstants`, estados visuales (`Background@InactivePointerOver` con `@CommonStates`), `ImageBrush` con ruta local o URL, XAML en línea con `:=`. | **Solo referencia** de técnica: se escribe un tema propio; no copiar YAML ajeno tal cual. |
| ↳ tema [Bubbles](https://github.com/ramensoftware/windows-11-taskbar-styling-guide/blob/main/Themes/Bubbles/README.md) | ídem | — | `CornerRadius` distinto por esquina (`16,5,5,16`): es la forma de hacer píldoras y remates LCARS redondeados de un solo lado. | Solo referencia |
| ↳ tema [Minecraft Hotbar](https://github.com/ramensoftware/windows-11-taskbar-styling-guide/blob/main/Themes/Minecraft%20Hotbar/README.md) | ídem | — | Usa `ImageBrush` y `LinearGradientBrush`, `CornerRadius=0` y fuente propia: muestra cómo poner imágenes de fondo por elemento (vía para codos no rectangulares). | Solo referencia |
| ↳ tema [Blob](https://github.com/ramensoftware/windows-11-taskbar-styling-guide/blob/main/Themes/Blob/README.md) | ídem | — | El más complejo (135 estilos XAML): `RenderTransform` con `TranslateTransform`/`ScaleTransform`, expresiones `{{...}}` con constantes. | Solo referencia |
| ↳ tema [Command Center](https://github.com/ramensoftware/windows-11-taskbar-styling-guide/blob/main/Themes/Command%20Center/README.md) | ídem | — | Radios y colores parametrizados con constantes (`$R1`, `$R2`); existe la misma familia para Inicio y centro de notificaciones, útil como modelo de tema coherente en los tres stylers. | Solo referencia |
| [windows-11-start-menu-styling-guide](https://github.com/ramensoftware/windows-11-start-menu-styling-guide) | Sin licencia | ★494 · push 2026-12-05 | 36 temas de menú Inicio (SideBySide, Windows10, FullScreen, Command Center…). | Solo referencia |
| [windows-11-notification-center-styling-guide](https://github.com/ramensoftware/windows-11-notification-center-styling-guide) | Sin licencia | ★142 · push 2026-12-04 | 19 temas del centro de notificaciones. | Solo referencia |
| [m417z/UWPSpy](https://github.com/m417z/UWPSpy) + [guía de bbmaster123](https://github.com/bbmaster123/FWFU/blob/main/Guides/uwpspy.md) | GPL-3.0 (UWPSpy) · guía sin licencia | ★645 · 2026-06-05 | Inspector para encontrar los *targets* XAML que se van a estilizar. | Herramienta de trabajo |

**Límites que la guía declara** (afectan el diseño): los estilos se aplican a las barras de todos los monitores por igual; `ImageBrush` no hace mosaico en la barra; los íconos no se pueden volver monocromos en bloque; `Fill` solo sirve en `Rectangle`. La guía también lista **StartAllBack entre las herramientas que entran en conflicto** con el styler: hay que desinstalarlo antes de probar.

---

## 3. Open-Shell: skins LCARS y cómo construir una `.skin7`

| Recurso | Licencia | ★ / actividad | Qué ofrece | Encaje |
|---|---|---|---|---|
| [Open-Shell/Open-Shell-Menu](https://github.com/Open-Shell/Open-Shell-Menu) — `Src/Skins/*` y `Src/Localization/English/SkinTutorial.html` | MIT | ★9530 · release v4.4.198 (2026-05-12) | Fuente de las skins oficiales (`ClassicSkin7`, `Immersive7`, `FullGlass`…), cada una con su `SkinDescription.txt` y `.rc`, y el tutorial de skins dentro del repo. | **Base reutilizable**: partir de una `SkinDescription.txt` oficial es legal y es lo que recomienda el tutorial. |
| [Tutorial «How To Skin a Start Menu»](https://www.classicshell.net/tutorials/skintutorial.html) ([espejo](https://coddec.github.io/Classic-Shell/www.classicshell.net/tutorials/skintutorial.html)) | Documentación de Classic Shell | — | Formato completo: DLL de recursos con un recurso de texto tipo `SKIN` ID=1; `Main_bitmap` con `Main_bitmap_slices_X/Y`; `Main_opacity` (`solid`/`region`/`alpha`/`glass`); `Main_font`, `Main_selection`, `Main_emblem1..10`, variaciones y `OPTION`. Prueba sin recompilar: archivos sueltos `1.txt`, `2.txt`, `12.bmp` en la carpeta Skins (aparece la opción «Custom»). | Solo referencia (imprescindible) |
| [LCARS Tactical \[7 style\] — juniper7 (foro Classic Shell archivado)](https://coddec.github.io/Classic-Shell/www.classicshell.net/forum/viewtopicf0b8.html?f=17&t=8054) | Sin declaración; los gráficos salen del fondo «Starship Atlantis» de TronTrek | 2017-10-27 · 175 descargas | Única skin LCARS encontrada. Hecha para Classic Start Menu 4.3.0. Las variaciones 2–4 exigen escala 100 % o 150 %, exactamente 13 entradas en la columna derecha y la fuente Franklin Gothic Medium Cond. | **Solo referencia** (derechos sin aclarar, frágil). |

**Lo que el formato permite y no**: el menú puede no ser rectangular (modos `region`/`alpha`), pero los píxeles transparentes solo pueden ir en los extremos izquierdo y derecho de cada línea y la zona opaca no puede tener huecos; el área de ítems debe ser opaca; `fullalpha` y `fullglass` **no** existen en `.skin7`. Un codo LCARS en una esquina es viable; un marco con hueco interior, no. Herramienta: Resource Hacker.

---

## 4. Frameworks y plantillas LCARS (geometría, proporciones, paleta)

| Recurso | Licencia | ★ / actividad | Qué ofrece | Encaje |
|---|---|---|---|---|
| [joernweissenborn/lcars](https://github.com/joernweissenborn/lcars) ([demo](https://joernweissenborn.github.io/lcars/)) | MIT | ★370 · push 2021-01-28 | Framework CSS de referencia. `lcars/stylus/lcars_colors.styl` trae la paleta TNG con nombres (ver §5). Barras = 1/3 de la unidad. **Ojo**: la carpeta `lcars/audio/` contiene sonidos que parecen de la serie; el MIT no los libera. | **Base reutilizable** para paleta y proporciones; no tocar el audio. |
| [leonawicz/trekcolors](https://github.com/leonawicz/trekcolors) | MIT (`MIT + file LICENSE`) | ★35 · push 2024-09-19 | Paquete R con las paletas LCARS por año de la ficción (2357, 2369, 2375, 2379) y otras de Star Trek. Fuente contra la que otros verifican sus hex. | **Base reutilizable** (datos de color) |
| [TheLCARS.com — Jim Robertus](https://www.thelcars.com/) y su [guía de colores](https://www.thelcars.com/colors.php) | EULA propio («free to use under my EULA»); © 2020-2026 TheLCARS.com | Activo (v27, sept. 2026) | Plantillas HTML+CSS sin imágenes, tema Classic (TNG/DS9/VOY), Nemesis Blue, Lower Decks, Picard, Voyager. Paletas hex por tema. Es la fuente que casi todos citan para colores y para la elección de Antonio. | **Solo referencia** hasta leer el EULA (no pude abrirlo). Los valores hex sí se pueden usar. |
| [louh/lcars](https://github.com/louh/lcars) | GPL-3.0 | ★251 · push 2026-11-13 | LCARS responsivo en HTML/CSS/JS (Vue): cómo colapsa el marco a distintos tamaños. | Solo referencia (copyleft fuerte; compatible solo si el repo propio es GPL-3) |
| [Aricwithana/LCARS-SDK](https://github.com/Aricwithana/LCARS-SDK) y su [issue #4 «Elbow radii»](https://github.com/Aricwithana/LCARS-SDK/issues/4) | Licencia propia «LCARS SDK License» | ★218 · push 2019-07-19 | SDK histórico. El issue #4 (17 comentarios, con capturas de *Nemesis*) discute la relación entre radio exterior e interior del codo. | Solo referencia |
| [Nishargo/lcars-web-design](https://github.com/Nishargo/lcars-web-design) | MIT | ★0 · creado y push 2026-11-02 | Kit compacto: tokens de geometría (`--bar-h` 90 px, `--col-w` 150 px, `--gap` 8 px, radio exterior elíptico 70×50 px, interior 35×25 px ≈ la mitad), 8 paletas como variables CSS, pitidos Web Audio procedurales. | Base reutilizable **con verificación**: repo nuevo, sin estrellas, sin revisión de terceros; cruzar sus números con trekcolors y thelcars. |
| [dorofino/LCARS-ESP32 — `LCARS_DESIGN_GUIDE.md`](https://github.com/dorofino/LCARS-ESP32/blob/main/LCARS_DESIGN_GUIDE.md) | MIT | ★0 · push 2026-05-30 | Guía de diseño escrita: principios (fondo negro, cálidos para estructura, fríos para datos, asimetría, remates en píldora, mayúsculas), anatomía del codo, constantes de separación y un catálogo de pitidos con frecuencias (ver §6). | Base reutilizable (texto y números), pensada para pantallas chicas |
| [«LCARS Rules» — A. P. Kuzub (like.audio)](https://like.audio/20260708/lcars-rules/) | Sin licencia | 2026-07-08 | Reglas concretas: radio interior del codo = mitad del exterior (44→22, 30→15, 16→8); uniones interiores en ángulo recto; barras redondeadas solo en los extremos; escalera de radios 44/40/30/25/16/15/12/10/8; separación negra de 10 px. | Solo referencia |
| [TEParsons/LCARS](https://github.com/TEParsons/LCARS) | CC0-1.0 | ★36 · push 2024-10-14 | Tema LCARS para Typora en un solo `lcars.css`; usa Teko y Share Tech Mono. | Base reutilizable (CC0), valor limitado |
| [Xiphoseer/htmlcars](https://github.com/Xiphoseer/htmlcars) | MPL-2.0 | ★63 · push 2024-10-29 | Implementación HTML5/SCSS. | Solo referencia |
| [th3jesta/ha-lcars](https://github.com/th3jesta/ha-lcars) | MIT | ★615 · push 2026-12-06 | Tema de Home Assistant, el proyecto LCARS más activo. `src/preamble.yaml` define ~60 colores hex y `src/themes/` 24 variantes (`tng.yaml`, `classic.yaml`, `nemesis_blue.yaml`, alertas…). Acredita colores y fuente a thelcars.com. | **Base reutilizable** para paletas y para el modo «alerta roja/amarilla» |
| [cdcor/LCARS-Generator](https://github.com/cdcor/LCARS-Generator) | Sin licencia | ★14 · push 2024-03-13 | Aplicación web que genera marcos LCARS en SVG. | Solo referencia (un SVG propio generado y redibujado sirve de plantilla) |
| [meWho — Project RITOS / Titan.DS](https://www.mewho.com/ritos/) · [TitanDS-DesktopApp-Releases](https://github.com/meWho3000/TitanDS-DesktopApp-Releases) | Sin licencia | ★32 · push 2026-11-27 | El estándar visual de LCARS interactivo (autor de System 47). App Electron. | Solo referencia visual |

Figma: no encontré ningún kit LCARS con licencia verificable.

---

## 5. Fuentes y paletas

### Fuentes

| Fuente | Licencia | Notas | Encaje |
|---|---|---|---|
| [Antonio](https://fonts.google.com/specimen/Antonio) (`google/fonts/ofl/antonio`, variable 100–700) | OFL-1.1 (`OFL.txt` presente) | Sustituto estándar de Helvetica Ultra Compressed; la usan thelcars.com, ha-lcars, pi-hole-lcars y LCARS-ESP32. | **Base reutilizable** (ya elegida) |
| [League Gothic](https://github.com/theleagueof/league-gothic) (`ofl/leaguegothic`, eje de ancho) | OFL-1.1 | Más comprimida que Antonio en su ancho mínimo; buena para rótulos grandes. | Base reutilizable |
| Big Shoulders Display (`ofl/bigshouldersdisplay`) · [repo](https://github.com/xotypeco/big_shoulders) | OFL-1.1 | Condensada, variable. | Base reutilizable |
| Bebas Neue (`ofl/bebasneue`) · [repo](https://github.com/dharmatype/Bebas-Neue) | OFL-1.1 | Solo mayúsculas, como LCARS. | Base reutilizable |
| Oswald, Teko, Fjalla One, Pathway Gothic One, Barlow Condensed, Saira Extra Condensed (todas en `google/fonts/ofl/`) | OFL-1.1 | Alternativas condensadas para texto de datos más legible. | Base reutilizable |
| [LCARS GTJ2 / GTJ3 — Jens Göttling](https://www.gtjlcars.de/LCARSindex/LCARSFONTS.htm) | «Freeware» según el sitio *(web, en alemán)* | Solo mayúsculas; el autor dice que es la más cercana a Helvetica Ultra Compressed. | Solo referencia (freeware no es licencia libre; no redistribuir) |
| Okuda (Pixel Sagas / Neale Davidson) | Contradictoria: «Personal Use Free» en FontSpace, «Freeware» en FontM | — | Descartar |
| Swiss 911 Ultra Compressed (Bitstream), Helvetica Ultra Compressed (Linotype), Compacta, Tungsten | Comerciales | Las tipografías reales: Compacta Light en la primera TNG, Helvetica Ultra Compressed de mediados de TNG a *Nemesis*, Tungsten en *Picard* ([Memory Alpha](https://memory-alpha.fandom.com/wiki/Star_Trek_fonts)). | Descartar (no redistribuibles) |
| `lcars x32.ttf` (dentro del repo de 2bndy5) | Origen y licencia sin aclarar | — | Descartar |

### Paleta TNG canónica (hex)

Tomada de `lcars_colors.styl` de joernweissenborn/lcars (MIT), coincidente con la lista «TNG 2369» que Nishargo/lcars-web-design dice haber verificado contra trekcolors:

| Grupo | Colores |
|---|---|
| Dorados y naranjas (marco, acciones) | pale-canary `#FFFF99` · golden-tanoi `#FFCC66` · neon-carrot `#FF9933` · atomic-tangerine `#FF9900` · orange-peel `#FF9966` · sandy-brown `#EE9955` |
| Azules (datos) | anakiwa `#99CCFF` · periwinkle `#CCDDFF` · blue-bell `#9999CC` · danub `#6688CC` · mariner `#3366CC` · bahama-blue `#006699` · indigo `#4455BB` · dodger-blue `#5599FF` |
| Violetas y rosas (navegación) | lilac `#CC99CC` · melrose `#9999FF` · hopbush `#CC6699` · lavender-purple `#9977AA` · cosmic `#774466` · eggplant `#664466` |
| Rojos y marrones (alerta, ingeniería) | chestnut-rose `#CC6666` · red-damask `#DD6644` · medium-carmine `#AA5533` · bourbon `#BB6622` · rust `#BB4411` · tamarillo `#882211` · red-alert `#EE1100` |
| Fondo | negro `#000000` |

Paleta «Classic» de [thelcars.com/colors.php](https://www.thelcars.com/colors.php) (alternativa más apagada): african-violet `#BAA4E5` · almond `#D29B7F` · almond-creme `#FCC19F` · barley `#EDB378` · bluey `#8899FF` · brown `#895129` · butterscotch `#EA9C72` · dirty-mauve `#7A506D` · dusty-mauve `#9D698A` · lilac `#8A72A7` · mars `#FF2200` · orange `#EB943A` · red `#CF4F4F` · subdued-sienna `#C47D69` · true-mauve `#C082A9`. La misma página da Nemesis Blue, Lower Decks, Picard y Voyager.

Las dos fuentes no coinciden entre sí: son reconstrucciones de fans, no una especificación de Okuda. Hay que elegir una y fijarla.

---

## 6. Sonidos

| Recurso | Licencia | Qué ofrece | Encaje |
|---|---|---|---|
| [Sinclair Studios — «Voyager computer beeps»](https://sinclairstudios.net/voyager-computer-beeps) | Sin licencia (artículo) | El único análisis de frecuencias que encontré. Cada pitido son **dos senoidales**: 1136 Hz a nivel 1,0 y 1041 Hz (razón 11/12) a nivel 0,5; esa pareja da el batido característico. Ataque lineal de 15 ms, caída exponencial con τ = 0,06 s, cola de 0,4 s. Rejilla de 62,5 ms (fusas a 120 bpm). Notas restringidas a una pentatónica (clases 1, 3, 6, 8, 10; MIDI 73–97). Trae secuenciador en la página y exporta WAV. | **Solo referencia** — los parámetros son hechos y se pueden reimplementar; el código no. |
| [dorofino/LCARS-ESP32 — §9 «Audio Design»](https://github.com/dorofino/LCARS-ESP32/blob/main/LCARS_DESIGN_GUIDE.md) | MIT | Catálogo: pulsación 1760 Hz/60 ms; navegación 880 Hz/80 ms; confirmación 1200→1800 Hz (60+80 ms, pausa 30 ms); alerta 1400 Hz ×3 (50 ms, pausas 30 ms); arranque 880→1320→1760→2200 Hz. Rango general 800–2400 Hz, tonos de 50–150 ms. | **Base reutilizable** |
| [sfc-gh-dfreriks/lcars-computer — `voice.py`](https://github.com/sfc-gh-dfreriks/lcars-computer) | Sin licencia | Timbre «vítreo»: senoidal + 2.º armónico a 0,25 + 3.º a 0,08. Secuencias: acuse 1318,5→1975,5 Hz; terminado 1046,5→1318,5→1568 Hz; error 392→370 Hz (140 y 220 ms); escucha 1760 Hz/70 ms. | Solo referencia (los números se pueden reusar; el código no) |
| [Nishargo/lcars-web-design — `references/animations.md`](https://github.com/Nishargo/lcars-web-design) | MIT | `lcarsBeep`: senoidal de 1600 Hz con caída exponencial de tono al 60 % en 50–60 ms; 2200 Hz para confirmar; 900 Hz para denegar; sirena 600↔900 Hz para alerta roja. | Base reutilizable (con la reserva del §4) |
| [grumdrig/jsfxr](https://github.com/grumdrig/jsfxr) | Unlicense | ★282. Generador de efectos en el navegador; exporta WAV. | Herramienta: lo generado es propio |
| [increpare/bfxr2](https://github.com/increpare/bfxr2) | MIT | ★367 · push 2026-11-18. Sucesor de bfxr, más formas de onda. | Herramienta |
| Freesound, sonidos CC0 sueltos: [Retro Sci Fi Computer (notKlaatu)](https://freesound.org/people/notKlaatu/sounds/260103/), [Minimalist Sci-Fi UI Cancel](https://freesound.org/people/plasterbrain/sounds/423167/) y [Error](https://freesound.org/people/plasterbrain/sounds/423166/) (plasterbrain), [Sci Fi Interface (Jofae)](https://freesound.org/people/Jofae/sounds/367997/) | CC0 *(web)* | Pitidos de interfaz generados con Audacity/ChipTone; evocan sin ser de la serie. | Base reutilizable (confirmar la etiqueta CC0 en cada ficha al descargar) |
| [TrekCore — audio de computadora](https://www.trekcore.com/audio/computer/), [LCARSCom.Net](http://www.levelsevenaccess.com/lcars/sounds.htm), [esquema «Star Trek LCARS» en WinCustomize](https://www.wincustomize.com/explore/sound_schemes/83), `lcars/audio/` de joernweissenborn | Audio de la serie (CBS/Paramount) | Muestras originales y esquemas de sonido de Windows ya armados. | **Solo referencia** para analizar; **no redistribuir** |

**Receta que se desprende** (mía, a partir de las cuatro fuentes): senoidal en 1000–2200 Hz, un segundo parcial cercano (razón ~11/12) o armónicos débiles, ataque de 5–15 ms, caída exponencial corta, duración de 50–150 ms, secuencias de 2–3 notas separadas ~30–60 ms; subir una quinta = éxito, tonos graves que bajan = error.

---

## 7. Fecha estelar

| Convención | Fórmula | Fuente | Nota |
|---|---|---|---|
| **TNG lineal «de fans»** (la más usada en calculadoras) | `SD = 1000 × (año − 2323) + 1000 × (día_del_año − 1 + fracción_del_día) / días_del_año` | [Wikipedia: Stardate](https://en.wikipedia.org/wiki/Stardate), calculadoras varias | Época 1 de enero de 2323; 2364 da 41xxx. Para una fecha de hoy da un número **negativo** (≈ −296 000 en 2026). No es canon: la guía de guionistas de 1987 solo fija los dígitos por temporada. |
| **TNG con desfase** | la misma, sumando un desfase fijo al año (p. ej. +340, de modo que 2025 → 2365) | [ConvMaster](https://www.convmaster.com/en/practical/stardate/) | Da un valor «de la época de la serie» (4xxxx) para el reloj de hoy. El desfase es arbitrario. |
| **TrekGuide** (ajuste a episodios) | `SD = (t − 2318-07-05 12:00) / 34 367,0564 s` — equivale a 918,23186 fechas por año de 365,2422 días; 1 fecha = 0,397766856 días | [TrekGuide: Stardates](https://trekguide.com/Stardates.htm); constantes del script en [este gist](https://gist.github.com/bendspoons/6c8aa9d4985069af6d6875f3b5632b59) | Anclas: «Data's Day» 44390.1 (nov. 2366) y «Homestead» 54868.6 (6 abr. 2378). Para fechas actuales TrekGuide propone `YYMM.DD` con YY = año − 1900 (11 sep. 2001 → 10109.11). |
| **Star Trek Online** | `SD = 1000 × (años transcurridos desde 1922-05-25)` | [Decimal Time](https://decimaltime.blogspot.com/p/stardates.html), Wikipedia | La época está inferida por fans, sin fuente oficial de Cryptic. Para el 5 de diciembre de 2026 da ≈ 104531 (cálculo mío: 104 años + 194 días). |
| **TOS (TrekGuide)** | 2635,10833 fechas por año desde 2265-04-25 00:00 | TrekGuide | Fuera del alcance TNG. |
| **Kelvin (películas de 2009)** | `AAAA.xx`, con xx = día del año / 365 | TrekGuide | Trivial y legible. |

Repos con implementación para contrastar: [pioz/stardate](https://github.com/pioz/stardate) (MIT, ★10), [NicolasFlandrois/Stardate](https://github.com/NicolasFlandrois/Stardate) (MIT, ★8), [philekiert/stardate-calculator](https://github.com/philekiert/stardate-calculator) (MIT, ★10, push 2026-03-29), [zeroturnaround/stardate-converter](https://github.com/zeroturnaround/stardate-converter) (MIT, ★20, archivado). Ninguna fórmula ocupa más de tres líneas de Lua: conviene escribirla propia en el script de Rainmeter. En el foro de Rainmeter solo hay [un hilo de 2012](https://forum.rainmeter.net/viewtopic.php?t=12401) sin código.

---

## 8. Otras barras y shells para Windows

Ninguna tiene tema LCARS: busqué «lcars» en los issues de Seelen-UI, YASB, yasb-themes y Zebar, y en el código de yasb-themes, sin resultados.

| Recurso | Licencia | ★ / actividad | Tecnología | RAM aproximada | Encaje |
|---|---|---|---|---|---|
| [amnweb/yasb](https://github.com/amnweb/yasb) + [yasb-themes](https://github.com/amnweb/yasb-themes) | MIT | ★5901 · v2.0.9 (2026-11-27) · temas ★473 | Python + Qt6, estilos en CSS | ~88 MB en reposo según un usuario ([issue #927](https://github.com/amnweb/yasb/issues/927)); 50–150 MB según prensa | Solo referencia: más pesada que Windhawk + Rainmeter y duplica la barra |
| [glzr-io/zebar](https://github.com/glzr-io/zebar) | GPL-3.0 | ★3151 · v3.3.1 (2026-03-16) | Tauri + WebView2; widgets en HTML/CSS/JS | ~50–75 MB **por widget**; un informe reciente de fuga hasta 1,2 GB con el proveedor de bandeja ([issue #330](https://github.com/glzr-io/zebar/issues/330)) | Descartar por consumo, aunque es donde más fácil se portaría un LCARS en CSS |
| [eythaann/Seelen-UI](https://github.com/eythaann/Seelen-UI) | AGPL-3.0 | ★18817 · v2.8.12 (2026-12-02) | Tauri + WebView2 por módulo | Cifras dispares: ~85 MB (una reseña) a 350–650 MB (README de un competidor) | Descartar (pesada y AGPL) |
| [lively-community/lively](https://github.com/lively-community/lively) | GPL-3.0 | ★20336 · push 2026-12-02 | Fondo animado; acepta una página web | 120–280 MB en reposo; 250–500 MB con página web interactiva (fuentes no primarias) | Descartar para el marco; Rainmeter lo hace con una fracción |
| [TranslucentTB](https://github.com/TranslucentTB/TranslucentTB) | GPL-3.0 | ★21087 · push 2026-12-04 | Nativo C++ | ~9 MB de memoria privada, 51–65 MB de *working set* ([prueba](https://translucenttb.dev/docs/performance/)) | Descartar: redundante con el taskbar styler, y la guía de Windhawk lo cita como posible conflicto |
| [dyeabel/LCARS](https://github.com/dyeabel/LCARS) | Sin licencia | ★1 · 2026-09-15 | Anfitrión nativo (Rust) que pone la interfaz Titan.DS de meWho detrás de los íconos del escritorio | No medido | Solo referencia (misma idea que el proyecto, pero basada en material sin licencia) |
| [williamlowrimore/desktop-theme](https://github.com/williamlowrimore/desktop-theme) | Sin licencia | ★6 · 2025-12-09 | App Java: tema LCARS de escritorio para Windows 11, proyecto de curso | No medido | Solo referencia |
| [LCARSx32/Main-LCARS-x32-Project](https://github.com/LCARSx32/Main-LCARS-x32-Project) | Apache-2.0 **o** GPL-3.0 (doble) | ★31 · 2018-06-18 | Reemplazo histórico del shell de Windows en Visual Basic | No medido | Solo referencia (abandonado) |
| Temas de alto contraste LCARS para Windows 11 ([hilo en ElevenForum](https://www.elevenforum.com/t/my-high-contrast-themes-based-on-star-trek-lcars.13260/)) | No comprobada | ~2023 | Archivos `.theme` de alto contraste con colores LCARS: recolorea ventanas clásicas sin ningún proceso residente | 0 MB | Solo referencia; idea barata para lo que los stylers no alcanzan |

Referencia de consumo de la pila elegida: Rainmeter suele ir de 20 a 50 MB con pocas skins (fuentes no primarias).

---

## 9. Cursores, íconos y escritorios Linux

| Recurso | Licencia | ★ / actividad | Qué ofrece | Encaje |
|---|---|---|---|---|
| RW Designer: [Star Trek Insignia](https://www.rw-designer.com/cursor-set/star-trek-insignia) (2013), [Star Trek Aero](https://www.rw-designer.com/cursor-set/star-trek-aero) (2010) | «Release to Public Domain» *(web)* | — | Juegos de cursores `.cur`/`.ani` con insignias de la Flota. No son LCARS; no encontré ningún juego de cursores propiamente LCARS. | Solo referencia: la insignia delta es marca registrada, la etiqueta de dominio público del autor no la libera |
| Temas «Star Trek LCARS» de Dana Theme Design en Internet Archive ([p. ej. danalc11](https://archive.org/details/danalc11)) | Sin licencia; incluyen sonidos de la serie | 2000–2001 | Paquetes para Windows 95–XP con cursores, íconos, fondos y sonidos. | Solo referencia histórica |
| [PaulGamerBoy101/Star-Trek-Cursors](https://github.com/PaulGamerBoy101/Star-Trek-Cursors) | Sin licencia | ★0 · 2025-09-01 | Cursores. | Descartar |
| [Sjengstah/lcars-desktop](https://github.com/Sjengstah/lcars-desktop) | GPL-3.0 | ★1 · push 2026-10-29 | LCARS para KDE Plasma 6: tema global, monitor del sistema, centro de control y de notificaciones, superposición de audio, **juego de íconos**. El autor avisa que es código generado en su mayoría por IA y sin soporte. | Solo referencia visual, la más cercana al alcance del proyecto (barra + notificaciones + monitor) |
| [lcarsde/lcarsde](https://github.com/lcarsde/lcarsde) | GPL-2.0 | ★153 · push 2026-10-15 · declarado sin mantenimiento | Entorno de escritorio LCARS completo para Linux (gestor de ventanas, barra de estado, menú). | Solo referencia: cómo resuelve marcos de ventana y barra |
| [wim66/lcars-conky](https://github.com/wim66/lcars-conky) | Sin licencia | ★2 · push 2026-07-30 | Conky LCARS: el equivalente directo de una skin de Rainmeter. | Solo referencia |
| [LioHeimberg/omarchy-lcars-theme](https://github.com/LioHeimberg/omarchy-lcars-theme) | Sin licencia | ★4 · push 2026-08-29 | Tema LCARS para Omarchy (Hyprland). | Solo referencia |
| [actionless/awesome_config](https://github.com/actionless/awesome_config) | GPL-3.0 | ★237 · push 2026-11-13 | Configuración de AwesomeWM con tema LCARS. | Solo referencia |
| [LCARS-Desktop (KDE Store)](https://store.kde.org/p/1006793/) y [ConkyLCARS en Pling](https://www.pling.com/find?search=lcars) | No comprobada | 2008 / 2016 | Temas GTK/Metacity antiguos y un conky. | Solo referencia histórica |
| [prefect421/es-theme-lcars-p42](https://github.com/prefect421/es-theme-lcars-p42) | CC0-1.0 | ★29 · push 2024-03-13 | Tema TNG para EmulationStation, con recursos gráficos en CC0. | Base reutilizable (pendiente de revisar qué gráficos trae) |

No hallé ningún paquete de íconos LCARS para Windows con licencia libre.

---

## Top 5 recomendado para este proyecto

1. **[Guías de estilo de Windhawk](https://github.com/ramensoftware/windows-11-taskbar-styling-guide)** (barra, Inicio, notificaciones) — no hay tema LCARS que copiar, así que los temas Bubbles (radio por esquina), Minecraft Hotbar (`ImageBrush`) y Command Center (constantes compartidas entre los tres stylers) son el manual práctico para escribir el propio.
2. **[2bndy5/LCARS-Door-Rainmeter-Skin](https://github.com/2bndy5/LCARS-Door-Rainmeter-Skin)** — única skin LCARS de Rainmeter con licencia MIT y actividad reciente; aporta medidores, `Colors.inc` y el flujo de CI que empaqueta el `.rmskin`, descartando sus binarios y su fuente.
3. **[joernweissenborn/lcars](https://github.com/joernweissenborn/lcars) + [leonawicz/trekcolors](https://github.com/leonawicz/trekcolors)** — ambos MIT: paleta TNG con nombres y hex, y proporciones de barras y codos, redistribuibles sin fricción en un repo público.
4. **[Sinclair Studios «Voyager computer beeps»](https://sinclairstudios.net/voyager-computer-beeps) + [guía de LCARS-ESP32](https://github.com/dorofino/LCARS-ESP32/blob/main/LCARS_DESIGN_GUIDE.md)** — entre los dos dan frecuencias, parciales, envolvente y un catálogo por acción: lo necesario para sintetizar sonidos propios y no depender de audio de la serie.
5. **[Open-Shell: `SkinTutorial.html` y `Src/Skins`](https://github.com/Open-Shell/Open-Shell-Menu)** — MIT; formato documentado y skins oficiales como punto de partida legal para una `.skin7` LCARS, con el modo de prueba de archivos sueltos (`1.txt`).

Mención aparte: para la fecha estelar, la tabla del §7 basta; la decisión pendiente es de convención (TNG con desfase o TrekGuide), no de código.

---

## No comprobado

- **EULA de thelcars.com**: la página dice que las plantillas son gratuitas «bajo mi EULA», pero la URL que probé devolvió 404 y no hallé el texto. No sé si permite redistribuir o derivar.
- **Licencia de Droptop Four**: el repo no declara ninguna y la portada no la muestra. Un repo de terceros cita CC BY-NC-SA 3.0 para una app de ejemplo del mismo autor; eso no confirma la de la suite.
- **Funcionamiento real** de cualquier skin o tema en Windows 11 25H2 (build 26200) con Rainmeter 4.5.28, Windhawk 1.7.3 u Open-Shell 4.4.198: no instalé ni ejecuté nada. En particular, no sé si la skin de 2bndy5, la de Jefson o «LCARS Tactical» cargan hoy.
- **Cifras de RAM**: todas son de terceros (un issue, reseñas, páginas de proveedores) y con métodos distintos; ninguna la medí. Las de Lively, Seelen UI y Rainmeter vienen de sitios de baja autoridad.
- **Contenido exacto de los temas de Windhawk**: revisé por patrones los README de cinco temas (Blob, Bubbles, Minecraft Hotbar, Squircle, Command Center), no los cuarenta, y no confirmé si el styler acepta geometrías `Path` o recortes (`Clip`) en XAML. No aparecen en esos cinco temas.
- **Hilo de ElevenForum** (temas de alto contraste LCARS): la página devolvió 403; solo conozco el resumen del buscador.
- **Reddit** (r/Rainmeter, r/startrek, r/desktops, r/Windhawk): el buscador no devolvió ningún hilo y no consulté Reddit directamente. Puede haber montajes LCARS que no vi.
- **Wallpaper Engine**: existen fondos LCARS en Steam Workshop (p. ej. «LCARS Star Trek Animated Desktop V6.1», 356 MB); no revisé licencias ni consumo, y varios fueron retirados por Steam.
- **Licencias de los recursos de DeviantArt, KDE Store/Pling, RW Designer y Freesound**: son las que muestra cada ficha según el buscador o el resumen de la página; no abrí cada ficha individual de Freesound ni de Pling.
- **Fuentes LCARS GTJ**: «freeware» según el sitio del autor, en alemán; no leí el texto legal completo.
- **Origen del audio en `lcars/audio/` de joernweissenborn**: por los nombres (`red_alert`, `tactinput_acknowledge`) parece de la serie; no lo escuché ni hallé declaración de procedencia.
- **Nishargo/lcars-web-design**: sus valores dicen estar verificados contra trekcolors; comprobé que la lista 2369 coincide con la de joernweissenborn, no contra el paquete R directamente.
- **Época de Star Trek Online** (25 de mayo de 1922): inferida por fans; sin fuente oficial.
- **Figma, GitLab y VisualSkins más allá del espejo de Jefson**: sin resultados útiles en las búsquedas hechas; no es prueba de que no exista nada.
- **Repos de calculadoras de fecha estelar**: verifiqué licencia y actividad, no qué fórmula implementa cada uno.
