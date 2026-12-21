# Auditoría del mod `taskbar-show-desktop-button-aero-peek` (Aero Peek en «Mostrar escritorio») antes de instalar

> Receta: `~/.claude/recetas/auditar-terceros.md`, adaptada a un mod de Windhawk como en `auditoria-windhawk.md`
> (pasos 0, 1, 3, 4, 5, 7, 8 y 10; el 2 y el 6 solo en lo que aplican). Fecha: 2026-12-06. **No se instaló ni se
> ejecutó nada**, y tampoco se cambió el registro ni se reinició el Explorador. La DLL y el `.wh.cpp` se bajaron a
> una carpeta nueva del scratchpad solo para calcular hashes y leer la DLL en estático. Las lecturas del registro y
> de la UI (UI Automation, `WindowFromPoint`) fueron de solo lectura. Equipo: Windows 11 Pro 25H2 (26200.7171), x64,
> Windhawk 1.7.3 con `windows-11-taskbar-styler` 1.11.2 y `taskbar-icon-size` 1.3.11 cargados en `explorer.exe`.

## Veredicto: `condicional`

No encontré bloqueantes, así que no hizo falta el verificador independiente del paso 8. Es un mod de m417z (el
autor de Windhawk) de 404 líneas: engancha dos métodos de la bandeja XAML, no usa la red, no escribe en el registro
ni en archivos y corre dentro de `explorer.exe`, sin proceso propio. Las condiciones vienen de cómo lo instalamos
(sin la UI) y de un ajuste de Windows que en este PC está apagado.

### Bloque para `windhawk/install-mods.ps1` (agregar al arreglo `$mods`; no se editó el script)

```powershell
    @{ Id = 'taskbar-show-desktop-button-aero-peek'; Version = '1.0.2'; Include = 'explorer.exe'
       Dll = 'e8a30ab97bc1d452f58fd005d1a9fa3c7970abae602bb7293307d75840b28431'
       Src = 'db617ef468ab6aa85c655dc9892af9bfcf10fd9e52ef9383b58fcb4f12d0c30e'
       Settings = [ordered]@{ hoverDelay = 500 } }
```

- Lo que el script deja en el registro: `Include=explorer.exe`, `Exclude=` (vacío) y `Architecture=x86-64`, que
  coinciden con `@include` y `@architecture` del mod (`.wh.cpp:10-11`). `hoverDelay` queda como `REG_DWORD`, porque
  `500` es `[int]`.
- Los dos hashes se calcularon con la misma función `Get-Sha256` del script (DLL tal cual; fuente sin CR). Ver
  «Versión y procedencia».
- `-Check` debería imprimir `== taskbar-show-desktop-button-aero-peek 1.0.2` y `hoverDelay = 500`. `sin comprobar`
  (el script no se ejecutó).
- Desinstalar: `install-mods.ps1 -Remove taskbar-show-desktop-button-aero-peek`.

### Condiciones

1. **Activar «Habilitar Peek»**, que hoy está apagado. Ruta: `SystemPropertiesPerformance.exe` → Efectos visuales →
   marcar «Habilitar Peek» → Aceptar (por usuario, sin UAC). En este PC, `HKCU\Software\Microsoft\Windows\DWM`
   tiene `EnableAeroPeek = 0` y `HKCU\…\Explorer\VisualEffects` tiene `VisualFXSetting = 3` (personalizado).
   - Con Peek apagado, lo más probable es que DWM ignore la llamada del mod y no pase nada al pasar el ratón.
     Fuentes secundarias: `Win+,` solo funciona con «Habilitar Peek»
     ([geekrewind](https://geekrewind.com/how-to-enable-or-disable-peek-in-windows-11/), resumen de búsqueda de
     elevenforum). El mod no lo menciona. `sin comprobar` en este PC.
   - Conviene la casilla y no el registro: según la misma fuente, el cambio por registro pide reiniciar.
   - Efecto colateral: al pasar el ratón sobre una miniatura de la barra, también se ve esa ventana en Peek (como
     en Win7).
2. **Escribir `hoverDelay` explícito** (el bloque de arriba ya lo hace). `install-mods.ps1` no pasa por la UI, que es
   la que siembra los valores por defecto del bloque `WindhawkModSettings`. Si falta el valor, el motor devuelve `0`
   (`windhawk/src/windhawk/engine/mod.cpp:1403`, `value_or(0)`, en v1.7.3). En ese caso `SetTimer` recibe 0 ms (Windows
   lo sube al mínimo de 10 ms) y Peek saltaría casi al instante de rozar la esquina.
3. **Versión fija**: 1.0.2, con los dos sha256 de arriba. Para subir de versión, leer
   `git diff 9cbb604..<commit nuevo> -- mods/taskbar-show-desktop-button-aero-peek.wh.cpp`, recalcular los hashes y
   cambiar el bloque.
4. **No desactivar, actualizar ni quitar el mod con el ratón sobre la esquina.** `Wh_ModUninit` está vacío
   (`.wh.cpp:396-398`): no cancela el temporizador ni apaga Peek. Si el mod se descarga con un temporizador
   pendiente (los 500 ms después de entrar en el botón), Windows llamaría a código ya liberado y Explorer podría
   caerse. Si Peek estaba activo, quedaría puesto hasta que se mueva el ratón o se llame a DWM. Es un riesgo
   teórico, deducido del código. `sin comprobar`.
5. **Probar con Open-Shell cuando se instale** (criterio de la fase 2: «Aero Peek funciona; convive con el Taskbar
   Styler»). No se espera choque (ver «Compatibilidad»), pero no se probó.

---

## Versión y procedencia

| Dato | Valor | Estado |
|---|---|---|
| Versión fijada | **1.0.2**, la última publicada (`versions.json`: 1.0, 1.0.1, 1.0.2). Tiene ~7 meses, más de las 2 semanas de la receta | confirmado |
| Commit en `ramensoftware/windhawk-mods` | `9cbb60401acaf5a46e7df2dcb5b62cb656507d3f` (2026-04-25 16:54:52 UTC, Michael Maltsev, PR #3899). Historial del archivo: `bef04b3e` (1.0, 2025-03-26), `613c1cd9` (1.0.1, 2025-03-27), `9cbb6040` (1.0.2) | confirmado |
| Changelog 1.0.2 | «Fixed compatibility with new insider Windows 11 builds». El diff 1.0.1→1.0.2 solo agrega `-lversion`, la búsqueda del módulo `SystemTray.dll` (o `Taskbar.View.dll` < 2604 o `ExplorerExtensions.dll`) y `LoadLibraryEx(..., LOAD_LIBRARY_SEARCH_SYSTEM32)` para `dwmapi.dll`. Nada nuevo de red ni de escrituras | confirmado |
| `.wh.cpp` servido | `https://mods.windhawk.net/mods/taskbar-show-desktop-button-aero-peek/1.0.2.wh.cpp`: 12 424 B, sin CR, **idéntico byte a byte** al del commit (`cmp`). sha256 `db617ef468ab6aa85c655dc9892af9bfcf10fd9e52ef9383b58fcb4f12d0c30e` | confirmado |
| DLL de 64 bits | `https://mods.windhawk.net/mods/taskbar-show-desktop-button-aero-peek/1.0.2_64.dll`: 114 176 B. sha256 `e8a30ab97bc1d452f58fd005d1a9fa3c7970abae602bb7293307d75840b28431` (calculado aquí con `sha256sum` y con `Get-Sha256` del script) | confirmado |
| Metadatos publicados | `mods.windhawk.net` no publica sha256: `versions.json` trae solo `version` y `timestamp` (1777136092 = 2026-04-25 16:54:52 UTC, igual al commit). La comparación que sí se puede hacer es con el git: el hash de git de la DLL bajada (`f41c0818270840ecfcc73c79f6532f55983da2b7`) es **el mismo blob** que `mods/taskbar-show-desktop-button-aero-peek/1.0.2_64.dll` en la rama `pages` | confirmado |
| Quién la compiló | El commit `888bf9e2` de `pages` (2026-04-25 16:56:30 UTC, `github-actions[bot]`, mensaje `deploy: 9cbb6040…`) es el único que tocó esa DLL. El sello PE de la DLL es 2026-04-25 16:56:05 UTC, durante ese CI. `deploy.yml` en ese commit compila con Windhawk **1.7.3** (`deploy.yml:45-56`) | confirmado |
| Diferencia con la auditoría de Windhawk | En el `deploy.yml` de abril de 2026, el instalador de 1.7.3 se baja **sin** verificar el sha256 (el chequeo `5116cc17…` está en el `deploy.yml` actual, `:76`, pero no en el de `9cbb604`). Sale de la URL de la release v1.7.3 de GitHub y quizá de la caché de Actions | confirmado |
| Otras arquitecturas | `1.0.2_arm64.dll` (107 008 B, sha256 `0aaa0fef…ad9e`). `1.0.2_32.dll` da **404**, coherente con `@architecture x86-64` | confirmado |
| Firma | La DLL **no** está firmada (`NotSigned`), igual que los otros mods. La garantía es el hash más el blob de `pages` | confirmado |
| Binario = código | Coinciden las cadenas (símbolos enganchados, `ShowDesktopStack`, `dwmapi.dll`, `kernelbase.dll`) y las importaciones con el `.wh.cpp`. No es una prueba criptográfica: no se recompiló | sin comprobar |
| Avisos de seguridad | `security-advisories` del repo: `[]` | confirmado |
| Rama de desarrollo | En `m417z/my-windhawk-mods` hay un cambio sin publicar (2026-11-09: «Replace deprecated `Wh_SetFunctionHookT` with `SetFunctionHook`»), mecánico y sin subir la versión. Puede salir un 1.0.3 | confirmado |

## Qué hace el código (`mods/taskbar-show-desktop-button-aero-peek.wh.cpp` @ `9cbb604`)

| Aspecto | Detalle | Estado |
|---|---|---|
| Procesos | Solo `explorer.exe` (`:10`). **No corre en su propio proceso**: no hay `@include windhawk.exe` ni código de herramienta | confirmado |
| Al iniciar (`Wh_ModInit`, `:343-378`) | Lee `hoverDelay` (`:339-341`). Carga `dwmapi.dll` desde System32 y pide la exportación **ordinal 113**, `DwmpActivateLivePreview`, que no está documentada (`:348-353`). Si no la encuentra, el mod no carga (`:355-358`) | confirmado |
| Qué engancha | Por símbolos (`HookSymbols`, `:240-261`), dos métodos de `SystemTray::implementation::IconView`: `OnPointerMoved` (`:244`) y `OnPointerExited` (`:249`). Si el módulo de la bandeja aún no cargó, engancha `LoadLibraryExW` de `kernelbase.dll` para esperarlo (`:368-374`, `:326-337`) y lo reintenta en `Wh_ModAfterInit` (`:380-394`) | confirmado |
| Dónde busca la bandeja | `SystemTray.dll`, o `Taskbar.View.dll` si su versión mayor es < 2604, o `ExplorerExtensions.dll` (`:290-313`). Aquí: `Taskbar.View.dll` **2125.27400.20.0** (no hay `SystemTray.dll`), así que engancha `Taskbar.View.dll` | confirmado |
| Lógica | Solo actúa si el elemento es `SystemTray.IconView` y tiene un ancestro llamado `ShowDesktopStack` (`:178-181`, `:227-230`). Al primer movimiento arranca un temporizador de `hoverDelay` ms (`:131-146`, `:196-198`). Si el puntero se mueve más que la distancia de arrastre antes de que Peek se active, el temporizador vuelve a empezar (`:199-204`, `:80-84`). Al vencer, llama `DwmpActivateLivePreview(true, NULL, NULL, 3, NULL)` (`:124-129`). Al salir, cancela y llama con `false` (`:148-158`, `:234`) | confirmado |
| Red | El mod no tiene ninguna llamada de red: importa solo `windhawk.dll` (API de mods), `ole32`, `OLEAUT32`, WinRT, `VERSION`, `libc++`/`libunwind`, `msvcrt`, `USER32` (`GetSystemMetrics`, `SetTimer`, `KillTimer`) y `KERNEL32`. No hay `Wh_GetUrlContent`, WinHTTP, WinINet ni sockets. La única URL del binario es la de `llvm-project` (información de compilación) | confirmado |
| Red del motor por este mod | `HookSymbols` usa la caché de símbolos del motor (paso 3 de `auditoria-windhawk.md`): un GET a `ramensoftware.github.io/windhawk-mod-symbol-cache/taskbar-show-desktop-button-aero-peek/pdb_7FDDF32BFAB24F4F8EC648F65BF3508D1.txt`, que manda el nombre del mod y el id del PDB. Hoy responde **404**: no hay entrada para este `Taskbar.View.dll` (sello 1759529595, imagen 10 891 264 B), ni con el formato `pdb_` ni con `symbol-cache-taskbar.view.dll/<sello>-<tamaño>`. Entonces usa el PDB **que ya está en disco**: `C:\ProgramData\Windhawk\Engine\Symbols\Taskbar.View.pdb\7FDDF32B…1\Taskbar.View.pdb` (55,6 MB, bajado para `taskbar-icon-size`; su id coincide con el del `Taskbar.View.dll` cargado). Los dos símbolos decorados que busca están en ese PDB | confirmado (que no vuelva a bajarlo de msdl es inferencia de cómo funciona symsrv) |
| Registro | El mod no usa `Reg*`. El motor guarda el resultado de los símbolos en `HKLM\SOFTWARE\Windhawk\Engine\ModsWritable\taskbar-show-desktop-button-aero-peek\SymbolCache`, como con los otros mods | confirmado |
| Archivos | Ninguno: no hay `CreateFile`/`WriteFile` en el código ni en las importaciones | confirmado |
| Lo que corre solo | Nada fuera de `explorer.exe`: no hay servicio, tarea ni proceso. Solo carga cuando Windhawk inyecta el mod | confirmado |
| Autoactualización | No tiene. Los mods no se actualizan solos, y el script lo fija por versión y hash | confirmado |
| Texto para agentes | No aplica (mod en C++). El README del mod (`:23-38`) solo describe la función y enlaza un GIF de imgur, que solo vería la UI de Windhawk | confirmado |
| Licencia | GPL-3.0 según la cabecera (`:15`). El repo `windhawk-mods` no declara licencia propia en GitHub. Sin riders | confirmado |

## Requisitos y compatibilidad

| Tema | Hallazgo | Estado |
|---|---|---|
| Build de Windows | «Only Windows 11 is supported» (`:33-34`). 26200 tiene `Taskbar.View.dll` 2125.x, con los métodos de `IconView` en su PDB y la cadena `ShowDesktopStack` en el binario. El mod ya contempla el traslado a `SystemTray.dll` de las builds nuevas (≥ 2604) | confirmado (estático); funcionamiento real sin comprobar |
| Botón «Mostrar escritorio» | Hace falta que exista: el mod solo reacciona dentro de `ShowDesktopStack`. Aquí existe y es visible: UI Automation lo ve como `Show Desktop` (`SystemTray.ShowDesktopButton`) en `1908,1024`, de **12 × 56 px**, en la esquina inferior derecha de la pantalla principal. `TaskbarSd` no está en `Explorer\Advanced` (o sea, el valor por defecto: «seleccionar la esquina lejana para mostrar el escritorio» activado). `WindowFromPoint` en tres puntos de esa esquina da `Shell_TrayWnd` (`explorer`): ninguna skin de Rainmeter lo tapa. El borde derecho de la pantalla 1 es físico (la pantalla 2 está a la izquierda), así que basta con llevar el ratón a la esquina | confirmado |
| Pantalla 2 | La barra secundaria (`Shell_SecondaryTrayWnd`, en `-1920,1108`, 1920 × 56) no tiene botón «Mostrar escritorio» según UI Automation. Peek solo se activa desde la esquina de la principal | confirmado (UIA) |
| «Habilitar Peek» (`EnableAeroPeek`) | **Apagado** (`0`). Ver condición 1 | confirmado el valor; su efecto sin comprobar |
| `DisablePreviewDesktop` | Vale `1` en `Explorer\Advanced`. Es el ajuste de la barra de Windows 10 («Usar Peek…»), que lee Explorer. El mod llama a DWM directamente y no lo consulta, así que probablemente da igual. No tocarlo, salvo que la prueba falle con «Habilitar Peek» ya activo | sin comprobar |
| Barra oculta automáticamente | Issue abierto #3297: con la barra en ocultación automática, Peek no salta hasta mover un poco el ratón (no llega el primer evento de puntero). Aquí la barra está fija (visible a 56 px) | confirmado (issue); no aplica |
| `windows-11-taskbar-styler` 1.11.2 | Hay un precedente en el issue #854: un estilo que agrandaba `ShowDesktopPipe` tapaba el botón y Peek no saltaba; se arregló con `Canvas.ZIndex=-1`. Nuestro `taskbar-styler.json` (9 reglas: fondo, Inicio, botones de tareas, reloj) **no toca** `ShowDesktop*`, `SystemTray*`, `IconView`, `ZIndex` ni la visibilidad de la bandeja. Lo único colapsado es `Rectangle#BackgroundStroke`, el borde superior. No comparten funciones enganchadas: el styler usa la API de diagnóstico XAML y engancha `RegOpenKeyExW`/`RegQueryValueExW` | confirmado (estático) |
| `taskbar-icon-size` 1.3.11 | Engancha 40 símbolos de `Taskbar.View.dll` (según su `SymbolCache` en el registro), entre ellos `SystemTrayFrame::GetShowDesktopButtonColumnWidth` y `MeasureOverride`, que dan el ancho del botón (12 px medidos ya con el mod puesto). **Ninguno** es `IconView::OnPointerMoved`/`OnPointerExited`. Los dos enganchan `kernelbase!LoadLibraryExW`, y Windhawk encadena los hooks (hoy ya conviven así styler e icon-size) | confirmado (estático) |
| Open-Shell 4.4.198 | Parchea la IAT de `explorer.exe` para `dwmapi` en los **ordinales 138, 140 y 141** (transiciones del menú; `StartMenuDLL.cpp:2961-2963` en v4.4.198), no el 113. Además, el mod obtiene el 113 con `GetProcAddress`, sin pasar por la IAT. Los hooks `WH_GETMESSAGE`/`WH_MOUSE`/`WH_CBT` de Open-Shell son de mensajes y no deberían comerse los eventos de puntero XAML de la bandeja | confirmado (código); convivencia real sin comprobar |
| Actualizaciones de Windows | Si cambia `Taskbar.View.dll`, hace falta otro PDB (el motor lo baja de msdl si la caché en línea no lo tiene). Si falla, el mod no carga, pero no rompe la barra. Mismo riesgo que `taskbar-icon-size` (issue #1193 en `auditoria-windhawk.md`) | sin comprobar |

## Ajustes

| Ajuste | Tipo | Por defecto (`:40-47`) | Formato aplanado para `install-mods.ps1` |
|---|---|---|---|
| `hoverDelay`: demora en ms antes de activar Peek | entero | `500` | `[ordered]@{ hoverDelay = 500 }` → `HKLM\SOFTWARE\Windhawk\Engine\Mods\taskbar-show-desktop-button-aero-peek\Settings\hoverDelay` (`REG_DWORD` 0x1F4) |

Es el único ajuste. Lo relee en caliente con `Wh_ModSettingsChanged` (`:400-404`) cuando el script actualiza
`SettingsChangeTime`. Se deja el valor por defecto (500). Si se siente lento, bajarlo es un cambio de una línea.

## Costo en memoria

- Corre dentro de `explorer.exe`, y `tools/medir.ps1` deja `explorer` **fuera** de la línea `LAYER` (`medir.ps1:5`,
  `:23`). Para el presupuesto medido suma **0 MB**: la capa sigue en 20,9 MB de ≤ 40. No crea un proceso
  `windhawk.exe`. `confirmado`.
- Costo real dentro de `explorer` (estimado, sin medir): la imagen ocupa 124 KB (`SizeOfImage` 126 976), casi todo
  respaldado por el archivo. Lo privado son unas pocas páginas de `.data`, la IAT y algo de *heap*. `libc++.whl` y
  `libunwind.whl` ya están cargadas por los otros dos mods. Estimado: < 1 MB privado. CPU: solo trabaja con eventos
  de puntero sobre ese botón de 12 px. En reposo, cero.
- Pico único (estimado, sin medir): la primera vez, el motor resuelve los símbolos leyendo el PDB local de 55,6 MB
  dentro de `explorer` (no hay caché en línea para esta build). Después quedan en `SymbolCache` y no se repite
  hasta la próxima actualización de `Taskbar.View.dll`.
- Para comprobarlo: `tools\medir.ps1 -Seconds 60` antes y después, mirando la fila `explorer` (hoy 251,3 MB
  privados, con los otros dos mods; varía mucho por sí sola).

## Hallazgos por paso

| Paso | Hallazgo | Estado |
|---|---|---|
| 0 · Aislar | Sesión en el repo del proyecto, nunca dentro de un clon. No se clonó el repo: se bajaron cuatro archivos sueltos a `scratchpad\audit-aeropeek\` (carpeta nueva). Los scripts de lectura están en otra carpeta (`scripts-aeropeek\`). PE leído con `python -I` | confirmado |
| 1 · Versión | 1.0.2, commit `9cbb604`, fuente = servida, DLL = blob de `pages` del CI con 1.7.3, sin avisos | confirmado |
| 2 · Lo que se ejecuta solo | Solo `Wh_ModInit`/`Wh_ModAfterInit` dentro de `explorer.exe` | confirmado |
| 3 · Red | Ninguna propia. El motor consulta la caché de símbolos (404 hoy) y usa el PDB local | confirmado |
| 4 · Escrituras | Ninguna propia. El motor escribe `ModsWritable\<id>\SymbolCache` (HKLM) | confirmado |
| 5 · Autoactualización | No hay | confirmado |
| 6 · Texto para agentes | No aplica | confirmado |
| 7 · Licencia | GPL-3.0 (cabecera), sin riders | confirmado |
| 8 · Veredicto | `condicional`, sin bloqueantes | — |

## No comprobado

- Que Peek funcione de verdad en 26200 con este mod. Y en especial, que «Habilitar Peek» apagado lo bloquee y
  que con la casilla marcada funcione (condición 1).
- Que `DisablePreviewDesktop = 1` no influya.
- La convivencia real con Open-Shell (aún no instalado) y con los hooks de mensajes de su `StartMenuDLL`.
- Que la DLL salga exactamente del `.wh.cpp` del commit (no se recompiló; no hay atestación).
- El costo real en `explorer`: lo privado tras cargar y el pico de la primera resolución de símbolos.
- El riesgo de caída al descargar el mod con un temporizador pendiente (condición 4). Viene de leer el código; no
  se reprodujo.
- La salida de `install-mods.ps1 -Check` con el bloque nuevo.

## Artefactos (scratchpad de la sesión, efímeros)

Base: `C:\Users\Usuario\AppData\Local\Temp\claude\299e2ec693a63761\00760afb-bacd-4fae-95d4-57e39a558c2f\scratchpad\`

- `audit-aeropeek\served\` (`1.0.2_64.dll`, `1.0.2_arm64.dll`, `1.0.2.wh.cpp`, `versions.json` y cabeceras HTTP)
- `audit-aeropeek\commit\` (`.wh.cpp` de `9cbb604` y de 1.0.1, para el diff)
- `scripts-aeropeek\` (`pe_info.py`, `sha_like_install.ps1`, `modver.ps1`, `uia_showdesktop.ps1`, `wfp.ps1`)
