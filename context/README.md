# Contexto: star-trek-interface (repo `RicketyMajor/lcars-desktop`)

Memoria externalizada del proyecto. Léela primero.

> Última actualización: 2026-12-06 · Último handoff: [handoff-004-centro.md](handoff/handoff-004-centro.md) (en curso)

## Mapa

| Ruta | Qué hay |
|---|---|
| `general/overview.md` | El brief estable: qué es, meta, reglas, fuera de alcance |
| `general/glossary.md` | Términos (LCARS, codo, layout, SMTC, working set…) |
| `general/punto-de-partida.md` | La máquina antes (StartAllBack) y después de las sesiones 001 y 002 |
| `sources/index.md` | Punteros: herramientas, mods, auditorías, cómo instala mods la UI de Windhawk |
| `sources/repos-referencia.md` | Investigación de ~75 repos y recursos (paleta, sonido, fecha estelar…) |
| `sources/auditoria-{windhawk,rainmeter,openshell,soundkeeper}.md` | Auditorías antes de instalar: veredicto, comando, condiciones |
| `sources/investigacion-*.md`, `sources/sonidos-star-trek.md`, `sources/auditoria-aero-peek.md` | Investigación de la fase 2: pantalla 2 y fondo, centro (15 capturas), Open-Shell Win7, sonido TNG |
| `sources/repositorios-ideas.txt` | Los cuatro enlaces originales de Alonso |
| `specs/2026-12-05-lcars-desktop-design.md` | Spec aprobada + estado de criterios de aceptación y desviaciones |
| `specs/2026-12-05-lcars-desktop-plan-fase1.md` | Plan de la fase 1 con tabla de estado de ejecución |
| `specs/2026-12-06-fase2-design.md` | **Spec aprobada de la fase 2**: 6 sub-proyectos en orden (audio, menú Win7, centro, pantalla 2, notificaciones, Player) |
| `specs/2026-12-06-plan-fase2-1-audio.md` | Plan del sub-proyecto 1 (audio), con casillas de avance |
| `specs/2026-12-06-plan-fase2-2-menu.md` | Plan del sub-proyecto 2 (menú Inicio Win7), hecho |
| `specs/2026-12-06-plan-fase2-3-centro.md` | Plan del sub-proyecto 3 (centro: `Bay` + `Core`), en curso |
| `specs/fase-2-borrador.md` | Borrador anterior (reemplazado; historia) |
| `decisions/log.md` | Decisiones y porqués, lo más nuevo arriba |
| `historial.md` | Cabeceras viejas de este README (grep, no leer entero) |
| `handoff/` | Un handoff por sesión, numerado; el último es el punto de retome |

## Cómo usar
- **¿Retomas?** Lee el último handoff (sus primeras ~40 líneas) y `general/overview.md`; el resto, solo cuando haga falta.
- **¿Decidiste algo?** Agrégalo arriba en `decisions/log.md`.
- **¿Cierras sesión?** Mueve la cabecera de abajo a `historial.md`, escribe `handoff/handoff-00N-<tema>.md` y actualiza este README.

## Sesión 004 (2026-12-06): en curso
- **Sub-proyecto 3 (centro)**: diseño fino aprobado, plan escrito, tareas 1–4 hechas (`Bay`, `Core`, `Telemetry`
  retirada, `Ambient` arriba); `tools/test-core.ps1` 22/22. Capa 33,4 MB privados.
- Abierto: el fundido de arranque deja skins a media opacidad al cargar varias juntas (ver el handoff 004).
- Falta: crítica visual y visto bueno, README y captura, cierre y push. El PC aún no se reinicia (al cerrar).
