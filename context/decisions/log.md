# Registro de decisiones (lo más nuevo arriba)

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
