# Auditoría de Rainmeter (capa de escritorio LCARS) antes de instalar

> Receta: `~/.claude/recetas/auditar-terceros.md`, adaptada a una app de escritorio madura que se instala con
> winget (pasos 0, 1, 3, 4, 5, 7, 8 y 10; 2 y 6 solo en lo que aplica). Fecha: 2026-12-05. **No se instaló ni se
> ejecutó nada**: el instalador se descargó solo para calcular su sha256 y se abrió con 7-Zip para listar su
> contenido, sin ejecutarlo. Destino: Windows 11 Pro 25H2 (build 26200), proyecto `lcars-desktop` (skins propias).

## Veredicto: `condicional`

No hay bloqueantes. El único punto delicado es la **autoactualización**: está activa por defecto y, al arrancar,
**ejecuta sola un instalador nuevo en modo silencioso**. Se puede apagar con dos claves de `Rainmeter.ini`, así que
es una condición y no un bloqueante. Como no hay bloqueantes, no hizo falta el verificador independiente que pide
el paso 8.

### Comando exacto de instalación (versión fijada)

Paso previo (condición 1, en PowerShell como usuario normal): crear el `Rainmeter.ini` con la autoactualización
apagada **antes** del primer arranque.

```powershell
New-Item -ItemType Directory -Force "$env:APPDATA\Rainmeter" | Out-Null
Set-Content -Path "$env:APPDATA\Rainmeter\Rainmeter.ini" -Encoding Unicode -Value "[Rainmeter]`r`nDisableVersionCheck=1`r`nDisableAutoUpdate=1"
```

Instalación:

```powershell
winget install --id Rainmeter.Rainmeter --exact --version 4.5.28.3936 --source winget --silent --custom "/AUTOSTARTUP=0" --accept-package-agreements --accept-source-agreements
```

Después, fijarlo en winget:

```powershell
winget pin add --id Rainmeter.Rainmeter --exact --blocking
```

- winget usa el switch silencioso de NSIS por defecto (`/S`) y le suma `--custom`, así que se ejecuta
  `Rainmeter-4.5.28.exe /S /AUTOSTARTUP=0`. winget comprueba el SHA256 del manifiesto antes de ejecutarlo.
- Es una instalación estándar en `C:\Program Files\Rainmeter`, de 64 bits en un equipo x64. El instalador arranca
  como usuario (`RequestExecutionLevel user`, `Build/Installer/Installer.nsi:45`) y se eleva solo con el plugin
  UAC (`Installer.nsi:572-582`, macro `Elevate` en `:92-117`), así que **pide UAC**. `--scope user` no sirve: el
  manifiesto solo declara `Scope: machine` y la instalación estándar exige administrador.
- En modo silencioso, una instalación nueva **no arranca Rainmeter al terminar**: `FinishRun` solo se llama si ya
  había una instancia corriendo (`Installer.nsi:201`, `:307-312`, `:610-615`).
- `/AUTOSTARTUP=0` es el valor por defecto en modo silencioso (`Installer.nsi:211-227`); se escribe para que quede
  explícito. Variante con autoarranque: `--custom "/AUTOSTARTUP=1"`. Solo es seguro si la condición 1 ya está
  cumplida.
- Desinstalar: `winget uninstall --id Rainmeter.Rainmeter --exact`. En modo silencioso **conserva**
  `%APPDATA%\Rainmeter` y `Documentos\Rainmeter\Skins`: solo los borra si se marca la casilla en la interfaz
  (`Installer.nsi:972-983`).

### Condiciones

1. **Apagar el chequeo de versiones y la autoinstalación antes del segundo arranque.** Con el bloque de arriba,
   las claves `DisableVersionCheck=1` y `DisableAutoUpdate=1` se leen en `Library/Rainmeter.cpp:1663-1664`; con
   `DisableVersionCheck=1` nunca se llama a `CheckForUpdates` (`Rainmeter.cpp:563-566`, que es el único punto
   desde donde se llama). El primer arranque nunca comprueba versiones porque crea `Rainmeter.data` y solo muestra
   la bienvenida (`Rainmeter.cpp:559-562`); por eso también vale desmarcar «Check for updates» y «Auto-install
   updates» en *Manage → Settings* durante la primera sesión (`Library/DialogManage.cpp:2468-2470`,
   `:2584-2593`). Crear el `.ini` antes tiene un efecto secundario útil: no se activa la disposición *illustro
   default* (la de la bienvenida), porque `CreateOptionsFile` solo copia esa disposición si el `.ini` no existe
   (`Rainmeter.cpp:296-302`, `:789-796`). El archivo se escribe en UTF-16 LE. Si se escribe en otra codificación,
   Rainmeter lo convierte y deja una copia en `Layouts\` (`Rainmeter.cpp:2209-2239`).
   **Sin esta condición**, en Windows ≥ 10.0.18362 de 64 bits Rainmeter consulta
   `status-v5-capable.json` (`Library/UpdateCheck.cpp:50-59`). Hoy ese archivo ofrece 4.5.28, pero cuando salga
   la 5.0 estable descargará su instalador y, en el arranque siguiente, lo ejecutará con
   `/S /RESTART=1 /PORTABLE=… /VERSION=… /D=…` (`Rainmeter.cpp:315-344`, línea `:339`), por encima del pin de
   winget. La propia ayuda de winget avisa de que «a pinned package may still upgrade on its own».
2. **Solo skins propias o auditadas.** Una skin es código, no datos: abre todas las bibliotecas de Lua 5.1.5,
   incluidas `os` e `io` (`luaL_openlibs`, `Library/lua/LuaScript.cpp:37`), puede ejecutar programas
   (`RunCommand` con `CreateProcess`, `Plugins/PluginRunCommand/PluginRunCommand.cpp:262`, además de las acciones
   de ratón) y puede hacer peticiones de red (WebParser). No abrir archivos `.rmskin` de terceros sin auditarlos: la
   asociación `.rmskin` → `SkinInstaller.exe` (`Installer.nsi:751-759`) instala también **DLL de plugins** en
   `%APPDATA%\Rainmeter\Plugins` (`Library/DialogInstall.cpp:1523`), y Rainmeter las carga como código nativo
   (`Library/MeasurePlugin.cpp:151-170`). Esto vale también para la skin LCARS-Door
   (`2bndy5/LCARS-Door-Rainmeter-Skin`) si se reutiliza.
3. **Fijar la versión en winget** (comando de arriba) y, antes de subir de versión, leer
   `git diff cbd52881..<sha nuevo>`. Ojo: la 5.0 cambia de rama mayor, así que habrá que auditarla de nuevo.
4. **No arrancar Rainmeter desde la terminal de Claude Code**: hacerlo desde el menú Inicio o con el autoarranque.
   Un proceso que cuelga del árbol de la sesión puede morir al cerrarla, como en T120/T155 (`sin comprobar` para
   Rainmeter). La instalación silenciosa no lo arranca, así que el comando de winget no tiene ese problema.
5. **WebParser solo contra URL de confianza**, si algún día se usa. Las bibliotecas que trae incluidas son viejas
   (PCRE 8.37 de 2015 y zlib 1.2.8; ver el paso 5) y procesan ese contenido.

---

## Versión fijada y procedencia (paso 1)

| Dato | Valor | Estado |
|---|---|---|
| Versión | **4.5.28.3936** (tag `v4.5.28.3936`, release estable publicada el 2026-10-12, hace 54 días) | confirmado |
| SHA del commit | `cbd528813fa72fd48fb946c0e994367ed1aca415` («UpdateCheck: Use status-v4.json for clients unable to upgrade to v5», Biru Mohanathas, commit sin firmar) | confirmado (`git rev-parse HEAD` del clon) |
| ID de winget | `Rainmeter.Rainmeter` (moniker `rainmeter`; versiones: 4.5.28.3936, 4.5.27.3934, 4.5.26.3894, 4.5.26, 4.5.25, 4.5.24, 4.5.23, 4.5.21, 4.5.20) | confirmado |
| URL del instalador | `https://github.com/rainmeter/rainmeter/releases/download/v4.5.28.3936/Rainmeter-4.5.28.exe` (un solo instalador x86 que instala 32 o 64 bits) | confirmado |
| SHA256 del manifiesto de winget | `DE6E010F8C28882BC28DCD8F319C899F34DFDDEC51E1E4DD4E7A23F68EBFE14D` | confirmado |
| SHA256 del *digest* del asset en GitHub | `de6e010f8c28882bc28dcd8f319c899f34dfddec51e1e4dd4e7a23f68ebfe14d` | confirmado |
| SHA256 calculado del instalador descargado (2 634 752 bytes) | `de6e010f8c28882bc28dcd8f319c899f34dfddec51e1e4dd4e7a23f68ebfe14d` (**coinciden los tres**, y también el `download_sha256` que publica hoy `version.rainmeter.net`) | confirmado |
| Manifiesto de winget | `InstallerType: nullsoft` · `Scope: machine` · `UpgradeBehavior: install` · `FileExtensions: rmskin` · `ProductCode: Rainmeter` · sin `InstallerSwitches` propios, así que usa los de NSIS (`/S`, `/D=<ruta>`) (`manifests/r/Rainmeter/Rainmeter/4.5.28.3936/…installer.yaml` en `microsoft/winget-pkgs`) | confirmado |
| Firma Authenticode | Instalador: `Valid`, firmante `CN=SignPath Foundation` (CA GlobalSign GCC R45 CodeSigning CA 2020, sello de tiempo DigiCert 2026). Los **80** `.exe` y `.dll` extraídos del instalador también tienen firma `Valid` de SignPath Foundation | confirmado |
| El binario sale del SHA fijado | Las dos `Rainmeter.dll` del instalador (x86 y x64) llevan incrustado `cbd528813fa72fd48fb946c0e994367ed1aca415` (cadena UTF-16) y la hora de compilación 2026-10-12 17:06, dos minutos después del commit. `Build.bat` solo incrusta `COMMIT_HASH` si existe `GITHUB_SHA`, es decir, en GitHub Actions (`Build/Build.bat:73`). El flujo de la release compila en `windows-2022`, firma con SignPath y empaqueta con NSIS 3.12.0 (`.github/workflows/build-signpath.yml:1-100`; acciones fijadas por SHA) | confirmado |
| Ejecución de Actions de esa release | No apareció ninguna ejecución de `build-signpath` para el tag ni para el SHA (la API no lista ejecuciones entre el 2026-09-28 y el 2026-11-30). El asset lo subió a mano `jsmorley` | sin comprobar |
| `gh attestation verify` | No hay atestaciones (HTTP 404) | confirmado |
| `gh api …/security-advisories` | `[]`, sin avisos publicados. NVD (`keywordSearch=rainmeter`): 0 CVE | confirmado |

**Por qué 4.5.28 y no la 5.0.** Las 5.0.0.5293 (RC1, 2026-10-12) y 5.0.0.5363 (RC2, 2026-11-15) son
*prereleases*, y además hay tags 5.0 de hace horas (5371, del 2026-12-04). 4.5.28 es la estable más reciente, tiene
más de dos semanas y está en winget. Lo que se pierde: **NowPlaying con la sesión de medios de Windows (SMTC)**, que
llega en la 5.0 (ver los plugins).

## Paso 0 · Aislamiento: confirmado

- Clon superficial del tag en
  `C:\Users\Usuario\AppData\Local\Temp\claude\299e2ec693a63761\3c796233-2efe-4568-b4c9-d40b90d6b53d\scratchpad\audit\rainmeter`
  (carpeta nueva, rutas absolutas, sin `cd` dentro). El instalador está aparte, en
  `C:\Users\Usuario\AppData\Local\Temp\claude\299e2ec693a63761\3c796233-2efe-4568-b4c9-d40b90d6b53d\scratchpad\audit\installer\Rainmeter-4.5.28.exe`,
  y su contenido extraído con 7-Zip en
  `C:\Users\Usuario\AppData\Local\Temp\claude\299e2ec693a63761\3c796233-2efe-4568-b4c9-d40b90d6b53d\scratchpad\audit\installer-extract`.
  El scratchpad se puede borrar; para reconstruirlo, clonar de nuevo con el SHA de arriba.
- No se ejecutó nada del repo ni del instalador. El repo no trae `CLAUDE.md`, `.claude/`, `.mcp.json` ni hooks.
- Rainmeter no estaba instalado (`winget list` vacío; no existen `%APPDATA%\Rainmeter`, `C:\Program Files\Rainmeter`
  ni `Documentos\Rainmeter`). La carpeta Documentos es local (`%USERPROFILE%\Documents`, no OneDrive).

## Paso 2 · Lo que se ejecuta solo (instalador y autoarranque)

| Hallazgo | Evidencia | Estado |
|---|---|---|
| Opciones del instalador en modo silencioso: `/S`, `/LANGUAGE=<LCID>`, `/RESTART=0\|1`, `/AUTOSTARTUP=0\|1`, `/PORTABLE=1`, `/VERSION=32\|64`, `/D=<ruta>` (en una instalación estándar se ignora `/D=`, que solo vale en modo portable) | `Installer.nsi:184-278` | confirmado |
| Cierra un Rainmeter en marcha (`WM_CLOSE` a la ventana `DummyRainWClass`) antes de copiar los archivos | `Installer.nsi:609-634` | confirmado |
| Copia `Rainmeter.exe`, `Rainmeter.dll`, `RestartRainmeter.exe`, `SkinInstaller.exe`, `Plugins\*.dll` (sin los `*Example*`), `Languages\`, y las skins y disposición *illustro* por defecto en `Defaults\` | `Installer.nsi:546-555`, `:694-717` | confirmado (y coincide con el listado de 7-Zip) |
| **Autoarranque**: solo un acceso directo **por usuario**, `%APPDATA%\Microsoft\Windows\Start Menu\Programs\Startup\Rainmeter.lnk`, creado en el contexto del usuario (`UAC_AsUser_Call`). En modo silencioso se crea solo con `/AUTOSTARTUP=1` (o si ya existía uno); en la interfaz gráfica la casilla viene **marcada** en una instalación nueva | `Installer.nsi:211-227`, `:430-434`, `:785-798`, `:875-878` | confirmado |
| Sin clave `Run`, sin tarea programada, sin servicio: el único código de autoarranque es el acceso directo | búsqueda de `CurrentVersion\Run`, `ITaskService`, `SchTasks` en el código y en el instalador | descartado |
| El acceso directo del menú Inicio es para todos los usuarios (`$SMPROGRAMS\Rainmeter.lnk`) | `Installer.nsi:775-783` | confirmado |
| Modo portable (`/PORTABLE=1`): sin UAC, sin registro, sin accesos directos; deja `Rainmeter.ini` dentro de la carpeta | `Installer.nsi:573`, `:721`, `:806-812` | confirmado |
| Texto dirigido a agentes (paso 6): no aplica a una app de escritorio | — | descartado |

## Paso 3 · Red y telemetría

README, «Privacy policy»: «This program will not transfer any information to other networked systems unless
specifically requested by the user or the person installing or operating it» (`README.md:11-13`). Lo que hace el
código:

| Llamada | Dominio · datos | Cómo se apaga | Estado |
|---|---|---|---|
| **Chequeo de versión**, en cada arranque salvo el primero (no hay temporizador periódico) | `GET https://version.rainmeter.net/rainmeter/status-v5-capable.json` en x64 con Windows ≥ 10.0.18362 (si no, `status-v4.json`), por WinINet con el proxy del sistema y el User-Agent `Rainmeter`. No envía identificadores: solo la IP. Guarda `LastCheck` en `Rainmeter.data` | `DisableVersionCheck=1` en `[Rainmeter]` de `Rainmeter.ini` (o la casilla «Check for updates») | confirmado (`UpdateCheck.cpp:34-36`, `:50-59`, `:113-229`, `:340-359`; `Rainmeter.cpp:559-566`, `:1663`) |
| **Descarga del instalador nuevo** si hay versión mayor | `URLDownloadToFile` desde la `download_url` del JSON. Solo acepta `https://github.com/rainmeter/rainmeter/` o `https://builds.rainmeter.net/` y un archivo que empiece por `Rainmeter`. Lo guarda en `%APPDATA%\Rainmeter\Updates\` y comprueba el SHA256 del JSON más la firma Authenticode (`WinVerifyTrust`, sin comprobar revocación: `WTD_REVOKE_NONE`) | `DisableAutoUpdate=1` (con el chequeo encendido, solo avisa en la bandeja) | confirmado (`UpdateCheck.cpp:368-464`, `:466-568`, `:570-636`, línea `:587`) |
| Telemetría, analítica, envío de errores o IDs de máquina | Ninguno. Las únicas llamadas de red del núcleo son las del actualizador, WebParser (`Library/MeasureWebParser.cpp:131`, `Library/Net.cpp:75`, `:187`) y las letras de NowPlaying. `Rainmeter.stats` guarda en local las estadísticas de red de la measure `Net` (`Rainmeter.cpp:2097-2109`) | — | descartado |
| WebParser (measure integrada) | Solo si una skin lo usa, contra la URL que la skin defina. La skin por defecto *illustro\Network* consulta `https://checkip.amazonaws.com/` (`Build/Skins/illustro/Network/Network.ini:41-42`), pero **no viene activa** en la disposición por defecto | No usar WebParser, o no cargar esa skin | confirmado |
| Letras de NowPlaying | `https://www.letras.mus.br/winamp.php?musica=<título>&artista=<artista>`, **solo** si una skin usa `PlayerType=LYRICS` | No usar `PlayerType=LYRICS` | confirmado (`Library/NowPlaying/Player.cpp:151-163`) |
| Plugin Ping | ICMP al host que fije la skin | No usar el plugin | confirmado (`Plugins/PluginPing/Ping.cpp:264`) |
| Botones de la interfaz (ayuda, foro, página web) | Abren el navegador solo cuando el usuario hace clic | — | confirmado (`Library/TrayIcon.cpp:22-24`; `Library/DialogAbout.cpp:1885-1890`) |

## Paso 4 · Escrituras fuera de su carpeta

| Dónde | Qué | Estado |
|---|---|---|
| `HKLM\SOFTWARE\Rainmeter` (ruta, `Language`, `NonDefault`) | Instalador. Como NSIS corre en 32 bits y no hay `SetRegView`, la ruta efectiva es `HKLM\SOFTWARE\WOW6432Node\Rainmeter`, que es la vista que lee Rainmeter (`KEY_WOW64_32KEY`) | confirmado por código (`Installer.nsi:722-725`; `Rainmeter.cpp:382`); la ruta WOW6432Node es inferida |
| `HKLM\…\Uninstall\Rainmeter` | Datos de desinstalación (`uninst.exe`) | confirmado (`Installer.nsi:727-749`, `:805`) |
| `HKCR\.rmskin` → `Rainmeter.SkinInstaller` (abrir = `SkinInstaller.exe "%1"`) | Instalador | confirmado (`Installer.nsi:751-759`) |
| `HKCR\.inc`: **solo si `.inc` no tiene asociación**, le copia la de `.ini` | Efecto secundario menor del instalador | confirmado (`Installer.nsi:761-768`) |
| Startup del usuario y menú Inicio de todos los usuarios | Ver el paso 2 | confirmado |
| `%APPDATA%\Rainmeter\` | `Rainmeter.ini` (ajustes), `Rainmeter.data`, `Rainmeter.stats`, `Rainmeter.log` (solo con `Logging=1`), `Layouts\`, `Plugins\` (plugins de usuario, copiados de `Defaults\Plugins`), `Addons\` y `Updates\` (actualizador). Además deja un **`Rainmeter.exe` oculto**, copia del ejecutable con los recursos cambiados (para addons antiguos). Al tocar los recursos lo más probable es que pierda la firma, y un antivirus podría marcarlo (inferido, sin comprobar) | confirmado (`Rainmeter.cpp:214-226`, `:277-294`, `:820-969`; `UpdateCheck.cpp:394-395`) |
| `Documentos\Rainmeter\Skins\` | Carpeta de skins. La crea y copia *illustro* la primera vez; crea `@Vault\Plugins\`; escribe `SkinPath` en el `.ini` | confirmado (`Rainmeter.cpp:417-439`, `:824-848`) |
| Cómo se mueve | `SkinPath=<ruta>` en `[Rainmeter]` cambia la carpeta de skins (podría apuntar al repo del proyecto). `Rainmeter.exe "<ruta>\Rainmeter.ini"` cambia la carpeta de ajustes. Con un `Rainmeter.ini` junto al `.exe`, todo queda en modo portable | confirmado (`Rainmeter.cpp:190-226`, `:418-425`) |
| En tiempo de ejecución, a petición de una skin o disposición | `HKCU\Control Panel\Desktop` (`WallpaperStyle`, `TileWallpaper`) y el fondo de pantalla con `!SetWallpaper`; área de trabajo del escritorio con `DesktopWorkArea` (se restaura al salir; útil para reservar los bordes del marco LCARS) | confirmado (`Library/System.cpp:1277-1347`; `Rainmeter.cpp:1666-1670`, `:1949-2030`, `:596-600`) |
| `PATH`, variables de entorno, perfiles de shell, `~/.claude` | Nada | descartado |

## Paso 5 · Autoactualización y dependencias

- **Autoactualización**: activa por defecto (`m_DisableVersionCheck(false)`, `m_DisableAutoUpdate(false)`,
  `Rainmeter.cpp:104-106`). El mecanismo está cuidado (lista blanca de dominios, SHA256 y firma), pero instala sin
  preguntar en el arranque siguiente (`Rainmeter.cpp:315-344`), así que haría inútil el pin de winget. Se apaga con
  la condición 1. **confirmado**.
- **Dependencias**: todas vienen dentro del repo y del binario, nada se descarga en tiempo de ejecución salvo el
  actualizador: Lua 5.1.5, PCRE 8.37 (2015-04-28), zlib 1.2.8, TagLib 1.13.1, nlohmann/json 3.10.1 y kiss_fft.
  PCRE 8.37 y zlib 1.2.8 tienen CVE públicos conocidos. Solo importan con entradas no confiables: `.rmskin` de
  terceros (los descomprime zlib), patrones de skins ajenas y contenido de WebParser. **confirmado (versiones)**;
  que se puedan explotar en Rainmeter queda **sin comprobar**.
- Los plugins en C# (`UsageMonitor`, `InputText`) necesitan .NET Framework 4 (`Application/Rainmeter.exe.config`),
  que Windows 11 trae.

## Plugins y measures incluidos en 4.5.28 (para `lcars-desktop`)

**18 DLL de plugins** (proyectos en `Plugins/`, `Rainmeter.sln:55-95`; confirmados también en el listado de 7-Zip
del instalador, x86 y x64): `ActionTimer`, `AdvancedCPU`, `AudioLevel`, `CoreTemp`, `FileView`, `FolderInfo`,
`InputText` (C#), `iTunesPlugin`, `PerfMon`, `PingPlugin`, `PowerPlugin`, `QuotePlugin`, `ResMon`, `RunCommand`,
`SpeedFanPlugin`, `UsageMonitor` (C#), `Win7AudioPlugin`, `WindowMessagePlugin`.

**Measures integradas en `Rainmeter.dll`** (no son plugins, `Library/Measure.cpp:757-848`): `CPU`, `Memory`,
`PhysicalMemory`, `SwapMemory`, `FreeDiskSpace`, `Uptime`, `NetIn`, `NetOut`, `NetTotal`, `Time`, `Calc`,
`Script` (Lua), `String`, `Loop`, `Registry`, `Plugin`, `Process`, `RecycleManager`, `SysInfo`, `MediaKey`,
`NowPlaying`, `WebParser`, `WifiStatus`. Por compatibilidad, `Measure=Plugin` + `Plugin=NowPlaying` (y `MediaKey`,
`Process`, `RecycleManager`, `SysInfo`, `WebParser`, `WifiStatus`) se traduce sola a la measure integrada
(`Library/Skin.cpp:2678-2697`; `Rainmeter.cpp:1930-1943`).

| Pedido | ¿Viene? | Detalle | Estado |
|---|---|---|---|
| `ActionTimer` | **Sí** (plugin) | `ActionList` con `Wait` y `Repeat`: animaciones LCARS | confirmado (`Plugins/PluginActionTimer/`) |
| `RunCommand` | **Sí** (plugin) | Ejecuta programas con `CreateProcess` y devuelve su salida | confirmado (`PluginRunCommand.cpp:262`) |
| `UsageMonitor` | **Sí** (plugin C#) | Lee contadores de rendimiento por categoría (ver GPU abajo) | confirmado |
| `NowPlaying` | **Sí, como measure integrada** (`Measure=NowPlaying`), no como DLL | Reproductores: AIMP, CAD, foobar2000 (vía CAD), iTunes, MediaMonkey, Spotify (lee el título de la ventana), Winamp, WMP y WLM (el predeterminado) | confirmado (`Library/MeasureNowPlaying.cpp:134-185`) |
| NowPlaying con SMTC | **No en 4.5.28.** Llega en la 5.0: `Library/NowPlaying/PlayerSMTC.cpp` (commit `fcbb48fb3c`, 2026-10-12, «NowPlaying: Add support for players through Windows media session»), presente en las RC 5.0.0.5293 y 5.0.0.5363 y ausente en el tag 4.5.28 | Mientras tanto, `Measure=MediaKey` manda las teclas multimedia (play, pausa, siguiente), que Windows reparte a la sesión activa | descartado en 4.5.28 (búsqueda de `GlobalSystemMediaTransportControls`, `Windows.Media.Control` y `SMTC` sin resultados en el clon) |
| `AudioLevel` | **Sí** (plugin) | WASAPI en *loopback*, RMS, picos y bandas FFT: visualizador | confirmado (`Plugins/PluginAudioLevel/PluginAudioLevel.cpp:243`, `:946`) |
| `HotKey` | **No.** Es de terceros: no hay proyecto ni DLL, y «hotkey» solo aparece en las cabeceras del SDK de Winamp | Si hace falta, necesita su propia auditoría | confirmado (ausente) |

### GPU con UsageMonitor

- `Alias=GPU` → categoría `GPU Engine`, contador `Utilization Percentage`, con PID → nombre de proceso y
  `MaxValue=100`. `Alias=VRAM` → `GPU Process Memory` / `Dedicated Usage` (bytes). `Alias=VRAMSHARED` →
  `Shared Usage` (`Plugins/PluginUsageMonitor/UsageMonitor.cs:14-28`, `:125-145`).
- `Index=0` devuelve la **suma** de todas las instancias, `Index=-1` el promedio, `Index=n` el n-ésimo proceso de
  mayor uso y `Name=<proceso>` uno concreto (`UsageMonitor.cs:1314-1331`). Por defecto se excluyen `_Total` e
  `Idle` (`:1254`).
- Con `Category`/`Counter` libres se puede leer cualquier categoría, por ejemplo `Category=GPU Adapter Memory`,
  `Counter=Dedicated Usage`, `Index=0` para la VRAM dedicada en uso de todo el adaptador (`UsageMonitor.cs:1205-1243`).
- **Sí puede leer el uso y la memoria de la GPU.** Ojo: la suma de `GPU Engine` reúne todos los motores (3D,
  copia, vídeo…) y puede pasar de 100 % o no coincidir con el Administrador de tareas, que muestra el motor más
  alto. Para el uso total conviene filtrar con `Whitelist`/`Name` o tomar el proceso de mayor uso (`sin comprobar`
  en ejecución). Ni UsageMonitor ni ningún plugin incluido da la **capacidad** total de VRAM ni la temperatura de
  la GPU. CoreTemp y SpeedFan dependen de esos programas externos. Para la temperatura habría que usar otra fuente
  (por ejemplo `RunCommand` con la herramienta del fabricante).

## Paso 7 · Licencia y riders

| Hallazgo | Evidencia | Estado |
|---|---|---|
| `LICENSE` = texto de la GNU GPL v2 (junio de 1991). SPDX de GitHub: `GPL-2.0`; winget: `GPL-2.0`. Coinciden | `LICENSE`; `gh api …/license` | confirmado |
| Las cabeceras del código dicen «version 2 of the License, or (at your option) any later version», o sea, en la práctica GPL-2.0-or-later | p. ej. `Installer.nsi:1-6`, `UpdateCheck.cpp:1-6` | confirmado |
| Componentes con otra licencia: TagLib (LGPL/MPL, `Library/taglib/COPYING.*`) y kiss_fft (BSD, `Plugins/PluginAudioLevel/kiss_fft130/COPYING`); Lua (MIT), PCRE (BSD) y zlib (zlib), según sus cabeceras | archivos citados | confirmado |
| Riders: no hay cláusulas contra la IA, Anthropic o los LLM, ni Commons Clause, ni edición «Pro» cerrada. Los aciertos de la búsqueda eran falsos positivos dentro de identificadores (`llM`) | búsqueda en todo el clon | descartado |
| Consecuencia para `lcars-desktop`: las skins propias (`.ini`, Lua, imágenes) son datos que Rainmeter interpreta; la GPL no las alcanza salvo que se redistribuya Rainmeter con ellas | interpretación habitual; no es consejo legal | sin comprobar |

## Paso 10 · Registro

- Este archivo. Versión `4.5.28.3936`, SHA `cbd528813fa72fd48fb946c0e994367ed1aca415`, instalador
  `de6e010f8c28882bc28dcd8f319c899f34dfddec51e1e4dd4e7a23f68ebfe14d`.
- Prueba de humo para el paso 9 (no hecha): tras instalar y arrancar, *About → Version* debe mostrar
  «Build commit: cbd5288» (`Library/DialogAbout.cpp:1885`; también va al log con `Logging=1`,
  `Rainmeter.cpp:473`). Comprobar que en `%APPDATA%\Rainmeter\Rainmeter.ini` siguen `DisableVersionCheck=1` y
  `DisableAutoUpdate=1`, y que no apareció `%APPDATA%\Rainmeter\Updates\`.

## No comprobado

- **Ejecución**: nada se ejecutó, así que no se comprobó en este PC el comportamiento real del instalador
  silencioso con winget (cómo aparece el aviso de UAC, la ruta final ni el código de salida), ni que el primer
  arranque respete el `.ini` creado antes.
- **Ejecución de CI de la release**: no se encontró la ejecución de GitHub Actions para el tag o el SHA. La
  procedencia se apoya en el hash del commit incrustado y en la firma de SignPath Foundation, no en una atestación.
- **Ruta efectiva del registro** (`WOW6432Node`): se dedujo de que NSIS es de 32 bits y no usa `SetRegView`.
- **El `Rainmeter.exe` oculto de `%APPDATA%\Rainmeter`**: que pierda la firma al reescribir los recursos y que algún
  antivirus lo marque son inferencias.
- **Contadores de GPU en este equipo**: que existan `GPU Engine`, `GPU Process Memory` y `GPU Adapter Memory`
  depende del controlador (WDDM 2.x); no se miró qué GPU tiene el PC. Tampoco se comprobó cuánto se parece la suma
  de `GPU Engine` al Administrador de tareas.
- **CVE de las bibliotecas incluidas** (PCRE 8.37, zlib 1.2.8, Lua 5.1.5, TagLib 1.13.1): no se analizó si se
  pueden explotar a través de Rainmeter.
- **Compatibilidad con 25H2 (build 26200)** y con Windhawk/Open-Shell en el mismo escritorio: no hay nada
  específico en el código; sin prueba real.
- **Licencia de las skins propias**: la lectura de la GPL de arriba es la interpretación habitual, no una revisión
  legal.
