# Cómo suenan las computadoras LCARS de TNG, y qué cambiar en `tools/make_sounds.py`

> Investigación del 2026-12-06 para mejorar la síntesis propia **sin copiar audio**. Complementa la §6 de
> `repos-referencia.md` (catálogos de dorofino, sfc-gh-dfreriks y Nishargo, que no se repiten aquí). Las mediciones
> de la tabla 2 son mías y se hicieron sobre muestras de TrekCore descargadas al scratchpad solo para analizarlas:
> no entran al repo ni se redistribuyen.

## 1. Quién hizo el sonido

- No está documentado quién creó los pitidos LCARS de TNG. Lo que hay son los créditos del equipo:
  - [Bill Wistrom](https://memory-alpha.fandom.com/wiki/Bill_Wistrom): supervisor de edición de sonido de TNG
    desde la temporada 1 hasta «Chain of Command, Part II». Antes estuvo en Glen Glenn Sound, la empresa que hizo
    los efectos de TOS.
  - [Jim Wolvington](https://memory-alpha.fandom.com/wiki/Jim_Wolvington): editor de sonido en las temporadas 1–5
    y supervisor de efectos en la 6. Los dos siguieron con el mismo cargo en Voyager, así que la biblioteca de la
    era TNG/VOY es continua.
  - Wistrom habla de los efectos en el extra «Timeless Sound Effects» del DVD de la temporada 6 (no lo vi).
- Antecedentes:
  - Los «bleeps and bloops» de TOS son de
    [Douglas Grindstaff](https://memory-alpha.fandom.com/wiki/Douglas_H._Grindstaff), con Jack Finlay y Joseph
    Sorokin.
  - Los efectos electrónicos y sintetizados de las películas 1–6 son de
    [Alan Howarth](https://memory-alpha.fandom.com/wiki/Alan_Howarth).
- Fans: la secuencia de pitidos de tono aleatorio es un tópico de la ciencia ficción desde los 60, hecho con el
  *sample and hold* de los sintetizadores
  ([MetaFilter](https://ask.metafilter.com/357998/Sound-effect-in-Star-Trek-IV-The-Voyage-home-and-Clara-and-the-Tardis)).
  En TNG, LCARS pita con cada palabra o dato nuevo que aparece en pantalla
  ([TV Tropes](https://tvtropes.org/pmwiki/pmwiki.php/Main/BeepingComputers)).

## 2. Rasgos acústicos

**El único análisis publicado** es el de
[Sinclair Studios](https://sinclairstudios.net/voyager-computer-beeps), sobre una muestra de VOY:
- dos senoidales: 1136 Hz a nivel 1 y 1041 Hz (razón **11/12**, un semitono y medio abajo) a nivel 0,5;
- ataque de 15 ms, caída exponencial con τ = 60 ms y cola de 0,4 s;
- rejilla de 62,5 ms (fusas a 120 bpm);
- notas de la pentatónica C#, D#, F#, G#, A#, entre MIDI 73 y 97 (554–2217 Hz).

**Medición propia** (FFT y envolvente con un script en el scratchpad; las fuentes son MP3 de
[TrekCore](https://www.trekcore.com/audio/), sección «Next Generation Era»; ±2 ms y niveles aproximados):

| Muestra | Tono | Parciales (nivel relativo) | Duración | Ataque | Lectura |
|---|---|---|---|---|---|
| Keypress 2 | 2048 Hz fijo | 2.º armónico (0,20) | 74 ms | ~5 ms | pitido de panel casi senoidal |
| Keypress 3 / Computer Beep 5 | 3063 Hz | 4600 (0,58) y 1526 (0,34): armónicos 2, 3 y 1 de ~1,53 kHz | 90 / 46 ms | 3–5 ms | timbre hueco, domina el 2.º armónico |
| Keypress 1 / Incoming Message | 2859 Hz | 4861 (×1,70; 0,9) y 6718 (×2,35; 0,3), inarmónicos | 69 ms; Incoming = 3 × 70 ms cada ~95 ms | 3–4 ms | vítreo, de campana |
| Computer Beep 1 | 1333 Hz fijo | 1224 Hz (×0,918 ≈ 11/12; 0,67) | ~480 ms con cola | ~10 ms | **el par 11/12** de Sinclair, también en TNG |
| Input OK 3 | 1279 → 854 Hz (quinta exacta hacia abajo) | 1172 (×0,916; 0,58) y 783 (×0,917; 0,52) | 140 + 400 ms | 15–20 ms | dos notas, ambas con el par 11/12 |
| Computer Beep 3 | 1211 Hz | 1141 (×0,94, un semitono; 0,51) | ~440 ms | — | variante del par |
| Input Failed 1 | 603 Hz, glissando 800 → 600 | 1499, 1426 | ~620 ms | ~8 ms | error: grave y descendente |
| Screen Search | blips de 2,58 / 3,87 / 3,98 kHz | +5,95 kHz | 56 blips de **14 ms**, en pares del mismo tono a 30 ms, un par cada ~90–115 ms | ~3 ms | el patrón de «trabajando» |
| Processing 2 | 800 Hz cada 65 ms; luego un trino de blips de 8 ms a 2,72 kHz cada 12,5 ms | — | 1,2 s | — | variante de «procesando» |

Qué se desprende:
1. **El tono es fijo dentro de cada nota.** En los pitidos de panel y de mensaje el glissando medido es menor al
   1 %. El movimiento va entre notas (quintas exactas). Solo los errores llevan glissando, y hacia abajo.
2. **Hay dos familias de timbre:**
   - **pitidos tonales** de 0,85–1,35 kHz, con un parcial pegado a 11/12 a nivel 0,5–0,67, que produce un batido
     de ~f/12 (unos 110 Hz): eso es el «temblor» característico;
   - **teclas** de 2–3 kHz, casi puras o con parciales vítreos.
3. **Ataque de 3–5 ms en las teclas** y de 10–20 ms en los pitidos tonales. Caída τ ≈ 25–60 ms, con cola.
4. **«Trabajando»** son trenes de blips de 8–16 ms, en pares o trinos, a 12–30 ms entre sí, con 2 a 3 tonos de
   2,5 a 4 kHz.

**Contraste con el `make_sounds.py` actual** (medido ejecutando sus funciones):
- Todas las notas tienen glissando (`click` baja 37 %, de 1600 a 1000 Hz).
- El timbre es armónico (2.º armónico a 0,2 y 3.º a 0,05) y el ataque es de 12 ms en todas.
- **Las notas cortas se cortan en seco** con la envolvente todavía al 33–46 % (`click` 0,46, `hover` 0,33, segunda
  nota de `confirm` 0,34). Ese corte genera un clic de banda ancha al final.
- **6 de los 9 sonidos duran menos de 250 ms**: `hover` 22, `click` 55, `confirm` 145, `usb-in`/`usb-out` 170,
  `notify` 185 y `deny` 240 ms.

## 3. Bluetooth

- Cuando el enlace A2DP está dormido, Windows descarta los primeros ~300 ms (hallazgo de esta sesión): un sonido
  más corto se pierde entero.
- La solución de fondo es mantener vivo el flujo (`auditoria-soundkeeper.md`). Sin eso, solo los sonidos largos
  conservan su parte informativa.
- Aunque el flujo esté vivo, A2DP suma latencia (dato general de SBC/AAC: unos 100–300 ms, sin medir con estos
  JBL). Con esa latencia, `hover` llega tarde respecto del puntero.
- Los blips de menos de ~10 ms pueden emborronarse con AAC, que trabaja en tramas de 1024 muestras (~23 ms). Por
  eso los blips del sonido «working» (propuesta 4) van de 14 ms.

## 4. Cinco cambios propuestos para `tools/make_sounds.py`

Criterio: **evocar sin calcar**. Se toman los rasgos (par 11/12, tono fijo, envolventes, patrones), pero con tonos
y secuencias propios de la pentatónica. No se reproducen los valores exactos de una muestra concreta (por ejemplo,
los 2859 Hz con ×1,70/×2,35 de Incoming Message).

**1. Cola en vez de corte, y notas que se solapan.** Cada nota sigue sonando hasta 7τ (unos −60 dB) y `seq`
coloca las notas por su inicio y suma las colas, como en Sinclair (*release* de 0,4 s, con las notas solapadas
sumadas). Así desaparece el clic final, el sonido queda más «LCARS» (el eco de una nota se mezcla con la
siguiente) y los archivos se alargan solos.

```python
gate = int(RATE * ms / 1000)
n = gate + int(RATE * 7 * tau_s)                      # cola hasta ~-60 dB
freq = f0 * (f1 / f0) ** (min(i, gate) / gate)        # el glissando (si lo hay) termina en el gate
# seq(): out[start + i] += v, con start = suma de (ms + pause) de las notas anteriores
# selftest: assert abs(s[-1]) < 0.01 * PEAK  (sin corte en seco)
```

**2. Timbre «par LCARS» para los pitidos tonales.** Se reemplaza `sin φ + 0,2·sin 2φ + 0,05·sin 3φ` por
`sin φ + 0,55·sin(11/12·φ)` en `confirm`, `notify`, `boot`, `usb-*` y `deny`. Base: Sinclair y Computer Beep 1 e
Input OK 3. Para `click` y `hover` queda un timbre de tecla, `sin φ + 0,2·sin 2φ`, como en Keypress 2. Conviene
pasarlo como parámetro: `timbre="pair" | "key"`.

**3. Tono fijo, intervalos de quinta y pentatónica.** `f1 = f0` en los pitidos. El «éxito» se expresa con un salto
de quinta (3:2) entre notas y no con glissandos. Solo `deny` conserva un glissando descendente de ~25 %, como Input
Failed. Las notas caen en una rejilla de 62,5 ms. Valores propuestos:

| Sonido | Hoy | Propuesto |
|---|---|---|
| `click` | 1600 → 1000 Hz, 55 ms, ataque 12 ms | **A#6 1865 Hz fijo**, 60 ms, ataque 4 ms, τ 0,03 s, timbre `key` |
| `hover` | 2000 → 1700 Hz, 22 ms | C#7 2217 Hz fijo, 15 ms, ataque 3 ms, τ 0,012 s, nivel 0,35 (igual que hoy) |
| `confirm` | 1200→1500, 1800→2200 | C#6 1109 → G#6 1661 Hz (quinta), inicios en 0 y 125 ms, τ 0,06 s, par |
| `deny` | 900→700, 700→500 | G#5 830 → 622 Hz y luego D#5 622 → 466 Hz, par (el batido da aspereza) |
| `boot` | escala con glissandos | C#6, D#6, F#6, G#6 y C#7 cada 62,5 ms; la última sostenida 170 ms |
| `usb-in` / `usb-out` | glissandos de 880↔1760 | F#6 1480 ↔ C#7 2217 Hz (quinta hacia arriba o hacia abajo), par |

**4. Sonido nuevo `working`** (patrón de Screen Search y Processing, con tonos propios). Blips de 14 ms (ataque 3
ms, τ 7 ms) en pares del mismo tono separados 30 ms, un par cada 100 ms, tonos de la pentatónica C#7–A#7 elegidos
con semilla fija (reproducible), en total 1 s y a nivel 0,3: los agudos suenan más fuertes. Como dura 1 s,
sobrevive al Bluetooth. Usos: mientras abre una app un lanzador, o en el refresco de Rainmeter, en lugar de `boot`.

```python
def working(seconds=1.0, seed=1701):
    rng = random.Random(seed)
    pitches = [2217, 2489, 2960, 3322, 3729]          # C#7 D#7 F#7 G#7 A#7
    notes = []
    for _ in range(int(seconds * 10)):
        f = rng.choice(pitches)
        notes += [(f, f, 14, 16, 1.0, 3, 0.007), (f, f, 14, 56, 1.0, 3, 0.007)]
    return seq(notes)
```

**5. Sonidos de evento que aguanten Bluetooth (opcional, solo si Sound Keeper no se adopta o no funciona con algún
JBL).**
- Para `notify`, `usb-in`/`usb-out`, `confirm` y `deny`: 300 ms o más en total, con la información **al final**.
- Se antepone una entrada suave de ~250 ms: el trino de `working` a −12 dB (ganancia 0,25).
- Con el enlace despierto, eso se oye como «procesa → resultado», muy de LCARS, y el sonido empieza al instante.
  Con el enlace dormido, lo que se pierde es la entrada y no el resultado.
- El costo: el resultado llega 250 ms después del evento. Para `notify` da igual; para `confirm` y `deny` hay que
  probarlo.
- `selftest`: exigir 300 ms o más a esos sonidos. `click` y `hover` quedan cortos y dependen del *keep-alive*.

## 5. Fuentes con licencia libre (CC0 verificado en cada ficha el 2026-12-06)

Ninguna se parece de verdad a LCARS de TNG: sintetizar sigue siendo mejor. Sirven para comparar oyendo.

| Sonido | Duración | Nota |
|---|---|---|
| [Retro Sci Fi Computer — notKlaatu](https://freesound.org/people/notKlaatu/sounds/260103/) | 5,2 s | Tonos y chirps de Audacity; el más cercano en espíritu |
| [Computer Beeps and Signals — Kinoton](https://freesound.org/people/Kinoton/sounds/351257/) | 8,4 s | Variantes de un sintetizador de 3 osciladores, con distorsión y *bitcrusher* |
| [Minimalist Sci-Fi UI Cancel](https://freesound.org/people/plasterbrain/sounds/423167/) y [Error](https://freesound.org/people/plasterbrain/sounds/423166/) — plasterbrain | 0,14 s | Pitidos de interfaz mínimos |
| [Sci Fi Interface — Jofae](https://freesound.org/people/Jofae/sounds/367997/) | 0,52 s | El autor pide uso «apropiado»: es un pedido, no una condición de la CC0 |
| [Star Trek Communicator Call Beep Re-Creation — wrstone](https://freesound.org/people/wrstone/sounds/125710/) | 2,0 s | Recreación de TOS: «una senoidal simple, dos veces» |
| ~~[S39-12 Original Star Trek Enterprise Electronic bridge sound — craigsmith](https://freesound.org/people/craigsmith/sounds/675345/)~~ | 51 s | **Evitar**: dice CC0, pero el título sugiere audio de la serie; procedencia dudosa |

La CC0 no exige atribución, pero si alguno entra al repo conviene anotar la URL en `NOTICE` o en el README.

## No comprobado

- Las mediciones se hicieron sobre MP3 recomprimidos de TrekCore, no sobre los originales. La era TNG/VOY mezcla
  temporadas y series.
- No vi el extra del DVD de la temporada 6, ni encontré quién hizo exactamente los pitidos.
- La latencia A2DP real con el Tune 770NC y el Go 3, y si AAC o SBC emborronan los blips de 14 ms.
- Si los cambios propuestos suenan bien: falta escucharlos, y antes no tocar `make_sounds.py`.
