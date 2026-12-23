# End-to-end check of the LCARS Start menu (Open-Shell), done the way a user would:
#   1 Win key -> LCARS menu      2-3 click on the orange Start block (left end, right end) -> LCARS menu
#   4 Shift+Win -> the native Windows menu      5 Win, type "notepad", Enter -> a Notepad window (search works)
# Leaves a screenshot of the open menu in $env:TEMP\lcars-menu.png and closes what it opened.
# Moves the mouse and presses keys: run it on an idle desktop.
# Usage: powershell -ExecutionPolicy Bypass -File tools\test-menu.ps1     (exit 1 if a check fails)
Add-Type -AssemblyName System.Windows.Forms
Add-Type -TypeDefinition @'
using System; using System.Runtime.InteropServices; using System.Collections.Generic; using System.Text;
public static class TM {
  delegate bool EnumProc(IntPtr h, IntPtr l);
  [DllImport("user32.dll")] static extern bool EnumWindows(EnumProc f, IntPtr l);
  [DllImport("user32.dll")] static extern bool IsWindowVisible(IntPtr h);
  [DllImport("user32.dll", CharSet=CharSet.Unicode)] static extern int GetClassName(IntPtr h, StringBuilder s, int n);
  [DllImport("user32.dll")] public static extern uint GetWindowThreadProcessId(IntPtr h, out uint pid);
  [DllImport("user32.dll")] public static extern bool SetCursorPos(int x, int y);
  [DllImport("user32.dll")] static extern void mouse_event(uint f, int x, int y, uint d, IntPtr e);
  [DllImport("user32.dll")] static extern void keybd_event(byte vk, byte scan, uint flags, IntPtr extra);
  [DllImport("user32.dll")] public static extern bool PostMessage(IntPtr h, uint m, IntPtr w, IntPtr l);
  [DllImport("dwmapi.dll")] static extern int DwmGetWindowAttribute(IntPtr h, int attr, out int v, int size);
  [DllImport("user32.dll")] public static extern IntPtr GetForegroundWindow();
  public static string ClassOf(IntPtr h) { var s = new StringBuilder(256); GetClassName(h, s, 256); return s.ToString(); }
  public static void Click() { mouse_event(2, 0, 0, 0, IntPtr.Zero); System.Threading.Thread.Sleep(60); mouse_event(4, 0, 0, 0, IntPtr.Zero); }
  // vk 0x5B (Win) is an extended key.
  public static void Key(byte vk, bool up) { keybd_event(vk, 0, (up ? 2u : 0u) | (vk == 0x5B ? 1u : 0u), IntPtr.Zero); System.Threading.Thread.Sleep(30); }
  public static void Tap(byte vk) { Key(vk, false); Key(vk, true); }
  // Visible top-level windows of a class, skipping the ones DWM keeps cloaked (how the native menu hides).
  public static List<IntPtr> Shown(string cls) {
    var l = new List<IntPtr>();
    EnumWindows((h, x) => {
      var s = new StringBuilder(256); GetClassName(h, s, 256); int c = 0;
      if (s.ToString() == cls && IsWindowVisible(h) && (DwmGetWindowAttribute(h, 14, out c, 4) != 0 || c == 0)) l.Add(h);
      return true; }, IntPtr.Zero);
    return l;
  }
}
'@
$fails = 0
function Check($name, [scriptblock]$cond, [int]$ms = 1500) {
    for ($t = 0; $t -lt $ms; $t += 100) { if (& $cond) { "PASS  $name"; return }; Start-Sleep -Milliseconds 100 }
    "FAIL  $name"; $script:fails++
}
function MenuOpen { [TM]::Shown('OpenShell.CMenuContainer').Count -gt 0 }
function NativeOpen {
    # The native menu takes the foreground: a CoreWindow of SearchHost (25H2) or StartMenuExperienceHost (older builds).
    $h = [TM]::GetForegroundWindow(); $p = [uint32]0; [TM]::GetWindowThreadProcessId($h, [ref]$p) | Out-Null
    [TM]::ClassOf($h) -eq 'Windows.UI.Core.CoreWindow' -and (Get-Process -Id $p -ErrorAction SilentlyContinue).Name -in 'SearchHost', 'StartMenuExperienceHost'
}
function CloseMenu { [TM]::Tap(0x1B); Start-Sleep -Milliseconds 500 }
function Win { [TM]::Tap(0x5B) }

if (-not (Get-Process StartMenu -ErrorAction SilentlyContinue)) { 'FAIL  Open-Shell (StartMenu.exe) is not running'; exit 1 }
$y = [System.Windows.Forms.Screen]::PrimaryScreen.Bounds.Bottom - 28   # middle of the 56 px taskbar
$shot = Join-Path $env:TEMP 'lcars-menu.png'

Win
Check 'Win key opens the LCARS menu' { MenuOpen }
Start-Sleep -Milliseconds 300
& (Join-Path $PSScriptRoot 'captura.ps1') -Out $shot | Out-Null
CloseMenu

foreach ($x in 10, 145) {
    [TM]::SetCursorPos($x, $y) | Out-Null; Start-Sleep -Milliseconds 200; [TM]::Click()
    Check "click at x=$x on the Start block opens the LCARS menu" { MenuOpen }
    CloseMenu
}

[TM]::Key(0x10, $false); Win; [TM]::Key(0x10, $true)
Check 'Shift+Win opens the native menu' { NativeOpen } 2500
CloseMenu

$before = [TM]::Shown('Notepad')
Win
Check 'menu open for the search' { MenuOpen }
foreach ($c in [char[]]'NOTEPAD') { [TM]::Tap([byte]$c) }
Start-Sleep -Milliseconds 1500
[TM]::Tap(0x0D)
Check 'search "notepad" + Enter opens Notepad' { @([TM]::Shown('Notepad') | Where-Object { $before -notcontains $_ }).Count -gt 0 } 6000
foreach ($h in [TM]::Shown('Notepad')) { if ($before -notcontains $h) { [TM]::PostMessage($h, 0x10, [IntPtr]::Zero, [IntPtr]::Zero) | Out-Null } }  # WM_CLOSE

[TM]::SetCursorPos(960, 540) | Out-Null
"screenshot: $shot"
if ($fails) { exit 1 }
