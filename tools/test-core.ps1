# End-to-end check of the center bay (Bay + Core skins):
#   repo   - the Telemetry skin is gone, every system measure lives only in Core.ini, the layout has Bay and Core;
#   live   - Bay and Core are active in Rainmeter and Telemetry is not;
#   values - Core's readings against Windows and nvidia-smi (Core dumps them while its mDump measure is enabled);
#   alert  - CPU, memory, drive and GPU alerts forced by lowering the thresholds: alert.wav plays and the CPU tab
#            blinks red/black; the thresholds go back to Variables.inc's values and every alert clears;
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
if ($cloud) { Check 'cloud-letter' ($d.cloud -eq $cloud) "$($d.cloud) vs $cloud" }   # no Google Drive: diskx must say -1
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
Check 'uptime' (Near $d.upsec $up 15) ('{0} vs {1:N0} s (the dump is a few seconds older)' -f $d.upsec, $up)
$nlm = [Activator]::CreateInstance([Type]::GetTypeFromCLSID('DCB00C01-570F-4A9B-8D69-199FDBA5723B'))
Check 'link' (($d.link -eq '1') -eq [bool]$nlm.IsConnectedToInternet) $d.link

# 4. Forced alerts: every threshold at -1 puts CPU (5 s average), memory, drives and GPU temperature over them at
# once; then the thresholds go back to Variables.inc's values, even if something above throws.
$thresholds = @{}
Get-Content (Join-Path $skins '@Resources\Variables.inc') |
    Where-Object { $_ -match '^((Cpu|Ram|Disk|Temp)(On|Off))=(.+)$' } | ForEach-Object { $thresholds[$Matches[1]] = $Matches[4].Trim() }
$rmPid = [uint32](Get-Process Rainmeter).Id
for ($i = 0; ($i -lt 60) -and [CT]::Playing($rmPid); $i++) { Start-Sleep -Milliseconds 100 }    # wait for quiet
try {
    foreach ($k in $thresholds.Keys) { & $rm '!SetVariable' $k '-1' 'LCARS\Core' }
    $sound = Sound $rmPid; Start-Sleep -Milliseconds 400; $sound = $sound -or (Sound $rmPid)
    $a = Dump
    Check 'alert-on' (($a.alertcpu -eq '1') -and ($a.alertram -eq '1') -and ($a.alertdisk -eq '1') -and ($a.alertgpu -eq '1')) ("cpu {0} ram {1} disk {2} gpu {3}" -f $a.alertcpu, $a.alertram, $a.alertdisk, $a.alertgpu)
    Check 'alert-sound' $sound
    Check 'alert-blink' (((@($a.tab0, $a.tab1) | Sort-Object) -join ',') -eq '000000,EE1100') "tab0 $($a.tab0) tab1 $($a.tab1)"
}
finally {
    foreach ($k in $thresholds.Keys) { & $rm '!SetVariable' $k $thresholds[$k] 'LCARS\Core' }
    foreach ($m in 'mDiskCp', 'mDiskDp', 'mDiskXp') { & $rm '!UpdateMeasure' $m 'LCARS\Core' }   # 60 s measures: recolor now
}
Check 'thresholds-read' ($thresholds.Count -eq 8) "$($thresholds.Count) of 8"
Start-Sleep -Seconds 2
$b = Dump
# Back to normal: an alert stays on only if its real value is still over the *Off threshold (a busy machine can have
# a genuine alert; the CPU check uses the instant reading, close enough to the 5 s average away from 85 %).
$disk = [math]::Max([double]$b.diskc, [math]::Max([double]$b.diskd, [double]$b.diskx))
$want = @{
    alertcpu  = [int]([double]$b.cpu -gt [double]$thresholds.CpuOff)
    alertram  = [int]([double]$b.ram -gt [double]$thresholds.RamOff)
    alertdisk = [int]($disk -gt [double]$thresholds.DiskOff)
    alertgpu  = [int]([double]$b.temp -gt [double]$thresholds.TempOff)
}
$wrong = @($want.Keys | Where-Object { [int]$b[$_] -ne $want[$_] })
$tabs = if ($want.alertcpu) { $true } else { ($b.tab0 -eq $b.tab1) -and ($b.tab0 -ne 'EE1100') }
Check 'alert-off' (($wrong.Count -eq 0) -and $tabs) "cpu $($b.alertcpu) ram $($b.alertram) disk $($b.alertdisk) gpu $($b.alertgpu) (expected $($want.alertcpu) $($want.alertram) $($want.alertdisk) $($want.alertgpu)) tab0 $($b.tab0) tab1 $($b.tab1)"

# 5. Click the DATA STORAGE tab (center of the tab, right of its label).
if (-not $NoClick) {
    $x = [int](Live 'LCARS\Core' 'WindowX') + 700; $y = [int](Live 'LCARS\Core' 'WindowY') + 530
    & $rm '!ZPos' '2' 'LCARS\Core'; Start-Sleep -Milliseconds 800
    $before = [CT]::Windows()
    [void][CT]::SetCursorPos($x, $y + 140); Start-Sleep -Milliseconds 400     # start off the tab so hover fires
    [void][CT]::SetCursorPos($x, $y); $hover = Sound $rmPid
    Start-Sleep -Milliseconds 700
    [CT]::Click(); $click = Sound $rmPid
    for ($i = 0; $i -lt 16; $i++) {                                           # Explorer can take several seconds
        Start-Sleep -Milliseconds 500
        $new = @([CT]::Windows() | Where-Object { $before -notcontains $_ })
        $owners = @($new | ForEach-Object { $p = 0; [void][CT]::GetWindowThreadProcessId($_, [ref]$p); (Get-Process -Id $p).Name } | Sort-Object -Unique)
        if ($owners -contains 'explorer') { break }
    }
    Check 'click-storage' ($hover -and $click -and ($owners -contains 'explorer')) ("hover {0} click {1} window [{2}]" -f $hover, $click, ($owners -join ' '))
    foreach ($h in $new) { [void][CT]::PostMessage($h, 0x10, [IntPtr]::Zero, [IntPtr]::Zero) }   # WM_CLOSE
    [void][CT]::SetCursorPos(960, 540)
    & $rm '!ZPos' '-2' 'LCARS\Core'
}
Remove-Item $dump -ErrorAction SilentlyContinue
"{0} failed" -f $fails
exit [int]($fails -gt 0)
