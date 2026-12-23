# Open-Shell 4.4.198 (Start menu only) + the LCARS skin + the Windhawk mods, in ONE elevated run.
# Audit: context/sources/auditoria-openshell.md (verdict: conditional; this script applies its conditions).
# Usage (one UAC prompt; the exit code says if it worked, details in backup\install-openshell.log):
#   (Start-Process powershell -Verb RunAs -Wait -PassThru -ArgumentList '-ExecutionPolicy Bypass -File <repo>\tools\install-openshell.ps1').ExitCode
#   powershell -File tools\install-openshell.ps1 -Check    verify, no admin (exit 1 on a problem)
#   elevated:  ... install-openshell.ps1 -Remove            uninstall Open-Shell (the Windhawk mods stay: install-mods.ps1 -Remove)
# Afterwards, as the user: if Explorer is gone (Open-Shell #2070), start explorer.exe; then run install.ps1, which
# imports openshell\settings.xml and starts the menu.
param([switch]$Check, [switch]$Remove)
$ErrorActionPreference = 'Stop'
$repo = Split-Path $PSScriptRoot
$id = 'Open-Shell.Open-Shell-Menu'
$version = '4.4.198'
$dir = Join-Path $env:ProgramFiles 'Open-Shell'
$skin = Join-Path $repo 'openshell\LCARS.skin7'
$skinDst = Join-Path $dir 'Skins\LCARS.skin7'
$backup = Join-Path $repo 'backup'

# winget pin list ignores --id/--exact (it lists every pin), so match the id in its text. No stderr redirection:
# with ErrorActionPreference=Stop, PowerShell 5.1 turns a redirected stderr line into a terminating error.
function Test-Pinned { (winget pin list | Out-String) -match [regex]::Escape($id) }
function Test-Explorer { if (-not (Get-Process explorer -ErrorAction SilentlyContinue)) { 'WARNING: explorer.exe is not running: start it as the user (Open-Shell #2070)' } }

if ($Check) {
    $exe = Test-Path (Join-Path $dir 'StartMenu.exe'); 'installed: ' + $exe
    $upd = (Get-ItemProperty 'HKLM:\SOFTWARE\OpenShell\OpenShell' -Name Update -ErrorAction SilentlyContinue).Update
    'update check off (HKLM Update=0): ' + ($upd -eq 0)
    $same = (Test-Path $skinDst) -and (Get-FileHash $skinDst).Hash -eq (Get-FileHash $skin).Hash; 'skin current: ' + $same
    $pin = Test-Pinned; 'winget pin: ' + $pin
    $run = [bool](Get-Process StartMenu -ErrorAction SilentlyContinue); 'running: ' + $run
    if ($exe -and $upd -eq 0 -and $same -and $pin -and $run) { exit 0 } else { exit 1 }
}

# By well-known role, not by name: the group is "Administradores" on a Spanish Windows.
$admin = ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
if (-not $admin) { 'Run this elevated (see the usage at the top).'; exit 2 }
New-Item -ItemType Directory -Force $backup | Out-Null
Start-Transcript (Join-Path $backup 'install-openshell.log') -Append | Out-Null
$code = 0
try {
    $quiet = '--silent', '--disable-interactivity', '--accept-source-agreements'   # /quiet, not winget's default /passive
    if ($Remove) {
        winget uninstall --id $id --exact @quiet
        if ($LASTEXITCODE) { throw "winget uninstall failed ($LASTEXITCODE)" }
        if (Test-Pinned) { winget pin remove --id $id --exact }
        Remove-Item $skinDst -Force -ErrorAction SilentlyContinue   # not tracked by the MSI
        & { $ErrorActionPreference = 'Continue'; reg delete 'HKLM\SOFTWARE\OpenShell\OpenShell' /v Update /f /reg:64 2>&1 | Out-Null }
        Test-Explorer
        'open-shell: removed'
        return
    }

    if (-not (Test-Path (Join-Path $dir 'StartMenu.exe'))) {
        # NOSTART=1: the setup would start StartMenu.exe elevated; install.ps1 starts it as the user instead.
        winget install --id $id --exact --version $version --source winget --scope machine @quiet `
            --custom 'ADDLOCAL=StartMenu NOSTART=1' --accept-package-agreements --log (Join-Path $backup 'openshell-winget.log')
        $wingetCode = $LASTEXITCODE
        # A non-zero code can still mean "installed" (e.g. 3010, reboot required): judge by the files, and go on to
        # lock the update check either way.
        if (-not (Test-Path (Join-Path $dir 'StartMenu.exe'))) { throw "winget install failed ($wingetCode)" }
        if ($wingetCode) { "note: winget returned $wingetCode but Open-Shell is installed" }
    }
    # Audit condition 1: no weekly version check (HKLM wins over HKCU and locks the setting).
    reg add 'HKLM\SOFTWARE\OpenShell\OpenShell' /v Update /t REG_DWORD /d 0 /f /reg:64 | Out-Null
    if ($LASTEXITCODE) { throw "reg add Update=0 failed ($LASTEXITCODE)" }
    # Audit condition 4: pin the version.
    if (-not (Test-Pinned)) {
        winget pin add --id $id --exact --blocking
        if (-not (Test-Pinned)) { throw 'winget pin add failed' }
    }
    # The skin: Open-Shell only reads Program Files\Open-Shell\Skins. This one file is made writable by the installing
    # user so openshell\build-skin.ps1 -Deploy can update it without admin (Open-Shell loads it as data only).
    Copy-Item $skin $skinDst -Force
    $me = [Security.Principal.WindowsIdentity]::GetCurrent().Name
    icacls $skinDst /grant "${me}:(M)" /q | Out-Null
    if ($LASTEXITCODE) { throw "icacls on the skin failed ($LASTEXITCODE)" }

    # Label of the Windows 7 shutdown button: Menu.Shutdown in the [en-US] section (settings.xml sets Language=en-US;
    # MenuContainer.cpp:1389). Keeps the file's encoding and line endings; written aside, then swapped in.
    $l10n = Join-Path $dir 'StartMenuL10N.ini'
    $orig = Join-Path $backup 'StartMenuL10N.ini.orig'
    if (-not (Test-Path $orig)) { Copy-Item $l10n $orig }
    $bytes = [IO.File]::ReadAllBytes($l10n)
    $bom = $bytes.Length -ge 3 -and $bytes[0] -eq 0xEF -and $bytes[1] -eq 0xBB -and $bytes[2] -eq 0xBF
    $text = [Text.Encoding]::UTF8.GetString($bytes, $(if ($bom) { 3 } else { 0 }), $bytes.Length - $(if ($bom) { 3 } else { 0 }))
    # The key inside [en-US] only: lines up to the next section header.
    $rx = [regex]'(?m)(^\[en-US\][^\n]*\n(?:(?!\[)[^\n]*\n)*?Menu\.Shutdown[ \t]*=)[^\r\n]*'
    if (-not $rx.IsMatch($text)) { throw 'Menu.Shutdown not found in the [en-US] section of StartMenuL10N.ini' }
    $new = $rx.Replace($text, '$1 POWER DOWN', 1)
    if ($new -ne $text) {
        $tmp = "$l10n.lcars-tmp"
        [IO.File]::WriteAllText($tmp, $new, (New-Object Text.UTF8Encoding $bom))
        [IO.File]::Replace($tmp, $l10n, [NullString]::Value)
    }
    if (-not ([IO.File]::ReadAllText($l10n) -match '(?m)^Menu\.Shutdown = POWER DOWN')) { throw 'POWER DOWN label not written' }
    'shutdown label: POWER DOWN'

    # The Windhawk mods (Start label, Aero Peek) need admin too: same prompt.
    & (Join-Path $repo 'windhawk\install-mods.ps1')
    Test-Explorer
    'open-shell: done'
}
catch {
    # Write the error inside the transcript: finally stops it before the host would print it.
    'FAILED: ' + ($_ | Out-String)
    $code = 1
}
finally { Stop-Transcript | Out-Null }
exit $code
