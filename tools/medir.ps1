# Measures the shell layer: working set now and average CPU over a window.
# Usage: powershell -File tools\medir.ps1 [-Seconds 60]
# explorer is listed apart: Windhawk mods and StartAllBack run inside it.
param([int]$Seconds = 60)
$names = 'Rainmeter', 'windhawk', 'StartMenu', 'wallpaper32', 'wallpaper64', 'webwallpaper32', 'wallpaperservice32', 'ui32'
function Get-Layer { Get-Process -Name ($names + 'explorer') -ErrorAction SilentlyContinue }
$t0 = @{}; Get-Layer | ForEach-Object { $t0[$_.Id] = $_.CPU }
Start-Sleep -Seconds $Seconds
$procs = Get-Layer
$cores = [Environment]::ProcessorCount
$rows = $procs | Group-Object Name | ForEach-Object {
    $cpu = ($_.Group | ForEach-Object { $_.CPU - [double]$t0[$_.Id] } | Measure-Object -Sum).Sum
    [pscustomobject]@{
        Name = $_.Name
        MB   = [math]::Round(($_.Group | Measure-Object WorkingSet64 -Sum).Sum / 1MB, 1)
        CPU  = [math]::Round($cpu / $Seconds / $cores * 100, 2)
    }
}
$rows | Sort-Object Name | Format-Table -AutoSize | Out-String | Write-Output
$layer = $rows | Where-Object Name -ne 'explorer'
'LAYER (without explorer): {0:N1} MB, {1:N2} % CPU over {2} s' -f [double]($layer | Measure-Object MB -Sum).Sum, [double]($layer | Measure-Object CPU -Sum).Sum, $Seconds
