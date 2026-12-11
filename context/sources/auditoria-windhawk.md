# Auditoría de Windhawk (motor de mods) antes de instalar

> Receta: `~/.claude/recetas/auditar-terceros.md`, adaptada a una app de escritorio madura que se instala con
> winget (pasos 0, 1, 3, 4, 5, 7, 8 y 10; 2 y 6 solo en lo que aplica). Fecha: 2026-12-05. **No se instaló ni se
> ejecutó nada**: el instalador se descargó solo para calcular su sha256 y leerlo en estático (7-Zip y
> descompresión LZMA de la cabecera NSIS). Destino: Windows 11 Pro 25H2, build 26200.7171, x64, con StartAllBack
> instalado y Smart App Control apagado. Proyecto: `lcars-desktop` (mods `windows-11-taskbar-styler`,
> `taskbar-icon-size` y `windows-11-notification-center-styler`).

## Veredicto: `condicional`

No hay bloqueantes: nada se actualiza solo y todo lo que llama a casa se puede apagar. Es instalable con las
condiciones de abajo. Como no hay bloqueantes, no hizo falta el verificador independiente del paso 8.

### Comando exacto de instalación (versión fijada)

En una consola **elevada** (el manifiesto declara `ElevationRequirement: elevationRequired`):

```powershell
winget install --id RamenSoftware.Windhawk --exact --version 1.7.3 --source winget --accept-package-agreements --accept-source-agreements
winget pin add --id RamenSoftware.Windhawk --exact --blocking
```

- winget comprueba el sha256 del manifiesto (`5116CC17…3C8F`), que coincide con el digest de GitHub y con el
  archivo bajado aquí. Ejecuta `windhawk_setup.exe /S /STANDARD`: instalación estándar en `C:\Program Files\Windhawk`,
  no portable.
- `winget pin --blocking` impide que `winget upgrade --all` lo suba a una versión sin auditar. Para subir de
  versión: `winget pin remove --id RamenSoftware.Windhawk`, auditar el diff y reinstalar con `--version <nueva>`.
- Variante opcional, sin comprobar: `--custom "/SKIP_SCHEDULED_TASK_UPDATE"` evitaría crear la tarea diaria de
  actualizaciones. El instalador tiene esa bandera (aparece en su cabecera), pero no se leyó su flujo de control.
- Si se quiere evitar las descargas sin checksum que hace el instalador en línea (paso 2), la alternativa es el
  instalador offline de la misma release (`windhawk_setup_offline.exe`, 148,9 MB, sha256
  `4d93016570f982326eebdfc9068e924ff21f6448534ea32672bb4c1d52a8193b` según GitHub; no se bajó) con `/S /STANDARD`.
  Eso queda fuera de winget.

### Condiciones

1. **Residuos de una instalación anterior (Windhawk 1.6, noviembre de 2025).** En este PC ya existen
   `HKLM\SOFTWARE\Windhawk\{Engine,Settings}`, `C:\ProgramData\Windhawk` (con `userprofile.json` y las DLL del mod
   `taskbar-volume-control` 1.2.2) y `C:\Program Files\Windhawk\Engine\1.6_1\32\windhawk.dll`. No hay servicio,
   tareas ni entrada de desinstalación. El instalador conserva la configuración, así que **al primer arranque se
   cargará `taskbar-volume-control` 1.2.2 en `explorer.exe`** (en el registro figura con `Disabled=0`), y el
   `userprofile.json` viejo conserva su id. Decidir antes: quitar ese mod desde la UI después de instalar o, si se
   quiere empezar de cero, borrar esas tres rutas antes de instalar (es destructivo, así que lo decide Alonso).
2. **Quitar StartAllBack antes** (es el objetivo del proyecto). Los tres mods actúan sobre la barra XAML nativa de
   Windows 11, y StartAllBack la reemplaza e inyecta su propio cargador en `explorer.exe`. El conflicto no se
   probó (sin comprobar).
3. **Apagar el chequeo de actualizaciones** justo después de instalar: Settings → desmarcar «Check for updates».
   La UI hace dos cosas: deja `DisableUpdateCheck=1` en `HKLM\SOFTWARE\Windhawk\Settings` y deshabilita la tarea
   (`appSettingsUtils.ts:395-396`, `:664-671`). El equivalente en una consola elevada:
   ```powershell
   schtasks /change /tn WindhawkUpdateTask /disable
   reg add "HKLM\SOFTWARE\Windhawk\Settings" /v DisableUpdateCheck /t REG_DWORD /d 1 /f
   ```
   El valor del registro **solo no basta**, porque `windhawk.exe -check-for-updates` no lo lee
   (`app.cpp:326-337`). Lo que corta el envío es la tarea deshabilitada.
4. **Compilar los mods en local** (recomendado, y antes de instalar los mods): Settings → «Always compile mods
   locally», o `reg add "HKLM\SOFTWARE\Windhawk\Settings" /v AlwaysCompileModsLocally /t REG_DWORD /d 1 /f`. Así la
   DLL que se inyecta en `explorer.exe` sale del código auditado aquí y no de un binario bajado sin firma ni hash
   (paso 3). La alternativa aceptable es usar los precompilados: se compilan en CI desde el mismo código con
   Windhawk 1.7.3, y el archivo servido es idéntico al blob de la rama `pages` (sha256 en la tabla de mods).
5. **Instalar cada mod en la versión auditada**: en su página, «Other versions» → «Choose a version...». La UI
   baja `mods.windhawk.net/mods/<id>/versions.json` y `…/<id>/<versión>.wh.cpp` (`extension.ts:577-579`, `:630-633`).
   No pulsar «Update» sin auditar el diff: los mods **no** se actualizan solos (paso 5).
6. **Temas propios con imágenes locales.** En `windows-11-taskbar-styler` y en el de notificaciones, dejar
   `theme` vacío (es el valor por defecto) y usar solo estilos propios. Las imágenes van con rutas locales
   (`file:///…`), nunca `http(s)://`. Si se elige un tema incluido, el mod manda una petición diaria de
   estadísticas y baja imágenes remotas (paso 3). Para apagar las estadísticas aunque haya tema: el valor binario
   `statsTimerLastTime` = `FFFFFFFFFFFFFFFF` en
   `HKLM\SOFTWARE\Windhawk\Engine\ModsWritable\<mod-id>\LocalStorage`.
7. **No usar la actualización desde la app** (botón de actualizar en About/UpdateModal): baja
   `releases/latest/download/windhawk_setup.exe` y lo ejecuta sin verificar hash (`updateUtils.ts:75-160`). Se
   actualiza con winget, con la versión fijada.
8. **Mantener la UI cerrada** cuando no se configura. En modo estándar, la UI de 1.7.3 es un VSCodium 1.74.2
   (Chromium de fines de 2022) que corre **como administrador** con `--no-sandbox --disable-gpu-sandbox`
   (`ui_control.cpp:198-200`) y muestra READMEs e imágenes remotas de `mods.windhawk.net`, `i.imgur.com` y
   `raw.githubusercontent.com` (CSP en `extension.ts:330-332`). El motor y los mods no dependen de la UI.

---

## Versión y procedencia

| Dato | Valor |
|---|---|
| Versión fijada | **v1.7.3** (release estable del 2025-12-08). Es la última estable y la que publica winget |
| Commit del tag | `c165997c54e71dad897460232d595db7cf2c06ab` (tag ligero, commit sin firma, autor Michael Maltsev) |
| Clon auditado | `git clone --depth 1 --branch v1.7.3` → `rev-parse HEAD` = el mismo SHA |
| winget | `RamenSoftware.Windhawk` · 1.7.3 · nullsoft · `https://github.com/ramensoftware/windhawk/releases/download/v1.7.3/windhawk_setup.exe` · `InstallerSha256: 5116CC1703384AAC88B8D7A3B57F172AEA5DA32B6DF7355FB2F8247D23813C8F` · switches `/S /STANDARD` · `Protocols: windhawk` |
| sha256 calculado | `5116cc1703384aac88b8d7a3b57f172aea5da32b6df7355fb2f8247d23813c8f` (11 570 480 B) = digest de la release en GitHub = manifiesto de winget |
| Authenticode | `Valid`. Firmante «Open Source Developer, Michael Maltsev» (Certum Code Signing 2021 CA), con sello de tiempo de Certum. El certificado venció el 2026-11-06, pero el sello lo mantiene válido |
| Attestations | No hay: `gh attestation verify` → HTTP 404 |
| Security advisories | `[]` (ninguno) |

**Por qué no 2.0.** Las releases de 2.0 son *prereleases* (`2.0.0-alpha.1` a `2.0.0-beta.1`, esta última del
2026-11-28). La más reciente con dos semanas o más es `2.0.0-alpha.8` (2026-10-25), una alfa sin tag en git (su
código está en el commit `7413a57a` de `main`) y que no está en winget (winget-pkgs tiene solo 1.7.1, 1.7.2 y
1.7.3). Además, el CI de `windhawk-mods` compila todos los mods con 1.7.3. Versión 2.0 quita VSCodium y deja de
correr la UI elevada (corrige la condición 8), pero es beta.

**Binario y fuente.** El repo no tiene workflows de CI (`.github/` solo trae `FUNDING.yml` y plantillas de issues),
así que el instalador se compila fuera de GitHub. Queda probado el publicador (firma) y que el archivo es el
mismo que distribuyen GitHub y winget. **No** queda probado que el binario salga de ese SHA.

---

## Hallazgos por paso

### 0. Aislamiento — `confirmado`
Sesión en `star-trek-interface`, nunca dentro del clon; solo rutas absolutas; Python con `-I`. Clon, instalador,
extracciones y mods en carpetas nuevas y separadas de `scratchpad\audit\` (lista al final).

### 1. Versión fijada — `confirmado`
Ver la tabla de arriba.

### 2. Lo que se ejecuta solo (instalador, servicio, tareas) — `confirmado`, salvo lo indicado

El script NSIS no está en el repo. Se leyó la cabecera descomprimida del instalador (3201 cadenas,
`nsis_strings.txt`). Lo que instala el modo estándar:

- **Servicio `Windhawk`**: se instala con `"…\windhawk.exe" -service` (plugin SimpleSC). Arranca automáticamente
  (`service.cpp:560-563` lo pone en `SERVICE_AUTO_START`) y corre como LocalSystem. Esto se infiere de
  `WTSQueryUserToken` + `CreateProcessAsUser` (`service.cpp:78`, `:87`), que lo exigen; la cuenta del instalador no
  se ve en las cadenas (`sin comprobar`). Toma `SeDebugPrivilege` (`:217`), inyecta el motor en los procesos
  (`:248-249`) y lanza `windhawk.exe -tray-only` en cada sesión (`:262-263`). **Este servicio es el autoarranque**:
  no hay clave `Run` ni acceso directo en Inicio.
- **Tarea `WindhawkUpdateTask`**: `CalendarTrigger` diario (`DaysInterval 1`) como **SYSTEM** (`S-1-5-18`),
  `windhawk.exe -check-for-updates`, límite de 72 h. Ver el paso 3.
- **Tarea `WindhawkRunUITask`**: sin disparadores, `RunLevel HighestAvailable`, `windhawk.exe -run-ui-as-admin`. El
  instalador le agrega por PowerShell (`-ExecutionPolicy Bypass`) la ACE `(A;;GRGX;;;AU)`: **cualquier usuario
  autenticado puede abrir la UI elevada sin aviso de UAC**. El comando es fijo. Es un diseño conocido; el riesgo
  es bajo en un PC de un solo usuario. Hay bandera `/SKIP_SCHEDULED_TASK_UI` y ajuste `DisableRunUIScheduledTask`.
- **Descargas durante la instalación (instalador en línea)**: con el plugin INetC baja de GitHub
  `windhawk-dependencies/releases/download/v1.0/windhawk-ui-1.0.7z`,
  `…/v1.6/windhawk-compiler-1.6.7z` y `…/v1.6/winrt_winui2_2.8.7_winui3_1.7.250401001.7z`, y los extrae con
  nsis7z. En la cabecera **no hay hashes** ni plugin de verificación: la integridad depende del TLS de GitHub. Esos
  assets no tienen digest en la API (se subieron entre 2023 y abril de 2025 y no cambiaron desde entonces).
  `confirmado` que se bajan; que no se verifican, `sin comprobar` (no se leyó el flujo de control).
- Sin escrituras en `PATH`, variables de entorno, `Run`/`RunOnce`, Winlogon, AppInit, IFEO, exclusiones de Defender
  ni reglas de firewall: ninguna cadena de la cabecera las menciona.
- El desinstalador quita el servicio (`RemoveService`) y las dos tareas (`schtasks /delete … /f`). Los residuos de
  este PC (condición 1) muestran que deja datos en `%ProgramData%\Windhawk` y en `HKLM\SOFTWARE\Windhawk`.

### 3. Red y telemetría

| Llamada | Dominio | Qué envía | Cuándo | Cómo se apaga | Estado |
|---|---|---|---|---|---|
| Chequeo de actualizaciones | `https://update.windhawk.net/versions.json` (`update_checker.cpp:10-11`) | **POST JSON** con el `userprofile.json` completo (`:71`, `:84`, `:92`): **id persistente** (GUID aleatorio, `userprofile.cpp:20-32`, `:72-77`), versión de Windows (`10.0.26200`, `:79-85`), versión de la app y, por cada mod instalado, `version`, `disabled`, `rating` y `latestVersion` (`userProfileUtils.ts:4-17`). User-Agent `Windhawk/1.7.3 (<arch>)` (`update_checker.cpp:63-68`) | Modo estándar: la tarea diaria como SYSTEM. Modo portable: un temporizador de 24 h en la bandeja (`main_window.cpp:14-16`; `main_window.h:112`, «portable version only») | Condición 3: deshabilitar la tarea | `confirmado` |
| Catálogo de mods | `https://mods.windhawk.net/catalogs/<idioma>.json` o `catalog.json` (`extension.ts:1179-1192`) | GET con User-Agent `Windhawk/<v>`, sin id | Al abrir la UI en Explore/Home | No abrir la UI | `confirmado` |
| Instalar un mod | `mods.windhawk.net/mods/<id>/<v>.wh.cpp`, `…/versions.json` y `…/<v>_64.dll` (`config.ts:8-9`, `modFilesUtils.ts:135-148`) | GET | Solo al pulsar Install/Update (`ModsBrowserOnline.tsx:900-903`, `ModsBrowserLocal.tsx:927-968`) | — | `confirmado` |
| DLL precompilada | Ídem | **Sin firma ni hash**: escribe el cuerpo de la respuesta tal cual (`modFilesUtils.ts:186-190`) y lo inyecta | Por defecto, salvo con `AlwaysCompileModsLocally` (`extension.ts:763-781`) | Condición 4 | `confirmado` |
| Changelog de la app | `https://ramensoftware.com/downloads/windhawk_setup.exe?version&changelog` (`ChangelogModal.tsx:8`) | GET | Al abrir el modal | — | `confirmado` |
| Actualizar la app | `github.com/ramensoftware/windhawk/releases/latest/download/windhawk_setup.exe` (`updateUtils.ts:75`) | GET y ejecuta `/AUTO_UPDATE` **sin verificar hash** (`:87`, `:156-160`) | Solo a mano (UpdateModal) | Condición 7 | `confirmado` |
| Caché de símbolos en línea | `https://ramensoftware.github.io/windhawk-mod-symbol-cache/<mod>/<clave>.txt` (`mod.cpp:2384-2389`) | GET: el nombre del mod y una clave del módulo de Windows | Cuando un mod usa `HookSymbols` y no hay caché local (aquí, `taskbar-icon-size`) | Sin bandera global; el resultado queda en `HKLM\…\ModsWritable\<mod>\SymbolCache` | `confirmado` |
| Símbolos de Microsoft | `https://msdl.microsoft.com/download/symbols` (`symbol_enum.cpp:31`) | GET de PDB | Respaldo cuando falla la caché en línea | — | `confirmado` |
| Estadísticas de los stylers | `github.com/ramensoftware/windows-11-{taskbar,notification-center}-styling-guide/releases/download/stats-v6|v7/<tema>.txt` | GET que cuenta descargas por **nombre de tema** | Cada 24 h, **solo si `theme` no está vacío** | Condición 6 | `confirmado` (ver mods) |
| UI (VSCodium) | — | `telemetry.telemetryLevel: off`, `update.mode: none` y `extensions.autoUpdate: false` (`ui_control.cpp:13-17`) | — | Viene apagado | `confirmado` |

- Juegos y antitrampas excluidos de la inyección por defecto: Steam, Riot, EasyAntiCheat, etc.
  (`all_processes_injector.cpp:240-245`, `process_lists.h:68-99`; `InjectIntoGames=0` en el registro de este PC).
  Los procesos críticos también quedan fuera (`InjectIntoCriticalProcesses=0`). `confirmado`.
- Ningún informe de errores remoto: `reportException` solo escribe en consola y en un aviso local
  (`extension.ts:1657-1660`). `descartado` que haya telemetría de errores.

### 4. Escrituras fuera de su carpeta — `confirmado`

- **Registro (HKLM)**: `SOFTWARE\Windhawk\Settings` (app), `SOFTWARE\Windhawk\Engine\Settings` (motor),
  `…\Engine\Mods\<id>` (config de cada mod) y `…\Engine\ModsWritable\<id>\{LocalStorage,SymbolCache}`
  (`appSettingsUtils.ts:259-272`; motor: `storage_manager.cpp:141-170`; `mod.cpp:1289-1333`). Además
  `Software\Microsoft\Windows\CurrentVersion\Uninstall\Windhawk`.
- **Datos**: `%ProgramData%\Windhawk` (`userprofile.json`, `Engine\Mods\{32,64}\*.dll`, `Engine\Symbols`,
  `ModsWritable\mod-storage\<id>` para la caché de imágenes de los stylers, `ModsSource`, `EditorWorkspace`,
  `UIData`). Programa en `C:\Program Files\Windhawk`.
- **Inyección**: el motor (`windhawk.dll`) se inyecta en todos los procesos permitidos, y cada mod carga solo en
  los suyos (`@include`).
- **Portable o por usuario**: hay modo portable (`/PORTABLE /D=<carpeta>`): todo queda en la carpeta, sin
  registro, sin servicio y sin tareas (texto del instalador). winget no lo ofrece; solo `/S /STANDARD`. El modo
  estándar pide administrador. No hay instalación por usuario.
- `windhawk://`: el manifiesto de winget lo declara y el `product.json` de VSCodium lo usa, pero no hay cadena de
  registro de protocolo en el instalador. Dónde queda registrado: `sin comprobar`.
- Nada en `~/.claude`, `%APPDATA%`, `PATH` ni perfiles de shell. `descartado`.

### 5. Autoactualización — `confirmado`: no hay

- **App**: solo avisa. La tarea diaria anota `latestVersion` y señala un evento (`app.cpp:326-342`, `userprofile.cpp:151-264`).
  Actualizar exige pulsar el botón (condición 7).
- **Mods**: no se actualizan solos. Solo se marcan como desactualizados (`extension.ts:397-398`), y `installMod`
  se dispara únicamente desde botones de la UI. Fijar versión: condición 5. Si un mod se reinstala de cero, la
  versión elegida se baja como `…/<id>/<versión>.wh.cpp`.
- **VSCodium y extensiones**: actualizaciones apagadas (`ui_control.cpp:14-17`).

### 6. Texto dirigido a agentes — no aplica
Es una app de escritorio y no trae instrucciones para agentes.

### 7. Licencia — `confirmado`

- `LICENSE` = GPL-3.0 (674 líneas; la API de GitHub la detecta como `GPL-3.0`). No hay riders: ni Commons Clause,
  ni exclusiones de IA o de empresas, ni versión Pro. Una búsqueda en `LICENSE`, `README.md` y `package.json`
  no encontró nada.
- Discrepancia de metadatos: el manifiesto de winget dice `License: Freeware`. No cambia nada: rige la GPL-3.0
  del repo.
- Los mods no declaran `@license`, así que por la regla del repo `windhawk-mods` quedan bajo **MIT** (README de
  `windhawk-mods`, línea 21).
- Componentes de terceros dentro: VSCodium (MIT), llvm-mingw y clangd. Sus licencias no se revisaron una por una.

### 8. Veredicto — `condicional` (arriba)

---

## Los tres mods (`ramensoftware/windhawk-mods`, `mods/<id>.wh.cpp`)

| Mod | Versión · commit (fecha) | `@include` · arch · `@compilerOptions` | sha256 del `.wh.cpp` | sha256 de `<v>_64.dll` servida |
|---|---|---|---|---|
| `windows-11-taskbar-styler` | **1.11.2** · `6f3d1264…2919` (2026-11-17) | `explorer.exe` · x86-64 · `-lcomctl32 -lgdi32 -lole32 -loleaut32 -lruntimeobject -lshlwapi` | `91ff9039dfb79dd0c838ddab448329c7c5a8fea48919f3e6363387d3e2380e23` | `f4463e1176d063b1c659a58cd63620b3955deed269eb84dba4c00ff5f0e93495` |
| `taskbar-icon-size` | **1.3.11** · `3188655e…4f315` (2026-10-29) | `explorer.exe` · x86-64 · `-lole32 -loleaut32 -lruntimeobject -lshcore -lversion` | `0ef2201c39ec4e396503509b218768abf25d98f09cafa013d32e865a934bdb1f` | `08465fdba44f98d4ddaaa6fc02ccbb61a4d6ac29540df051cfbb86b4081dd51a` |
| `windows-11-notification-center-styler` | **1.8** · `4197cf6f…b907` (2026-10-24) | `ShellExperienceHost.exe`, `ShellHost.exe` · x86-64 · `-lcomctl32 -lole32 -loleaut32 -lruntimeobject -lshlwapi` | `bde7d763e1d2e2f0be98c6ca6d85d65796975d6005405c5bdb388f565075d1ac` | `8928276296f1ab2cf55c8afffccfc9c663519f21814ea80f32c4f0e6cde4239b` |

Las tres versiones tienen dos semanas o más. El `.wh.cpp` que sirve `mods.windhawk.net/mods/<id>/<v>.wh.cpp` es
**idéntico** al del commit (sha256 sin CR). La DLL servida es **idéntica** al blob de la rama `pages` (mismo
hash de git). Esa rama la publica `deploy.yml`: compila con Windhawk 1.7.3 (verifica el mismo sha256 del
instalador) y `scripts/compile_mod.py`. `mods.windhawk.net` es GitHub Pages (`CNAME` en `pages`) detrás de
Cloudflare. El `versions.json` de los tres no pide `minWindhawkVersion`, y todas las APIs de `WindhawkUtils` que
usan existen en el `windhawk_utils.h` de 1.7.3. `confirmado`.

**Red** (en el código: se descontaron el README y los metadatos; la llamada que vale es `Wh_GetUrlContent` del
motor, que usa WinHTTP, `mod.cpp:2150-2364`):

- `windows-11-taskbar-styler`:
  - **Estadísticas**: `StartStatsTimer` (`:22330-22447`, se llama en `:22521`) pide
    `…/windows-11-taskbar-styling-guide/releases/download/stats-v6/<tema>.txt` cada 24 h. Antes sale si `theme`
    está vacío (`:22370-22373`; valor por defecto `""`, `:515`) o si `statsTimerLastTime` vale `-1`
    (`:22342-22345`).
  - **Imágenes remotas**: solo para URIs `http`/`https` de los estilos (`:15900-15914`). Se descargan con
    `Wh_GetUrlContent` (`:15055`) a la caché `mod-storage\<id>\images` (`:14893-14918`) por archivo temporal y
    renombrado (`:15078`). Los temas incluidos apuntan a `raw.githubusercontent.com` (p. ej. `:1089`, `:3067-3098`).
  - Sin WinHttp, WinINet, URLDownload ni sockets directos. `confirmado`.
- `windows-11-notification-center-styler`: igual. Estadísticas (`stats-v7`, `:13168-13287`), solo en
  `ShellExperienceHost` (`:13354-13356`) y solo con tema (`:13208-13211`; por defecto `""`, `:370`). Imágenes
  remotas: `DownloadImage` (`:7387-7435`), caché en `:7242-7264`, `NetworkInformation` para reintentar
  (`:7227-7238`). `confirmado`.
- `taskbar-icon-size`: no llama a la red. Usa `HookSymbols` (`:2800`, `:3118`, `:3194`, `:3265`), que pasa por la
  caché de símbolos en línea y msdl (paso 3). `confirmado`.

**Escrituras**:

- Los dos stylers escriben `statsTimerLastTime` (REG_BINARY, en `…\ModsWritable\<id>\LocalStorage`) y la caché de
  imágenes en `%ProgramData%\Windhawk\Engine\ModsWritable\mod-storage\<id>\images`.
- Enganchan `RegOpenKeyExW` y `RegQueryValueExW` **solo para leer**: hacen creer a `explorer.exe` que existe
  `HKLM\Software\Microsoft\XAML\Debug\DisableCompositionDiag` (`taskbar-styler :22203-22250`). No escriben en el
  registro de Windows.
- `taskbar-icon-size` engancha `LoadLibraryExW` para hookear `taskbar.dll` cuando carga (`:3338-3453`).
- Nada fuera de lo esperado. `confirmado`.

**Riesgos de uso** (issues abiertos, sin comprobar en este PC):

- Tras una actualización mensual de Windows, los mods que dependen de símbolos (`taskbar-icon-size`) pueden fallar
  hasta que Microsoft publique los PDB (issue #1193, cerrado: había que limpiar `Engine\Symbols`).
- Issue #689: bloqueo al arrancar con un mod para *todos* los procesos + símbolos en línea + VPN con *kill switch*.
  Aquí los mods son solo para `explorer.exe` y `ShellExperienceHost.exe`, y Tailscale no corta la red por defecto.
- Issue #691 («Service Start Failed» en 25H2): los casos reportados son ARM64 o cambios de versión de Windows.
  Este PC es x64.
- Smart App Control está **apagado** (`VerifiedAndReputablePolicyState=0`), así que no bloqueará las DLL sin firma
  (issues #1062 y #1211).

---

## No comprobado

- Que el binario de la release salga del SHA `c165997`: no hay CI ni attestations, y se compila fuera de GitHub.
- El flujo de control del instalador NSIS: si verifica de algún modo los tres `.7z` que baja, qué hacen
  `/SKIP_SCHEDULED_TASK_UPDATE` y `/SKIP_SCHEDULED_TASK_UI`, y con qué cuenta registra el servicio (se infiere
  LocalSystem).
- El contenido de los `.7z` de `windhawk-dependencies` (VSCodium, compilador, cabeceras WinRT): no se bajaron.
- Que las DLL precompiladas sean reproducibles desde el `.wh.cpp` (no se compiló nada). La versión exacta de
  Electron/Chromium de VSCodium 1.74.2.
- Dónde registra la UI el protocolo `windhawk://` (HKCU o HKCR) y si lo hace.
- El conflicto con StartAllBack y el comportamiento real en la build 26200.7171 (no se ejecutó nada).
- Que `taskbar-volume-control` 1.2.2 (residuo) siga funcionando o sea compatible con los mods nuevos.
- Las licencias de los componentes de terceros empaquetados (VSCodium, llvm-mingw, clangd, WIL, WinUI).

## Artefactos (scratchpad de la sesión, efímeros)

Base: `C:\Users\Usuario\AppData\Local\Temp\claude\299e2ec693a63761\3c796233-2efe-4568-b4c9-d40b90d6b53d\scratchpad\`

- `audit\windhawk` (clon de v1.7.3)
- `audit\windhawk-dl\windhawk_setup.exe` (instalador, no ejecutado)
- `audit\windhawk-extract\` (`command-line.txt`, `product.json`, cabeceras y `nsis_strings.txt`)
- `audit\windhawk-mods\` (los tres `.wh.cpp` del commit)
- `audit\windhawk-mods-served\` y `audit\windhawk-mods-dll\` (lo que sirve `mods.windhawk.net`)
- `scripts\nsis_header_strings.py` y `scripts\nsis_task_xml.py` (lectura estática de la cabecera NSIS)
