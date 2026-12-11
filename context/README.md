# Contexto: star-trek-interface

Memoria externalizada del proyecto. Léela primero.

> Última actualización: 2026-12-06 · Último handoff: [handoff-001-arranque.md](handoff/handoff-001-arranque.md)

## Mapa

| Carpeta | Qué hay |
|---|---|
| `general/` | `overview.md` (qué es, meta, reglas) · `glossary.md` · `punto-de-partida.md` (máquina y config de StartAllBack) |
| `sources/` | `index.md` (punteros a herramientas y repos) · `repos-referencia.md` (investigación ampliada) |
| `specs/` | Requisitos + criterios de aceptación, un archivo por pieza |
| `decisions/` | `log.md`, append-only, lo más nuevo arriba |
| `historial.md` | Cabeceras viejas de este README (grep, no leer entero) |
| `handoff/` | Un handoff por sesión, numerado; el último es el punto de retome |

## Sesión 001 (2026-12-05), en curso

- Brainstorming terminado; diseño aprobado → `specs/2026-12-05-lcars-desktop-design.md`.
- Repo público `RicketyMajor/lcars-desktop` creado vacío; rama `lcars` en commit-queue (desde 2026-12-06,
  `until_empty`); hook `pre-push` bloquea `origin`. Push siempre: `git push queue main:lcars`.
- Agentes (si se cortan, se reanudan con `SendMessage`, nunca se relanzan):
  - Fable · investigación → `sources/repos-referencia.md` (terminado).
  - Opus · auditoría Windhawk → `sources/auditoria-windhawk.md` (id ae8c23563a2503ef1).
  - Opus · auditoría Rainmeter → `sources/auditoria-rainmeter.md` (id a2be27d1fb503c643).
  - Opus · auditoría Open-Shell → `sources/auditoria-openshell.md` (id a36dcfd0a3ff68e69).
