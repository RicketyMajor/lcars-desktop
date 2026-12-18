# Investigación: el centro de la pantalla principal y diseños para dos pantallas

Fecha: 2026-12-06. Continúa `investigacion-pantalla2-fondo.md` (técnica multimonitor, fondo, licencias de imágenes).
Solo lectura: no se instaló ni cambió nada. Marcas: **[visto]** lo vi en la imagen · **[doc]** documentación ·
**[código]** Rainmeter `v4.5.28.3936` · **[estimado]** cálculo sin medir.

Punto de partida: el negro se queda. El problema es el vacío del centro del monitor principal. Presupuesto: ≤ 40 MB
de memoria privada para toda la capa (hoy ~18 MB) y < 1 % de CPU; una skin cuesta al menos ancho × alto × 4 bytes.

## 1. Qué ponen en el centro: 15 capturas vistas

Descargadas a una carpeta vacía del scratchpad y abiertas una por una. Las de DeviantArt son la vista previa que
entrega su oEmbed (≈ 1200 px de ancho). No son 15 escritorios equivalentes: la 3 es una ventana de aplicación, la 5
un panel angosto y la 6 un tutorial de paneles; cuentan como referencia de composición.

| # | Fuente | Qué hay en el centro [visto] | Cómo se integra con el marco |
|---|---|---|---|
| 1 | [Drache93/omarchy-lcars](https://github.com/Drache93/omarchy-lcars) (MIT, Linux) | Nada decorativo: las ventanas reales (monitor de sistema, terminales) en mosaico | El marco rodea las ventanas; cada una con borde redondeado propio |
| 2 | [zdanee/lcars-voyager](https://github.com/zdanee/lcars-voyager) (GPL-3, Linux) | Foto de un personaje de la serie con viñeta | Marco de cuatro codos alrededor; el centro es el fondo de pantalla |
| 3 | [Snapwave333/lcars-desktop](https://github.com/Snapwave333/lcars-desktop) (sin licencia, Tauri) | Título gigante «LCARS DESKTOP», subtítulo y un panel funcional con archivos | Columnas de botones a ambos lados; barras finas de color sobre el título |
| 4 | [Sjengstah/lcars-desktop](https://github.com/Sjengstah/lcars-desktop) (GPL-3, KDE) | Emblema delta de la Flota, grande, como fondo texturado | No se integra: el marco LCARS es solo un panel de diagnóstico arriba a la izquierda |
| 5 | [tomhumbert/lcars-desktop](https://github.com/tomhumbert/lcars-desktop) (GPL-3, Conky) | Datos: secciones tituladas de CPU, memoria, GPU, disco, procesos y una consola | Columna de bloques con valores a la izquierda; todo dentro de un solo marco |
| 6 | [2bndy5/LCARS-Door](https://github.com/2bndy5/LCARS-Door-Rainmeter-Skin) (MIT, Rainmeter) | Globo de alambre, clima y calendario; delta como botón; nebulosa de fondo | Ventanas emergentes con marco propio de bloques de color |
| 7 | [Jefson v2.5.1](https://www.deviantart.com/jefson/art/LCARS-for-Rainmeter-v2-5-1-Reupload-Jan-29-2017-660304000) (Rainmeter) | Sello de la Federación + «THE LCARS COMPUTER NETWORK · AUTHORIZED ACCESS ONLY» + bloque de números | Un codo interior envuelve el sello; columnas de botones numerados a los lados |
| 8 | [idahoprime](https://www.deviantart.com/idahoprime/art/LCARS-Rainmeter-screenshot-489115950) (fondo estático + Rainmeter) | Núcleo de curvatura vertical, flanqueado por gráficas de CPU, discos y temperaturas | Marco anidado: dos bahías con codos; bloques numerados entre ellas |
| 9 | [T-Coder](https://www.deviantart.com/t-coder/art/LCARS-Desktop-With-Wallpaper-149750499) (Rainmeter, 2010) | Esquema de una nave en planta, en líneas amarillas, con el uso de cada disco conectado por líneas a partes de la nave | El esquema ocupa la bahía inferior; arriba, gráficas y lanzadores |
| 10 | [ramonrod55](https://www.deviantart.com/ramonrod55/art/Star-Trek-LCARS-DS-Rainmeter-908970505) (dos monitores) | Izquierda: ficha de personal con foto, escáner médico, naves. Derecha: corte lateral de la nave (MSD), clima, núcleo | Cada monitor tiene su propia composición; marco gris, todo lleno, sin vacío |
| 11 | [DJohnson1](https://www.deviantart.com/djohnson1/art/Rainmeter-screenshot-900331771) (Rainmeter) | Dos «análisis» seudocientíficos: hélice de ADN con cifras y una molécula 3D | Paneles con codo propio en el centro; clima a la izquierda, lanzadores y notas a la derecha |
| 12 | [pashaak, LCARS System 3](https://www.deviantart.com/pashaak/art/newest-screenshot-LCARS-SYSTEM-3-810500993) | Sello de la Federación + nombre de la «red» familiar + «AUTHORIZED ACCESS ONLY» + bloque de números | Igual que la 7: codo interior y columnas de botones |
| 13 | [Jefson v2.1](https://www.deviantart.com/jefson/art/LCARS-for-Rainmeter-v2-1-358937078) | Reloj gigante arriba y una foto del usuario (pase de diapositivas) enmarcada | El marco es el de la foto |
| 14 | [Jefson 2012](https://www.deviantart.com/jefson/art/LCARS-for-Rainmeter-302634203) (azul) | Gráficas de red e información de wifi entre corchetes; reloj grande arriba; la mitad izquierda queda negra | Bahías apiladas con codos repetidos |
| 15 | [Jefson v2.5 WiP](https://www.deviantart.com/jefson/art/LCARS-for-Rainmeter-v2-5-WiP-549935418) | Dibujo isométrico del «núcleo del computador» con líneas que llevan a los datos reales (sistema, CPU, memoria, GPU) | Bahía con codo propio; columnas de botones a la izquierda |

**Recuento** (una captura puede caer en varios):

| Patrón | Cuántas | Cuáles |
|---|---|---|
| Datos reales en el centro (gráficas, listas, ventanas) | 8 | 1, 3, 5, 6, 8, 9, 14, 15 |
| Marco anidado: codos y bahías interiores que parten el centro | 8 | 7, 8, 9, 11, 12, 13, 14, 15 |
| Objeto de ingeniería o nave (núcleo, corte, planta) | 4 | 8, 9, 10, 15 |
| Texto grande de identidad («…NETWORK», «AUTHORIZED ACCESS ONLY», título) | 3 | 3, 7, 12 |
| Emblema (sello de la Federación o delta) | 3 | 4, 7, 12 |
| Foto o fondo enmarcado | 3 | 2, 10, 13 |
| Bloques de números de relleno | 4 | 7, 8, 12, 15 |
| Gráfico seudocientífico («Okudagrama»: ADN, molécula, escáner) | 2 | 10, 11 |
| Reloj gigante | 2 | 13, 14 |
| Globo de alambre | 1 | 6 |
| Centro negro vacío | 0 | (la 14 deja media pantalla negra) |
| Campo de estrellas, planeta girando o barrido de sensores | 0 | — |

Lo que se saca:
1. Alonso tiene razón: ninguna deja el centro vacío, y 9 de 15 lo llenan con material de la serie (emblema, nave,
   núcleo, personajes). Eso es justo lo que este repo no puede publicar.
2. Lo que quita el vacío no es tanto el dibujo como el **marco anidado**: un segundo codo que crea una bahía, con un
   título. Aparece en 8 y es geometría pura.
3. El mejor patrón es **dibujo + líneas hacia datos reales** (9 y 15): el dibujo deja de ser adorno. La 15 lo hace
   con el propio computador, no con la nave.
4. Estrellas, planetas y barridos no aparecen: son ideas nuestras, no una convención del género.

## 2. Cada patrón: fidelidad, costo y si se puede publicar

Costos [estimado]. Una bahía central de 1100×650 px ≈ 2,9 MB; partida en dos o tres skins, menos. Estático =
`Update=-1`, 0 % de CPU. Las skins van «en el escritorio»: una ventana encima las tapa, así que lo animado gasta
aunque no se vea.

| Patrón | Fidelidad TNG | Costo en Rainmeter | Publicable | Alternativa original con el mismo efecto |
|---|---|---|---|---|
| Marco anidado + título | Alta: así son los paneles | Estático, 1–3 MB | Sí | Es geometría; texto propio («MAIN COMPUTER · ACCESS GRANTED», nombre del equipo) |
| Emblema | Alta | Una imagen, 1–2 MB | **No** (marca de Paramount) | Ninguna con el mismo efecto. Un sello propio sería inventar una marca; mejor el título |
| Nave o corte (MSD) | Muy alta | Estático | **No** | **Esquema del propio PC**: bloques por núcleo, bancos de memoria, una «bahía» por disco, GPU, enlace de red, con líneas a los valores reales. Es la captura 15 hecha original |
| Núcleo de curvatura | Alta | Estático, o a pasos de 1 s | Zona gris: es un diseño reconocible | Una columna abstracta de píldoras que se llenan con la carga de CPU; sin imitar la forma del núcleo |
| Okudagrama seudocientífico | Alta (casi todos los paneles de fondo lo eran) | Estático gratis; animado a 1 s bajo | Sí si se genera | Rejilla de cifras + barras + curva hecha con el historial real de CPU (`Line`); el `Ambient` actual es el germen |
| Datos reales | Media-alta | Los de `Telemetry`, ya pagados | Sí | Ya existe; es moverlos o ampliarlos |
| Bloques de números | Alta | 0 estático | Sí | Ya existe (`Ambient`, numeración de lanzadores) |
| Reloj gigante | Baja-media | ≈ 0 | Sí | **Cronómetro orbital**: un «sistema estelar» de órbitas concéntricas donde cada cuerpo marca hora, minuto y día; se redibuja una vez por minuto |
| Barrido de sensores | Media | A pasos de 1–5 s, ≈ 0; fluido, caro | Sí | Anillo de 24–60 segmentos donde avanza uno encendido |
| Foto o fondo enmarcado | Baja | 0 en Rainmeter si es fondo de Windows | Solo con imagen propia o libre | Campo de estrellas procedural dentro de la bahía (ver el otro documento) |
| Planeta girando | Media | Caro: secuencia de mapas de bits y `Update` bajo | Solo si se genera | No vale lo que cuesta; lo cubre el cronómetro orbital |

## 3. Diseños para dos pantallas, de igual a igual

Memoria privada estimada sobre los ~18 MB actuales; todas caben en 40 MB. Ninguna pasa de ≈ 0,1 % de CPU si lo
animado va a pasos de 1 s o más.

| Diseño | Principal | Centro del principal | Secundaria | Memoria extra | Riesgos |
|---|---|---|---|---|---|
| **U · idea de Alonso**: funcional + ambiental | Todo lo funcional (marco, lanzadores, telemetría, cabecera) | No lo define: hay que sumarle una pieza de centro (U+N, U+P) | Skin propia, casi solo estética: marco distinto, Okudagrama generado, cronómetro orbital, barrido a pasos. Se carga solo si hay segundo monitor | +3–6 MB | Lo ambiental animado gasta aunque no se mire: tenerlo a pasos lentos. Por sí sola no arregla el vacío |
| **A · estación auxiliar estática** (anterior) | Igual que hoy | Sigue vacío | Marco espejado, esquema del PC, cronómetro, zonas horarias | +3–6 MB | No responde la queja principal; el esquema del PC queda en la pantalla que menos se mira |
| **B · visor** (anterior) | Igual que hoy | Sigue vacío | Estrellas procedurales y marco mínimo | +1–2 MB | Ídem; y las estrellas no son convención del género |
| **C · ingeniería** (anterior) | Marco y lanzadores | **Más vacío**: se lleva la telemetría | Telemetría ampliada | +2–4 MB | Empeora el problema. Descartar |
| **N · marco anidado** | Hoy + un codo interior que crea una bahía con título y bloques numerados | Bahía titulada, sin dibujo | La que se elija (U, A o nada) | +1–3 MB | Si queda solo marco, puede verse como una caja vacía con borde |
| **P · núcleo del PC** | Hoy + bahía central con el esquema del propio PC y líneas a los valores | Dibujo original conectado a datos reales | La de U | +3–6 MB en el centro | Es el que más trabajo de diseño pide. Las medidas son por skin: o el esquema absorbe `Telemetry`, o se duplican medidas (más CPU), o las líneas llegan a la skin vecina |
| **V · centro como visor** | Hoy + bahía central con cronómetro orbital o barrido | Pieza ambiental | Estación con telemetría (como C) | +3–5 MB | Pone lo ambiental en la pantalla de trabajo y los datos lejos: al revés de lo que pide Alonso |

Lectura: U y N/P no compiten, se suman. U decide el reparto entre pantallas; N o P deciden el centro. A y B quedan
absorbidas por U (son variantes de qué poner en la secundaria). C y V van contra lo pedido.

### Técnica: la skin de la pantalla 2 aparece solo si hay segundo monitor

En el layout la skin va con `Active=0` y posición `0@2`. Una guarda vive en una skin que siempre está cargada y ya
se actualiza cada segundo (`Header`, `Update=1000`):

```ini
[mMonitors]
Measure=SysInfo
SysInfoType=NUM_MONITORS
UpdateDivider=5
IfCondition=mMonitors > 1
IfTrueAction=[!ActivateConfig "LCARS\Aux" "Aux.ini"]
IfFalseAction=[!DeactivateConfig "LCARS\Aux"]
```

- `NUM_MONITORS`: «The number of display monitors currently active» [doc:
  [SysInfo](https://docs.rainmeter.net/manual/measures/sysinfo/)]. Viene con Rainmeter. Alternativa sin él: un
  `Calc` con `Formula=#VSCREENAREAWIDTH# - #PSCREENAREAWIDTH#` y `DynamicVariables=1` (mayor que 0 si hay más
  escritorio que el primario); Rainmeter recalcula esas variables en cada skin al recibir `WM_DISPLAYCHANGE`
  [código: `System.cpp`, `Skin::OnDelayedMove`].
- Las acciones saltan solo al cambiar el resultado: «The action is executed only once when the condition becomes
  "true"» [doc: [IfConditions](https://docs.rainmeter.net/manual/measures/general-options/ifconditions/)]. No se
  repiten cada 5 s.
- `!ActivateConfig` «Activates a skin», `!DeactivateConfig` «Deactivates a skin» [doc:
  [Bangs](https://docs.rainmeter.net/manual/bangs/)]. Desactivada no ocupa memoria ni CPU.
- `!Hide`/`!Show` es peor aquí: la skin oculta sigue cargada, conserva su memoria y sigue actualizando medidas (el
  temporizador llama a `Update` sin mirar si está oculta) [código: `Skin.cpp`]. Solo conviene si se quiere que
  reaparezca sin parpadeo.
- Costo de la guarda: una medida cada 5 s. Despreciable.
- Hace falta porque, sin ella, `@2` con el monitor ausente cae sobre el primario (ver el otro documento).
- Con varias skins en la pantalla 2: ponerlas en un grupo y usar `!DeactivateConfigGroup`; para activarlas, una
  línea por skin. En modo «duplicar» hay un solo escritorio y la guarda da 1.

## 4. Recomendación

**U + N ahora, con P como segundo paso.** Tomar el reparto de Alonso tal cual (principal funcional; secundaria
ambiental con skin propia que se activa sola con la guarda) y resolver el centro del principal con un marco
anidado: un codo interior que abre una bahía titulada con bloques numerados y texto de identidad propio. Es lo que
hacen 8 de las 15 capturas, es lo más fiel a TNG, es estático (0 % de CPU, 1–3 MB) y no toca nada de Paramount.
Dentro de esa bahía, el paso siguiente es el esquema del propio PC con líneas a los valores reales (P): da el
efecto del corte de la nave o del emblema sin copiarlos y convierte el centro en algo cierto. En la secundaria:
marco distinto (espejado), Okudagrama generado y cronómetro orbital a pasos de un minuto; el barrido, solo a pasos.
Descartaría C y V, y dejaría las estrellas como opción menor dentro de la secundaria, no como solución del centro.

Riesgos: el centro solo se ve con el escritorio despejado, así que no vale gastar en animarlo; P pide decidir qué
skin es dueña de las medidas; el orden de monitores puede cambiar y mandar la skin auxiliar a la otra pantalla; el
alcance («varios monitores: fuera») hay que actualizarlo en overview, spec y `decisions/log.md`.

## No comprobado

- Nada se probó en Rainmeter: ni la guarda, ni el orden de carga, ni qué hace `!DeactivateConfig` sobre una skin
  que no está cargada, ni si la condición dispara su acción en la primera evaluación.
- La muestra es de 15 y está sesgada a lo que tiene captura pública fácil de bajar (GitHub y DeviantArt). No se
  miró Reddit, Google Imágenes, temas de Windhawk ni capturas propias de SourceForge. Los recuentos orientan, no miden.
- Las capturas de DeviantArt se vieron en vista previa reducida: el texto pequeño no se lee, y la 10 (dos
  monitores, 1280×360) solo permite describir bloques grandes.
- Las licencias de las skins de DeviantArt no se revisaron aquí; solo importan si se copiara algo, y no se propone.
- Todas las cifras de memoria y CPU son estimaciones. La base de ~18 MB privados es el dato que dio la sesión.
- «Zona gris» del núcleo de curvatura es un juicio mío, no un criterio legal.
