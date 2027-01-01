# Handoff 005: verificación del arranque, bugs del menú y pantalla 2 (sub-proyecto 4)

> Fecha: 2026-12-09 · Autor: Claude (Opus 5.5) con Alonso · Continúa: `handoff-004-centro.md` ·
> Sesión **en curso**. Alonso reinicia el PC al cerrarla.

## Abrir primero
1. **Retomar los dos agentes Opus con `SendMessage`** (los cortó el límite de 5 h a las ~15:35; se reinicia a las
   20:00 de Santiago). No relanzarlos de cero: tabla «Agentes».
2. Orden acordado (Alonso, 2026-12-09): verificación → bugs nuevos → **sub-proyecto 4 (pantalla 2)** → fase 3
   («toda la interfaz de Windows», absorbe el sub-proyecto 5 de notificaciones), diseñada con el inventario del agente.

## Pendiente para Alonso
- (nada por ahora)

## Estado
- **Verificación del arranque: completa.** `test-menu.ps1` 6/6, `test-core.ps1` 23/23 con clic, captura de las dos
  pantallas (Win+D 2 s): ninguna skin a media opacidad (`FadeDuration=0` aguantó el reinicio), «01 ACCESS» visible.
- **`explorer.exe` estable**: 319 MB a las 9,4 h y 321 MB a las 9,5 h del arranque: el salto a 886 MB de la 004 eran
  las ventanas de las pruebas, no una fuga. Medir de nuevo al cerrar.
- **Bug POWER DOWN (arreglado, `26e7efd`)**: desaparecía con el mouse encima pero seguía activo. Causa: Open-Shell lee
  la imagen de selección de un botón partido como **estados apilados** (`MenuPaint.cpp`, «draw selection
  background»: `OffsetRect(..., srcHeight*stateLeft)`): 3 para el apagado (normal, hover, presionado) y 2 para los
  ítems con flecha (0 = la otra mitad activa, transparente; 1 = activa). El arte tenía uno: leía fuera de la imagen.
  Ahora `make_menu_art.py` apila los estados (POWER DOWN: rosa, blanco al hover, `#FF9900` presionado, como los
  lanzadores). Verificado con capturas: POWER DOWN y «Google Chrome» (ítem partido) en sus dos mitades.
- **Fijado «Start Menu (Windows)» (arreglado, `82f724c`)**: Open-Shell lo re-crea en cada armado del menú mientras
  `StartScreenShortcut` = 1 (`MenuContainer.cpp:8095`); el borrado de `install.ps1` nunca servía. Ahora
  `StartScreenShortcut=0` en `settings.xml` y Open-Shell lo borra solo (comprobado).
- **Bug ventanas de Chrome tras suspender** (abierto): solo Chrome, de la principal (Samsung, **DVI**) a la izquierda
  (CHL, HDMI), solo al suspender; los dos ajustes de Windows de recordar ubicaciones ya están en 0 (activados).
  Investiga un agente Opus → `../sources/investigacion-chrome-suspender.md`.

- **Sub-proyecto 4, diseño fino (ronda 1, Alonso):** marco **en el fondo de pantalla** de la pantalla 2 (PNG generado
  por script con marco espejado, rótulos, estrellas y **rejilla tenue**, puesto solo en esa pantalla con
  `IDesktopWallpaper`); Rainmeter solo dibuja lo que se mueve, en ventanas chicas. Protagonista: **cronómetro
  orbital**. Título: «el que calce más con el canon» → **STELLAR CARTOGRAPHY** (sala de la Enterprise-D en TNG y
  *Generations*; *Astrometrics* es de Voyager).
- Presupuesto en reposo al empezar el diseño: **32,7 MB privados, 0,07 % de CPU** (`explorer.exe` 427 MB tras las
  pruebas, que abren ventanas: mismo patrón que la 004).

## Agentes de la sesión
| Agente | Modelo | Escribe | Estado |
|---|---|---|---|
| `afbf9426cb3b1d94a` | Fable | inventario fase 3 | **falló al inicio** (Fable pide créditos de uso); relanzado con Opus |
| `ad347286f188e28b7` | Opus | `../sources/investigacion-fase3-windows-entera.md` | **cortado por el límite de 5 h**; retomar con `SendMessage` |
| `a8c04a10269822364` | Opus | `../sources/investigacion-chrome-suspender.md` | **cortado por el límite de 5 h**; retomar con `SendMessage` |

## Lo que no funcionó (y por qué)
- **Fable no está disponible** sin créditos de uso aparte: usar Opus para investigar.
- `reg query … /v` desde Git Bash: la conversión de rutas rompe `/v` (usar `MSYS_NO_PATHCONV=1`).
- `& StartMenu.exe -xml` no espera (programa de ventana): `$LASTEXITCODE` vacío; leer el registro después.

## Datos para seguir (verificados)
- Monitores: principal Samsung C32R50x por **DVI** (`VideoOutputTechnology=4`), secundaria CHL C22X3F por HDMI (5).
- `HKCU\Control Panel\Desktop`: `RestorePreviousStateRecalcBehavior=0`, `MonitorRemovalRecalcBehavior=0`.
- Fuentes de Open-Shell 4.4.198 en `%TEMP%\os-src` (`gh api …?ref=v4.4.198`): `MenuPaint.cpp`, `SkinManager.cpp`,
  `MenuContainer.cpp`, `SettingsUI.cpp`.
- El reloj de la barra **secundaria** sale en Antonio naranja; el de la **principal**, en la fuente nativa blanca
  (para la fase 3, bandeja).
- El submenú de POWER DOWN (Sleep, Hibernate) tiene fondo translúcido con borde gris: pulir en la fase 3 o antes.

## Skills de la sesión
Fijas: `context-manager`, `brainstorming`, `writing-plans`, `commit`, `verify-and-stop`. Opcionales (Alonso):
`impeccable`, `systematic-debugging`, `research`, `code-review`. Internet: sigue sin haber skill de Rainmeter,
Windhawk ni LCARS; no se instala nada.
