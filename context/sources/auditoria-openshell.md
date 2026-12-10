# Auditoría de Open-Shell (menú Inicio) antes de instalar

> Receta: `~/.claude/recetas/auditar-terceros.md`, adaptada a una app de escritorio madura que se instala con
> winget (pasos 0, 1, 3, 4, 5, 7, 8 y 10; 2 y 6 solo en lo que aplica). Fecha: 2026-12-05. **No se instaló ni se
> ejecutó nada**: el instalador se descargó solo para calcular su sha256. Destino: Windows 11 Pro 25H2 (build
> 26200), con la barra de tareas estilizada por Windhawk, para el proyecto `lcars-desktop`.

## Veredicto: `condicional`

No hay bloqueantes. Es instalable si se cumplen las condiciones de abajo: instalar solo el componente de menú,
apagar el chequeo semanal de versiones y dejar a Windhawk a cargo de la barra de tareas y del botón de Inicio.
Como no hay bloqueantes, no hizo falta el verificador independiente que pide el paso 8.

### Comando exacto de instalación (versión fijada, solo el menú)

```powershell
winget install --id Open-Shell.Open-Shell-Menu --exact --version 4.4.198 --source winget --scope machine --custom "ADDLOCAL=StartMenu" --accept-package-agreements --accept-source-agreements
```

- winget suma `--custom` a los switches del manifiesto, así que se ejecuta
  `OpenShellSetup_4_4_198.exe /quiet /norestart ADDLOCAL=StartMenu`. El bootstrapper extrae
  `%ALLUSERSPROFILE%\OpenShellSetup64_4_4_198.msi` y llama a `msiexec.exe /i "<msi>" /quiet /norestart ADDLOCAL=StartMenu`,
  pasando los argumentos tal cual; al terminar borra el MSI (`Src/Setup/Setup.cpp:390`, `:404`, `:440`).
- Con `ADDLOCAL=StartMenu` se instalan la feature raíz `OpenShell` (obligatoria: `Absent="disallow"`) y `StartMenu`.
  Quedan fuera **Classic Explorer** (que por defecto sí se instalaría, `Level=1`), **Classic IE** (`Level=2`, ya
  excluido por defecto) y **Update** (`Level=1`: `Update.exe`, `DesktopToasts.dll` y el activador de toasts)
  (`Src/Setup/Setup.wxs:57-122`). Este uso es el ejemplo oficial de la ayuda del instalador: «`/qn ADDLOCAL=StartMenu`
  … installs only Open-Shell Start Menu» (`Src/Setup/Setup.rc:130`).
- Pide UAC (el manifiesto declara `Scope: machine`). Desinstalar: `winget uninstall --id Open-Shell.Open-Shell-Menu --exact`.

### Condiciones

1. **Apagar el chequeo de versiones** justo después de instalar (en consola elevada). Bloquea el ajuste para todos
   los usuarios; el valor de HKLM se lee antes que el de HKCU y lo deja fijo (`Src/Lib/Settings.cpp:285-300`):
   ```powershell
   reg add "HKLM\SOFTWARE\OpenShell\OpenShell" /v Update /t REG_DWORD /d 0 /f /reg:64
   ```
   La alternativa, solo para el usuario actual, es `reg add "HKCU\Software\OpenShell\OpenShell\Settings" /v Update /t REG_DWORD /d 0 /f`.
   Sin `Update.exe` no hay interfaz para cambiarlo, porque el ajuste del menú solo sirve para generar el ADMX
   (`Src/StartMenu/StartMenuDLL/SettingsUI.cpp:4533`).
2. **Dejar la barra de tareas a Windhawk.** Mantener `CustomTaskbar=0` (es el valor por defecto,
   `SettingsUI.cpp:4465`) y `EnableStartButton=0` (valor forzado en Win10 y Win11, `SettingsUI.cpp:4902-4903`).
   Así Open-Shell solo intercepta el clic en el botón nativo y la tecla Win, y no pinta la barra ni el botón. No
   combinar «Replace Start button» de Open-Shell con los mods `start-button-replacer` o
   `taskbar-start-button-position` de Windhawk.
3. **Ejecutar el comando desde una terminal propia del usuario** (PowerShell elevada), no desde la de Claude Code.
   La acción final del MSI arranca `StartMenu.exe` (`Setup.wxs:682`, `:693`). Si ese proceso queda colgando del
   árbol de la sesión, puede morir al cerrarla, como en las trampas T120 y T155 (`sin comprobar`). Si se instala
   desde aquí de todos modos, cerrar la sesión de Windows y volver a entrar, o agregar `NOSTART=1` a `--custom` y
   reiniciar la sesión (`Setup.wxs:672`, `:693`).
4. **Fijar la versión en winget** después de instalar:
   `winget pin add --id Open-Shell.Open-Shell-Menu --exact --blocking`. Antes de subir de versión, leer
   `git diff b2070640..<sha nuevo>`. Una actualización conserva las features elegidas (`MigrateFeatures="yes"`,
   `Setup.wxs:687`).
5. **Tener a mano la recuperación.** En 4.4.198, el Restart Manager puede dejar `explorer.exe` detenido al final del
   setup (issue #2070, corregido recién en 4.4.202, PR #2552). Para recuperarlo: Ctrl+Shift+Esc → «Ejecutar nueva
   tarea» → `explorer.exe`. Si una desinstalación queda rota, usar `Utility.exe` de la release → «Remove Open-Shell»
   (sha256 publicado por GitHub: `c500948236f8cd764e29a534d4f7f112b5740e69ff7af285959f2a902ceceec4`; no se descargó).
6. **Licencia de la skin.** Si la skin LCARS reutiliza bitmaps o el texto de una skin incluida (`Src/Skins/`),
   aplica la cláusula de *assets*: uso libre solo en proyectos gratuitos. Tampoco se puede usar el nombre ni el logo
   «Open-Shell» para identificar el proyecto (detalle en el paso 7).

---

## Versión fijada y procedencia (paso 1)

| Dato | Valor | Estado |
|---|---|---|
| Versión | **4.4.198** (tag `v4.4.198`, publicada el 2026-05-12, estable) | confirmado |
| SHA del commit | `b2070640ffbe047791de25f83063fb62bbc7d22f` («Fix open/save file dialog getting stuck after Windows 11 update (#2457)») | confirmado (`git rev-parse HEAD` del clon) |
| ID de winget | `Open-Shell.Open-Shell-Menu` (moniker `openshellmenu`; versiones en winget: 4.4.198, 196, 195, 194, 191, 190, 170, 160, 152, 142, 131) | confirmado |
| URL del instalador | `https://github.com/Open-Shell/Open-Shell-Menu/releases/download/v4.4.198/OpenShellSetup_4_4_198.exe` (la misma para x86 y x64) | confirmado |
| SHA256 del manifiesto de winget | `A4D2D4459DE55B5E962BA2A14F7BB794170511649138173DFA72949837B48C3F` | confirmado |
| SHA256 del *digest* del asset en GitHub | `a4d2d4459de55b5e962ba2a14f7bb794170511649138173dfa72949837b48c3f` | confirmado |
| SHA256 calculado del instalador descargado (9 924 608 bytes) | `a4d2d4459de55b5e962ba2a14f7bb794170511649138173dfa72949837b48c3f` (**coinciden los tres**) | confirmado |
| Switches del manifiesto | `Silent: /quiet /norestart` · `SilentWithProgress: /passive /norestart` · `InstallLocation: APPLICATIONFOLDER="<INSTALLPATH>"` · `Log: /log "<LOGPATH>"` · `UpgradeBehavior: install` · `Scope: machine` (`manifests/o/Open-Shell/Open-Shell-Menu/4.4.198/…installer.yaml` en `microsoft/winget-pkgs`) | confirmado |
| Firma Authenticode del instalador | **Sin firma** (`Get-AuthenticodeSignature` → `NotSigned`). La firma con SignPath empieza en 4.4.199 (notas de la release v4.4.199) | confirmado |
| `gh attestation verify` | No hay atestaciones (HTTP 404) | confirmado |
| Cómo se construye la release | AppVeyor compila `master` con `Src\Setup\__MakeFinal.bat` y publica la release y el tag `v$(APPVEYOR_BUILD_VERSION)` como prerelease (`appveyor.yml:1-25`). Que el binario salga de ese SHA depende de confiar en AppVeyor: no hay compilación reproducible | sin comprobar |
| `gh api …/security-advisories` | `[]`, sin avisos publicados | confirmado |

**Por qué 4.4.198 y no una más nueva.** La release más reciente con dos semanas o más es **v4.4.202** (2026-10-12),
pero es una *prerelease*, igual que 4.4.199 a 4.4.202, y **ninguna está en winget**. Además, tienen regresiones
abiertas: #2539 (4.4.201, panel de Explorer en blanco), #2532 (4.4.200, vistas de tareas inestables), #2571 y #2592
(4.4.202, opacidad de la barra y barra desaparecida). 4.4.198 es la última estable (`releases/latest`) y la única
fijable por winget. Lo que se pierde al no tomar 4.4.202: binarios firmados, el arreglo de #2070 (Explorer detenido
tras el setup) y correcciones de *use-after-free* y lecturas fuera de rango (PR #2548, #2549 y #2550).

## Paso 0 · Aislamiento: confirmado

- Clon superficial del tag en `C:\Users\Usuario\AppData\Local\Temp\claude\299e2ec693a63761\3c796233-2efe-4568-b4c9-d40b90d6b53d\scratchpad\audit\openshell`
  (carpeta nueva, siempre con rutas absolutas, sin `cd` dentro). El instalador está en su propia carpeta:
  `C:\Users\Usuario\AppData\Local\Temp\claude\299e2ec693a63761\3c796233-2efe-4568-b4c9-d40b90d6b53d\scratchpad\audit\openshell-installer\OpenShellSetup_4_4_198.exe`.
  El scratchpad se puede borrar; para reconstruirlo, clonar de nuevo con el SHA de arriba.
- No se ejecutó nada del repo ni del instalador. El repo no trae `CLAUDE.md`, `.claude/`, `.mcp.json` ni hooks.
- Open-Shell no estaba instalado en el PC (`winget list` vacío, sin `HKLM\Software\OpenShell`).

## Paso 2 · Lo que se ejecuta solo (instalador, autoarranque, hooks)

| Hallazgo | Evidencia | Estado |
|---|---|---|
| El bootstrapper solo extrae el MSI de su arquitectura (XOR 0xFF y verificación FNV interna) a `%ALLUSERSPROFILE%` y lanza `msiexec` con los argumentos recibidos; luego lo borra | `Src/Setup/Setup.cpp:63-271`, `:390-442` | confirmado |
| Acciones propias del MSI: `CloseStartMenu` (ejecuta `SetupHelper.exe exitSM`, que llama a `StartMenu.exe -exit`) y `LaunchStartMenu` (arranca `StartMenu.exe` al final, salvo con `NOSTART=1`) | `Setup.wxs:682-694`; `Src/Setup/SetupHelper/SetupHelper.cpp:13-57` | confirmado |
| **Autoarranque 1**: `HKLM\Software\Microsoft\Windows\CurrentVersion\Run` → `"Open-Shell Start Menu" = "<dir>\StartMenu.exe" -autorun` (parte de la feature StartMenu) | `Setup.wxs:588-592`, `:104` | confirmado |
| **Autoarranque 2 (emulación COM)**: al autorregistrarse, `StartMenuHelper64.dll` crea `HKCR\CLSID\{ECD4FC4D-521C-11D0-B792-00A0C90312E1}\TreatAs = {D3214FBB-…}`. Así Explorer carga el helper en lugar de `explorerframe.dll` para esa clase, y el helper arranca `StartMenu.exe -startup` si `AutoStart=1`. Para escribir en claves de HKCR protegidas activa `SeBackupPrivilege` y `SeRestorePrivilege` (`REG_OPTION_BACKUP_RESTORE`) | `Src/StartMenu/StartMenuHelper/StartMenuHelper.cpp:20-26`, `:37-43`, `:114-118`, `:173-222`, `:325-341` | confirmado |
| Tarea programada «Open-Shell Start Menu»: el código existe pero **está comentado**, así que no se crea | `StartMenuHelper.cpp:228-273`, `:302-320` | descartado |
| Inyección en `explorer.exe`: `StartMenu.exe` pone un `SetWindowsHookEx(WH_GETMESSAGE)` en el hilo de la barra de tareas, con lo que `StartMenuDLL.dll` se carga en Explorer. Desde ahí parchea la IAT de funciones de `dwmapi`, `uxtheme`, `gdi32` y `user32`, además de `ShellRegisterHotKey` en `twinui` (así captura la tecla Win), y pone hooks `WH_GETMESSAGE`, `WH_MOUSE` y `WH_CBT` en Explorer. Es la función declarada del programa, no algo oculto | `Src/StartMenu/StartMenu.cpp:101`; `Src/StartMenu/StartMenuDLL/StartMenuDLL.cpp:2961-3029`, `:3048-3061`, `:3196`; `Src/Lib/IatHookHelper.cpp:51-126` | confirmado |
| Tras una actualización de Windows (si sube la versión de `user32.dll` respecto de `HKLM\…\OpenShell\WinVersion`), `-autorun` muestra un aviso y pide **UAC** para relanzarse con `-upgrade`, que vuelve a registrar el helper con `regsvr32 /s` | `StartMenu.cpp:279-330`, `:451-468` | confirmado |
| No hay texto dirigido a agentes (paso 6): no aplica a una app de escritorio | — | descartado |

## Paso 3 · Red y telemetría

| Llamada | Dominio · datos | Cómo se apaga | Estado |
|---|---|---|---|
| **Chequeo de versión semanal**, lanzado desde el propio menú cada vez que se abre (y a lo sumo una vez por semana) **aunque `Update.exe` no esté instalado** | `GET https://api.github.com/repos/Open-Shell/Open-Shell-Menu/releases/latest` (`/releases` si `Nightly=1`) por WinINet, con el proxy del sistema. Envía la IP y el User-Agent `"Open-Shell Menu 4.4.198 (Win <versión>)"`. Guarda `LastUpdateTime` en `HKCU\Software\OpenShell\OpenShell` | Ajuste compartido `Update` (DWORD, por defecto 1) = 0 en HKLM (fijo) o en HKCU (ver la condición 1). Si está en 0, retorna antes de cualquier conexión | confirmado (`Src/StartMenu/StartMenuDLL/MenuContainer.cpp:8654`; `Src/Lib/DownloadHelper.cpp:158-283`, `:172`, `:387-493`, `:456-457`, `:466`, `:474-475`, `:670-672`) |
| Qué pasa si encuentra una versión nueva | Solo intenta lanzar `<dir>\Update.exe -popup`. Sin la feature Update, `CreateProcess` falla en silencio: **no descarga ni instala nada** | — | confirmado (`MenuContainer.cpp:7358-7375`) |
| Descarga del instalador nuevo (solo en `Update.exe`, que queda excluido) | La verificación de la firma del archivo descargado **está comentada**. Se baja por HTTPS desde GitHub, sin checksum ni firma, y lo abre el usuario | Se evita excluyendo la feature Update (`ADDLOCAL=StartMenu`) | confirmado (`DownloadHelper.cpp:809-823`; `Src/Update/Update.cpp:249-270`) |
| «Search the Internet» del cuadro de búsqueda | Lo inicia el usuario: abre el navegador con la consulta | `SearchInternet=0` si se quiere ocultar | confirmado (`MenuContainer.cpp:1049`, `:1154`; `SettingsUI.cpp:4387`) |
| Estado de Windows Update en el menú de apagado (`CheckWinUpdates`) | Local (`ISystemInformation`, `wuaext.dll`), sin red | — | confirmado (`MenuContainer.cpp:7377-7420`) |
| Telemetría, analítica o IDs de máquina | El único código de red de todo `Src/` está en `Src/Lib/DownloadHelper.cpp` (búsqueda de `WinHttp`, `InternetOpen`, `URLDownload`, `socket`) | — | descartado |

No exige cuenta, clave ni API de pago.

## Paso 4 · Escrituras fuera de su carpeta

| Dónde | Qué | Estado |
|---|---|---|
| `C:\Program Files\Open-Shell\` (con `Skins\`) | Binarios, `.chm`, `PolicyDefinitions.zip` y skins incluidas | confirmado (`Setup.wxs:39-44`, `:417-575`) |
| `C:\Windows\System32\StartMenuHelper64.dll` y `C:\Windows\SysWOW64\StartMenuHelper32.dll` | Extensión de shell autorregistrada (`SelfRegCost`) | confirmado (`Setup.wxs:644-660`) |
| `HKLM\Software\OpenShell\OpenShell` | `Version`, `Path`, `DefaultLanguage`, `WinVersion` | confirmado (`Setup.wxs:577-587`; `StartMenuHelper.cpp:275-299`) |
| `HKLM\…\CurrentVersion\Run` | Autoarranque (ver el paso 2) | confirmado |
| `HKCR\CLSID\{ECD4FC4D-…}\TreatAs` | Emulación COM en Explorer (ver el paso 2) | confirmado |
| `HKCR\CLSID\{E595F05F-…}`, `{D3214FBB-…}`, `{5ab14324-…}`, `{82e749ed-…}` y `ContextMenuHandlers\StartMenuExt` en `exefile`, `lnkfile`, `Folder` y `Launcher.ImmersiveApplication`/`DesktopPackagedApplication`/`SystemSettings` | Entrada «Pin to Start menu» en el menú contextual y carpeta «Modern Settings» | confirmado (`StartMenuHelper/*.rgs`; `StartMenuHelper.cpp:121-126`) |
| Menú Inicio de todos los usuarios → carpeta `Open-Shell` | Accesos a la ayuda, el readme y la configuración (con `START_MENU_FOLDER=1`, el valor por defecto) y «Start Screen.lnk» | confirmado (`Setup.wxs:45-53`, `:485-494`, `:602-643`, `:671`) |
| `HKCU\Software\OpenShell\StartMenu\Settings` y `HKCU\Software\OpenShell\OpenShell\Settings` | Ajustes del usuario | confirmado (`Src/Lib/Settings.cpp:405-430`, `:575-594`, `:613-640`) |
| `%LOCALAPPDATA%\OpenShell\` | `DataCache.db` (caché de ítems), `ModernSettings.dat`, logs opcionales y volcados de fallo | confirmado (`StartMenuDLL/ItemManager.cpp:3238`, `:3399`; `StartMenuHelper/ModernSettings.cpp:4`; `MenuContainer.cpp:7632`; `StartMenuDLL.cpp:95-110`) |
| `%ALLUSERSPROFILE%\OpenShellSetup64_4_4_198.msi` | Temporal durante el setup; se borra al terminar | confirmado (`Setup.cpp:390`, `:440`) |
| PATH, variables de entorno, perfiles de shell, `~/.claude` o el vault | Nada | descartado (búsqueda en `Src/`) |

No hay escrituras por `tmp` + renombrado en rutas del vault.

## Paso 5 · Autoactualización y dependencias

- **No se autoactualiza**: como mucho avisa (y sin `Update.exe`, ni eso), y queda apagado con la condición 1.
  `confirmado`.
- Dependencia de terceros: solo `nlohmann.json 3.11.2`, fijada en `Src/Lib/packages.config`. `confirmado`.
- Es un binario nativo compilado por AppVeyor. No descarga nada en tiempo de ejecución, salvo el JSON de versiones.
  `confirmado`.

## Compatibilidad con Windows 11 24H2/25H2 y con Windhawk

Issues revisados el 2026-12-05 (`gh search issues`). Los de Classic Explorer (#2365, #2406, #2594) no aplican porque
esa feature queda fuera.

| Issue | Qué dice | Relevancia |
|---|---|---|
| #2359 (abierto) | En 25H2, a algunos no les arranca solo al iniciar sesión (4.4.196). Lo arreglan abriéndolo a mano | Media. Si pasa: cerrar sesión, o revisar `AutoStart` y el valor de `Run` |
| #2348 (cerrado) | Menú muerto hasta reiniciar Explorer, atribuido a KB5068861 (Windows). El autor lo da por resuelto en 25H2 26200.7922. Usa **Windhawk** y no lo culpa | Baja |
| #2325 (abierto) | La tecla Win abre el menú nativo en vez del de Open-Shell. Pasa con **ExplorerPatcher**, que no se usará aquí | Baja |
| #2299, #2343, #2318 (cerrados el 2026-05-12) | «Backup → Load/Save XML» se colgaba en 24H2/25H2. **Corregido en 4.4.198** (PR #2457) | Resuelto en la versión fijada |
| #2376 (abierto) | En 25H2 el vidrio y la transparencia del menú no se ven bien | Baja para LCARS (fondo opaco). Además, `.skin7` no admite `fullalpha` ni `fullglass` (`SkinTutorial.html:312`) |
| #2509 (abierto) | Explorer se cae en 26200, pero el volcado culpa a WindowBlinds y muestra que Open-Shell ni estaba cargado | Ninguna |
| #2470 (abierto) | La configuración del menú no abre en 25H2 (4.4.198). Hay un atajo: Shift+clic derecho en el botón | Baja |
| #2603 (abierto, 2026-11-25) | Aviso 1946: no se pudo poner `StartPinOption` en «Start Screen.lnk» (4.4.198) | Baja: el MSI lo trata como aviso, no como error. Confirmar en el log |
| #2526 (cerrado) | Fallo ocasional con el mod de **Windhawk** `taskbar-primary-on-secondary-monitor` (4.4.200) | Baja: ese mod no está en el plan |
| #2280 (cerrado) | Programas que no abrían desde el menú: la causa era **Windhawk**, y se arregló con su lista de exclusiones | Si pasa, mirar primero Windhawk |

**Convivencia con Windhawk (Taskbar Styler).** Ningún issue reporta un conflicto con `windows-11-taskbar-styler`.
Varios usuarios usan los dos a la vez (#2348, #2526, #2280). El reparto que lo hace posible: Windhawk estiliza el
XAML de la barra, y Open-Shell (con `EnableStartButton=0` y `CustomTaskbar=0`) solo intercepta el clic y la tecla
Win y dibuja su propia ventana de menú. Los dos se inyectan en `explorer.exe`: Open-Shell con parches en la IAT y
Windhawk con hooks *inline*. Un conflicto puntual es posible pero no está documentado. Estado: `sin comprobar` en
este PC. El mod `windows-11-start-menu-styler` deja de importar, porque el menú nativo no se mostrará.

## Skins y ajustes (para `lcars-desktop`)

- **Carpeta de skins**: solo `<carpeta de instalación>\Skins\`, es decir, `C:\Program Files\Open-Shell\Skins\`. No
  hay carpeta por usuario: `GetSkinsPath` usa la carpeta del módulo + `Skins\` (`Src/StartMenu/StartMenuDLL/SkinManager.cpp:3245-3257`),
  y la lista de la configuración se arma con `*.skin7` o `*.skin` de esa carpeta (`SettingsUI.cpp:221-240`). Copiar
  ahí requiere ser administrador (`SkinTutorial.html:37`, `:77`).
- **Formato**: un `.skin7` (estilo Windows 7) es una DLL de solo recursos. El recurso obligatorio es de tipo `SKIN` con
  ID=1 (el texto de la skin); los bitmaps van en `BITMAP` (BMP) o en `IMAGE` (PNG/JPG) (`SkinTutorial.html:66`, `:95`).
  Se carga **como datos** (`LoadLibraryEx(..., LOAD_LIBRARY_AS_DATAFILE|LOAD_LIBRARY_AS_IMAGE_RESOURCE)`,
  `SkinManager.cpp:3137`), así que una skin no ejecuta código.
- **Modo de desarrollo «Custom»**: `1.txt` (descripción) + `<id>.bmp` o `.png` sueltos en `Skins\` aparecen como skin
  «Custom» sin compilar (`SkinTutorial.html:891-905`; `SettingsUI.cpp:224`; `SkinManager.cpp:1711`). Sirve para
  iterar antes de empaquetar el `.skin7`.
- **Documentación del formato en el clon**:
  - Tutorial y referencia completos: `Src/Localization/English/SkinTutorial.html` (2203 líneas; es el «How To Skin a
    Start Menu»).
  - Valores por defecto de una skin vacía: `Src/StartMenu/StartMenuDLL/SkinDescription7.txt` (`.skin7`) y
    `SkinDescription.txt` (`.skin`).
  - Fuentes de skins de ejemplo: `Src/Skins/<Nombre>7/` (por ejemplo `Metro7`, `Midnight7`, `Win7Aero7`).
  - Botón de Inicio custom: `Src/Localization/English/ButtonTutorial.html`.
- **Ajustes en XML**: se pueden exportar e importar.
  - Por línea de comandos: `"C:\Program Files\Open-Shell\StartMenu.exe" -backup <archivo.xml>` exporta, y
    `"C:\Program Files\Open-Shell\StartMenu.exe" -xml <archivo.xml>` importa y recarga el menú
    (`Src/StartMenu/StartMenu.cpp:568-594`). El parser admite rutas entre comillas (`Src/Lib/StringUtils.cpp:460`, `GetToken`).
  - Desde la interfaz: Configuración → Backup → Save/Load XML (`Settings.cpp:1675`, `:1705`).
  - Formato: `<Settings component="StartMenu" version="4.4.198">` con un elemento por ajuste
    (`Settings.cpp:702-760`, `:858-900`). **No se exportan** los valores por defecto, los fijados por HKLM o por
    política, ni los compartidos (por ejemplo `Update`), así que la condición 1 va aparte.
  - Ajustes útiles para versionar: `MenuStyle` (Win7 = estilo de `.skin7`), `SkinW7`, `SkinVariationW7`,
    `SkinOptionsW7`, `WinKey`, `MouseClick`, `AutoStart`, `EnableStartButton`, `CustomTaskbar`
    (`SettingsUI.cpp:4137`, `:4163`, `:4179`, `:4334`, `:4445-4466`).
  - También hay plantillas ADMX en `PolicyDefinitions.zip` para fijar valores por política.

## Paso 7 · Licencia y riders

| Ítem | Evidencia | Estado |
|---|---|---|
| Código bajo **MIT**. SPDX en GitHub y licencia en winget: `MIT`. Coinciden | `LICENSE:1-21`; `Src/LICENSE.txt:1-24` | confirmado |
| **Rider de assets**: bitmaps, iconos, **skins** y documentación HTML tienen copyright. Uso comercial solo con permiso escrito; uso libre en proyectos gratuitos y builds personales | `Src/LICENSE.txt:27-39` | confirmado. Condición 6 si la skin LCARS deriva de assets incluidos |
| Marca: el nombre y el logo «Open-Shell» no se pueden usar en proyectos públicos ni para identificar otros productos | `Src/LICENSE.txt:41-43`; EULA del instalador, punto 4 (`Src/Localization/English/OpenShellEULA.rtf`) | confirmado |
| EULA del binario: gratis para uso personal y comercial; redistribución gratuita | `OpenShellEULA.rtf`, puntos 2 y 3 | confirmado |
| Cláusulas contra Anthropic, «AI companies» o LLM, «Commons Clause» o versión Pro cerrada | Búsqueda en `LICENSE`, `Src/LICENSE.txt` y `README.md` | descartado |
| Cabeceras «Confidential information of Ivo Beltchev…» en algunos `.cpp` | `Src/Setup/Setup.cpp:3`, `SetupHelper.cpp:3`. Son restos de Classic Shell: el autor liberó el código bajo MIT (`Src/LICENSE.txt:4`) | confirmado (sin efecto) |

## Paso 10 · Registro

Este archivo. Como no se instaló, falta la prueba de humo del paso 9. Después de instalar, conviene revisar:

- que `C:\Program Files\Open-Shell\` tenga `StartMenu.exe` y `StartMenuDLL.dll`, y **no** `ClassicExplorer*.dll`,
  `ClassicIE*` ni `Update.exe`;
- que exista `HKLM\SOFTWARE\OpenShell\OpenShell\Update = 0`;
- que no haya nada nuevo en `~/.claude` ni en el PATH.

## No comprobado

- Que el binario de la release salga exactamente del commit `b2070640`: no hay atestación ni build reproducible, y
  la release la publica AppVeyor. Sí coinciden los tres sha256 (winget, GitHub y local).
- El contenido real del MSI embebido: no se extrajo (`extract64` habría ejecutado el bootstrapper). Tampoco se
  confirmó que `ADDLOCAL=StartMenu` deje afuera la feature Update en el MSI compilado; se dedujo de `Setup.wxs` y de
  la ayuda oficial.
- Si el `StartMenu.exe` que lanza el MSI muere al cerrar la sesión de Claude Code cuando se instala desde su
  terminal (condición 3).
- La convivencia real con Windhawk y `windows-11-taskbar-styler` en este PC (25H2, build 26200): no hay issues de
  conflicto, pero tampoco una prueba.
- Si en 25H2 aparecen los problemas de arranque automático de #2359 o el aviso 1946 de #2603.
- El comportamiento de la emulación COM `TreatAs` y de los hooks frente a futuras actualizaciones acumulativas
  de Windows (aviso y UAC de `-upgrade`).
- Si Windhawk ya está instalado: `winget list --name Windhawk` no lo encontró, pero pudo instalarse por otra vía.
- Fuera del alcance de la receta: «LCARS» es una marca de Paramount/CBS. Para un uso personal no importa, pero
  habría que mirarlo si la skin se publica.
