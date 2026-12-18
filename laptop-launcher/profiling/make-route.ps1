param([int]$StartSec = 300, [int]$Cycles = 9, [string]$Out = 'D:\vodka-profiles\bench-route.txt')
# Builds a LARP_INPUT_SCRIPT: the same on-foot route every run, starting $StartSec after vodka starts.
# One 60 s cycle: sprint 20 s, turn right while sprinting 8 s, sprint 20 s, stop and pan the camera 360 degrees 12 s.
$L = New-Object System.Collections.Generic.List[string]
$L.Add("# auto benchmark route: start $StartSec s after launch, $Cycles cycles of 60 s")
function Sprint([double]$from, [double]$to) {
  $L.Add(("{0:F1}s stick l 0 1" -f $from))
  for ($t = $from; $t -lt $to; $t += 0.35) { $L.Add(("{0:F2}s press A 120" -f $t)) }
}
for ($c = 0; $c -lt $Cycles; $c++) {
  $b = $StartSec + 60 * $c
  $L.Add("# cycle $($c + 1)")
  Sprint $b ($b + 20)
  $L.Add(("{0}s stick r 0.45 0" -f ($b + 20)))
  Sprint ($b + 20) ($b + 28)
  $L.Add(("{0}s stick r 0 0" -f ($b + 28)))
  Sprint ($b + 28) ($b + 48)
  $L.Add(("{0}s stick l 0 0" -f ($b + 48)))
  $L.Add(("{0}s stick r 0.6 0" -f ($b + 48)))
  $L.Add(("{0}s stick r 0 0" -f ($b + 60)))
}
$L.Add(("{0}s stick l 0 0" -f ($StartSec + 60 * $Cycles)))
[IO.File]::WriteAllLines($Out, $L, (New-Object Text.UTF8Encoding($false)))
"wrote $Out ($($L.Count) lines)"
