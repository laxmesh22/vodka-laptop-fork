param(
  [string]$Tag = ('bench-' + (Get-Date -Format 'MMdd-HHmm')),
  [switch]$Custom,          # use vodka-custom.cmd (fork) instead of vodka-series-s.cmd
  [int]$StartSec = 300,     # seconds after launch when the route starts: load your save before this
  [int]$Minutes = 9,
  [string[]]$Set = @()      # extra LARP_ values, e.g. -Set 'LARP_UPSCALER_SCALE=0.58'
)
# One-command auto benchmark: restart the game with the scripted route, record, analyse.
$dir = 'C:\Users\laxme\AppData\Local\CNF-Larp-Community'
& D:\vodka-profiles\make-route.ps1 -StartSec $StartSec -Cycles $Minutes | Out-Null
Get-Process vodka, vodka-custom -EA SilentlyContinue | ForEach-Object { $_.CloseMainWindow() | Out-Null }
Start-Sleep 8
Get-Process vodka, vodka-custom -EA SilentlyContinue | Stop-Process -Force
Get-CimInstance Win32_Process -Filter "Name='cmd.exe'" | Where-Object { $_.CommandLine -match 'vodka-(series-s|profile|custom)' } | ForEach-Object { Stop-Process -Id $_.ProcessId -Force -EA SilentlyContinue }
Start-Sleep 2
Remove-Item Env:NoDefaultCurrentDirectoryInExePath -EA SilentlyContinue
$env:VODKA_CUSTOM = if ($Custom) { '1' } else { '0' }
$args2 = @($Tag, '"LARP_INPUT_SCRIPT=D:\vodka-profiles\bench-route.txt"') + ($Set | ForEach-Object { '"' + $_ + '"' })
Start-Process -FilePath "$dir\vodka-profile.cmd" -ArgumentList $args2
$launched = Get-Date
Start-Sleep 20
$p = Get-Process vodka, vodka-custom -EA SilentlyContinue | Select-Object -First 1
if (-not $p) { "game did not start"; return }
"started $($p.Name) pid $($p.Id) at $($launched.ToString('HH:mm:ss')); route starts at $($launched.AddSeconds($StartSec).ToString('HH:mm:ss'))"
$wait = ($p.StartTime.AddSeconds($StartSec) - (Get-Date)).TotalSeconds
if ($wait -gt 0) { Start-Sleep -Seconds ([int]$wait) }
& D:\vodka-profiles\record.ps1 -Tag $Tag -Minutes $Minutes
& D:\vodka-profiles\analyze.ps1 -Tags $Tag 2>&1 | Where-Object { $_ -notmatch '^warn:' }
