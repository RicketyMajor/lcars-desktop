# Plan: fase 2, sub-proyecto 3 (centro de la pantalla principal)

> **Hecho (sesión 004):** las 6 tareas; `test-core.ps1` 22/22; 34,4 MB privados y 0,14 % de CPU. Desviaciones:
> medidas de pasos con sufijo `…Step`, tolerancia de `uptime` 15 s, clic con sondeo de 8 s, `FadeDuration=0`, la
> geometría reacomodada tras la crítica (Core en 300,182; Bay en 190,192) y el `Ambient` en Lua llenando el panel.
> El código final es el del repo; los bloques «Archivo:» son la primera versión.

> **Para quien ejecute:** tareas en orden, casillas `- [ ]`. Spec: `2026-12-06-fase2-design.md`, sección 3 (con su
> «Detalle aprobado, sesión 004»). Investigación: `../sources/investigacion-centro-y-pantalla2.md`. Los bloques
> precedidos por «Archivo:» son el contenido inicial de ese archivo; se sacan al repo con `extract.py` (scratchpad).

**Meta:** llenar el centro de la pantalla principal con una bahía LCARS en corchete que encierra un esquema tipo placa
del propio PC con valores reales, y retirar `Telemetry` sin medir nada dos veces, dentro del presupuesto.

**Arquitectura:** `Bay` (estática, ventana angosta de 130×820 en x 190, y 180) dibuja la columna y los dos codos;
`Core` (cada 1 s, 1156×830 en x 324, y 170) dibuja las barras de la bahía, el título, la placa y tiene **todas** las
medidas del sistema (las de `Telemetry` incluidas). Las pistas y alertas son variables que cambian las `IfCondition`
de las medidas; los medidores las leen con `DynamicVariables=1`. Una medida de prueba deshabilitada (`mDump`) vuelca
los valores a `%APPDATA%\Rainmeter\lcars-core-dump.ini` cuando `tools/test-core.ps1` la habilita.

**Herramientas:** Rainmeter 4.5.28 (medidas `CPU`, `PhysicalMemory`, `FreeDiskSpace`, `NetIn/Out`, `Uptime`,
`SysInfo`, plugin `RunCommand` con `nvidia-smi`), PowerShell 5.1. Sin dependencias nuevas.

## Restricciones globales (de la spec)
- Toda la capa ≤ **40 MB de memoria privada** y < **1 % de CPU** en 60 s de reposo (`tools/medir.ps1`).
- Sin `UsageMonitor` ni PDH (cargan el CLR, ~50 MB); la GPU sigue por `nvidia-smi` cada 10 s.
- Animación a pasos de ≥ 1 s; nada fluido. Skins grandes partidas (≈ ancho × alto × 4 B).
- Publicable: nada de Paramount; textos propios en inglés de la nave. Código y README en inglés.
- Antes de recargar skins (suena el arranque), capturar o mover el mouse: comprobar que Alonso no juega
  (`pausar-ui-si-juega`). Las órdenes a Rainmeter van por PowerShell (`& Rainmeter.exe '!Bang' …`).
- Commits sin firma de Claude; push solo `git push queue main:lcars`.

## Datos verificados antes del plan (prueba con una skin oculta, sesión 004)
- `!WriteKeyValue` **no crea** el archivo: hay que crearlo antes. Escribe bien en `#SETTINGSPATH#`.
- `FreeDiskSpace` con una unidad ausente: libre 0, total 0, etiqueta vacía → regla «total 0 = OFFLINE».
  H: tiene etiqueta `Google Drive` y total 400 GB.
- Un `Calc` puede leerse a sí mismo (valor anterior): sirve para la histéresis y el parpadeo.
- `Uptime` con `Format="%4!i!D %3!02i!:%2!02i!:%1!02i!"`, `AddDaysToHours=0` da `13D 15:28:58`.
- `SysInfo INTERNET_CONNECTIVITY` da 1 con internet. `CPU` con `Processor=1..12` coincide con los contadores de Windows.
- `[\x00B7]` (punto medio) se resuelve dentro de las opciones.
- Una carpeta de skin nueva no existe para Rainmeter hasta `!RefreshApp` (hecho una vez con `Bay` y `Core` vacías).

## Geometría (píxeles de pantalla a 1920×1080; `Core` en coordenadas propias)

| Pieza | Dónde |
|---|---|
| `Bay` | ventana x 190, y 180, 130×820; columna 0–90; codo de arriba hasta y 140; bloques 144–690; codo de abajo desde y 694; barras de 20 px (y 0–20 y 800–820) hasta x 130 |
| `Core` | ventana x 324, y 170, 1156×830; barra de arriba y 10–30 + título a la derecha; barra de abajo y 810–830 con UPTIME (588–868) y LINK (872–1156) |
| Fila 1 | PROCESSOR x 20–560, MEMORY x 600–1136; pestaña y 70–96, caja hasta y 350 |
| Bus | y 420–426, de x 20–296 y 544–1136; texto OPTICAL DATA NETWORK centrado en x 420 |
| Fila 2 | VISUAL x 20–430, STORAGE x 470–800, COMM LINK x 840–1136; pestaña y 500–526, caja hasta y 724 |
| Pistas | CPU x 198 y MEMORY x 866 (y 350–420); GPU x 118, STORAGE x 633, COMM x 986 (y 426–500) |
| Barras | 10 segmentos de 16 px + huecos de 4 px (196×24); columnas de hilo 26×128 (11 px + huecos de 2) |

Los huecos entre segmentos son rectángulos negros (`#Ink#`) dibujados encima de un `Bar` cuyo valor se redondea a
decenas (`Round(x/10)*10`): así el relleno avanza de a un segmento.

---

### Tarea 1: la prueba `tools/test-core.ps1` (primero, falla)

**Archivos:** crear `tools/test-core.ps1`.

**Interfaces:** consume `mDump` en `LCARS\Core` (claves `cpu t1..t12 ram diskc diskd cloud diskx gpu vram temp
netin netout upsec link alertcpu tab0 tab1`) y las variables `CpuOn`/`CpuOff`; la posición de `Core` sale del
`Rainmeter.ini` vivo. Sale con 0 si todo pasa.

- [ ] **Paso 1: escribir la prueba.**

Archivo: `tools/test-core.ps1`
```powershell
# End-to-end check of the center bay (Bay + Core skins):
#   repo   - the Telemetry skin is gone, every system measure lives only in Core.ini, the layout has Bay and Core;
#   live   - Bay and Core are active in Rainmeter and Telemetry is not;
#   values - Core's readings against Windows and nvidia-smi (Core dumps them while its mDump measure is enabled);
#   alert  - a CPU alert forced by lowering the thresholds: alert.wav plays once and the tab blinks red/black;
#   click  - the DATA STORAGE tab plays hover and click and opens This PC (Core is raised above windows meanwhile).
# The click part moves the mouse: run it on an idle desktop, or pass -NoClick. Exit code 0 when everything passes.
# Usage: powershell -File tools\test-core.ps1 [-NoClick]
param([switch]$NoClick)
Add-Type -TypeDefinition @'
using System; using System.Runtime.InteropServices; using System.Collections.Generic;
[Guid("D666063F-1587-4E43-81F1-B948E807363F"), InterfaceType(ComInterfaceType.InterfaceIsIUnknown)]
interface IMMDevice { int Activate(ref Guid id, int ctx, IntPtr p, [MarshalAs(UnmanagedType.IUnknown)] out object o); }
[Guid("A95664D2-9614-4F35-A746-DE8DB63617E6"), InterfaceType(ComInterfaceType.InterfaceIsIUnknown)]
interface IMMDeviceEnumerator { int f(); int GetDefaultAudioEndpoint(int flow, int role, out IMMDevice d); }
[ComImport, Guid("BCDE0395-E52F-467C-8E3D-C4579291692E")] class MMDeviceEnumerator { }
[Guid("77AA99A0-1BD6-484F-8BC7-2C654C9A9B6F"), InterfaceType(ComInterfaceType.InterfaceIsIUnknown)]
interface IAudioSessionManager2 { int a(); int b(); int GetSessionEnumerator(out IAudioSessionEnumerator e); }
[Guid("E2F5BB11-0570-40CA-ACDD-3AA01277DEE8"), InterfaceType(ComInterfaceType.InterfaceIsIUnknown)]
interface IAudioSessionEnumerator { int GetCount(out int n); int GetSession(int i, out IAudioSessionControl2 s); }
[Guid("bfb7ff88-7239-4fc9-8fa2-07c950be9c6d"), InterfaceType(ComInterfaceType.InterfaceIsIUnknown)]
interface IAudioSessionControl2 { int GetState(out int s); int b(); int c(); int d(); int e(); int f(); int g(); int h(); int i();
  int j(); int k(); int GetProcessId(out uint pid); }
public static class CT {
  delegate bool EnumProc(IntPtr h, IntPtr l);
  [DllImport("user32.dll")] static extern bool EnumWindows(EnumProc f, IntPtr l);
  [DllImport("user32.dll")] static extern bool IsWindowVisible(IntPtr h);
  [DllImport("user32.dll")] static extern int GetWindowTextLength(IntPtr h);
  [DllImport("user32.dll")] static extern IntPtr GetWindow(IntPtr h, uint cmd);
  [DllImport("user32.dll")] public static extern bool SetCursorPos(int x, int y);
  [DllImport("user32.dll")] static extern void mouse_event(uint f, int x, int y, uint d, IntPtr e);
  [DllImport("user32.dll")] public static extern uint GetWindowThreadProcessId(IntPtr h, out uint pid);
  [DllImport("user32.dll")] public static extern bool PostMessage(IntPtr h, uint m, IntPtr w, IntPtr l);
  public static void Click() { mouse_event(2, 0, 0, 0, IntPtr.Zero); System.Threading.Thread.Sleep(60); mouse_event(4, 0, 0, 0, IntPtr.Zero); }
  public static List<IntPtr> Windows() {
    var l = new List<IntPtr>();
    EnumWindows((h, x) => { if (IsWindowVisible(h) && GetWindowTextLength(h) > 0 && GetWindow(h, 4) == IntPtr.Zero) l.Add(h); return true; }, IntPtr.Zero);
    return l;
  }
  public static bool Playing(uint pid) {
    var en = (IMMDeviceEnumerator)new MMDeviceEnumerator(); IMMDevice dev; en.GetDefaultAudioEndpoint(0, 1, out dev);
    var iid = typeof(IAudioSessionManager2).GUID; object o; dev.Activate(ref iid, 23, IntPtr.Zero, out o);
    IAudioSessionEnumerator e; ((IAudioSessionManager2)o).GetSessionEnumerator(out e); int n; e.GetCount(out n);
    for (int i = 0; i < n; i++) { IAudioSessionControl2 s; e.GetSession(i, out s); uint p; s.GetProcessId(out p); int st; s.GetState(out st); if (p == pid && st == 1) return true; }
    return false;
  }
}
'@
$repo = Split-Path $PSScriptRoot -Parent
$skins = Join-Path $repo 'rainmeter\LCARS'
$rm = Join-Path $env:ProgramFiles 'Rainmeter\Rainmeter.exe'
$settings = Join-Path $env:APPDATA 'Rainmeter\Rainmeter.ini'
$dump = Join-Path $env:APPDATA 'Rainmeter\lcars-core-dump.ini'
$script:fails = 0
function Check([string]$name, [bool]$ok, [string]$detail = '') {
    '{0}  {1,-22} {2}' -f $(if ($ok) { 'PASS' } else { 'FAIL' }), $name, $detail
    if (-not $ok) { $script:fails++ }
}
function Near($a, $b, [double]$tol) { ($null -ne $a) -and ($a -ne '') -and ([math]::Abs([double]$a - [double]$b) -le $tol) }
function Live([string]$cfg, [string]$key) {      # a key of one config in the live Rainmeter.ini
    $in = $false
    foreach ($l in Get-Content $settings) {
        if ($l -match '^\[(.+)\]$') { $in = ($Matches[1] -eq $cfg); continue }
        if ($in -and $l -match "^$key=(.*)$") { return $Matches[1] }
    }
}
function Dump {                                  # Core writes two updates' worth of values (tab0 and tab1: both blink phases)
    Set-Content $dump '[Core]' -Encoding ASCII   # !WriteKeyValue does not create files
    & $rm '!EnableMeasure' 'mDump' 'LCARS\Core'; Start-Sleep -Milliseconds 2600
    & $rm '!DisableMeasure' 'mDump' 'LCARS\Core'; Start-Sleep -Milliseconds 300
    $h = @{}; Get-Content $dump | Where-Object { $_ -match '^(\w+)=(.*)$' } | ForEach-Object { $h[$Matches[1]] = $Matches[2] }
    $h
}
function Sound([uint32]$id) { for ($i = 0; $i -lt 40; $i++) { if ([CT]::Playing($id)) { return $true }; Start-Sleep -Milliseconds 50 }; $false }

# 1. Repo.
Check 'telemetry-removed' (-not (Test-Path (Join-Path $skins 'Telemetry')))
$owners = @(Get-ChildItem $skins -Recurse -Include *.ini, *.inc |
    Select-String -Pattern '^Measure=(CPU|PhysicalMemory|FreeDiskSpace|NetIn|NetOut|Uptime)\s*$', 'nvidia-smi' |
    ForEach-Object { Split-Path $_.Path -Leaf } | Sort-Object -Unique)
Check 'measures-only-in-core' (($owners -join ',') -eq 'Core.ini') ($owners -join ',')
$layout = Get-Content (Join-Path $repo 'rainmeter\Layouts\LCARS\Rainmeter.ini') -Raw
Check 'layout' (($layout -match '\[LCARS\\Bay\]') -and ($layout -match '\[LCARS\\Core\]') -and ($layout -notmatch 'Telemetry'))

# 2. Live skins.
Check 'live-skins' (((Live 'LCARS\Bay' 'Active') -eq '1') -and ((Live 'LCARS\Core' 'Active') -eq '1') -and ((Live 'LCARS\Telemetry' 'Active') -ne '1'))
if (-not (Get-Process Rainmeter -ErrorAction SilentlyContinue) -or (Live 'LCARS\Core' 'Active') -ne '1') {
    "{0} failed (Rainmeter or Core not running: live checks skipped)" -f $fails; exit 1
}

# 3. Values.
$d = Dump
Check 'dump' ($d.Count -ge 20) "$($d.Count) keys"
$os = Get-CimInstance Win32_OperatingSystem
$ram = 100 * ($os.TotalVisibleMemorySize - $os.FreePhysicalMemory) / $os.TotalVisibleMemorySize
Check 'memory' (Near $d.ram $ram 3) ('{0} vs {1:N1} %' -f $d.ram, $ram)
$threads = @(1..12 | ForEach-Object { $d["t$_"] } | Where-Object { $_ -ne $null -and [double]$_ -ge 0 -and [double]$_ -le 100 })
Check 'cpu' ((Near $d.cpu 50 50) -and $threads.Count -eq 12) ('total {0}, threads {1}' -f $d.cpu, ($threads -join ' '))
$vols = Get-CimInstance Win32_LogicalDisk -Filter 'DriveType=3'
$cloud = ($vols | Where-Object VolumeName -eq 'Google Drive').DeviceID
Check 'cloud-letter' ($d.cloud -eq $cloud) "$($d.cloud) vs $cloud"
foreach ($p in @(@('diskc', 'C:'), @('diskd', 'D:'), @('diskx', $cloud))) {
    $v = $vols | Where-Object DeviceID -eq $p[1]
    $want = if ($v) { 100 * ($v.Size - $v.FreeSpace) / $v.Size } else { -1 }
    Check $p[0] (Near $d[$p[0]] $want 1) ('{0} vs {1:N1}' -f $d[$p[0]], $want)
}
$smi = (& nvidia-smi --query-gpu=temperature.gpu,utilization.gpu,memory.used --format=csv,noheader,nounits) -split ',\s*'
Check 'gpu-temp' (Near $d.temp $smi[0] 5) "$($d.temp) vs $($smi[0]) C"
Check 'gpu-vram' (Near $d.vram $smi[2] 500) "$($d.vram) vs $($smi[2]) MB"
Check 'gpu-load' (Near $d.gpu 50 50) "$($d.gpu) %"
Check 'network' ((Near $d.netin 0 1e10) -and (Near $d.netout 0 1e10) -and [double]$d.netin -ge 0) "in $($d.netin) out $($d.netout) B/s"
$up = ((Get-Date) - $os.LastBootUpTime).TotalSeconds
Check 'uptime' (Near $d.upsec $up 5) ('{0} vs {1:N0} s' -f $d.upsec, $up)
$nlm = [Activator]::CreateInstance([Type]::GetTypeFromCLSID('DCB00C01-570F-4A9B-8D69-199FDBA5723B'))
Check 'link' (($d.link -eq '1') -eq [bool]$nlm.IsConnectedToInternet) $d.link

# 4. Forced CPU alert (thresholds at -1: the 5 s CPU average is over them at once), then back to normal.
$rmPid = [uint32](Get-Process Rainmeter).Id
for ($i = 0; ($i -lt 60) -and [CT]::Playing($rmPid); $i++) { Start-Sleep -Milliseconds 100 }    # wait for quiet
& $rm '!SetVariable' 'CpuOn' '-1' 'LCARS\Core'; & $rm '!SetVariable' 'CpuOff' '-1' 'LCARS\Core'
$sound = Sound $rmPid; Start-Sleep -Milliseconds 400; $sound = $sound -or (Sound $rmPid)
$a = Dump
Check 'alert-on' ($a.alertcpu -eq '1') $a.alertcpu
Check 'alert-sound' $sound
Check 'alert-blink' (((@($a.tab0, $a.tab1) | Sort-Object) -join ',') -eq '000000,EE1100') "tab0 $($a.tab0) tab1 $($a.tab1)"
& $rm '!SetVariable' 'CpuOn' '90' 'LCARS\Core'; & $rm '!SetVariable' 'CpuOff' '85' 'LCARS\Core'
Start-Sleep -Seconds 2
$b = Dump
Check 'alert-off' (($b.alertcpu -eq '0') -and ($b.tab0 -eq $b.tab1) -and ($b.tab0 -ne 'EE1100')) "alert $($b.alertcpu) tab0 $($b.tab0) tab1 $($b.tab1)"

# 5. Click the DATA STORAGE tab (center of the tab, right of its label).
if (-not $NoClick) {
    $x = [int](Live 'LCARS\Core' 'WindowX') + 700; $y = [int](Live 'LCARS\Core' 'WindowY') + 513
    & $rm '!ZPos' '2' 'LCARS\Core'; Start-Sleep -Milliseconds 800
    $before = [CT]::Windows()
    [void][CT]::SetCursorPos($x, $y + 140); Start-Sleep -Milliseconds 400     # start off the tab so hover fires
    [void][CT]::SetCursorPos($x, $y); $hover = Sound $rmPid
    Start-Sleep -Milliseconds 700
    [CT]::Click(); $click = Sound $rmPid
    Start-Sleep -Seconds 3
    $new = @([CT]::Windows() | Where-Object { $before -notcontains $_ })
    $owners = @($new | ForEach-Object { $p = 0; [void][CT]::GetWindowThreadProcessId($_, [ref]$p); (Get-Process -Id $p).Name } | Sort-Object -Unique)
    Check 'click-storage' ($hover -and $click -and ($owners -contains 'explorer')) ("hover {0} click {1} window [{2}]" -f $hover, $click, ($owners -join ' '))
    foreach ($h in $new) { [void][CT]::PostMessage($h, 0x10, [IntPtr]::Zero, [IntPtr]::Zero) }   # WM_CLOSE
    [void][CT]::SetCursorPos(960, 540)
    & $rm '!ZPos' '-2' 'LCARS\Core'
}
Remove-Item $dump -ErrorAction SilentlyContinue
"{0} failed" -f $fails
exit [int]($fails -gt 0)
```

- [ ] **Paso 2: correrla y verla fallar** (`powershell -File tools\test-core.ps1 -NoClick`): `telemetry-removed`,
  `measures-only-in-core`, `layout` y `live-skins` en FAIL, y sale antes de los valores.

---

### Tarea 2: variables y la skin `Bay`

**Archivos:** modificar `rainmeter/LCARS/@Resources/Variables.inc` (al final); crear `rainmeter/LCARS/Bay/Bay.ini`.

**Interfaces:** produce las variables `Bay*`, `Dim`, los rótulos de hardware y los umbrales que usa `Core` (Tarea 3)
y la prueba (`CpuOn`, `CpuOff`).

- [ ] **Paso 1: agregar al final de `Variables.inc`:**
```ini

; center bay (Bay + Core skins): bracket geometry, Bay's top-left corner on screen at (190,180)
BayColW=90
BayBarH=20
BayR=30
BayRi=15
BayH=820
BayStub=130
; idle trace color on the Core board
Dim=33334D
; hardware labels on the Core board: edit them for your PC (the board draws 12 processor threads and 2 DIMMs)
CpuName=I5-12400 [\x00B7] 12 THREADS
RamName=DIMM 1-2 [\x00B7] 16 GB
GpuName=RTX 3060 [\x00B7] 12 GB
NetName=ETHERNET [\x00B7] 1 GBPS
; Core thresholds: traces light at *Busy (%, bytes/s); alerts start above *On and clear below *Off (%, degrees C)
CpuBusy=20
GpuBusy=20
RamBusy=75
NetBusy=102400
CpuOn=90
CpuOff=85
RamOn=90
RamOff=85
DiskOn=90
DiskOff=89
TempOn=85
TempOff=80
```

- [ ] **Paso 2: escribir `Bay.ini`.**

Archivo: `rainmeter/LCARS/Bay/Bay.ini`
```ini
[Rainmeter]
; Static: the center bay's bracket. A narrow window of its own, so the bracket never becomes a bitmap of the
; whole bay; the Core skin draws the bars, the title and the board.
Update=-1
AccurateText=1
OnRefreshAction=[!SetTransparency 0][!CommandMeasure mBoot "Execute 1"]

[Metadata]
Name=LCARS Bay
Author=RicketyMajor
Information=Bracket of the center bay: a column with a top and a bottom elbow and numbered blocks.
License=MIT

[Variables]
@include=#@#Variables.inc
BootDelay=300
@include2=#@#Boot.inc
; where the top elbow ends and the bottom one starts
Y1=140
Y2=694

; Top elbow: bar along the top, curving down into the column.
[TopElbow]
Meter=Shape
Shape=Path P | Fill Color #Carrot# | StrokeWidth 0
P=#BayR#,0 | LineTo #BayStub#,0 | LineTo #BayStub#,#BayBarH# | LineTo (#BayColW#+#BayRi#),#BayBarH# | ArcTo #BayColW#,(#BayBarH#+#BayRi#),#BayRi#,#BayRi#,0,1 | LineTo #BayColW#,#Y1# | LineTo 0,#Y1# | LineTo 0,#BayR# | ArcTo #BayR#,0,#BayR#,#BayR#,0,0 | ClosePath 1

; Bottom elbow: column curving right into the bar along the bottom.
[LowElbow]
Meter=Shape
Shape=Path P | Fill Color #Melrose# | StrokeWidth 0
P=0,#Y2# | LineTo #BayColW#,#Y2# | LineTo #BayColW#,(#BayH#-#BayBarH#-#BayRi#) | ArcTo (#BayColW#+#BayRi#),(#BayH#-#BayBarH#),#BayRi#,#BayRi#,0,1 | LineTo #BayStub#,(#BayH#-#BayBarH#) | LineTo #BayStub#,#BayH# | LineTo #BayR#,#BayH# | ArcTo 0,(#BayH#-#BayR#),#BayR#,#BayR#,0,0 | ClosePath 1

[Blocks]
Meter=Shape
Shape=Rectangle 0,144,#BayColW#,136 | Fill Color #Bell# | StrokeWidth 0
Shape2=Rectangle 0,284,#BayColW#,60 | Fill Color #Lilac# | StrokeWidth 0
Shape3=Rectangle 0,348,#BayColW#,180 | Fill Color #Sky# | StrokeWidth 0
Shape4=Rectangle 0,532,#BayColW#,90 | Fill Color #Hopbush# | StrokeWidth 0
Shape5=Rectangle 0,626,#BayColW#,64 | Fill Color #Peach# | StrokeWidth 0

[sCode]
X=(#BayColW#-6)
StringAlign=Right
FontFace=#Font#
FontSize=11
FontWeight=700
FontColor=#Ink#
AntiAlias=1

[Code1]
Meter=String
MeterStyle=sCode
Y=258
Text=01-0472
[Code2]
Meter=String
MeterStyle=sCode
Y=322
Text=02-1138
[Code3]
Meter=String
MeterStyle=sCode
Y=506
Text=03-2214
[Code4]
Meter=String
MeterStyle=sCode
Y=600
Text=04-0626
[Code5]
Meter=String
MeterStyle=sCode
Y=668
Text=05-1701
```

- [ ] **Paso 3: cargarla en su sitio** (escritorio libre): `!ActivateConfig "LCARS\Bay" "Bay.ini"`, `!Move 190 180`,
  `!ZPos -2`, `!ClickThrough 1`, `!Draggable 0`, `!SnapEdges 0`, `!KeepOnScreen 0` (todos con `"LCARS\Bay"`).
- [ ] **Paso 4: captura** (`tools/captura.ps1`) recortada a x 150–700, y 150–1024: codos con radio interior la mitad
  del exterior, sin huecos ni dientes en las uniones, códigos legibles. Commit: `feat: add the center bay bracket skin`.

---

### Tarea 3: la skin `Core` (medidas, placa, pistas, alertas, clic)

**Archivos:** crear `rainmeter/LCARS/Core/Core.ini`.

**Interfaces:** consume las variables de la Tarea 2; produce `mDump` y el resto de lo que lee `test-core.ps1`.
Copia las medidas de `Telemetry.ini` (GPU por `nvidia-smi` con `memory.total` agregado), que se borra en la Tarea 4.

- [ ] **Paso 1: escribir `Core.ini`.**

Archivo: `rainmeter/LCARS/Core/Core.ini`
```ini
[Rainmeter]
; 1 s cadence. Owns every system measure of the suite (the old Telemetry skin's included): nothing is measured twice.
Update=1000
AccurateText=1
OnRefreshAction=[!SetTransparency 0][!CommandMeasure mBoot "Execute 1"]

[Metadata]
Name=LCARS Core
Author=RicketyMajor
Information=Center bay: a top-down board of this PC (processor threads, memory banks, GPU, storage, network) with live segmented bars, traces that light up with activity, alerts, uptime and link status. Tabs open Task Manager, This PC and Network Connections.
License=MIT

[Variables]
@include=#@#Variables.inc
BootDelay=450
@include2=#@#Boot.inc
; runtime state, set by the measures' IfConditions and read by the meters (DynamicVariables=1)
TabCPU=#Peach#
TabRAM=#Lilac#
TabGPU=#Gold#
TabDisk=#Bell#
SegCPU=#Sky#
SegRAM=#Sky#
SegTemp=#Peach#
SegC=#Sky#
SegD=#Sky#
SegX=#Sky#
TrCPU=#Dim#
TrRAM=#Dim#
TrGPU=#Dim#
TrDisk=#Dim#
TrNet=#Dim#
LinkC=#Sky#
LinkT=LINK ONLINE
; Google Drive's drive letter changes (G: or H:): the label measures below find it
Cloud=G:
CloudOK=0
; test hook output (tools/test-core.ps1 creates the file before enabling mDump)
Dump=#SETTINGSPATH#lcars-core-dump.ini

; ================= measures =================
; Bars show 10 segments: each "s" measure rounds its value to tens, so the fill moves one segment at a time.

; ---- processor: total, a 5 s average for the alert (a launch spike must not sound it), and 12 threads ----
[mCPU]
Measure=CPU
[mCPUs]
Measure=Calc
Formula=Round(mCPU/10)*10
MinValue=0
MaxValue=100
[mCPUa]
Measure=Calc
Formula=mCPU
AverageSize=5
[mT1]
Measure=CPU
Processor=1
[mT1s]
Measure=Calc
Formula=Round(mT1/10)*10
MinValue=0
MaxValue=100
[mT2]
Measure=CPU
Processor=2
[mT2s]
Measure=Calc
Formula=Round(mT2/10)*10
MinValue=0
MaxValue=100
[mT3]
Measure=CPU
Processor=3
[mT3s]
Measure=Calc
Formula=Round(mT3/10)*10
MinValue=0
MaxValue=100
[mT4]
Measure=CPU
Processor=4
[mT4s]
Measure=Calc
Formula=Round(mT4/10)*10
MinValue=0
MaxValue=100
[mT5]
Measure=CPU
Processor=5
[mT5s]
Measure=Calc
Formula=Round(mT5/10)*10
MinValue=0
MaxValue=100
[mT6]
Measure=CPU
Processor=6
[mT6s]
Measure=Calc
Formula=Round(mT6/10)*10
MinValue=0
MaxValue=100
[mT7]
Measure=CPU
Processor=7
[mT7s]
Measure=Calc
Formula=Round(mT7/10)*10
MinValue=0
MaxValue=100
[mT8]
Measure=CPU
Processor=8
[mT8s]
Measure=Calc
Formula=Round(mT8/10)*10
MinValue=0
MaxValue=100
[mT9]
Measure=CPU
Processor=9
[mT9s]
Measure=Calc
Formula=Round(mT9/10)*10
MinValue=0
MaxValue=100
[mT10]
Measure=CPU
Processor=10
[mT10s]
Measure=Calc
Formula=Round(mT10/10)*10
MinValue=0
MaxValue=100
[mT11]
Measure=CPU
Processor=11
[mT11s]
Measure=Calc
Formula=Round(mT11/10)*10
MinValue=0
MaxValue=100
[mT12]
Measure=CPU
Processor=12
[mT12s]
Measure=Calc
Formula=Round(mT12/10)*10
MinValue=0
MaxValue=100

; ---- memory ----
[mRAM]
Measure=PhysicalMemory
[mRAMTotal]
Measure=PhysicalMemory
Total=1
UpdateDivider=-1
[mRAMp]
Measure=Calc
Formula=100*mRAM/mRAMTotal
MinValue=0
MaxValue=100
[mRAMs]
Measure=Calc
Formula=Round(mRAMp/10)*10
MinValue=0
MaxValue=100
[mRAMGB]
Measure=Calc
Formula=mRAM/1073741824
[mRAMTotGB]
Measure=Calc
Formula=mRAMTotal/1073741824
UpdateDivider=-1

; ---- storage: C:, D: and the Google Drive volume, every 60 s. Percent -1 = offline (no such drive: total 0) ----
[mDiskC]
Measure=FreeDiskSpace
Drive=C:
InvertMeasure=1
UpdateDivider=60
[mDiskCT]
Measure=FreeDiskSpace
Drive=C:
Total=1
UpdateDivider=60
[mDiskCp]
Measure=Calc
Formula=mDiskCT > 0 ? 100*mDiskC/mDiskCT : -1
UpdateDivider=60
DynamicVariables=1
IfCondition=mDiskCp < 0
IfTrueAction=[!SetOption ValC Text "OFFLINE"]
IfFalseAction=[!SetOption ValC Text "%1%"]
IfCondition2=mDiskCp > #DiskOn#
IfTrueAction2=[!SetVariable SegC #Red#]
IfFalseAction2=[!SetVariable SegC #Sky#]
[mDiskCs]
Measure=Calc
Formula=mDiskCp < 0 ? 0 : Round(mDiskCp/10)*10
UpdateDivider=60
MinValue=0
MaxValue=100
[mDiskD]
Measure=FreeDiskSpace
Drive=D:
InvertMeasure=1
UpdateDivider=60
[mDiskDT]
Measure=FreeDiskSpace
Drive=D:
Total=1
UpdateDivider=60
[mDiskDp]
Measure=Calc
Formula=mDiskDT > 0 ? 100*mDiskD/mDiskDT : -1
UpdateDivider=60
DynamicVariables=1
IfCondition=mDiskDp < 0
IfTrueAction=[!SetOption ValD Text "OFFLINE"]
IfFalseAction=[!SetOption ValD Text "%1%"]
IfCondition2=mDiskDp > #DiskOn#
IfTrueAction2=[!SetVariable SegD #Red#]
IfFalseAction2=[!SetVariable SegD #Sky#]
[mDiskDs]
Measure=Calc
Formula=mDiskDp < 0 ? 0 : Round(mDiskDp/10)*10
UpdateDivider=60
MinValue=0
MaxValue=100
[mLblG]
Measure=FreeDiskSpace
Drive=G:
Label=1
UpdateDivider=60
IfMatch=^Google Drive$
IfMatchAction=[!SetVariable Cloud G:][!SetVariable CloudOK 1][!UpdateMeasureGroup Cloud]
[mLblH]
Measure=FreeDiskSpace
Drive=H:
Label=1
UpdateDivider=60
IfMatch=^Google Drive$
IfMatchAction=[!SetVariable Cloud H:][!SetVariable CloudOK 1][!UpdateMeasureGroup Cloud]
[mDiskX]
Measure=FreeDiskSpace
Drive=#Cloud#
InvertMeasure=1
UpdateDivider=60
DynamicVariables=1
Group=Cloud
[mDiskXT]
Measure=FreeDiskSpace
Drive=#Cloud#
Total=1
UpdateDivider=60
DynamicVariables=1
Group=Cloud
[mDiskXp]
Measure=Calc
Formula=(#CloudOK# = 1) && (mDiskXT > 0) ? 100*mDiskX/mDiskXT : -1
UpdateDivider=60
DynamicVariables=1
Group=Cloud
IfCondition=mDiskXp < 0
IfTrueAction=[!SetOption ValX Text "OFFLINE"]
IfFalseAction=[!SetOption ValX Text "%1%"]
IfCondition2=mDiskXp > #DiskOn#
IfTrueAction2=[!SetVariable SegX #Red#]
IfFalseAction2=[!SetVariable SegX #Sky#]
[mDiskXs]
Measure=Calc
Formula=mDiskXp < 0 ? 0 : Round(mDiskXp/10)*10
UpdateDivider=60
Group=Cloud
MinValue=0
MaxValue=100
[mDiskMax]
Measure=Calc
Formula=Max(mDiskCp, Max(mDiskDp, mDiskXp))

; ---- network: the histograms scale themselves (AutoScale) ----
[mNetIn]
Measure=NetIn
Interface=Best
[mNetOut]
Measure=NetOut
Interface=Best

; ---- GPU: one nvidia-smi call every 10 s (temperature, load, VRAM used and total; temperature has decimals:
; "52.69, 21, 1287, 12288"). UsageMonitor is avoided on purpose: its PDH queries load the .NET performance-counter
; provider, which pulls the whole CLR (~50 MB) into Rainmeter. ----
[mGpuRun]
Measure=Plugin
Plugin=RunCommand
Program=nvidia-smi
Parameter=--query-gpu=temperature.gpu,utilization.gpu,memory.used,memory.total --format=csv,noheader,nounits
State=Hide
OutputType=ANSI
[mGpuTick]
Measure=Calc
Formula=1
UpdateDivider=10
OnUpdateAction=[!CommandMeasure mGpuRun "Run"]
[mTempS]
Measure=String
String=[mGpuRun]
DynamicVariables=1
RegExpSubstitute=1
Substitute="(?s)^\s*(\d+).*":"\1","^$":"0"
[mGpuS]
Measure=String
String=[mGpuRun]
DynamicVariables=1
RegExpSubstitute=1
Substitute="(?s)^\s*[\d.]+,\s*([\d.]+).*":"\1","^$":"0"
[mVramS]
Measure=String
String=[mGpuRun]
DynamicVariables=1
RegExpSubstitute=1
Substitute="(?s)^\s*[\d.]+,\s*[\d.]+,\s*([\d.]+).*":"\1","^$":"0"
[mVramTotS]
Measure=String
String=[mGpuRun]
DynamicVariables=1
RegExpSubstitute=1
Substitute="(?s)^\s*[\d.]+,\s*[\d.]+,\s*[\d.]+,\s*([\d.]+).*":"\1","^$":"0"
[mGPU]
Measure=Calc
Formula=[mGpuS]
DynamicVariables=1
MinValue=0
MaxValue=100
[mGPUs]
Measure=Calc
Formula=Round(mGPU/10)*10
MinValue=0
MaxValue=100
[mVRAM]
Measure=Calc
Formula=[mVramS]*1048576
DynamicVariables=1
[mVRAMs]
Measure=Calc
Formula=[mVramTotS] > 0 ? Round(10*[mVramS]/[mVramTotS])*10 : 0
DynamicVariables=1
MinValue=0
MaxValue=100
[mTemp]
Measure=Calc
Formula=[mTempS]
DynamicVariables=1
; the TEMP bar spans 30-95 C
[mTemps]
Measure=Calc
Formula=Round(Clamp((mTemp-30)/6.5,0,10))*10
MinValue=0
MaxValue=100

; ---- bay status: uptime and internet link ----
[mUptime]
Measure=Uptime
Format="%4!i!D %3!02i!:%2!02i!:%1!02i!"
AddDaysToHours=0
RegExpSubstitute=1
Substitute="^0D ":""
[mLink]
Measure=SysInfo
SysInfoType=INTERNET_CONNECTIVITY
UpdateDivider=10
IfCondition=mLink = 1
IfTrueAction=[!SetVariable LinkC #Sky#][!SetVariable LinkT "LINK ONLINE"]
IfFalseAction=[!SetVariable LinkC #Red#][!SetVariable LinkT "LINK OFFLINE"]

; ---- traces: light up with real activity (storage has no activity measure without PDH: alert only) ----
[mBusyCPU]
Measure=Calc
Formula=mCPU >= #CpuBusy#
DynamicVariables=1
IfCondition=mBusyCPU = 1
IfTrueAction=[!SetVariable TrCPU #Sky#]
IfFalseAction=[!SetVariable TrCPU #Dim#]
[mBusyRAM]
Measure=Calc
Formula=mRAMp >= #RamBusy#
DynamicVariables=1
IfCondition=mBusyRAM = 1
IfTrueAction=[!SetVariable TrRAM #Sky#]
IfFalseAction=[!SetVariable TrRAM #Dim#]
[mBusyGPU]
Measure=Calc
Formula=mGPU >= #GpuBusy#
DynamicVariables=1
IfCondition=mBusyGPU = 1
IfTrueAction=[!SetVariable TrGPU #Sky#]
IfFalseAction=[!SetVariable TrGPU #Dim#]
[mBusyNet]
Measure=Calc
Formula=(mNetIn + mNetOut) >= #NetBusy#
DynamicVariables=1
IfCondition=mBusyNet = 1
IfTrueAction=[!SetVariable TrNet #Sky#]
IfFalseAction=[!SetVariable TrNet #Dim#]

; ---- alerts with hysteresis (on above *On, off below *Off): red segments, alert.wav once per crossing ----
[mAlertCPU]
Measure=Calc
Formula=mAlertCPU ? (mCPUa > #CpuOff#) : (mCPUa > #CpuOn#)
DynamicVariables=1
IfCondition=mAlertCPU = 1
IfTrueAction=[Play "#@#Sounds\alert.wav"][!SetVariable SegCPU #Red#]
IfFalseAction=[!SetVariable SegCPU #Sky#]
[mAlertRAM]
Measure=Calc
Formula=mAlertRAM ? (mRAMp > #RamOff#) : (mRAMp > #RamOn#)
DynamicVariables=1
IfCondition=mAlertRAM = 1
IfTrueAction=[Play "#@#Sounds\alert.wav"][!SetVariable SegRAM #Red#]
IfFalseAction=[!SetVariable SegRAM #Sky#]
[mAlertGPU]
Measure=Calc
Formula=mAlertGPU ? (mTemp > #TempOff#) : (mTemp > #TempOn#)
DynamicVariables=1
IfCondition=mAlertGPU = 1
IfTrueAction=[Play "#@#Sounds\alert.wav"][!SetVariable SegTemp #Red#]
IfFalseAction=[!SetVariable SegTemp #Peach#]
[mAlertDisk]
Measure=Calc
Formula=mAlertDisk ? (mDiskMax > #DiskOff#) : (mDiskMax > #DiskOn#)
DynamicVariables=1
IfCondition=mAlertDisk = 1
IfTrueAction=[Play "#@#Sounds\alert.wav"][!SetVariable TrDisk #Red#]
IfFalseAction=[!SetVariable TrDisk #Dim#]

; ---- tabs blink red/black in 1 s steps while their alert lasts (0 normal, 1 black, 2 red) ----
[mBlink]
Measure=Calc
Formula=1 - mBlink
[mTabCPU]
Measure=Calc
Formula=mAlertCPU * (1 + mBlink)
IfCondition=mTabCPU = 0
IfTrueAction=[!SetVariable TabCPU #Peach#]
IfCondition2=mTabCPU = 1
IfTrueAction2=[!SetVariable TabCPU #Ink#]
IfCondition3=mTabCPU = 2
IfTrueAction3=[!SetVariable TabCPU #Red#]
[mTabRAM]
Measure=Calc
Formula=mAlertRAM * (1 + mBlink)
IfCondition=mTabRAM = 0
IfTrueAction=[!SetVariable TabRAM #Lilac#]
IfCondition2=mTabRAM = 1
IfTrueAction2=[!SetVariable TabRAM #Ink#]
IfCondition3=mTabRAM = 2
IfTrueAction3=[!SetVariable TabRAM #Red#]
[mTabGPU]
Measure=Calc
Formula=mAlertGPU * (1 + mBlink)
IfCondition=mTabGPU = 0
IfTrueAction=[!SetVariable TabGPU #Gold#]
IfCondition2=mTabGPU = 1
IfTrueAction2=[!SetVariable TabGPU #Ink#]
IfCondition3=mTabGPU = 2
IfTrueAction3=[!SetVariable TabGPU #Red#]
[mTabDisk]
Measure=Calc
Formula=mAlertDisk * (1 + mBlink)
IfCondition=mTabDisk = 0
IfTrueAction=[!SetVariable TabDisk #Bell#]
IfCondition2=mTabDisk = 1
IfTrueAction2=[!SetVariable TabDisk #Ink#]
IfCondition3=mTabDisk = 2
IfTrueAction3=[!SetVariable TabDisk #Red#]

; ---- test hook for tools/test-core.ps1: enabled for a couple of updates, it writes the live values ----
[mDump]
Measure=Calc
Formula=0
Disabled=1
DynamicVariables=1
OnUpdateAction=[!WriteKeyValue Core cpu "[mCPU:1]" "#Dump#"][!WriteKeyValue Core t1 "[mT1:1]" "#Dump#"][!WriteKeyValue Core t2 "[mT2:1]" "#Dump#"][!WriteKeyValue Core t3 "[mT3:1]" "#Dump#"][!WriteKeyValue Core t4 "[mT4:1]" "#Dump#"][!WriteKeyValue Core t5 "[mT5:1]" "#Dump#"][!WriteKeyValue Core t6 "[mT6:1]" "#Dump#"][!WriteKeyValue Core t7 "[mT7:1]" "#Dump#"][!WriteKeyValue Core t8 "[mT8:1]" "#Dump#"][!WriteKeyValue Core t9 "[mT9:1]" "#Dump#"][!WriteKeyValue Core t10 "[mT10:1]" "#Dump#"][!WriteKeyValue Core t11 "[mT11:1]" "#Dump#"][!WriteKeyValue Core t12 "[mT12:1]" "#Dump#"][!WriteKeyValue Core ram "[mRAMp:1]" "#Dump#"][!WriteKeyValue Core diskc "[mDiskCp:1]" "#Dump#"][!WriteKeyValue Core diskd "[mDiskDp:1]" "#Dump#"][!WriteKeyValue Core cloud "#Cloud#" "#Dump#"][!WriteKeyValue Core diskx "[mDiskXp:1]" "#Dump#"][!WriteKeyValue Core gpu "[mGPU:0]" "#Dump#"][!WriteKeyValue Core vram "[mVramS]" "#Dump#"][!WriteKeyValue Core temp "[mTemp:0]" "#Dump#"][!WriteKeyValue Core netin "[mNetIn:0]" "#Dump#"][!WriteKeyValue Core netout "[mNetOut:0]" "#Dump#"][!WriteKeyValue Core upsec "[mUptime:0]" "#Dump#"][!WriteKeyValue Core link "[mLink:0]" "#Dump#"][!WriteKeyValue Core alertcpu "[mAlertCPU:0]" "#Dump#"][!WriteKeyValue Core "tab[mBlink:0]" "#TabCPU#" "#Dump#"]

; ================= meters =================
[sTab]
FontFace=#Font#
FontSize=13
FontWeight=700
FontColor=#Ink#
AntiAlias=1
StringCase=Upper
[sSub]
FontFace=#Font#
FontSize=11
FontWeight=600
FontColor=#Bell#
AntiAlias=1
StringCase=Upper
[sRow]
FontFace=#Font#
FontSize=12
FontWeight=700
FontColor=#Bell#
AntiAlias=1
StringCase=Upper
[sVal]
StringAlign=Right
FontFace=#Font#
FontSize=16
FontWeight=600
FontColor=#Text#
AntiAlias=1
StringCase=Upper
[sNum]
StringAlign=Center
FontFace=#Font#
FontSize=9
FontWeight=600
FontColor=#Bell#
AntiAlias=1
[sSeg]
W=196
H=24
SolidColor=#Track#
BarOrientation=Horizontal
DynamicVariables=1
[sCol]
Y=136
W=26
H=128
SolidColor=#Track#
BarOrientation=Vertical
DynamicVariables=1
[sPill]
FontFace=#Font#
FontSize=11
FontWeight=700
FontColor=#Ink#
AntiAlias=1
StringAlign=RightCenter

; ---- bay bars and title (the Bay skin draws the column and the elbows these bars continue) ----
[TopBar]
Meter=Shape
Shape=Rectangle 0,10,300,#BayBarH# | Fill Color #Carrot# | StrokeWidth 0
Shape2=Rectangle 304,10,180,#BayBarH# | Fill Color #Bell# | StrokeWidth 0
Shape3=Rectangle 488,10,352,#BayBarH# | Fill Color #Gold# | StrokeWidth 0
[Title]
Meter=String
X=1156
Y=20
StringAlign=RightCenter
FontFace=#Font#
FontSize=20
FontWeight=700
FontColor=#Text#
AntiAlias=1
Text=MAIN COMPUTER [\x00B7] ACCESS 4471
[LowBar]
Meter=Shape
Shape=Rectangle 0,810,420,#BayBarH# | Fill Color #Melrose# | StrokeWidth 0
Shape2=Rectangle 424,810,160,#BayBarH# | Fill Color #Hopbush# | StrokeWidth 0
Shape3=Rectangle 588,810,280,#BayBarH# | Fill Color #Gold# | StrokeWidth 0
Shape4=Rectangle 872,810,284,#BayBarH# | Fill Color #LinkC# | StrokeWidth 0
DynamicVariables=1
[UptimeText]
Meter=String
MeterStyle=sPill
MeasureName=mUptime
X=862
Y=820
Text=UPTIME %1
[LinkText]
Meter=String
MeterStyle=sPill
X=1150
Y=820
Text=#LinkT#
DynamicVariables=1

; ---- bus and traces ----
[Bus]
Meter=Shape
Shape=Rectangle 20,420,276,6 | Fill Color #Bell# | StrokeWidth 0
Shape2=Rectangle 544,420,592,6 | Fill Color #Bell# | StrokeWidth 0
Shape3=Rectangle 198,350,4,70 | Fill Color #TrCPU# | StrokeWidth 0
Shape4=Rectangle 866,350,4,70 | Fill Color #TrRAM# | StrokeWidth 0
Shape5=Rectangle 118,426,4,74 | Fill Color #TrGPU# | StrokeWidth 0
Shape6=Rectangle 633,426,4,74 | Fill Color #TrDisk# | StrokeWidth 0
Shape7=Rectangle 986,426,4,74 | Fill Color #TrNet# | StrokeWidth 0
DynamicVariables=1
[BusLabel]
Meter=String
X=420
Y=423
StringAlign=CenterCenter
FontFace=#Font#
FontSize=12
FontWeight=700
FontColor=#Bell#
AntiAlias=1
Text=OPTICAL DATA NETWORK

; ---- PRIMARY PROCESSOR ----
[OutCPU]
Meter=Shape
Shape=Rectangle 20,83,540,267,14 | Fill Color 0,0,0,0 | StrokeWidth 2 | Stroke Color #Peach#
[TabCPU]
Meter=Shape
Shape=Rectangle 20,70,540,26,13 | Fill Color #TabCPU# | StrokeWidth 0
DynamicVariables=1
MouseOverAction=#HoverPlay#
LeftMouseUpAction=#ClickPlay#["taskmgr.exe"]
[TabCPULabel]
Meter=String
MeterStyle=sTab
X=38
Y=72
Text=PRIMARY PROCESSOR
[SubCPU]
Meter=String
MeterStyle=sSub
X=38
Y=104
Text=#CpuName#
[C1]
Meter=Bar
MeterStyle=sCol
MeasureName=mT1s
X=48
BarColor=#SegCPU#
[C2]
Meter=Bar
MeterStyle=sCol
MeasureName=mT2s
X=88
BarColor=#SegCPU#
[C3]
Meter=Bar
MeterStyle=sCol
MeasureName=mT3s
X=128
BarColor=#SegCPU#
[C4]
Meter=Bar
MeterStyle=sCol
MeasureName=mT4s
X=168
BarColor=#SegCPU#
[C5]
Meter=Bar
MeterStyle=sCol
MeasureName=mT5s
X=208
BarColor=#SegCPU#
[C6]
Meter=Bar
MeterStyle=sCol
MeasureName=mT6s
X=248
BarColor=#SegCPU#
[C7]
Meter=Bar
MeterStyle=sCol
MeasureName=mT7s
X=288
BarColor=#SegCPU#
[C8]
Meter=Bar
MeterStyle=sCol
MeasureName=mT8s
X=328
BarColor=#SegCPU#
[C9]
Meter=Bar
MeterStyle=sCol
MeasureName=mT9s
X=368
BarColor=#SegCPU#
[C10]
Meter=Bar
MeterStyle=sCol
MeasureName=mT10s
X=408
BarColor=#SegCPU#
[C11]
Meter=Bar
MeterStyle=sCol
MeasureName=mT11s
X=448
BarColor=#SegCPU#
[C12]
Meter=Bar
MeterStyle=sCol
MeasureName=mT12s
X=488
BarColor=#SegCPU#
[Num1]
Meter=String
MeterStyle=sNum
X=61
Y=268
Text=01
[Num2]
Meter=String
MeterStyle=sNum
X=101
Y=268
Text=02
[Num3]
Meter=String
MeterStyle=sNum
X=141
Y=268
Text=03
[Num4]
Meter=String
MeterStyle=sNum
X=181
Y=268
Text=04
[Num5]
Meter=String
MeterStyle=sNum
X=221
Y=268
Text=05
[Num6]
Meter=String
MeterStyle=sNum
X=261
Y=268
Text=06
[Num7]
Meter=String
MeterStyle=sNum
X=301
Y=268
Text=07
[Num8]
Meter=String
MeterStyle=sNum
X=341
Y=268
Text=08
[Num9]
Meter=String
MeterStyle=sNum
X=381
Y=268
Text=09
[Num10]
Meter=String
MeterStyle=sNum
X=421
Y=268
Text=10
[Num11]
Meter=String
MeterStyle=sNum
X=461
Y=268
Text=11
[Num12]
Meter=String
MeterStyle=sNum
X=501
Y=268
Text=12
[LblCPU]
Meter=String
MeterStyle=sRow
X=48
Y=302
Text=TOTAL
[BarCPU]
Meter=Bar
MeterStyle=sSeg
MeasureName=mCPUs
X=120
Y=302
BarColor=#SegCPU#
[ValCPU]
Meter=String
MeterStyle=sVal
MeasureName=mCPU
X=540
Y=298
Text=%1%
; gaps: 2 px across the thread columns (segments of 11 px), 4 px across the TOTAL bar (segments of 16 px)
[MaskCPU]
Meter=Shape
Shape=Rectangle 44,147,474,2 | Fill Color #Ink# | StrokeWidth 0
Shape2=Rectangle 44,160,474,2 | Fill Color #Ink# | StrokeWidth 0
Shape3=Rectangle 44,173,474,2 | Fill Color #Ink# | StrokeWidth 0
Shape4=Rectangle 44,186,474,2 | Fill Color #Ink# | StrokeWidth 0
Shape5=Rectangle 44,199,474,2 | Fill Color #Ink# | StrokeWidth 0
Shape6=Rectangle 44,212,474,2 | Fill Color #Ink# | StrokeWidth 0
Shape7=Rectangle 44,225,474,2 | Fill Color #Ink# | StrokeWidth 0
Shape8=Rectangle 44,238,474,2 | Fill Color #Ink# | StrokeWidth 0
Shape9=Rectangle 44,251,474,2 | Fill Color #Ink# | StrokeWidth 0
Shape10=Rectangle 136,302,4,24 | Fill Color #Ink# | StrokeWidth 0
Shape11=Rectangle 156,302,4,24 | Fill Color #Ink# | StrokeWidth 0
Shape12=Rectangle 176,302,4,24 | Fill Color #Ink# | StrokeWidth 0
Shape13=Rectangle 196,302,4,24 | Fill Color #Ink# | StrokeWidth 0
Shape14=Rectangle 216,302,4,24 | Fill Color #Ink# | StrokeWidth 0
Shape15=Rectangle 236,302,4,24 | Fill Color #Ink# | StrokeWidth 0
Shape16=Rectangle 256,302,4,24 | Fill Color #Ink# | StrokeWidth 0
Shape17=Rectangle 276,302,4,24 | Fill Color #Ink# | StrokeWidth 0
Shape18=Rectangle 296,302,4,24 | Fill Color #Ink# | StrokeWidth 0

; ---- MEMORY BANKS ----
[OutRAM]
Meter=Shape
Shape=Rectangle 600,83,536,267,14 | Fill Color 0,0,0,0 | StrokeWidth 2 | Stroke Color #Lilac#
[TabRAM]
Meter=Shape
Shape=Rectangle 600,70,536,26,13 | Fill Color #TabRAM# | StrokeWidth 0
DynamicVariables=1
MouseOverAction=#HoverPlay#
LeftMouseUpAction=#ClickPlay#["taskmgr.exe"]
[TabRAMLabel]
Meter=String
MeterStyle=sTab
X=618
Y=72
Text=MEMORY BANKS
[SubRAM]
Meter=String
MeterStyle=sSub
X=618
Y=104
Text=#RamName#
; two modules seen from above, with their pin rows
[Dimms]
Meter=Shape
Shape=Rectangle 628,140,480,34,6 | Fill Color 0,0,0,0 | StrokeWidth 2 | Stroke Color #Lilac#
Shape2=Line 640,180,1096,180 | StrokeWidth 6 | Stroke Color #Lilac# | StrokeDashes 0.5,0.5
Shape3=Rectangle 628,200,480,34,6 | Fill Color 0,0,0,0 | StrokeWidth 2 | Stroke Color #Lilac#
Shape4=Line 640,240,1096,240 | StrokeWidth 6 | Stroke Color #Lilac# | StrokeDashes 0.5,0.5
[Dimm1]
Meter=String
MeterStyle=sSub
X=644
Y=147
FontColor=#Lilac#
Text=DIMM 1
[Dimm2]
Meter=String
MeterStyle=sSub
X=644
Y=207
FontColor=#Lilac#
Text=DIMM 2
[LblRAM]
Meter=String
MeterStyle=sRow
X=628
Y=302
Text=IN USE
[BarRAM]
Meter=Bar
MeterStyle=sSeg
MeasureName=mRAMs
X=700
Y=302
BarColor=#SegRAM#
[ValRAMGB]
Meter=String
MeterStyle=sVal
MeasureName=mRAMGB
MeasureName2=mRAMTotGB
NumOfDecimals=1
X=1040
Y=298
Text=%1/%2 GB
[ValRAM]
Meter=String
MeterStyle=sVal
MeasureName=mRAMp
X=1116
Y=298
Text=%1%
[MaskRAM]
Meter=Shape
Shape=Rectangle 716,302,4,24 | Fill Color #Ink# | StrokeWidth 0
Shape2=Rectangle 736,302,4,24 | Fill Color #Ink# | StrokeWidth 0
Shape3=Rectangle 756,302,4,24 | Fill Color #Ink# | StrokeWidth 0
Shape4=Rectangle 776,302,4,24 | Fill Color #Ink# | StrokeWidth 0
Shape5=Rectangle 796,302,4,24 | Fill Color #Ink# | StrokeWidth 0
Shape6=Rectangle 816,302,4,24 | Fill Color #Ink# | StrokeWidth 0
Shape7=Rectangle 836,302,4,24 | Fill Color #Ink# | StrokeWidth 0
Shape8=Rectangle 856,302,4,24 | Fill Color #Ink# | StrokeWidth 0
Shape9=Rectangle 876,302,4,24 | Fill Color #Ink# | StrokeWidth 0

; ---- VISUAL PROCESSOR ----
[OutGPU]
Meter=Shape
Shape=Rectangle 20,513,410,211,14 | Fill Color 0,0,0,0 | StrokeWidth 2 | Stroke Color #Gold#
[TabGPU]
Meter=Shape
Shape=Rectangle 20,500,410,26,13 | Fill Color #TabGPU# | StrokeWidth 0
DynamicVariables=1
MouseOverAction=#HoverPlay#
LeftMouseUpAction=#ClickPlay#["taskmgr.exe"]
[TabGPULabel]
Meter=String
MeterStyle=sTab
X=38
Y=502
Text=VISUAL PROCESSOR
[SubGPU]
Meter=String
MeterStyle=sSub
X=38
Y=534
Text=#GpuName#
[LblLoad]
Meter=String
MeterStyle=sRow
X=48
Y=572
Text=LOAD
[BarLoad]
Meter=Bar
MeterStyle=sSeg
MeasureName=mGPUs
X=120
Y=572
BarColor=#Sky#
[ValLoad]
Meter=String
MeterStyle=sVal
MeasureName=mGPU
X=414
Y=568
Text=%1%
[LblVram]
Meter=String
MeterStyle=sRow
X=48
Y=624
Text=VRAM
[BarVram]
Meter=Bar
MeterStyle=sSeg
MeasureName=mVRAMs
X=120
Y=624
BarColor=#Bell#
[ValVram]
Meter=String
MeterStyle=sVal
MeasureName=mVRAM
AutoScale=1
NumOfDecimals=1
X=414
Y=620
Text=%1B
[LblTemp]
Meter=String
MeterStyle=sRow
X=48
Y=676
Text=TEMP
[BarTemp]
Meter=Bar
MeterStyle=sSeg
MeasureName=mTemps
X=120
Y=676
BarColor=#SegTemp#
[ValTemp]
Meter=String
MeterStyle=sVal
MeasureName=mTemp
X=414
Y=672
Text=%1 C
[MaskGPU]
Meter=Shape
Shape=Rectangle 136,572,4,128 | Fill Color #Ink# | StrokeWidth 0
Shape2=Rectangle 156,572,4,128 | Fill Color #Ink# | StrokeWidth 0
Shape3=Rectangle 176,572,4,128 | Fill Color #Ink# | StrokeWidth 0
Shape4=Rectangle 196,572,4,128 | Fill Color #Ink# | StrokeWidth 0
Shape5=Rectangle 216,572,4,128 | Fill Color #Ink# | StrokeWidth 0
Shape6=Rectangle 236,572,4,128 | Fill Color #Ink# | StrokeWidth 0
Shape7=Rectangle 256,572,4,128 | Fill Color #Ink# | StrokeWidth 0
Shape8=Rectangle 276,572,4,128 | Fill Color #Ink# | StrokeWidth 0
Shape9=Rectangle 296,572,4,128 | Fill Color #Ink# | StrokeWidth 0

; ---- DATA STORAGE ----
[OutDisk]
Meter=Shape
Shape=Rectangle 470,513,330,211,14 | Fill Color 0,0,0,0 | StrokeWidth 2 | Stroke Color #Bell#
[TabDisk]
Meter=Shape
Shape=Rectangle 470,500,330,26,13 | Fill Color #TabDisk# | StrokeWidth 0
DynamicVariables=1
MouseOverAction=#HoverPlay#
LeftMouseUpAction=#ClickPlay#["explorer.exe" shell:MyComputerFolder]
[TabDiskLabel]
Meter=String
MeterStyle=sTab
X=488
Y=502
Text=DATA STORAGE
[SubDisk]
Meter=String
MeterStyle=sSub
X=488
Y=534
Text=LOCAL [\x00B7] EXTERNAL [\x00B7] CLOUD
[LblC]
Meter=String
MeterStyle=sRow
X=490
Y=572
Text=C:
[BarC]
Meter=Bar
MeterStyle=sSeg
MeasureName=mDiskCs
X=522
Y=572
BarColor=#SegC#
[ValC]
Meter=String
MeterStyle=sVal
MeasureName=mDiskCp
X=790
Y=568
Text=%1%
[LblD]
Meter=String
MeterStyle=sRow
X=490
Y=624
Text=D:
[BarD]
Meter=Bar
MeterStyle=sSeg
MeasureName=mDiskDs
X=522
Y=624
BarColor=#SegD#
[ValD]
Meter=String
MeterStyle=sVal
MeasureName=mDiskDp
X=790
Y=620
Text=%1%
[LblX]
Meter=String
MeterStyle=sRow
X=490
Y=676
Text=#Cloud#
DynamicVariables=1
[BarX]
Meter=Bar
MeterStyle=sSeg
MeasureName=mDiskXs
X=522
Y=676
BarColor=#SegX#
[ValX]
Meter=String
MeterStyle=sVal
MeasureName=mDiskXp
X=790
Y=672
Text=%1%
[MaskDisk]
Meter=Shape
Shape=Rectangle 538,572,4,128 | Fill Color #Ink# | StrokeWidth 0
Shape2=Rectangle 558,572,4,128 | Fill Color #Ink# | StrokeWidth 0
Shape3=Rectangle 578,572,4,128 | Fill Color #Ink# | StrokeWidth 0
Shape4=Rectangle 598,572,4,128 | Fill Color #Ink# | StrokeWidth 0
Shape5=Rectangle 618,572,4,128 | Fill Color #Ink# | StrokeWidth 0
Shape6=Rectangle 638,572,4,128 | Fill Color #Ink# | StrokeWidth 0
Shape7=Rectangle 658,572,4,128 | Fill Color #Ink# | StrokeWidth 0
Shape8=Rectangle 678,572,4,128 | Fill Color #Ink# | StrokeWidth 0
Shape9=Rectangle 698,572,4,128 | Fill Color #Ink# | StrokeWidth 0

; ---- COMM LINK: 60 s of history, one sample per second drawn 4 px wide ----
[OutNet]
Meter=Shape
Shape=Rectangle 840,513,296,211,14 | Fill Color 0,0,0,0 | StrokeWidth 2 | Stroke Color #Hopbush#
Shape2=Rectangle 860,590,240,28 | Fill Color #Track# | StrokeWidth 0
Shape3=Rectangle 860,656,240,28 | Fill Color #Track# | StrokeWidth 0
[TabNet]
Meter=Shape
Shape=Rectangle 840,500,296,26,13 | Fill Color #Hopbush# | StrokeWidth 0
MouseOverAction=#HoverPlay#
LeftMouseUpAction=#ClickPlay#["control.exe" ncpa.cpl]
[TabNetLabel]
Meter=String
MeterStyle=sTab
X=858
Y=502
Text=COMM LINK
[SubNet]
Meter=String
MeterStyle=sSub
X=858
Y=534
Text=#NetName#
[LblIn]
Meter=String
MeterStyle=sRow
X=860
Y=566
Text=IN
[ValIn]
Meter=String
MeterStyle=sVal
MeasureName=mNetIn
AutoScale=1
NumOfDecimals=1
FontSize=14
X=1116
Y=564
Text=%1B/S
[HistIn]
Meter=Histogram
MeasureName=mNetIn
X=860
Y=590
W=60
H=28
PrimaryColor=#Sky#
AutoScale=1
TransformationMatrix=4;0;0;1;-2580;0
[LblOut]
Meter=String
MeterStyle=sRow
X=860
Y=632
Text=OUT
[ValOut]
Meter=String
MeterStyle=sVal
MeasureName=mNetOut
AutoScale=1
NumOfDecimals=1
FontSize=14
X=1116
Y=630
Text=%1B/S
[HistOut]
Meter=Histogram
MeasureName=mNetOut
X=860
Y=656
W=60
H=28
PrimaryColor=#Melrose#
AutoScale=1
TransformationMatrix=4;0;0;1;-2580;0
```

- [ ] **Paso 2: cargarla** (escritorio libre): `!ActivateConfig "LCARS\Core" "Core.ini"`, `!Move 324 170`, `!ZPos -2`,
  `!ClickThrough 0`, `!Draggable 0`, `!SnapEdges 0`, `!KeepOnScreen 0`.
- [ ] **Paso 3: valores.** `powershell -File tools\test-core.ps1 -NoClick`: todo PASS salvo los chequeos de repo
  (`telemetry-removed`, `measures-only-in-core`, `layout`), que cierran en la Tarea 4. Si una medida falla, mirar
  `mDump` y el registro de Rainmeter (`systematic-debugging`).
- [ ] **Paso 4: captura** del centro (x 150–1500, y 150–1024): pestañas, segmentos de a uno, columnas, DIMM, bus,
  historiales, título y barras de la bahía unidas a los codos de `Bay`. Commit: `feat: add the center core board skin`.

---

### Tarea 4: retirar `Telemetry`, subir `Ambient` y fijar el layout

**Archivos:** borrar `rainmeter/LCARS/Telemetry/`; modificar `rainmeter/LCARS/Ambient/Ambient.ini` y
`rainmeter/Layouts/LCARS/Rainmeter.ini`.

- [ ] **Paso 1: `Ambient`.** Las filas bajan 30 px (`Y=0/22/44/66` → `30/52/74/96`) y entra la pestaña, después de
  `[sCell]`:
```ini
[Title]
Meter=Shape
Shape=Rectangle 0,6,380,16,8 | Fill Color #Bell# | StrokeWidth 0
[TitleText]
Meter=String
X=366
Y=5
StringAlign=Right
FontFace=#Font#
FontSize=11
FontWeight=700
FontColor=#Ink#
AntiAlias=1
Text=DATA STREAM 03
```
- [ ] **Paso 2: layout.** Quitar `[LCARS\Telemetry]`; `[LCARS\Ambient]` a `WindowY=176`; agregar antes de Ambient:
```ini
[LCARS\Bay]
Active=1
WindowX=190
WindowY=180
AlwaysOnTop=-2
ClickThrough=1
Draggable=0
SnapEdges=0
KeepOnScreen=0
LoadOrder=3

[LCARS\Core]
Active=1
WindowX=324
WindowY=170
AlwaysOnTop=-2
ClickThrough=0
Draggable=0
SnapEdges=0
KeepOnScreen=0
LoadOrder=3
```
- [ ] **Paso 3:** `git rm -r rainmeter/LCARS/Telemetry`; copiar el layout a `%APPDATA%\Rainmeter\Layouts\LCARS` y
  `!LoadLayout LCARS` (suena el arranque: escritorio libre).
- [ ] **Paso 4:** `powershell -File tools\test-core.ps1` (con clic): todo PASS. Commit:
  `feat: retire the telemetry skin into the core board and raise the ambient grid`.

---

### Tarea 5: crítica visual, ajustes y presupuesto

- [ ] **Paso 1:** captura completa; crítica con `impeccable` (alineación con el marco, ritmo de huecos, jerarquía,
  legibilidad de Antonio a 9–11 pt, que nada se corte). Ajustar coordenadas en `Core.ini`/`Bay.ini` y repetir.
- [ ] **Paso 2:** mostrar la captura a Alonso para el visto bueno estético (único paso con él).
- [ ] **Paso 3:** `powershell -File tools\medir.ps1 -Seconds 60`: ≤ 40 MB privados y < 1 % de CPU. Si no alcanza,
  achicar la ventana de `Core` antes que partirla.
- [ ] **Paso 4:** commit de los ajustes: `fix: tune the center bay layout after review`.

---

### Tarea 6: documentación y cierre (`verify-and-stop`, `code-review`)

- [ ] **Paso 1: README.** Fila del marco en «What's inside» (centro: placa del PC en vivo; ya no «telemetry»),
  cifras de `medir.ps1`, `tools\test-core.ps1` en la sección de pruebas si la hay, y los rótulos de hardware de
  `Variables.inc` en «Requirements» (la placa dibuja 12 hilos y 2 DIMM). Captura nueva `docs/screenshot.png`
  (escritorio libre, sin ventanas).
- [ ] **Paso 2: contexto.** Spec (avance), `decisions/log.md` (cierre y desviaciones), `overview.md` (Rainmeter ya no
  tiene «telemetría» aparte), `punto-de-partida.md`, glosario (bahía ya está; agregar *placa*, *pista*).
- [ ] **Paso 3:** `verify-and-stop` contra los criterios de la sección 3 de la spec; `code-review` en paralelo.
- [ ] **Paso 4:** commits y `git push queue main:lcars`.
