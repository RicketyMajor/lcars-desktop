# Contexto: star-trek-interface (repo `RicketyMajor/lcars-desktop`)

Memoria externalizada del proyecto. Léela primero.

> Última actualización: 2026-12-06 · Último handoff: [handoff-002-cierre-fase1-y-fase2.md](handoff/handoff-002-cierre-fase1-y-fase2.md) (en curso)

## Mapa

| Ruta | Qué hay |
|---|---|
| `general/overview.md` | El brief estable: qué es, meta, reglas, fuera de alcance |
| `general/glossary.md` | Términos (LCARS, codo, layout, SMTC, working set…) |
| `general/punto-de-partida.md` | La máquina antes (StartAllBack) y después de la sesión 001 |
| `sources/index.md` | Punteros: herramientas, mods, auditorías, cómo instala mods la UI de Windhawk |
| `sources/repos-referencia.md` | Investigación de ~75 repos y recursos (paleta, sonido, fecha estelar…) |
| `sources/auditoria-{windhawk,rainmeter,openshell}.md` | Auditorías antes de instalar: veredicto, comando, condiciones |
| `sources/repositorios-ideas.txt` | Los cuatro enlaces originales de Alonso |
| `specs/2026-12-05-lcars-desktop-design.md` | Spec aprobada + estado de criterios de aceptación y desviaciones |
| `specs/2026-12-05-lcars-desktop-plan-fase1.md` | Plan de la fase 1 con tabla de estado de ejecución |
| `specs/fase-2-borrador.md` | Lo que viene: cierre de fase 1, Open-Shell, Player, notificaciones, pulido, ideas |
| `decisions/log.md` | Decisiones y porqués, lo más nuevo arriba |
| `historial.md` | Cabeceras viejas de este README (grep, no leer entero) |
| `handoff/` | Un handoff por sesión, numerado; el último es el punto de retome |

## Cómo usar
- **¿Retomas?** Lee el último handoff (sus primeras ~40 líneas) y `general/overview.md`; el resto, solo cuando haga falta.
- **¿Decidiste algo?** Agrégalo arriba en `decisions/log.md`.
- **¿Cierras sesión?** Mueve la cabecera de abajo a `historial.md`, escribe `handoff/handoff-00N-<tema>.md` y actualiza este README.

## Sesión 002 (2026-12-06): en curso
- Lanzadores arreglados y verificados 9/9 con `tools/test-launchers.ps1`; esquema de sonidos verificado.
- Diagnóstico de sonido: con Bluetooth y el motor de audio en reposo se pierde el inicio; el silencio inicial se probó y se revirtió.
- Fase 2 ampliada: segunda pantalla, fondo y menú estilo Windows 7. Tres agentes investigan (ver handoff 002).

## Sesión 001 (2026-12-05 → 06): cerrada
- Brainstorming → spec → plan → **fase 1 implementada y verificada con captura** (marco LCARS, barra LCARS,
  telemetría, ambiente, sonidos). StartAllBack fuera; Rainmeter 4.5.28 y Windhawk 1.7.3 dentro, fijados.
- Pendiente: pruebas a mano (lanzadores, sonidos, reinicio), **decisión del presupuesto de memoria** y fase 2
  (`specs/fase-2-borrador.md`).
- Cola: todo empujado a la rama `lcars` de commit-queue (sale de 1 a 3 commits por día desde el 2026-12-06).
- Agentes usados (terminados): Fable para la investigación y tres Opus para las auditorías.
