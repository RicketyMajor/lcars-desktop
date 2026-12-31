# lcars-desktop installer. Idempotent, per user, no admin rights.
# Font -> sound scheme -> Rainmeter skins (junction) + layout -> taskbar alignment -> black wallpaper -> Start menu.
# Before changing sounds or wallpaper it saves the current values in backup\ (git-ignored).
# Usage: powershell -ExecutionPolicy Bypass -File install.ps1
$ErrorActionPreference = 'Stop'
$repo = $PSScriptRoot
$res = Join-Path $repo 'rainmeter\LCARS\@Resources'
$backup = Join-Path $repo 'backup'
New-Item -ItemType Directory -Force $backup | Out-Null

function Set-Value($path, $name, $value, $type = 'String') {
    if (-not (Test-Path $path)) { New-Item -Path $path -Force | Out-Null }
    $current = (Get-ItemProperty -Path $path -Name $name -ErrorAction SilentlyContinue).$name
    if ("$current" -ne "$value") { New-ItemProperty -Path $path -Name $name -Value $value -PropertyType $type -Force | Out-Null; return $true }
    return $false
}

# 1. Font (per user): Rainmeter loads it from @Resources\Fonts by itself; the taskbar clock needs it installed.
$fontSrc = Join-Path $res 'Fonts\Antonio-VariableFont_wght.ttf'
$fontDir = Join-Path $env:LOCALAPPDATA 'Microsoft\Windows\Fonts'
$fontDst = Join-Path $fontDir 'Antonio-VariableFont_wght.ttf'
New-Item -ItemType Directory -Force $fontDir | Out-Null
if (-not (Test-Path $fontDst)) { Copy-Item $fontSrc $fontDst }
if (Set-Value 'HKCU:\Software\Microsoft\Windows NT\CurrentVersion\Fonts' 'Antonio (TrueType)' $fontDst) { 'font: installed' } else { 'font: ok' }

# 2. Sound scheme "LCARS" (event -> file). The previous scheme is exported once to backup\sounds-before.reg.
$soundsBackup = Join-Path $backup 'sounds-before.reg'
if (-not (Test-Path $soundsBackup)) { reg export 'HKCU\AppEvents\Schemes' $soundsBackup /y | Out-Null }
$snd = Join-Path $res 'Sounds'
$events = [ordered]@{
    '.Default\.Default'              = 'click'
    '.Default\SystemAsterisk'        = 'confirm'
    '.Default\SystemExclamation'     = 'deny'
    '.Default\SystemHand'            = 'alert'
    '.Default\Notification.Default'  = 'notify'
    '.Default\DeviceConnect'         = 'usb-in'
    '.Default\DeviceDisconnect'      = 'usb-out'
    'Explorer\EmptyRecycleBin'       = 'confirm'
}
Set-Value 'HKCU:\AppEvents\Schemes\Names\LCARS' '(default)' 'LCARS' | Out-Null
$changed = 0
foreach ($e in $events.GetEnumerator()) {
    $file = Join-Path $snd "$($e.Value).wav"
    $key = "HKCU:\AppEvents\Schemes\Apps\$($e.Key)"
    if (Set-Value "$key\LCARS" '(default)' $file) { $changed++ }
    if (Set-Value "$key\.Current" '(default)' $file) { $changed++ }
}
Set-Value 'HKCU:\AppEvents\Schemes' '(default)' 'LCARS' | Out-Null
"sounds: $changed values set"

# 3. Rainmeter: junction Skins\LCARS -> repo, and the LCARS layout. Never replaces a real folder.
$skins = Join-Path ([Environment]::GetFolderPath('MyDocuments')) 'Rainmeter\Skins'
$link = Join-Path $skins 'LCARS'
$target = Join-Path $repo 'rainmeter\LCARS'
New-Item -ItemType Directory -Force $skins | Out-Null
$item = Get-Item $link -ErrorAction SilentlyContinue
if (-not $item) { New-Item -ItemType Junction -Path $link -Target $target | Out-Null; 'skins: junction created' }
elseif ($item.LinkType -eq 'Junction' -and $item.Target -contains $target) { 'skins: ok' }
else { throw "$link exists and is not a junction to $target. Move it away and run again." }

$layoutDir = Join-Path $env:APPDATA 'Rainmeter\Layouts\LCARS'
New-Item -ItemType Directory -Force $layoutDir | Out-Null
Copy-Item (Join-Path $repo 'rainmeter\Layouts\LCARS\Rainmeter.ini') $layoutDir -Force
$rm = Join-Path $env:ProgramFiles 'Rainmeter\Rainmeter.exe'
if (-not (Test-Path $rm)) { 'rainmeter: not installed, layout copied only' }
elseif (Get-Process Rainmeter -ErrorAction SilentlyContinue) { & $rm '!LoadLayout' 'LCARS'; 'rainmeter: layout LCARS loaded' }
else {
    # Not running: apply the layout as Rainmeter.ini (old one saved once) and start Rainmeter through WMI,
    # so it is not a child of this terminal and survives closing it.
    $ini = Join-Path $env:APPDATA 'Rainmeter\Rainmeter.ini'
    $iniBackup = Join-Path $backup 'rainmeter-before.ini'
    if ((Test-Path $ini) -and -not (Test-Path $iniBackup)) { Copy-Item $ini $iniBackup }
    Copy-Item (Join-Path $layoutDir 'Rainmeter.ini') $ini -Force
    Invoke-CimMethod -ClassName Win32_Process -MethodName Create -Arguments @{ CommandLine = "`"$rm`"" } | Out-Null
    'rainmeter: started with layout LCARS'
}

# 4. Taskbar icons on the left (native setting).
if (Set-Value 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced' 'TaskbarAl' 0 'DWord') { 'taskbar: aligned left' } else { 'taskbar: ok' }

# 5. Solid black wallpaper. The previous wallpaper path is saved once to backup\wallpaper-before.txt.
$wpBackup = Join-Path $backup 'wallpaper-before.txt'
$desktop = 'HKCU:\Control Panel\Desktop'
if (-not (Test-Path $wpBackup)) { (Get-ItemProperty $desktop).Wallpaper | Set-Content $wpBackup }
Set-Value 'HKCU:\Control Panel\Colors' 'Background' '0 0 0' | Out-Null
if ((Get-ItemProperty $desktop).Wallpaper -ne '') {
    Add-Type -Namespace Lcars -Name Native -MemberDefinition '[DllImport("user32.dll", CharSet=CharSet.Unicode)] public static extern bool SystemParametersInfo(int a, int b, string c, int d);'
    [Lcars.Native]::SystemParametersInfo(0x14, 0, '', 3) | Out-Null  # SPI_SETDESKWALLPAPER, update ini + broadcast
    'wallpaper: solid black'
} else { 'wallpaper: ok' }

# 6. Start menu (Open-Shell, installed elevated by tools\install-openshell.ps1): settings, classic context menu,
#    Aero Peek, and the menu process started as this user, outside this terminal's process tree.
$sm = Join-Path $env:ProgramFiles 'Open-Shell\StartMenu.exe'
if (-not (Test-Path $sm)) { 'start menu: Open-Shell not installed (run tools\install-openshell.ps1 elevated first)' }
else {
    # settings.xml holds this machine's sound paths; point them at this repo. -xml cuts its path at the first
    # space (StartMenu.cpp:571), hence a copy in TEMP.
    $xml = Join-Path $env:TEMP 'lcars-openshell.xml'
    (Get-Content (Join-Path $repo 'openshell\settings.xml') -Raw).Replace('C:\Users\Usuario\Documents\dev\star-trek-interface', $repo) |
        Set-Content $xml -Encoding UTF8
    & $sm -xml $xml   # imports, asks a running menu to reload, exits
    if ($LASTEXITCODE) { throw "Open-Shell rejected $xml" }
    # StartScreenShortcut=0 in settings.xml: Open-Shell re-creates its "Start Menu (Windows)" pin on every menu build
    # while that setting is on (MenuContainer.cpp:8095) and deletes it when off. Shift+Win opens the native menu.
    # Classic context menu: an EMPTY default value (not a missing one) under this key. Set-Value can't tell them apart.
    $cm = 'HKCU:\Software\Classes\CLSID\{86ca1aa0-34aa-4e8b-a509-50c905bae2a2}\InprocServer32'
    $restart = -not ((Test-Path -LiteralPath $cm) -and (Get-Item -LiteralPath $cm).GetValueNames() -contains '')
    if ($restart) { New-Item -Path $cm -Force | Out-Null; Set-ItemProperty -LiteralPath $cm -Name '(default)' -Value '' }
    if (Set-Value 'HKCU:\Software\Microsoft\Windows\DWM' 'EnableAeroPeek' 1 'DWord') { $restart = $true }
    if ($restart) {
        Stop-Process -Name explorer -Force
        Start-Sleep 5
        if (-not (Get-Process explorer -ErrorAction SilentlyContinue)) {
            Invoke-CimMethod -ClassName Win32_Process -MethodName Create -Arguments @{ CommandLine = 'explorer.exe' } | Out-Null
        }
        'explorer: restarted (classic context menu, Aero Peek)'
    }
    if (-not (Get-Process StartMenu -ErrorAction SilentlyContinue)) {
        # No arguments: -autorun may stop on an OS-upgrade message box (StartMenu.cpp:451).
        Invoke-CimMethod -ClassName Win32_Process -MethodName Create -Arguments @{ CommandLine = "`"$sm`"" } | Out-Null
    }
    'start menu: settings imported, running'
}
