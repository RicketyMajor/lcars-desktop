# Measures the shell layer: private memory and working set now, and average CPU over a window.
# The budget is on private memory (what the process holds for itself, stable); the working set also counts
# Windows DLL pages shared with other processes and drifts with what was touched lately (40-86 MB in one day).
# Usage: powershell -File tools\medir.ps1 [-Seconds 60]
# explorer is listed apart: Windhawk mods and StartAllBack run inside it.
param([int]$Seconds = 60)
$names = 'SoundKeeper64', 'Rainmeter', 'windhawk', 'StartMenu', 'wallpaper32', 'wallpaper64', 'webwallpaper32', 'wallpaperservice32', 'ui32'
function Get-Layer { Get-Process -Name ($names + 'explorer') -ErrorAction SilentlyContinue }
$t0 = @{}; Get-Layer | ForEach-Object { $t0[$_.Id] = $_.CPU }
Start-Sleep -Seconds $Seconds
$procs = Get-Layer
$cores = [Environment]::ProcessorCount
$rows = $procs | Group-Object Name | ForEach-Object {
    $cpu = ($_.Group | ForEach-Object { $_.CPU - [double]$t0[$_.Id] } | Measure-Object -Sum).Sum
    [pscustomobject]@{
        Name = $_.Name
        Priv = [math]::Round(($_.Group | Measure-Object PrivateMemorySize64 -Sum).Sum / 1MB, 1)
        WS   = [math]::Round(($_.Group | Measure-Object WorkingSet64 -Sum).Sum / 1MB, 1)
        CPU  = [math]::Round($cpu / $Seconds / $cores * 100, 2)
    }
}
$rows | Sort-Object Name | Format-Table -AutoSize | Out-String | Write-Output
$layer = $rows | Where-Object Name -ne 'explorer'
$sum = { param($p) [double]($layer | Measure-Object $p -Sum).Sum }
'LAYER (without explorer): {0:N1} MB private (budget 40), {1:N1} MB working set, {2:N2} % CPU (budget 1) over {3} s' -f (& $sum Priv), (& $sum WS), (& $sum CPU), $Seconds
