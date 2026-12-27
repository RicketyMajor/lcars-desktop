# Historial de cabeceras del README (lo más nuevo arriba)

Append-only. Cuando se cierra una sesión, la cabecera de estado anterior del README se mueve aquí. Consultar con
`grep`, no leer entero.

## Sesión 003 (2026-12-06): cerrada (falta el reinicio)
- **Sub-proyecto 1 (audio) cerrado**: Sound Keeper sirve en los dos JBL; sonidos v3 adoptados (`working` en `boot`).
- **Sub-proyecto 2 (menú Inicio Win7) cerrado**: Open-Shell + skin `LCARS.skin7`, «01 ACCESS», POWER DOWN, Aero Peek,
  menú contextual clásico; `tools/test-menu.ps1` 6/6; capa 25,0 MB privados. Arreglo de seguridad en `install-mods.ps1`.
- Siguiente (sesión 004): verificar el arranque tras el reinicio y empezar el sub-proyecto 3 (centro).
- Agentes (terminados): Opus (auditoría Aero Peek), Fable (botón Inicio), Opus (revisión adversaria del instalador).

Handoff: `handoff/handoff-003-menu-inicio.md`.

## Sesión 002 (2026-12-06): cerrada
- Fase 1 cerrada salvo el reinicio: lanzadores 10/10 (`tools/test-launchers.ps1`, Steam incluido), esquema de
  sonidos verificado, presupuesto en **memoria privada ≤ 40 MB** (20,9 MB).
- **Fase 2 investigada, diseñada y aprobada** (`specs/2026-12-06-fase2-design.md`). Sub-proyecto 1 (audio) en curso:
  Sound Keeper instalado y probado con el Go 3; vista previa v3 de sonidos lista; faltan los audífonos y el cierre.
- Siguiente: terminar el audio y planificar el sub-proyecto 2 (menú Inicio estilo Windows 7).
- Cola: todo empujado a la rama `lcars`. Agentes (terminados): 1 Fable y 2 Opus de investigación.

Handoff: `handoff/handoff-002-cierre-fase1-y-fase2.md`.

## Sesión 001 (2026-12-05 → 06): cerrada
- Brainstorming → spec → plan → **fase 1 implementada y verificada con captura** (marco LCARS, barra LCARS,
  telemetría, ambiente, sonidos). StartAllBack fuera; Rainmeter 4.5.28 y Windhawk 1.7.3 dentro, fijados.
- Pendiente: pruebas a mano (lanzadores, sonidos, reinicio), **decisión del presupuesto de memoria** y fase 2
  (`specs/fase-2-borrador.md`).
- Cola: todo empujado a la rama `lcars` de commit-queue (sale de 1 a 3 commits por día desde el 2026-12-06).
- Agentes usados (terminados): Fable para la investigación y tres Opus para las auditorías.

Handoff: `handoff/handoff-001-arranque.md`.
