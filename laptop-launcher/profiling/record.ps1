param([string]$Tag = 'test', [int]$Minutes = 7)
# Samples the running game every 2 s: window-title FPS, GPU, card memory, CPU, game-drive reads.
$out = "D:\vodka-profiles\$Tag.csv"
"time,fps,ms,draws,gpu,watts,mhz,tempC,vramMiB,cpu,hReadMBs,gameRAMGB" | Set-Content $out
$c = New-Object System.Diagnostics.PerformanceCounter("Processor","% Processor Time","_Total"); $c.NextValue() | Out-Null
$hd = $null
try { $hd = New-Object System.Diagnostics.PerformanceCounter("PhysicalDisk","Disk Read Bytes/sec","1 H:"); $hd.NextValue() | Out-Null } catch {}
$end = (Get-Date).AddMinutes($Minutes)
while ((Get-Date) -lt $end) {
  Start-Sleep -Seconds 2
  $p = Get-Process vodka,vodka-custom -ErrorAction SilentlyContinue | Select-Object -First 1; if (-not $p) { break }
  $t = $p.MainWindowTitle; $fps=''; $ms=''; $dr=''
  if ($t -match '([\d.]+) fps ([\d.]+) ms.* (\d+) draws') { $fps=$matches[1]; $ms=$matches[2]; $dr=$matches[3] }
  $g = (nvidia-smi --query-gpu=utilization.gpu,power.draw,clocks.gr,temperature.gpu,memory.used --format=csv,noheader,nounits 2>&1) -join '' -replace ' ',''
  $h = if ($hd) { $hd.NextValue()/1MB } else { 0 }
  "{0},{1},{2},{3},{4},{5:N0},{6:N0},{7:N1}" -f (Get-Date).ToString('HH:mm:ss'),$fps,$ms,$dr,$g,$c.NextValue(),$h,($p.WorkingSet64/1GB) | Add-Content $out
}
"recorded $Tag"
