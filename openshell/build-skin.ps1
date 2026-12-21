# Builds openshell\LCARS.skin7, the resource-only DLL Open-Shell loads as a skin, from openshell\skin\
# (skin.txt + PNGs from tools\make_menu_art.py) with windres + gcc (Strawberry Perl ships both).
# Usage: powershell -ExecutionPolicy Bypass -File openshell\build-skin.ps1 [-Deploy]
#   -Deploy copies it over the installed skin; tools\install-openshell.ps1 makes that one file writable by you,
#   so no admin is needed. The menu reloads a changed skin the next time it opens.
param([switch]$Deploy)
$ErrorActionPreference = 'Stop'
$src = Join-Path $PSScriptRoot 'skin'
$out = Join-Path $PSScriptRoot 'LCARS.skin7'
$obj = Join-Path $env:TEMP 'lcars-skin.o'
Push-Location $src   # windres resolves the file names in skin.rc from here
try {
    & windres -i skin.rc -o $obj -O coff; if ($LASTEXITCODE) { throw 'windres failed' }
    & gcc -shared -nostdlib -s '-Wl,--entry=0,--no-insert-timestamp' -o $out $obj  # same input, same bytes; if ($LASTEXITCODE) { throw 'gcc failed' }
}
finally { Pop-Location; Remove-Item $obj -ErrorAction SilentlyContinue }

# Check: load it as data, the way Open-Shell does (SkinManager.cpp:3137), and find every resource.
Add-Type -Namespace Lcars -Name Res -MemberDefinition @'
[DllImport("kernel32.dll", CharSet=CharSet.Unicode, SetLastError=true)] public static extern IntPtr LoadLibraryEx(string f, IntPtr h, uint flags);
[DllImport("kernel32.dll", CharSet=CharSet.Unicode)] public static extern IntPtr FindResource(IntPtr m, IntPtr name, string type);
[DllImport("kernel32.dll")] public static extern bool FreeLibrary(IntPtr m);
'@
$h = [Lcars.Res]::LoadLibraryEx($out, [IntPtr]::Zero, 0x22)  # LOAD_LIBRARY_AS_DATAFILE | AS_IMAGE_RESOURCE
if ($h -eq [IntPtr]::Zero) { throw "cannot load $out" }
$missing = @()
if ([Lcars.Res]::FindResource($h, [IntPtr]1, 'SKIN') -eq [IntPtr]::Zero) { $missing += 'SKIN 1' }
foreach ($i in 1..9) { if ([Lcars.Res]::FindResource($h, [IntPtr]$i, 'IMAGE') -eq [IntPtr]::Zero) { $missing += "IMAGE $i" } }
[Lcars.Res]::FreeLibrary($h) | Out-Null
if ($missing) { throw "missing resources: $($missing -join ', ')" }
"built $out ($((Get-Item $out).Length) bytes)"

if ($Deploy) {
    $dst = Join-Path $env:ProgramFiles 'Open-Shell\Skins\LCARS.skin7'
    Copy-Item $out $dst -Force
    "deployed to $dst"
}
