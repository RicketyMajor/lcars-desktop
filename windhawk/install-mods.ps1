# Installs the LCARS Windhawk mods without the Windhawk window, the way its UI does it
# (vscode-windhawk: modFilesUtils.ts, compilerUtils.ts, modConfigUtils.ts at Windhawk v1.7.3):
#   prebuilt DLL from mods.windhawk.net (pinned version, sha256 checked) -> Engine\Mods\64\<id>_<ver>_<rand>.dll,
#   runtime libs copied next to it, HKLM\SOFTWARE\Windhawk\Engine\Mods\<id> + Settings (flattened JSON).
# Needs Windhawk 1.7.3 installed and an ELEVATED PowerShell:
#   powershell -ExecutionPolicy Bypass -File windhawk\install-mods.ps1 [-Remove taskbar-volume-control]
# -Check prints the flattened settings and exits without touching anything (no admin needed).
# The running engine picks up registry changes; restarting Explorer afterwards makes sure.
param([string[]]$Remove = @(), [switch]$Check)
$ErrorActionPreference = 'Stop'
[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12

$data = Join-Path $env:ProgramData 'Windhawk'
$modsDir = Join-Path $data 'Engine\Mods\64'
$srcDir = Join-Path $data 'ModsSource'
$regMods = 'HKLM:\SOFTWARE\Windhawk\Engine\Mods'
$compilerBin = Join-Path $env:ProgramFiles 'Windhawk\Compiler\x86_64-w64-mingw32\bin'
$url = 'https://mods.windhawk.net/mods'

function ConvertTo-FlatSettings($obj, $prefix = '', $out = [ordered]@{}) {
    # {"a":[{"b":"x"}]} -> a[0].b = x, the key format of the Windhawk settings store.
    if ($obj -is [System.Array]) { for ($i = 0; $i -lt $obj.Count; $i++) { ConvertTo-FlatSettings $obj[$i] "$prefix[$i]" $out | Out-Null } }
    elseif ($obj -is [System.Management.Automation.PSCustomObject]) {
        foreach ($p in $obj.PSObject.Properties) { ConvertTo-FlatSettings $p.Value ($(if ($prefix) { "$prefix.$($p.Name)" } else { $p.Name })) $out | Out-Null }
    }
    else { $out[$prefix] = $obj }
    $out
}

$styler = Get-Content (Join-Path $PSScriptRoot 'taskbar-styler.json') -Raw | ConvertFrom-Json
# The Start label path in the JSON is this machine's (so it can be pasted in the Windhawk UI); point it at this repo.
$label = Join-Path $PSScriptRoot 'assets\start-01-access-v1.png'
$styler.styleConstants = @($styler.styleConstants | ForEach-Object { if ($_ -like 'startLabel=*') { "startLabel=$label" } else { $_ } })
$mods = @(
    @{ Id = 'windows-11-taskbar-styler'; Version = '1.11.2'; Include = 'explorer.exe'
       Dll = 'f4463e1176d063b1c659a58cd63620b3955deed269eb84dba4c00ff5f0e93495'
       Src = '91ff9039dfb79dd0c838ddab448329c7c5a8fea48919f3e6363387d3e2380e23'
       Settings = ConvertTo-FlatSettings $styler }
    @{ Id = 'taskbar-icon-size'; Version = '1.3.11'; Include = 'explorer.exe'
       Dll = '08465fdba44f98d4ddaaa6fc02ccbb61a4d6ac29540df051cfbb86b4081dd51a'
       Src = '0ef2201c39ec4e396503509b218768abf25d98f09cafa013d32e865a934bdb1f'
       Settings = [ordered]@{ TaskbarHeight = 56; IconSize = 26; TaskbarButtonWidth = 52; IconSizeSmall = 16; TaskbarButtonWidthSmall = 32 } }
    # Audit: context/sources/auditoria-aero-peek.md. hoverDelay must be explicit: a missing value reads as 0.
    @{ Id = 'taskbar-show-desktop-button-aero-peek'; Version = '1.0.2'; Include = 'explorer.exe'
       Dll = 'e8a30ab97bc1d452f58fd005d1a9fa3c7970abae602bb7293307d75840b28431'
       Src = 'db617ef468ab6aa85c655dc9892af9bfcf10fd9e52ef9383b58fcb4f12d0c30e'
       Settings = [ordered]@{ hoverDelay = 500 } }
)

if ($Check) { foreach ($m in $mods) { "== $($m.Id) $($m.Version)"; $m.Settings.GetEnumerator() | ForEach-Object { '{0} = {1}' -f $_.Key, $_.Value } }; return }
if (-not (Test-Path $compilerBin)) { throw "Windhawk is not installed ($compilerBin missing)." }
New-Item -ItemType Directory -Force $modsDir, $srcDir | Out-Null

# Runtime libs the mod DLLs link against (compilerUtils.ts copyCompilerLibs).
foreach ($pair in @(@('libc++.dll', 'libc++.whl'), @('libunwind.dll', 'libunwind.whl'), @('windhawk-mod-shim.dll', 'windhawk-mod-shim.dll'))) {
    $dst = Join-Path $modsDir $pair[1]
    if (-not (Test-Path $dst)) { Copy-Item (Join-Path $compilerBin $pair[0]) $dst }
}

# Mods installed by earlier versions of this script kept TEMP's ACL: reset them to the folder's.
icacls (Join-Path $modsDir '*.dll') /reset /q | Out-Null
icacls (Join-Path $srcDir '*.wh.cpp') /reset /q | Out-Null

foreach ($id in $Remove) {
    "remove: $id"
    Remove-Item "$regMods\$id" -Recurse -Force -ErrorAction SilentlyContinue
    Get-ChildItem (Join-Path $data 'Engine\Mods') -Recurse -Filter "${id}_*.dll" | Remove-Item -Force -ErrorAction SilentlyContinue
    Remove-Item (Join-Path $srcDir "$id.wh.cpp") -Force -ErrorAction SilentlyContinue
}

function Get-Sha256($path, [switch]$NoCR) {
    $bytes = [IO.File]::ReadAllBytes($path)
    if ($NoCR) { $bytes = [byte[]]($bytes -ne 13) }
    -join ([Security.Cryptography.SHA256]::Create().ComputeHash($bytes) | ForEach-Object { $_.ToString('x2') })
}

foreach ($m in $mods) {
    $key = "$regMods\$($m.Id)"
    $current = Get-ItemProperty $key -ErrorAction SilentlyContinue
    if ($current -and $current.Version -eq $m.Version -and (Test-Path (Join-Path $modsDir $current.LibraryFileName))) {
        "$($m.Id): $($m.Version) already installed"
    }
    else {
        $tmp = Join-Path $env:TEMP "$($m.Id)_$($m.Version)_64.dll"
        Invoke-WebRequest -UseBasicParsing "$url/$($m.Id)/$($m.Version)_64.dll" -OutFile $tmp
        if ((Get-Sha256 $tmp) -ne $m.Dll) { Remove-Item $tmp; throw "$($m.Id): DLL sha256 mismatch, not installing." }
        $srcTmp = Join-Path $env:TEMP "$($m.Id).wh.cpp"
        Invoke-WebRequest -UseBasicParsing "$url/$($m.Id)/$($m.Version).wh.cpp" -OutFile $srcTmp
        if ((Get-Sha256 $srcTmp -NoCR) -ne $m.Src) { Remove-Item $srcTmp; throw "$($m.Id): source sha256 mismatch, not installing." }

        $dllName = '{0}_{1}_{2}.dll' -f $m.Id, $m.Version, (Get-Random -Minimum 100000 -Maximum 1000000)
        $dll = Join-Path $modsDir $dllName
        $src = Join-Path $srcDir "$($m.Id).wh.cpp"
        Move-Item $tmp $dll -Force
        Move-Item $srcTmp $src -Force
        # A move keeps TEMP's ACL (it granted Modify to a sandbox group): take the folder's (admins write, users
        # read), then check the hash again, now that nobody else can swap the file explorer.exe will load.
        icacls $dll /reset /q | Out-Null; icacls $src /reset /q | Out-Null
        if ((Get-Sha256 $dll) -ne $m.Dll) { Remove-Item $dll -Force; throw "$($m.Id): DLL changed after download, not installing." }
        Get-ChildItem $modsDir -Filter "$($m.Id)_*.dll" | Where-Object Name -ne $dllName | Remove-Item -Force -ErrorAction SilentlyContinue

        New-Item $key -Force | Out-Null
        foreach ($v in @(@('LibraryFileName', $dllName), @('Include', $m.Include), @('Exclude', ''), @('Architecture', 'x86-64'), @('Version', $m.Version))) {
            New-ItemProperty $key -Name $v[0] -Value $v[1] -PropertyType String -Force | Out-Null
        }
        New-ItemProperty $key -Name 'Disabled' -Value 0 -PropertyType DWord -Force | Out-Null
        "$($m.Id): installed $dllName"
    }

    # Settings: replaced as a whole, then SettingsChangeTime tells the running mod to reload them.
    Remove-Item "$key\Settings" -Recurse -Force -ErrorAction SilentlyContinue
    New-Item "$key\Settings" -Force | Out-Null
    foreach ($s in $m.Settings.GetEnumerator()) {
        $type = if ($s.Value -is [int] -or $s.Value -is [long]) { 'DWord' } else { 'String' }
        New-ItemProperty "$key\Settings" -Name $s.Key -Value $s.Value -PropertyType $type -Force | Out-Null
    }
    $now = [int]([DateTimeOffset]::UtcNow.ToUnixTimeSeconds() -band 0x7fffffff)
    New-ItemProperty $key -Name 'SettingsChangeTime' -Value $now -PropertyType DWord -Force | Out-Null
    "$($m.Id): $($m.Settings.Count) settings written"
}
