# End-to-end check of the launcher column: hovers and clicks each button with the real mouse, then reports
#   sound  - Rainmeter's audio session went active (the hover/click sound really played),
#   window - a new visible window appeared (the app opened, even behind others),
#   front  - the process in the foreground afterwards.
# The column is raised above all windows for the test (!ZPos 2) and put back on the desktop after (!ZPos -2), so no
# window gets minimized; windows the test opened are closed again. Moves the mouse: run it on an idle desktop.
# Usage: powershell -File tools\test-launchers.ps1                (every button)
#        powershell -Command "& tools\test-launchers.ps1 -Only 1,8 -Wait 8"   (-File cannot pass a list)
param([int[]]$Only, [int]$Wait = 4)
Add-Type -TypeDefinition @'
using System; using System.Runtime.InteropServices; using System.Collections.Generic; using System.Text;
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
public static class LT {
  delegate bool EnumProc(IntPtr h, IntPtr l);
  [DllImport("user32.dll")] static extern bool EnumWindows(EnumProc f, IntPtr l);
  [DllImport("user32.dll")] static extern bool IsWindowVisible(IntPtr h);
  [DllImport("user32.dll")] static extern int GetWindowTextLength(IntPtr h);
  [DllImport("user32.dll")] static extern IntPtr GetWindow(IntPtr h, uint cmd);
  [DllImport("user32.dll")] public static extern bool SetCursorPos(int x, int y);
  [DllImport("user32.dll")] static extern void mouse_event(uint f, int x, int y, uint d, IntPtr e);
  [DllImport("user32.dll")] static extern IntPtr GetForegroundWindow();
  [DllImport("user32.dll")] public static extern uint GetWindowThreadProcessId(IntPtr h, out uint pid);
  [DllImport("user32.dll")] public static extern bool PostMessage(IntPtr h, uint m, IntPtr w, IntPtr l);
  public static uint FgPid() { uint p; GetWindowThreadProcessId(GetForegroundWindow(), out p); return p; }
  public static void Click() { mouse_event(2, 0, 0, 0, IntPtr.Zero); System.Threading.Thread.Sleep(60); mouse_event(4, 0, 0, 0, IntPtr.Zero); }
  // Visible, titled, unowned top-level windows: what a user would call "a window".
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
# Button geometry from the live Rainmeter settings and the skin (40 px buttons every 44 px, column 150 px wide).
$ini = Get-Content "$env:APPDATA\Rainmeter\Rainmeter.ini"
$at = [array]::IndexOf($ini, '[LCARS\Launchers]')
$wx = [int](($ini[$at..($at + 12)] -match '^WindowX=')[0] -replace '\D')
$wy = [int](($ini[$at..($at + 12)] -match '^WindowY=')[0] -replace '\D')
$names = (Get-Content "$PSScriptRoot\..\rainmeter\LCARS\@Resources\Launchers.inc") -match '^L\d+Name=' -replace '^L\d+Name='
if (-not $Only) { $Only = 1..$names.Count }
$rm = [uint32](Get-Process Rainmeter).Id
function Sound { for ($i = 0; $i -lt 30; $i++) { if ([LT]::Playing($rm)) { return 'yes' }; Start-Sleep -Milliseconds 40 }; 'no' }

$rainmeter = "$env:ProgramFiles\Rainmeter\Rainmeter.exe"
$opened = @()
& $rainmeter !ZPos 2 'LCARS\Launchers'; Start-Sleep -Milliseconds 800
foreach ($i in $Only) {
    $y = $wy + 44 * ($i - 1) + 20
    [void][LT]::SetCursorPos($wx + 400, $y); Start-Sleep -Milliseconds 300    # start off the column so hover fires
    $before = [LT]::Windows()
    [void][LT]::SetCursorPos($wx + 75, $y); $hover = Sound
    Start-Sleep -Milliseconds 700
    [LT]::Click(); $click = Sound
    Start-Sleep -Seconds $Wait
    $new = [LT]::Windows() | Where-Object { $before -notcontains $_ }
    $opened += $new
    $front = (Get-Process -Id ([LT]::FgPid()) -ErrorAction SilentlyContinue).Name
    $owners = $new | ForEach-Object { $p = 0; [void][LT]::GetWindowThreadProcessId($_, [ref]$p); (Get-Process -Id $p).Name } | Sort-Object -Unique
    '{0}. {1,-9} sound(hover/click)={2}/{3}  window={4,-3} [{5}]  front={6}' -f $i, $names[$i - 1], $hover, $click, ($(if ($new) { 'yes' } else { 'no' })), ($owners -join ' '), $front
    Start-Sleep -Milliseconds 500
}
foreach ($h in $opened) { [void][LT]::PostMessage($h, 0x10, [IntPtr]::Zero, [IntPtr]::Zero) }   # WM_CLOSE
[void][LT]::SetCursorPos(960, 540)
& $rainmeter !ZPos -2 'LCARS\Launchers'
