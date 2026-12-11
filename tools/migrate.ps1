# Migration from StartAllBack: uninstall it, install Windhawk 1.7.3 pinned, apply the audit conditions
# (context/sources/auditoria-windhawk.md). Back up StartAllBack first:
#   reg export HKCU\Software\StartIsBack backup\startallback.reg
# Run from an ELEVATED PowerShell:  powershell -ExecutionPolicy Bypass -File tools\migrate.ps1
# Log: backup\migrate.log (git-ignored).
$log = Join-Path $PSScriptRoot '..\backup\migrate.log'
Start-Transcript -Path $log -Force | Out-Null
try {
    '== 1. Uninstall StartAllBack'
    $sab = 'C:\Program Files\StartAllBack\StartAllBackCfg.exe'
    if (Test-Path $sab) { Start-Process $sab -ArgumentList '/uninstall', '/silent' -Wait; 'done' } else { 'not installed' }

    '== 2. Install Windhawk 1.7.3 (pinned)'
    winget install --id RamenSoftware.Windhawk --exact --version 1.7.3 --source winget --accept-package-agreements --accept-source-agreements
    winget pin add --id RamenSoftware.Windhawk --exact --blocking

    '== 3. No update check (task + value), compile mods locally'
    schtasks /change /tn WindhawkUpdateTask /disable
    reg add 'HKLM\SOFTWARE\Windhawk\Settings' /v DisableUpdateCheck /t REG_DWORD /d 1 /f
    reg add 'HKLM\SOFTWARE\Windhawk\Settings' /v AlwaysCompileModsLocally /t REG_DWORD /d 1 /f
    schtasks /query /tn WindhawkUpdateTask /fo list | Select-String 'Status'
}
finally { Stop-Transcript | Out-Null }
