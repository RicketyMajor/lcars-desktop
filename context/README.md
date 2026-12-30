# Contexto: star-trek-interface (repo `RicketyMajor/lcars-desktop`)

Memoria externalizada del proyecto. Léela primero.

> Última actualización: 2026-12-09 · Último handoff: [handoff-004-centro.md](handoff/handoff-004-centro.md) (cerrada)

## Mapa

| Ruta | Qué hay |
|---|---|
| `general/overview.md` | El brief estable: qué es, meta, reglas, fuera de alcance |
| `general/glossary.md` | Términos (LCARS, codo, layout, SMTC, working set…) |
| `general/punto-de-partida.md` | La máquina antes (StartAllBack) y después de cada sesión (001–004) |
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
| `specs/2026-12-06-plan-fase2-3-centro.md` | Plan del sub-proyecto 3 (centro: `Bay` + `Core`), hecho |
| `specs/fase-2-borrador.md` | Borrador anterior (reemplazado; historia) |
| `decisions/log.md` | Decisiones y porqués, lo más nuevo arriba |
| `historial.md` | Cabeceras viejas de este README (grep, no leer entero) |
| `handoff/` | Un handoff por sesión, numerado; el último es el punto de retome |

## Cómo usar
- **¿Retomas?** Lee el último handoff (sus primeras ~40 líneas) y `general/overview.md`; el resto, solo cuando haga falta.
- **¿Decidiste algo?** Agrégalo arriba en `decisions/log.md`.
- **¿Cierras sesión?** Mueve la cabecera de abajo a `historial.md`, escribe `handoff/handoff-00N-<tema>.md` y actualiza este README.

## Sesión 004 (2026-12-06): cerrada; PC reiniciado el 2026-12-09
- **Sub-proyecto 3 (centro) cerrado**: `Bay` + `Core` (placa del PC con todas las medidas, alertas, clic), `Telemetry`
  retirada, `Ambient` llenando el panel derecho (Lua); crítica visual aplicada y aprobada; README con glosario y
  captura nueva; `tools/test-core.ps1` todo PASS. Capa 34,4 MB privados, 0,14 % de CPU.
- Arreglo de raíz: el fundido de arranque ya no deja skins a media opacidad (`FadeDuration=0`).
- Tras el reinicio la capa arrancó sola y los `-Check` dan 0. Siguiente (sesión 005): terminar la verificación
  (`test-menu`, `test-core` con clic, captura sin skins a media opacidad), seguir `explorer.exe` y empezar el
  sub-proyecto 4 (pantalla 2) cuidando el presupuesto (34,4 de 40 MB).
- Agentes (terminados): 3 Opus (crítica visual, revisión de estándares, revisión contra la spec).
