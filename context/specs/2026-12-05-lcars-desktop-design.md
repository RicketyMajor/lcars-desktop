# Spec: lcars-desktop (diseño)

> Estado: **fase 1 implementada**; falta verificar el autoarranque tras un reinicio · Dueño: Alonso · Actualizado: 2026-12-06
> Decisiones y alternativas rechazadas: `../decisions/log.md`. Fuentes: `../sources/index.md`, `../sources/repos-referencia.md`.

## Qué y por qué

Reemplazar StartAllBack (de pago) por una capa de interfaz estilo **LCARS de Star Trek: TNG** sobre Windows 11,
hecha con herramientas libres, de **muy bajo consumo**, con animaciones por evento, ambiente sutil y sonidos
sintetizados propios. Todo lo que sea texto vive en el repo público `RicketyMajor/lcars-desktop`.

## Arquitectura: tres capas, una dueña cada una

| Unidad | Herramienta (versión fijada) | Qué hace | Depende de |
|---|---|---|---|
| Barra de tareas | Windhawk 1.7.3 + mod `windows-11-taskbar-styler` 1.11.2 | Tema LCARS propio: fondo negro, bloque-codo naranja donde va Inicio, botones en píldora, reloj en Antonio. Barra más alta (mod `taskbar-icon-size`). | StartAllBack **desinstalado** (conflicto documentado en la guía del styler) |
| Notificaciones | mod `windows-11-notification-center-styler` | Colores y fuente LCARS en el centro de notificaciones y el calendario | Windhawk |
| Menú Inicio | Open-Shell 4.4.198 | Menú clásico de una columna con skin `LCARS.skin7` propia: la banda lateral es una columna-codo, las entradas son píldoras; botón de Inicio propio | `windres` + `gcc` (Strawberry) para compilar la skin |
| Marco de escritorio | Rainmeter 4.5.28 | Suite `LCARS`: cabecera, columna lateral, codos, lanzadores, telemetría, reproductor, bloques de ambiente, sonidos de clic/hover/arranque | Fuente Antonio instalada |
| Nativo | scripts del repo | Esquema de sonidos «LCARS», fuente Antonio, fondo negro sólido, íconos de la barra a la izquierda | — |

Fuera de las tres capas no corre nada residente. Windhawk vive dentro de `explorer.exe` (más su proceso de bandeja).

## Sistema visual

- **Paleta** (TNG, de `joernweissenborn/lcars`, MIT). Roles:
  - Marco y codos: golden-tanoi `#FFCC66`, neon-carrot `#FF9933`, orange-peel `#FF9966`.
  - Navegación y lanzadores: lilac `#CC99CC`, melrose `#9999FF`, hopbush `#CC6699`.
  - Datos y telemetría: anakiwa `#99CCFF`, blue-bell `#9999CC`.
  - Alerta: chestnut-rose `#CC6666` (aviso), red-alert `#EE1100` (crítico).
  - Fondo `#000000`. Texto: negro sobre bloques de color, o `#FF9900` sobre negro.
- **Tipografía**: Antonio (OFL), mayúsculas, alineada a la derecha dentro de los bloques (convención LCARS).
- **Geometría** (a 1920×1080): barra horizontal de 28 px, columna lateral de 150 px, separación de 4 px entre bloques.
  Radio interior del codo = **mitad del exterior** (regla repetida en varias fuentes).
  Uniones interiores en ángulo recto; extremos de barra redondeados (píldora) o rectos.
- **Textos**: inglés in-universe (OPS, ENGINEERING, SENSORS, STARDATE).

## Componentes

### A. Windhawk (`windhawk/`)
- `mods.md`: lista de mods con versión fijada y por qué.
- `taskbar-styler.json`: los ajustes del tema LCARS (el JSON de ajustes del mod, para pegar en su pestaña avanzada).
  Técnica tomada de los temas Bubbles (radio por esquina), Minecraft Hotbar (`ImageBrush`) y Command Center
  (constantes): la guía no tiene licencia, así que se copian ideas, no texto.
- Alineación izquierda: ajuste nativo (`TaskbarAl=0` en `HKCU\...\Explorer\Advanced`), sin mod.
- Agrupar botones: el comportamiento por defecto de Win11 (equivale a `TaskbarGrouping=1` de StartAllBack).

### B. Rainmeter (`rainmeter/LCARS/`)
Se enlaza con una *junction* desde `Documentos\Rainmeter\Skins\LCARS`, así el repo es la fuente de verdad.
- `@Resources/Variables.inc`: paleta, geometría, rutas. `@Resources/Launchers.inc`: los lanzadores (10 desde la sesión 002).
  `@Resources/Sounds/`: los `.wav` generados.
- `Frame`: cabecera + columna + codos, dibujados con meters `Shape` (sin bitmaps).
- `Header`: «USS ENTERPRISE NCC-1701-D · OPERATIONS», fecha estelar, hora, fecha terrestre.
- `Launchers`: Chrome, Discord, Explorador, Terminal, Obsidian, Herdr, Claude Desktop, VS Code, Bloc de notas y
  (desde 2026-12-06) Steam;
  numerados al estilo LCARS («01-4471»).
- `Telemetry`: CPU, RAM, disco, red; GPU (uso y VRAM por contadores de rendimiento; temperatura con `nvidia-smi`
  cada 10 s, oculto).
- `Ambient`: bloques de números que cambian cada 2–5 s (costo bajo y constante; desactivable).
- `Player` (fase 2): lo que suena en Spotify o Chrome vía la sesión de medios de Windows (SMTC), con
  reproducir/pausa/siguiente. El plugin se elige en fase 2.
- Animación por evento: secuencia de arranque al cargar el layout, resaltado al pasar el mouse, destello al clic.
- Referencia de técnica: `2bndy5/LCARS-Door-Rainmeter-Skin` (MIT). No se copian sus binarios ni su fuente.

### C. Open-Shell (`openshell/`, fase 2)

> **Reemplazado** por `2026-12-06-fase2-design.md`, sección 2: estilo **Windows 7** de dos columnas y botón
> **nativo** rotulado «01 ACCESS» (no una columna ni botón propio). Hecho en la sesión 003.
- `skin/`: descriptor de la skin (texto) + bitmaps; `build.ps1` compila `LCARS.skin7` (DLL de recursos, `windres` + `gcc`).
- Límites del formato (investigación): admite el codo en la esquina, pero no huecos interiores ni `fullalpha`.
- `settings.xml`: ajustes exportados (estilo clásico de una columna, skin LCARS, botón propio, tecla Win).
- Base: el tutorial de skins y `Src/Skins` del repo de Open-Shell (MIT).

### D. Nativo
- `tools/make_sounds.py` (solo stdlib: `wave`, `math`) → `sounds/*.wav`. Receta: senoidal de 1000–2200 Hz con un
  segundo parcial cercano (razón ~11/12), ataque de 5–15 ms, caída exponencial, 50–150 ms; secuencias de 2–3 notas.
  Sonidos: `click`, `hover`, `confirm`, `deny`, `alert`, `boot` (secuencia «computer online»), `notify`, `usb-in`, `usb-out`.
  Todos originales, publicables.
- Esquema de Windows «LCARS»: notificación, error, advertencia, papelera, USB conectado y desconectado
  (`HKCU\AppEvents\Schemes`).
- Sonido de inicio de sesión: lo reproduce el skin `Header` al cargar (Windows 11 ya no tiene un evento de logon fiable).
- Fuente: `fonts/Antonio-*.ttf` + `OFL.txt`, instalada por usuario.
- Fondo: color sólido negro (nativo, sin archivo).

### E. Instalación (`install.ps1`, idempotente)
Fuente → sonidos y esquema → junction del skin Rainmeter + layout → alineación y fondo. Los ajustes de Windhawk y
Open-Shell se aplican desde su propia interfaz con los archivos del repo (los pasos van en el README). No pide
administrador.

## Desviaciones durante la implementación (2026-12-06)
- La fuente y los sonidos viven en `rainmeter/LCARS/@Resources/{Fonts,Sounds}` (no en `fonts/` y `sounds/` en la raíz).
- El marco se partió en `Frame` + `Column` (memoria); hay seis skins, no cinco.
- La GPU se lee con `nvidia-smi` (uso, VRAM y temperatura cada 10 s); `UsageMonitor` cargaba el CLR de .NET.
- Los mods de Windhawk se instalan con `windhawk/install-mods.ps1` (sin la UI) y la migración con `tools/migrate.ps1`.
- Barra de 56 px (`taskbar-icon-size`). Selector del reloj: `TextBlock#TimeInnerTextBlock`.
- Detalle y porqués: `../decisions/log.md` (2026-12-06).

## Arranque automático
Rainmeter (lo registra su instalador; carga el layout `LCARS`), Windhawk (su tarea/servicio), Open-Shell (por defecto).

## Presupuesto de recursos (criterio medible)
- Los tres programas juntos ≤ **40 MB de memoria privada** y < **1 % de CPU** promedio en 60 s de reposo.
  (Hasta el 2026-12-06 decía ≤ 60 MB de *working set*: se cambió porque el *working set* cuenta DLL de Windows
  compartidas y deriva sola, 40–103 MB en un día sin cambios; ver `../decisions/log.md`.)
- Medición: `tools/medir.ps1` (Get-Process + muestreo de CPU), antes (StartAllBack + Wallpaper Engine) y después.

## Migración y rollback
1. `reg export HKCU\Software\StartIsBack backup/startallback.reg` (local, fuera del repo).
2. Auditar e instalar Windhawk, Rainmeter y Open-Shell con winget, en versiones fijadas (`~/.claude/recetas/auditar-terceros.md`).
3. Desinstalar StartAllBack (con aprobación de Alonso) → reiniciar el Explorador.
4. Desinstalar Wallpaper Engine (con aprobación).
5. `install.ps1` + ajustes de Windhawk.
- **Rollback**: desactivar los mods en Windhawk, cerrar Rainmeter, reinstalar StartAllBack e importar el `.reg`.

## Repo y publicación
- `RicketyMajor/lcars-desktop`, público, creado vacío. Licencia **MIT** para lo propio; la fuente lleva OFL.
- Rama `lcars` en `RicketyMajor/commit-queue`: desde el 2026-12-06, `until_empty: true`. Deploy key y secreto
  `DEPLOY_KEY_LCARS_DESKTOP`. Hook `pre-push` que bloquea `origin`.
- Commits sin firma ni trailer de Claude. `context/` se versiona (es la memoria entre sesiones).

## Fases
- **Fase 1 (2026-12-05):** spec, plan, repo y cola, sonidos, marco Rainmeter (Frame, Header, Launchers, Telemetry,
  Ambient), tema de barra en Windhawk, migración en el PC.
- **Fase 2 (al volver, desde ~2027-01-17):** skin de Open-Shell, Player, styler de notificaciones, pulido de animación.

## Criterios de aceptación

`[x]` hecho y verificado · `[~]` hecho, falta verificar o decidir · `[ ]` pendiente.

- [x] StartAllBack desinstalado; respaldo `backup/startallback.reg`. *(Wallpaper Engine se quedó instalado en la sesión 001; Alonso lo desinstaló el 2026-12-06.)*
- [x] La barra se ve LCARS (fondo negro, codo naranja, íconos a la izquierda, reloj en Antonio). Verificado con captura.
- [~] Marco y cabecera visibles con la fecha estelar correcta (41928,9 el 2026-12-06 01:09, igual a `tools/stardate.py`). **Sin probar tras un reinicio real** (el autoarranque está configurado: `Rainmeter.lnk` en Inicio).
- [x] Los lanzadores abren su app y suenan al clic; el hover suena y se puede apagar en `Variables.inc`. Verificado el 2026-12-06 con `tools/test-launchers.ps1` (9/9 y luego 10/10 con Steam), tras doblar las comillas de las rutas (Chrome y VS Code no abrían).
- [x] La telemetría muestra CPU, RAM, disco, red, uso y VRAM de la GPU, y su temperatura. Verificado con captura.
- [x] Esquema «LCARS» aplicado (16 valores en `HKCU\AppEvents`). Los 8 eventos resuelven y suenan con `PlaySound` (2026-12-06). Con salida Bluetooth y el motor de audio en reposo, el inicio del primer sonido puede perderse (ver handoff 002).
- [x] Presupuesto: **18,2 MB privados** (≤ 40) y **0,02 % de CPU** (< 1), medido con `tools/medir.ps1` el 2026-12-06.
- [x] Repo público con README de instalación y captura; los commits están en la cola (rama `lcars`, salen desde 2026-12-06).
- [x] (Fase 2) Menú Inicio Open-Shell con skin LCARS (sesión 003; estilo Win7 y botón nativo, ver la spec de fase 2).
- [ ] (Fase 2) Player; notificaciones LCARS; centro y pantalla 2 (spec de fase 2, sub-proyectos 3–6).

## Fuera de alcance
Reemplazar `explorer.exe`; varios monitores; estilizar el Explorador de archivos; cursores e íconos; voz;
cualquier audio, logo o fuente de Paramount o de terceros sin licencia libre.

## Fecha estelar (era TNG desplazada)
`SD = 1000 × (año + 338 − 2323) + 1000 × (día_del_año − 1 + fracción_del_día) / días_del_año`, con un decimal.
2026 → 2364 → 41000; el 2026-12-05 a las 12:00 da 41000 + 1000 × 338,5 / 365 ≈ **41927,4**.
