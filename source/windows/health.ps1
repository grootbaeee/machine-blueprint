# ===================== HEALTH: ONLY WHAT ANY USER MAY READ, NEVER WITH ADMIN RIGHTS =====================
function MpHl($what, $result, $state) { (@('health', $what, $result, $state) | ForEach-Object { ([string]$_) -replace '[\t\r\n]+', ' ' }) -join "`t" }
function Get-MpHealth {
  $n = 0
  try {
    foreach ($d in @(Get-PhysicalDisk -ErrorAction Stop)) {
      if (-not $d) { continue }; $s = [string]$d.HealthStatus; $m = ([string]$d.FriendlyName).Trim(); if (-not $m) { $m = 'without a name' }
      if ($s -in 'Healthy', '0') { MpHl "Drive $m" 'Windows says it is fine' 'ok'; $n++ }
      elseif ($s -in 'Warning', 'Unhealthy', '1', '2') { MpHl "Drive $m" "Windows reports a problem: $s" 'look'; $n++ }
    }
  } catch { }
  if (-not $n) { MpHl 'Drive health' 'Windows does not tell it without admin rights' 'unknown' }
  $boot = $null; try { $boot = (Get-CimInstance Win32_OperatingSystem -OperationTimeoutSec 10 -ErrorAction Stop).LastBootUpTime } catch { }
  if ($boot) {
    $bad = 0; $read = $false
    foreach ($q in @(@('Microsoft-Windows-WHEA-Logger', @(), 'Hardware faults in the system log'), @('disk', @(7, 11, 51, 153), 'Drive errors in the system log'), @('stornvme', @(11, 129), 'NVMe errors in the system log'), @('nvlddmkm', @(13, 14, 153), 'Graphics card faults in the system log'))) {
      $f = @{ LogName = 'System'; ProviderName = $q[0]; StartTime = $boot; Level = @(1, 2, 3) }; if ($q[1].Count) { $f['Id'] = $q[1] }
      try { $c = @(Get-WinEvent -FilterHashtable $f -MaxEvents 1000 -ErrorAction Stop).Count; $read = $true; if ($c) { $bad++; MpHl $q[2] $(if ($c -ge 1000) { '1000 or more' } else { "$c" }) 'look' } }
      catch { if ($_.FullyQualifiedErrorId -like 'NoMatchingEventsFound*') { $read = $true } }   # other errors: this program never wrote to the log, or it cannot be read
    }
    if (-not $read) { MpHl 'Faults in the system log' 'the log cannot be read by this user' 'unknown' } elseif (-not $bad) { MpHl 'Faults in the system log' 'none since the last start' 'ok' }
  } else { MpHl 'Faults in the system log' 'the time of the last start is not known' 'unknown' }
  $smi = $null; try { $smi = (Get-Command nvidia-smi.exe -CommandType Application -ErrorAction Stop | Select-Object -First 1).Source } catch { }
  if (-not $smi) { foreach ($r in @($env:ProgramW6432, $env:ProgramFiles)) { if ($r -and -not $smi) { $c = Join-Path $r 'NVIDIA Corporation\NVSMI\nvidia-smi.exe'; if (Test-Path -LiteralPath $c -PathType Leaf) { $smi = $c } } } }   # place of older drivers
  if ($smi) {
    if ($script:WinClock) { $script:WinClock.Restart() }   # own time budget, also after a slow scan
    $ask = { param($q) $t = WinRun $smi "--query-gpu=$q --format=csv,noheader"; if ($t) { @(($t.Trim() -split "`r?`n") | ForEach-Object { $_.Trim() }) } else { @() } }
    $names = @(& $ask 'name'); $temp = @(& $ask 'temperature.gpu'); $why = @(& $ask 'clocks_event_reasons.active'); if (-not ($why -match '^0x')) { $why = @(& $ask 'clocks_throttle_reasons.active') }
    for ($i = 0; $i -lt $names.Count; $i++) {
      $x = @(); $l = 'ok'
      if ($i -lt $temp.Count -and $temp[$i] -match '^\d+$') { $x += "$($temp[$i]) C"; if ([int]$temp[$i] -ge 85) { $l = 'look' } }
      if ($i -lt $why.Count -and $why[$i] -match '^0x([0-9a-fA-F]+)$') { if ([Convert]::ToInt64($Matches[1], 16) -band 0xE8) { $x += 'slowed down by heat or power protection'; $l = 'look' } else { $x += 'not slowed down by heat' } }
      if ($x.Count) { MpHl ("GPU $i, " + ($names[$i] -replace '^NVIDIA ', '')) ($x -join ', ') $l }
    }
  }
}
