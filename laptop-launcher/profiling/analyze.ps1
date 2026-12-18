param([string[]]$Tags)
# Report per test tag from D:\vodka-profiles\<tag>.csv (sampler) and <tag>.log (vodka log with LARP_HITCH_MS=40).
foreach ($Tag in $Tags) {
  $csv = "D:\vodka-profiles\$Tag.csv"; $logf = "D:\vodka-profiles\$Tag.log"
  "================ $Tag ================"
  if (Test-Path $csv) {
    $w = Import-Csv $csv | Where-Object { $_.fps -ne '' -and [int]$_.draws -gt 1000 }
    if ($w) {
      $f = $w | ForEach-Object { [double]$_.fps }
      "In-world samples {0} | FPS avg {1:N1}, min {2} | below 29: {3:P0}, below 27: {4:P0}, below 25: {5:P0}" -f $w.Count, ($f|Measure -Av).Average, ($f|Measure -Min).Minimum, (($f|?{$_ -lt 29}).Count/$w.Count), (($f|?{$_ -lt 27}).Count/$w.Count), (($f|?{$_ -lt 25}).Count/$w.Count)
      "Draws avg {0:N0} max {1} | GPU avg {2:N0}% max {3} | clock avg {4:N0} MHz | temp max {5} C | CPU avg {6:N0}% | game-drive avg {7:N0} MB/s max {8}" -f ($w|%{[int]$_.draws}|Measure -Av).Average, ($w|%{[int]$_.draws}|Measure -Max).Maximum, ($w|%{[int]$_.gpu}|Measure -Av).Average, ($w|%{[int]$_.gpu}|Measure -Max).Maximum, ($w|%{[int]$_.mhz}|Measure -Av).Average, ($w|%{[double]$_.tempC}|Measure -Max).Maximum, ($w|%{[int]$_.cpu}|Measure -Av).Average, ($w|%{[int]$_.hReadMBs}|Measure -Av).Average, ($w|%{[int]$_.hReadMBs}|Measure -Max).Maximum
      "Whole-card VRAM (all apps) max {0} MiB" -f ($w|%{[int]$_.vramMiB}|Measure -Max).Maximum
    } else { "no in-world samples" }
  }
  if (Test-Path $logf) {
    $l = Get-Content $logf
    $hz = foreach ($x in ($l | Select-String 'hitch: frame interval')) { if ($x.Line -match 'dt_ms=([\d.]+).*?prep_ms=([\d.]+).*?gpu_wait_ms=([\d.]+).*?pso_wait_ms=([\d.]+).*?draws=(\d+)' -and [int]$matches[5] -gt 1000) { [pscustomobject]@{dt=[double]$matches[1]; prep=[double]$matches[2]; gw=[double]$matches[3]; pso=[double]$matches[4]} } }
    "Slow frames in world: >40 ms {0} | >60 ms {1} | >100 ms {2} | worst {3} ms | avg prep {4:N1} ms | GPU-wait frames {5} | shader-wait frames {6}" -f @($hz).Count, @($hz|?{$_.dt -gt 60}).Count, @($hz|?{$_.dt -gt 100}).Count, ($hz|Measure dt -Max).Maximum, ($hz|Measure prep -Av).Average, @($hz|?{$_.gw -gt 1}).Count, @($hz|?{$_.pso -gt 1}).Count
    $cm = foreach ($x in ($l | Select-String 'card memory summary')) { $h=@{}; foreach ($m in [regex]::Matches($x.Line,'(\w+)=(\d+)')) { $h[$m.Groups[1].Value]=[double]$m.Groups[2].Value }; [pscustomobject]$h }
    $cmw = $cm | Where-Object { $_.card_mb -gt 3000 }
    if ($cmw) {
      "GAME VRAM: max used {0} MB of budget {1} MB (target {2}) | over-target samples {3} | at-budget samples {4} | smallest headroom {5} MB | refused loads {6} | dropped {7}" -f ($cmw|Measure card_mb -Max).Maximum, ($cmw|Measure budget_mb -Min).Minimum, ($cmw|Measure target_mb -Min).Minimum, ($cmw|Measure over_target_samples -Sum).Sum, ($cmw|Measure at_budget_samples -Sum).Sum, ($cmw|Measure min_headroom_mb -Min).Minimum, ($cmw|Measure window_refused -Sum).Sum, ($cmw|Measure dropped -Sum).Sum
      $verdict = if (($cmw|Measure over_target_samples -Sum).Sum -gt 0 -or ($cmw|Measure min_headroom_mb -Min).Minimum -lt 250) { 'VRAM: TOO TIGHT (over target or <250 MB headroom)' } elseif (($cmw|Measure min_headroom_mb -Min).Minimum -lt 600) { 'VRAM: OK but little headroom' } else { 'VRAM: SAFE, room for more quality' }
      $verdict
    } else { "no in-world card memory summaries" }
    ($l | Select-String ' WARN ' | Where-Object { $_.Line -notmatch 'hitch:|settings.ini|outside the host policy' } | ForEach-Object { ($_.Line -replace '^\S+\s+WARN\s+','') -replace '\s+',' ' } | Select-Object -Unique -First 6) | ForEach-Object { "warn: " + $_.Substring(0,[math]::Min(200,$_.Length)) }
  }
}
