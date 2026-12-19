# Handoff 002: cierre de la fase 1 y diseño de la fase 2

> Fecha: 2026-12-06 · Autor: Claude (Opus 5.5) con Alonso · Continúa: `handoff-001-arranque.md`
> Estado: **en curso** (se completa al cerrar la sesión).

## Abrir primero (próxima sesión)
1. Leer «Estado» y «Pendiente para Alonso» de este archivo.
2. Si los agentes de investigación terminaron, sus resultados están en `../sources/` (ver «Plan y agentes»).
3. Fase 2 aprobada: `../specs/2026-12-06-fase2-design.md`. Seguir con el plan del sub-proyecto en curso.

## Pendiente para Alonso
- Reiniciar el PC para verificar el autoarranque (corta la sesión: hacerlo al final).
- Escuchar la vista previa de sonidos v3 cuando esté y elegir; confirmar que el primer sonido tras silencio se oye.

## Estado
- **Hecho:**
  - skills elegidas (ver `../decisions/log.md`);
  - lanzadores arreglados (comillas dobladas y Discord por su lanzador actual) y verificados los 9 con
    `tools/test-launchers.ps1`, que mueve el mouse, hace clic y comprueba la ventana y la sesión de audio;
  - `make_sounds.py` escribe por reemplazo (los `.wav` del esquema quedan mapeados en memoria);
  - esquema de sonidos verificado: los 8 eventos resuelven y suenan por `PlaySound`;
  - Steam agregado como lanzador 10 (la columna inferior baja a y=704); `test-launchers.ps1` 10/10 sin minimizar ventanas;
  - Wallpaper Engine desinstalado por Alonso (winget ya no lo lista);
  - presupuesto en memoria privada ≤ 40 MB (decidido por Claude a pedido de Alonso; hoy 18,2 MB);
  - fase 2 investigada (5 informes en `../sources/`), diseñada en brainstorming y aprobada (`../specs/2026-12-06-fase2-design.md`).
- **En curso:** 3 agentes de investigación (abajo).
- **Falta:** reinicio, diseño y plan de la fase 2.
- **Decidido por Claude a pedido de Alonso:** presupuesto en memoria privada ≤ 40 MB (hoy 18,2 MB).
- **Bloqueado:** nada.

## Plan y agentes (sesión 002)
| Agente | Modelo | Escribe | Para qué |
|---|---|---|---|
| `a362fd9cae4a0dafa` | Fable | `../sources/investigacion-pantalla2-fondo.md` (hecho) y luego `../sources/investigacion-centro-y-pantalla2.md` | Rainmeter multimonitor, contenido de la pantalla 2 y fondo; después, con capturas reales: qué va en el **centro vacío** del principal y diseños de dos pantallas (incluida la idea de Alonso) |
| `aa6e9950c60a442e2` | Opus | `../sources/investigacion-openshell-win7.md` | Skin `.skin7` estilo Windows 7, compilación, botón Inicio, «volver a Win7» |
| `ae6d24559364cf3c8` | Opus | `../sources/auditoria-soundkeeper.md`, `../sources/sonidos-star-trek.md` | Despertador de audio Bluetooth (Sound Keeper) y diseño sonoro TNG |

Si un límite los corta: reanudar con `SendMessage` al id, después del reinicio de la ventana; no relanzarlos.

---

## Meta
Cerrar la fase 1 (sección 0 de `../specs/fase-2-borrador.md`) y diseñar la fase 2, que creció con pedidos nuevos de
Alonso: diseño para la **segunda pantalla** (hoy solo negro y la barra), qué va en el **fondo negro**, y una
interfaz «más bonita, ojalá volver a Windows 7» (leído como menú Open-Shell de dos columnas).

## Lo que funcionó
- Probar los lanzadores sin Alonso: `SetCursorPos` + `mouse_event` sobre las coordenadas de `Rainmeter.ini`,
  y la sesión de audio de Rainmeter (`IAudioSessionManager2`, estado activo) como prueba objetiva de que el sonido salió.
- `PlaySound` síncrono con `SND_ALIAS | SND_NODEFAULT`: devuelve si Windows resolvió el alias del esquema y
  tarda lo que dura el sonido.

## Lo que no funcionó (y por qué)
- **Diagnosticar el sonido preguntando «¿lo oíste?»**: cada prueba corría en un PowerShell nuevo, y con el motor
  de audio detenido (`audiodg` arranca con el primer sonido) más el enlace Bluetooth (JBL Go 3 y JBL Tune 770NC),
  el comienzo del primer sonido de cada proceso se pierde. Se concluyó mal que «Bluetooth se come los sonidos
  cortos» y se agregaron 300 ms de silencio a todos los `.wav`: el hover de Rainmeter pasó a sonar tarde. **Revertido.**
  Alonso confirmó que antes de la sesión hover y clic sonaban bien por los audífonos.
- `sed` con barras invertidas de Windows: se comió `\` dos veces (`Variables.inc`, `Launchers.inc`). Para rutas de
  Windows, usar Edit o Python, no `sed`.
- `MinimizeAll` antes de hacer clic minimiza también Discord; después, cerrar su ventana la deja **oculta y
  minimizada** a la vez, y entonces una segunda instancia no la muestra. Desde la bandeja limpia sí funciona.
- Una notificación de prueba con el AUMID de PowerShell nunca apareció (sin causa confirmada; no afecta al esquema).

## Evidencia y datos
- Pantallas: `DISPLAY1` principal 1920×1080 en (0,0) con todo el marco; `DISPLAY2` 1920×1080 en (−1920, 84), vacía.
  Monitores: Samsung C32R50x y CHL C22X3F.
- Medición (60 s, 2026-12-06 01:2x): capa 79,3 MB WS, 0,03 % CPU; Rainmeter 50,4 WS / 13,8 privados; Windhawk 28,9 / 3,8.
- `test-launchers.ps1` final: 9/9 con sonido de hover y clic; ventana nueva o app al frente en los 9.
