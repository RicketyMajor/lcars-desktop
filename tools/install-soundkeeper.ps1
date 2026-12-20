# Sound Keeper 1.3.6 (audit: context/sources/auditoria-soundkeeper.md) keeps the default audio output awake, so
# Bluetooth devices do not swallow the start of short sounds. Per user, no admin rights, idempotent.
# Usage: powershell -File tools\install-soundkeeper.ps1 [-Mode "sleepy"]   install or switch mode
#        powershell -File tools\install-soundkeeper.ps1 -Check             verify (exit 1 on a problem)
#        powershell -File tools\install-soundkeeper.ps1 -Remove            stop and delete
param([string]$Mode = 'sleepy', [switch]$Check, [switch]$Remove)
$ErrorActionPreference = 'Stop'
$dir = "$env:USERPROFILE\.cache\finalistas\soundkeeper"
$exe = Join-Path $dir 'SoundKeeper64.exe'
$lnk = Join-Path ([Environment]::GetFolderPath('Startup')) 'Sound Keeper.lnk'
$url = 'https://veg.by/files/winsoft/soundkeeper_v1.3.6.7z'
$sha7z = '50373FFD393E3EDC7658528392AF51F63D9B83108C8F8C6A462BE4DD8280CD7B'
$shaExe = '51D0E490EFDB009A08D3CC2EB40869CE138E01F76ADA866BDF0D8B45FEE806EC'

function Test-Exe {
    if (-not (Test-Path $exe)) { return $false }
    if ((Get-FileHash $exe -Algorithm SHA256).Hash -ne $shaExe) { return $false }
    $sig = Get-AuthenticodeSignature $exe
    $sig.Status -eq 'Valid' -and $sig.SignerCertificate.Subject -like 'CN=Evgenij Vrublevskij,*'
}
function Get-Running { Get-CimInstance Win32_Process -Filter "Name='SoundKeeper64.exe'" }

if ($Remove) {
    if (Test-Path $exe) { & $exe kill; Start-Sleep 1 }
    Remove-Item $lnk, $dir -Recurse -Force -ErrorAction SilentlyContinue
    'removed'; exit 0
}

if ($Check) {
    $ok = Test-Exe; 'exe hash+signature: ' + $ok
    $sc = if (Test-Path $lnk) { (New-Object -ComObject WScript.Shell).CreateShortcut($lnk) }
    $okLnk = [bool]($sc -and $sc.TargetPath -eq $exe); 'startup shortcut: ' + $okLnk + $(if ($sc) { " [$($sc.Arguments)]" })
    $run = Get-Running; 'running: ' + [bool]$run + $(if ($run) { " [$($run.CommandLine)]" })
    'audio engine (audiodg) up: ' + [bool](Get-Process audiodg -ErrorAction SilentlyContinue)
    if ($ok -and $okLnk -and $run) { exit 0 } else { exit 1 }
}

if (-not (Test-Exe)) {
    New-Item -ItemType Directory -Force $dir | Out-Null
    $arc = Join-Path $dir 'soundkeeper_v1.3.6.7z'
    Invoke-WebRequest -Uri $url -OutFile $arc -UseBasicParsing
    if ((Get-FileHash $arc -Algorithm SHA256).Hash -ne $sha7z) { Remove-Item $arc; throw 'archive sha256 mismatch' }
    & "$env:SystemRoot\System32\tar.exe" -xf $arc -C $dir SoundKeeper64.exe ReadMe.txt   # Windows' bsdtar reads 7z; Git's tar does not
    Remove-Item $arc
    if (-not (Test-Exe)) { Remove-Item $exe -ErrorAction SilentlyContinue; throw 'exe hash or signature mismatch' }
}
# Startup shortcut: quoted target (the exe reads its settings from its own path and command line), mode as arguments.
$sc = (New-Object -ComObject WScript.Shell).CreateShortcut($lnk)
$sc.TargetPath = $exe; $sc.Arguments = $Mode; $sc.WorkingDirectory = $dir; $sc.Save()
# A new instance replaces the running one; started outside this shell's process tree.
Invoke-CimMethod -ClassName Win32_Process -MethodName Create -Arguments @{ CommandLine = "`"$exe`" $Mode" } | Out-Null
Start-Sleep 2
"installed, mode: $Mode"
