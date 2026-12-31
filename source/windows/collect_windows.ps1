# ===================== WINDOWS =====================
# Reads WMI, the registry and a few standard tools. Works in Windows PowerShell 5.1 and PowerShell 7; no admin rights needed.
# Get-MachineFacts returns the facts, one per line, fields separated by TAB. Nothing runs when this file is loaded.

function WinNum($v, $digits = 0) {   # a number with a dot, whatever the Windows language is
  if ($null -eq $v -or "$v" -eq '') { return '' }
  return ([math]::Round([double]$v, $digits, [MidpointRounding]::AwayFromZero)).ToString('0.####', [Globalization.CultureInfo]::InvariantCulture)
}
function WinAdd {   # adds one fact line
  $f = foreach ($a in $args) { ("$a" -replace '[\t\r\n]+', ' ').Trim() }
  $script:WinOut.Add(($f -join "`t"))
}
function WinLetter([int]$n) { $s = ''; while ($n -gt 0) { $n--; $s = [string][char](65 + $n % 26) + $s; $n = [math]::Floor($n / 26) }; return $s }
function WinReal($s) { $t = "$s".Trim(); return -not ($t -eq '' -or $t -match '^(to be filled|default string|system manufacturer|system product name|system version|system sku|sku$|not applicable|not specified|none$|n/a$|oem$|invalid|unknown|type1|0123456789|x+$|0+$)' -or $t -match 'o\.e\.m\.') }
function WinClean($s) { return ("$s" -replace '\((R|TM|C)\)', '' -replace ' @ .*', '' -replace '\bCPU\b', '' -replace '\d+(st|nd|rd|th) Gen ', '' -replace ' (with|w/) Radeon.*', '' -replace ' \d+-Core Processor.*', '' -replace ' Processor\s*$', '' -replace '\s+', ' ').Trim() }
function WinLane($gen) { switch ("$gen") { '1' { 0.25 } '2' { 0.5 } '3' { 0.985 } '4' { 1.969 } '5' { 3.938 } '6' { 7.56 } default { 0 } } }
function WinMin($a, $b) { if (-not $a) { return $b }; if (-not $b) { return $a }; return [math]::Min([int]$a, [int]$b) }

function WinCim($class, $filter) {   # all objects of a WMI class, or nothing
  try { if ($filter) { return @(Get-CimInstance -ClassName $class -Filter $filter -OperationTimeoutSec 10 -ErrorAction Stop) } else { return @(Get-CimInstance -ClassName $class -OperationTimeoutSec 10 -ErrorAction Stop) } } catch { return @() }
}
function WinReg($path) { try { return Get-ItemProperty -Path $path -ErrorAction SilentlyContinue } catch { return $null } }

function WinStop($p) {   # ends a program that does not answer, with everything it started
  try { if ($PSVersionTable.PSVersion.Major -ge 7) { $p.Kill($true) } else { & "$env:SystemRoot\System32\taskkill.exe" /T /F /PID $p.Id 2>&1 | Out-Null } } catch { }
  try { if (-not $p.WaitForExit(1000)) { $p.Kill() } } catch { }
}

function WinRun($file, $arguments, $ms = 5000) {   # runs a program and returns its text; gives up after $ms
  if ($script:WinClock.Elapsed.TotalSeconds -gt 25) { $script:WinNoAnswer = $true; return '' }
  $p = $null
  try {
    $i = New-Object System.Diagnostics.ProcessStartInfo
    if ($file -match '\.(cmd|bat)$') { $i.FileName = "$env:SystemRoot\System32\cmd.exe"; $i.Arguments = '/d /c ""' + $file + '" ' + $arguments + '"' } else { $i.FileName = $file; $i.Arguments = $arguments }
    $i.UseShellExecute = $false; $i.CreateNoWindow = $true; $i.RedirectStandardOutput = $true; $i.RedirectStandardError = $true; $i.RedirectStandardInput = $true
    $p = [System.Diagnostics.Process]::Start($i); $p.StandardInput.Close()
    $a = $p.StandardOutput.ReadToEndAsync(); $b = $p.StandardError.ReadToEndAsync()
    if (-not $p.WaitForExit($ms)) { $script:WinNoAnswer = $true; WinStop $p; return '' }
    $t = ''; if ($a.Wait(1000)) { $t = $a.Result }; if ($b.Wait(1000) -and $b.Result) { if ($t) { $t = $t + "`n" + $b.Result } else { $t = $b.Result } }
    return $t
  } catch { return '' } finally { if ($p) { $p.Dispose() } }
}
function WinFind($name, $noStore) {   # full path of a program on the PATH; noStore: skip the folder where Windows keeps its python.exe that only opens the Store
  try { $c = @(Get-Command -Name $name -CommandType Application -ErrorAction SilentlyContinue | Where-Object { $_.Source -match '\.(exe|cmd|bat)$' -and -not ($noStore -and $_.Source -match '\\WindowsApps\\') }); if ($c.Count) { return $c[0].Source } } catch { }
  return ''
}
function WinVersion($file, $arguments) { $t = WinRun $file $arguments; if ($t -match '\d+\.\d+[0-9A-Za-z.+-]*') { return $Matches[0].TrimEnd('.') }; return '' }

function WinProps($id) {   # link, place in the tree and driver of one device; every device is asked once
  if ($script:WinPropCache.ContainsKey($id)) { return $script:WinPropCache[$id] }
  $h = @{}; $script:WinPropCache[$id] = $h
  if ($script:WinPropClock.Elapsed.TotalSeconds -gt 11) { $script:WinLate = $true; return $h }
  $keys = [string[]]@('DEVPKEY_Device_Parent', 'DEVPKEY_Device_Children', 'DEVPKEY_Device_BusNumber', 'DEVPKEY_Device_Address', 'DEVPKEY_Device_Numa_Node', 'DEVPKEY_Device_Driver', 'DEVPKEY_PciDevice_CurrentLinkSpeed', 'DEVPKEY_PciDevice_CurrentLinkWidth', 'DEVPKEY_PciDevice_MaxLinkSpeed', 'DEVPKEY_PciDevice_MaxLinkWidth')
  $script:WinPropClock.Start(); $list = @(); $slow = $false; $w = [System.Diagnostics.Stopwatch]::StartNew()
  try {
    if ($script:WinPnp.ContainsKey($id)) { $list = @((Invoke-CimMethod -InputObject $script:WinPnp[$id] -MethodName GetDeviceProperties -Arguments @{ devicePropertyKeys = $keys } -OperationTimeoutSec 4 -ErrorAction Stop).deviceProperties) }
  } catch { $list = @(); $slow = $_.Exception -is [TimeoutException] -or "$($_.FullyQualifiedErrorId)" -match '0x0*40004' -or $w.Elapsed.TotalSeconds -gt 3.5 }
  if ($slow) { $script:WinLate = $true } elseif (-not $list.Count -and -not $script:WinLate) {   # after a timeout never ask again: the next command has no time limit
    try { $list = @(Get-PnpDeviceProperty -InstanceId $id -KeyName $keys -ErrorAction Stop) } catch { $list = @() } }
  $script:WinPropClock.Stop()
  foreach ($x in $list) { if ($x -and $null -ne $x.Data) { $h[($x.KeyName -replace '^DEVPKEY_(Device|PciDevice)_', '')] = $x.Data } }
  return $h
}

function WinPciRead {   # one object per interesting PCI device, with its way to the processor
  $all = @(); $isa = @{}
  foreach ($id in @($script:WinPnp.Keys)) {
    if ($id -notmatch '^PCI\\VEN_([0-9A-F]{4})&DEV_([0-9A-F]{4})') { continue }
    $ve = $Matches[1].ToLower(); $de = $Matches[2].ToLower(); $cl = ''
    foreach ($c in @($script:WinPnp[$id].CompatibleID)) { if ("$c" -match '^PCI\\CC_([0-9A-F]{4,6})') { $cl = $Matches[1]; break } }
    $kind = switch -Regex ($cl) { '^03' { 'gpu' } '^0108' { 'nvme' } '^010[14 67]' { 'storage' } '^0C03' { 'usb' } '^02' { 'net' } '^12' { 'accel' } '^0604' { 'bridge' } '^(0400|0480|0B40)' { 'card' } '^0601' { 'isa' } '^0600' { 'host' } default { '' } }
    if ($kind) { $all += New-Object PSObject -Property @{ id = $id; ve = $ve; de = $de; kind = $kind; class = $cl; name = "$($script:WinPnp[$id].Name)"; bus = -1; dev = -1; fn = -1; addr = ''; chain = @(); parent = ''; via = 'cpu'; integ = $false; cpu = 1; lnow = ''; lmax = ''; gnow = ''; gmax = ''; wired = ''; wgen = ''; sw = ''; label = ''; drv = ''; use = 0 } }
  }
  $byId = @{}; foreach ($d in $all) { $byId[$d.id] = $d }
  # the important devices first, in case Windows answers slowly
  $order = 'isa', 'gpu', 'nvme', 'accel', 'card', 'storage', 'net', 'usb', 'bridge'
  foreach ($k in $order) { foreach ($d in $all) { if ($d.kind -ne $k) { continue }
      $id = $d.id; $chain = @()
      while ($id -like 'PCI\*' -and $chain.Count -lt 12) {
        $chain = @($id) + $chain; $h = WinProps $id
        if ($byId.ContainsKey($id)) { $y = $byId[$id]
          if ($y.bus -lt 0 -and $null -ne $h['BusNumber'] -and $null -ne $h['Address']) { $y.bus = [int64]$h['BusNumber']; $y.dev = [int64]$h['Address'] -shr 16; $y.fn = [int64]$h['Address'] -band 0xffff
            $y.addr = '{0:x2}:{1:x2}.{2:x}' -f ($y.bus -band 255), $y.dev, $y.fn; if ($y.bus -gt 255) { $y.addr = ('{0:x4}:' -f ($y.bus -shr 8)) + $y.addr } } }
        $id = "$($h['Parent'])"
      }
      $d.chain = $chain; if ($chain.Count -gt 1) { $d.parent = $chain[$chain.Count - 2] }
      if ($k -eq 'isa' -and $d.bus -ge 0) { $isa[[string]$d.bus] = 1 }
  } }
  $hasChild = @{}; foreach ($id in @($script:WinPropCache.Keys)) { $x = "$($script:WinPropCache[$id]['Parent'])"; if ($x) { $hasChild[$x] = 1 }; if ($script:WinPropCache[$id]['Children']) { $hasChild[$id] = 1 } }   # Children also counts card readers, sound and other parts not listed here
  $top = -1; foreach ($d in $all) { $n = (WinCached $d.id)['Numa_Node']; if ($null -ne $n -and [int64]$n -ge 0 -and [int64]$n -lt 64) { $top = [math]::Max($top, [int64]$n) } }
  $nodes = [math]::Max($top + 1, $script:WinCpus)
  $res = @()
  foreach ($d in $all) {
    if ($d.kind -eq 'isa' -or $d.kind -eq 'host' -or $d.chain.Count -eq 0) { continue }
    $n = $d.chain.Count; $h = WinCached $d.id; $base = 1
    $r = $byId[$d.chain[0]]; $rve = ''; $rdev = -1; $rbus = -1; if ($r) { $rve = $r.ve; $rdev = $r.dev; $rbus = $r.bus }
    $s2 = $null; if ($n -ge 2) { $s2 = $byId[$d.chain[1]] }
    if ($script:WinArm) { $d.via = 'soc' }
    elseif ($rve -eq '8086') { if ($isa.ContainsKey([string]$rbus) -and $rdev -ge 17) { $d.via = 'chipset' } }
    elseif ($rve -eq '1022' -or $rve -eq '1002') {
      if ($n -eq 1 -and $rdev -ge 16) { $d.via = 'chipset' }
      if ($n -ge 2 -and $s2 -and $s2.ve -eq '1022' -and $s2.kind -eq 'bridge') { $d.via = 'chipset'; $base = 3 }
    }
    $inner = ($rve -eq '1022' -and ($rdev -eq 7 -or $rdev -eq 8))
    $d.integ = ($n -eq 1) -or ($inner -and $n -eq 2)
    if ($script:WinLate -and -not "$((WinCached $d.chain[0])['Parent'])") { $d.via = ''; $d.integ = $false }   # the way to the processor could not be read to its end
    $x = $h['Numa_Node']
    if ($script:WinCpus -gt 1) { if ($null -ne $x -and [int64]$x -ge 0 -and [int64]$x -lt $nodes) { $d.cpu = [int][math]::Floor([int64]$x * $script:WinCpus / $nodes) + 1 } else { $d.cpu = ''; $script:WinNoNode = $true } }
    if ($d.kind -eq 'bridge') {   # keep only ports with nothing behind them
      if ($script:WinLate) { continue }   # some devices did not answer, so a port that looks free may be in use
      if ($hasChild.ContainsKey($d.id) -or ($inner -and $d.integ)) { continue }
      if ($n -gt 1 -and -not ($d.via -eq 'chipset' -and $n -eq 3)) { continue }
      $d.wired = $h['MaxLinkWidth']; if (-not $d.wired -or [int]$d.wired -ge 255) { continue }
      $d.wgen = $h['MaxLinkSpeed']; $d.kind = 'empty'
    } elseif ($n -gt $base) {
      $l = $d.chain[$base]; $p = $d.chain[$base - 1]; $lo = $byId[$l]
      if ($l -ne $d.id -and $lo -and $lo.kind -eq 'bridge' -and $lo.ve -ne '1002' -and $lo.ve -ne '8086') { $d.sw = $l; $l = $d.id; $p = $d.parent }
      $a = WinCached $l; $b = WinCached $p
      $d.lnow = $a['CurrentLinkWidth']; $d.lmax = $a['MaxLinkWidth']; $d.gnow = $a['CurrentLinkSpeed']; $d.gmax = $a['MaxLinkSpeed']; $d.wired = $b['MaxLinkWidth']; $d.wgen = $b['MaxLinkSpeed']
    }
    $d.drv = "$($h['Driver'])"; $res += $d
  }
  return @($res | Sort-Object -Property bus, dev, fn)
}
function WinCached($id) { if ($script:WinPropCache.ContainsKey($id)) { return $script:WinPropCache[$id] }; return @{} }

function WinRam($kind, $isVm) {
  $types = @{ 20 = 'DDR'; 21 = 'DDR2'; 22 = 'DDR2'; 24 = 'DDR3'; 26 = 'DDR4'; 27 = 'LPDDR'; 28 = 'LPDDR2'; 29 = 'LPDDR3'; 30 = 'LPDDR4'; 32 = 'HBM'; 33 = 'HBM2'; 34 = 'DDR5'; 35 = 'LPDDR5'; 36 = 'HBM3' }
  $slowest = @{ 'DDR3' = 800; 'DDR4' = 1600; 'DDR5' = 3200 }
  $arr = @(WinCim 'Win32_PhysicalMemoryArray' | Where-Object { $_ -and ($null -eq $_.Use -or $_.Use -eq 3) }); $n = $script:WinCpus
  $st = @(); $plain = $false; $named = 0; $zero = $false
  foreach ($m in (WinCim 'Win32_PhysicalMemory')) {
    if (-not $m -or -not $m.Capacity) { continue }
    $ty = ''; if ($null -ne $m.SMBIOSMemoryType) { $ty = "$($types[[int]$m.SMBIOSMemoryType])" }
    $sp = 0; if ($m.ConfiguredClockSpeed) { $sp = [int]$m.ConfiguredClockSpeed } elseif ($m.Speed) { $sp = [int]$m.Speed }
    if ($slowest.ContainsKey($ty) -and $sp -gt 0 -and $sp -lt $slowest[$ty]) { $sp = $sp * 2 }   # older BIOSes give MHz instead of MT/s
    $loc = "$($m.DeviceLocator)".Trim(); $both = "$loc $($m.BankLabel)"
    $sol = ($ty -like 'LPDDR*' -and $both -notmatch 'CAMM') -or $both -match 'on ?board|motherboard|soldered' -or [int]$m.FormFactor -in 21, 22
    # sticks or soldered chips. Win32 numbers: 8 DIMM, 12 SODIMM, 21 and 22 chip packages; the rest says nothing certain
    $ff = [int]$m.FormFactor; $lp = $ty -like 'LPDDR*'; $onb = $both -match 'on[ -]?board|motherboard|solder'; $form = @{ 8 = 'DIMM'; 12 = 'SODIMM' }[$ff]; if ($both -match 'CAMM') { $form = 'CAMM' }; $up = ''; $why = ''
    if ($ff -in 21, 22 -and $both -match 'SO-?DIMM|CAMM') { $why = 'the BIOS reports soldered chips but names the place as a slot' }
    elseif ($form) { if ($lp -and $form -ne 'CAMM') { $why = "the BIOS reports $ty, which is normally soldered, as a $form" } elseif ($onb) { $why = "the BIOS reports a $form but names the place as soldered on the board" } elseif ($form -eq 'DIMM' -and $kind -eq 'laptop') { $why = 'the BIOS reports full-size DIMMs, which do not fit in a laptop' } else { $up = 'stick' } }
    elseif ($lp -or $onb -or $ff -in 21, 22) { $up = 'chip' }
    $cpu = 1
    if ($n -gt 1) { $cpu = 0; if ($both -match '(?<![A-Z0-9])(CPU|PROC|P|NODE)[ _-]*(\d)') { $cpu = [int]$Matches[2]; $named++; if ($cpu -eq 0) { $zero = $true } } elseif ($n -eq 2 -and $loc -match '^([AB])\d+$') { $cpu = 1 + [int]($Matches[1] -eq 'B'); $named++ } }
    $ch = ''; if ($both -match 'channel[ _-]*([A-Z0-9])') { $ch = $Matches[1] } elseif ($both -match 'DIMM[ _-]*([A-Z])\d') { $ch = $Matches[1] } elseif ($n -eq 1 -and $loc -match '^([A-P])\d$') { $ch = $Matches[1]; $plain = $true }
    if ($ch -and $both -match 'controller[ _-]*(\d)') { $ch = $Matches[1] + $ch }
    $w = [int]$m.DataWidth; if ($w -ge 65535) { $w = 0 }; if ($w -eq 72 -or $w -eq 80) { $w = 64 }
    $st += New-Object PSObject -Property @{ gb = [double]$m.Capacity / 1GB; ty = $ty; sp = $sp; loc = $loc; sol = $sol; cpu = $cpu; ch = $ch; w = $w; form = $form; up = $up; why = $why; ecc = ([int]$m.TotalWidth -lt 65535 -and [int]$m.TotalWidth -gt [int]$m.DataWidth -and [int]$m.DataWidth -ge 64) }
  }
  if (-not $st.Count) {
    $g = ''; $c = @(WinCim 'Win32_ComputerSystem'); if ($c.Count -and $c[0].TotalPhysicalMemory) { $g = [math]::Ceiling([double]$c[0].TotalPhysicalMemory / 1GB) }
    WinAdd 'ramtotal' (WinNum $g) '' '' '' ''; $script:WinRamGb = $g
    $script:WinUpRam = @('unknown', 'Windows gives no list of the RAM; look up the exact model')
    WinAdd 'unknown' 'RAM type, speed and number of slots' 'Look at the board, or in Task Manager under Performance, Memory'; return
  }
  if ($n -gt 1) {
    if ($zero) { foreach ($s in $st) { $s.cpu++ } }
    if ($named -ne $st.Count -or @($st | Where-Object { $_.cpu -lt 1 -or $_.cpu -gt $n }).Count) {
      for ($i = 0; $i -lt $st.Count; $i++) { $st[$i].cpu = [int][math]::Floor($i * $n / $st.Count) + 1 }
      WinAdd 'unknown' 'Which RAM stick belongs to which processor: the BIOS names do not tell, so they are listed in BIOS order' 'Look at the board or in its manual' }
  }
  $slots = 0; foreach ($a in $arr) { $slots += [int]$a.MemoryDevices }
  $anysol = @($st | Where-Object { $_.sol }).Count -gt 0; $L = 0; $free = 0; $sum = 0; $bits = 0; $chs = @{}; $spd = 0; $nowidth = $false
  for ($c = 1; $c -le $n; $c++) {
    $mine = @($st | Where-Object { $_.cpu -eq $c })
    foreach ($s in $mine) { $L++; $state = 'used'; if ($s.sol) { $state = 'soldered' }; $x = ''; if ($s.sp) { $x = $s.sp }
      WinAdd 'ram' "RAM $(WinLetter $L)$c" (WinNum $s.gb 2) $s.ty $x $c $s.loc $state
      $sum += $s.gb; $bits += $s.w; if (-not $s.w) { $nowidth = $true }; if ($s.sp -and ($spd -eq 0 -or $s.sp -lt $spd)) { $spd = $s.sp }; if ($s.ch) { $chs["$c/$($s.ch)"] = 1 } }
    if (-not $anysol -and -not $isVm) { for ($i = $mine.Count; $i -lt [math]::Floor($slots / $n); $i++) { $L++; $free++; WinAdd 'ram' "RAM $(WinLetter $L)$c" 0 '' '' $c '' 'empty' } }
  }
  $script:WinRamGb = $sum; $chan = ''; $bw = ''
  if ($isVm) { $chan = '' }
  elseif ($anysol) {   # soldered RAM: many BIOSes give a wrong width per chip, so only believable totals are used
    if (-not $nowidth -and ($bits -in 32, 64, 128 -or ($bits -eq 256 -and $script:WinCpuName -match 'Max'))) { $chan = "$bits-bit bus"; if ($spd) { $bw = $bits / 8 * $spd / 1000 } }
    else { WinAdd 'unknown' 'Width of the memory bus, and so the RAM speed in GB/s' "Look up the exact computer model or processor on the maker's site" }
  } else {
    if (@($st | Where-Object { -not $_.ch }).Count -or ($plain -and $chs.Count -eq 1 -and $st.Count -gt 1)) { $chs = @{} }   # not every stick tells its channel; and A1, A2, A3 can also be slots of processor A
    if ($chs.Count) { $chan = [int][math]::Ceiling($chs.Count / $n) } elseif ($kind -ne 'server' -and $n -eq 1 -and $st.Count -eq 1) { $chan = 1 } else { WinAdd 'unknown' 'Number of memory channels in use' 'Look at the board or in its manual' }
    if ($chan -and $spd) { $bw = $chan * 8 * $spd / 1000 }
  }
  $ecc = ''; foreach ($a in $arr) { if ($a.MemoryErrorCorrection -eq 3) { if (-not $ecc) { $ecc = 'no' } } elseif ($a.MemoryErrorCorrection -in 5, 6) { $ecc = 'yes' } }
  if (-not $ecc -and @($st | Where-Object { $_.ecc }).Count) { $ecc = 'yes' }
  $max = 0; foreach ($a in $arr) { if ($a.MaxCapacityEx) { $max += [double]$a.MaxCapacityEx / 1MB } elseif ($a.MaxCapacity) { $max += [double]$a.MaxCapacity / 1MB } }
  $mx = ''; if ($max -ge $sum -and -not $isVm) { $mx = WinNum $max }
  WinAdd 'ramtotal' (WinNum $sum 1) $chan (WinNum $bw 1) $ecc $mx
  $script:WinUpRam = @(WinRamUpgrade $st $slots $ecc $mx)
  if ($free -ge 8) { WinAdd 'unknown' "Whether all $free empty RAM slots really exist: some BIOSes count positions that are not on the board, and then their most GB is wrong too" 'Look at the board or in its manual' }
  if ($free) { WinAdd 'unknown' 'Names of the empty RAM slots: Windows names only the filled ones' 'Look at the board or in its manual' }
  if ($anysol -and $slots -gt $st.Count) { WinAdd 'unknown' 'Whether there is a free RAM slot besides the soldered RAM' "Look up the exact model on the maker's site" }
}

function WinRamUpgrade($st, $slots, $ecc, $mx) {   # state and detail of the RAM for the upgrade facts
  $chip = @($st | Where-Object { $_.up -eq 'chip' }); $stick = @($st | Where-Object { $_.up -eq 'stick' }); $bad = @($st | Where-Object { $_.why }); $more = [math]::Max(0, $slots - $st.Count); $look = 'look up the exact model'
  if ($bad.Count) { return @('unknown', "$($bad[0].why); $look") }
  if ($chip.Count + $stick.Count -lt $st.Count) { return @('unknown', "Windows does not say whether the RAM is sticks or soldered chips; $look") }
  $sol = ''; if ($chip.Count) { $sum = 0; foreach ($s in $chip) { $sum += $s.gb }; $sol = ("$(WinNum $sum 2) GB $($chip[0].ty)").Trim() + ' soldered' }
  if ($chip.Count -and -not $stick.Count) {
    if ($more -and @($chip | Where-Object { $_.ty -like 'LPDDR*' }).Count) { return @('unknown', "the BIOS reports soldered $($chip[0].ty) but also counts $more more RAM place(s); $look") }
    if (-not $more) { if ($chip[0].ty -eq 'LPDDR5') { $sol = "$sol, unless this model uses a CAMM2 module, which Windows does not show" }; return @('soldered', $sol) }
    return @('unknown', "$sol; the BIOS counts $more more RAM place(s), but Windows does not show whether that is a real slot; $look")
  } else { $e = ''; if ($ecc -eq 'yes') { $e = ' ECC' }; $n = $stick.Count + $more; $p = 's'; if ($n -eq 1) { $p = '' }
    $t = "$n $($stick[0].form) slot$p ($(("$($stick[0].ty)$e").Trim())), $more free"; if ($sol) { $t = "$sol, $t" } }
  if ($mx) { $t = "$t, the BIOS claims up to $mx GB, check the maker's manual" }
  $state = 'replaceable'; if ($sol) { $state = 'partly' }; return @($state, $t)
}

function WinUpgrade {   # what can be replaced: one line per part. Only what Windows can prove, the rest is unknown
  if ($script:WinVm -or (WinReg 'HKLM:\SYSTEM\CurrentControlSet\Control').ContainerType) { return }
  $look = 'look up the exact model'; $rows = @(); if ($script:WinUpRam.Count) { $rows += , @('RAM', $script:WinUpRam[0], $script:WinUpRam[1]) }
  foreach ($d in $script:WinDrives) { $a = $null; $slot = $script:WinSlotOf[$d.up]
    if ($d.bus -match '^(Virtual|Storage Spaces|iSCSI|Fibre Channel|USB|14|16|9|6)$' -or $d.kind -eq 'SD card') { continue }
    if ($d.kind -eq 'eMMC') { $a = 'SSD', 'soldered', 'eMMC chip' } elseif ($d.kind -eq 'UFS') { $a = 'SSD', 'soldered', 'UFS chip' } elseif ($d.kind -eq 'SD card or eMMC') { $a = 'SSD', 'unknown', "SD card or eMMC chip; $look" }
    elseif ($d.model -match '^APPLE SSD') { $a = 'SSD', 'unknown', "Apple drive with its own connector or soldered; $look" }
    elseif ($d.kind -eq 'NVMe SSD') { if ($slot) { $a = 'SSD', 'replaceable', "NVMe M.2 card, the BIOS names its slot $slot" } elseif ($script:WinKind -eq 'desktop') { $a = 'SSD', 'usually', 'NVMe, on a desktop nearly always an M.2 card, not proven' } else { $a = 'SSD', 'unknown', 'NVMe, usually an M.2 card, not proven' } }
    elseif ($d.kind -eq 'SATA SSD') { $a = 'SSD', 'replaceable', 'SATA, size not readable: 2.5 inch or a small card' }
    elseif ($d.kind -eq 'SATA drive') { $a = 'SSD', 'replaceable', 'SATA drive, SSD or hard disk not readable' }
    elseif ($d.kind -eq 'hard disk (HDD)') { $a = 'hard disk', 'replaceable', 'size not readable: 2.5 or 3.5 inch' }
    else { $a = 'SSD', 'unknown', "type of connection not readable; $look" }
    $rows += , $a }
  foreach ($l in $script:WinOut.ToArray()) { $f = $l -split "`t"; if ($f[0] -eq 'slot' -and $f[2] -eq 'Network' -and $f[6] -match 'Wi-Fi') { $h = 'on PCIe, card or soldered'; if ($f[6] -match ' on USB') { $h = 'on USB, a stick, card or soldered' }; $rows += , @('Wi-Fi card', 'unknown', "$h, not proven; $look") } }
  foreach ($part in 'RAM', 'SSD', 'hard disk', 'Wi-Fi card') { $mine = @($rows | Where-Object { $_[0] -eq $part }); if (-not $mine.Count) { continue }
    $s = @($mine | ForEach-Object { $_[1] } | Select-Object -Unique); $state = $s[0]; if ($s.Count -gt 1) { $state = 'partly'; if ($s -contains 'unknown') { $state = 'unknown' } elseif ($s -contains 'usually' -and $s -notcontains 'soldered') { $state = 'usually' } }
    $many = @($mine | ForEach-Object { $_[2] } | Select-Object -Unique).Count -gt 1; $txt = @($mine | ForEach-Object { if ($many -and $_[1] -notin 'unknown', 'usually') { "$($_[2]) ($($_[1]))" } else { $_[2] } } | Select-Object -Unique)   # different drives: say behind each one what is known
    WinAdd 'upgrade' $part $state ($txt -join '; ') 'read from this computer' }
}

function WinSlots($pci, $laptop) {   # cards, NVMe drives, free slots, network
  $sys = @{}; $left = @(); $bios = @(WinCim 'Win32_SystemSlot'); $twice = @{}
  foreach ($s in $bios) { if ($s -and $null -ne $s.BusNumber -and $null -ne $s.DeviceNumber) { $twice["$($s.BusNumber):$($s.DeviceNumber).$($s.FunctionNumber)"] += 1 } }
  foreach ($s in $bios) {
    if (-not $s) { continue }
    $nm = "$($s.SlotDesignation)".Trim(); $hit = $false
    if ($null -ne $s.BusNumber -and $s.BusNumber -lt 255 -and $null -ne $s.DeviceNumber) { $a = '{0:x2}:{1:x2}' -f [int]$s.BusNumber, [int]$s.DeviceNumber
      # several ports often differ only in the last number (the function), so that one decides; without it only a clear match counts
      $full = "$a.{0:x}" -f [int]$s.FunctionNumber; $found = @()
      foreach ($d in $pci) { $near = @($d.addr); foreach ($q in $d.chain) { $h = WinCached $q; if ($null -ne $h['BusNumber'] -and $null -ne $h['Address']) { $near += '{0:x2}:{1:x2}.{2:x}' -f ([int64]$h['BusNumber'] -band 255), ([int64]$h['Address'] -shr 16), ([int64]$h['Address'] -band 0xffff) } }
        foreach ($x in @($near | Select-Object -Unique)) { if ($x -and $x.StartsWith("$a.") -and $a -ne '00:00') { $found += , @($d, $x) } } }
      $sure = @($found | Where-Object { $_[1] -eq $full }); if (-not $sure.Count -and @($found | ForEach-Object { $_[1] } | Select-Object -Unique).Count -eq 1) { $sure = $found }
      if ($twice["$($s.BusNumber):$($s.DeviceNumber).$($s.FunctionNumber)"] -gt 1) { $sure = @() }   # the BIOS gives two slots the same address
      foreach ($y in $sure) { $d = $y[0]; $hit = $true; if (-not $sys.ContainsKey($d.id)) { $sys[$d.id] = @($nm, [int]$s.CurrentUsage) }; if ($s.CurrentUsage -eq 4 -and $nm -match '(^|[^A-Z0-9])M\.?2([^0-9]|$)') { $script:WinSlotOf[$d.id] = $nm } } }
    if (-not $hit -and $s.CurrentUsage -eq 3 -and (WinReal $nm)) { $left += $nm }
  }
  $seen = @{}; $L = 0; $M = 0; $names = @(); $skip = '^(1a03|102b|1af4|1234|15ad|1414|80ee|1b36|1013|1ab8)$'
  foreach ($d in $pci) { if ($d.kind -eq 'gpu' -and $d.ve -match $skip) { $d.kind = 'skip' } }
  foreach ($d in $pci) { $one = $d.addr -replace '\.[^.]*$', ''
    if ($d.integ -and $d.kind -ne 'empty') { continue }
    if ($d.kind -eq 'gpu') { $d.use = 1 } elseif ($d.kind -eq 'accel' -or $d.kind -eq 'card') { $d.use = 2 } elseif ($d.kind -in 'net', 'storage', 'usb' -and -not ($d.ve -eq '1022' -and $d.via -eq 'chipset') -and [int]"0$($d.lmax)" -ge 4 -and -not $seen.ContainsKey($one)) { $d.use = 3 }
    if ($d.use) { $seen[$one] = 1 }
    if ($d.kind -eq 'empty' -and -not $laptop) { $q = $sys[$d.id]; if ([int]$d.wired -ge 16 -or ($q -and $q[1] -eq 3)) { $d.use = 9; if ($q -and $q[0] -match 'M\.?2|NVME') { $d.use = 8 } } } }
  $cpus = @(1..$script:WinCpus) + ''
  foreach ($c in $cpus) {
    foreach ($r in 1, 2, 3, 9) { foreach ($d in $pci) { if ("$($d.cpu)" -eq "$c" -and $d.use -eq $r) { $L++; $d.label = "PCIe $(WinLetter $L)$c"
          if ($r -eq 9) { WinAdd 'slot' $d.label 'PCIe' $c $d.wired $d.wgen '' '' '' $d.via $d.addr } else { WinAdd 'slot' $d.label 'PCIe' $c $d.wired (WinMin $d.gmax $d.wgen) (WinClean $d.name) $d.lnow $d.gnow $d.via $d.addr } } } }
    foreach ($d in $pci) { if ("$($d.cpu)" -ne "$c") { continue }
      if ($d.kind -eq 'nvme') { $M++; $d.label = "NVMe $(WinLetter $M)$c"; $nm = $d.name; if ($script:WinDiskOf.ContainsKey($d.id)) { $nm = $script:WinDiskOf[$d.id] }; WinAdd 'slot' $d.label 'NVMe' $c $d.wired (WinMin $d.gmax $d.wgen) $nm $d.lnow $d.gnow $d.via $d.addr }
      elseif ($d.use -eq 8) { $M++; $d.label = "NVMe $(WinLetter $M)$c"; WinAdd 'slot' $d.label 'NVMe' $c $d.wired $d.wgen '' '' '' $d.via $d.addr } }
  }
  $tb = 0
  foreach ($d in $pci) { if ($d.kind -eq 'empty' -and -not $d.use) { if ($d.name -match 'Thunderbolt|USB4') { $tb++; WinAdd 'slot' "Thunderbolt $(WinLetter $tb)$($d.cpu)" 'Thunderbolt' $d.cpu '' '' '' '' '' $d.via $d.addr } else { WinAdd 'slot' 'unused port' 'PCIe port' $d.cpu $d.wired $d.wgen '' '' '' $d.via $d.addr } } }
  $k = 0; $net = @{}; $usb = @()
  foreach ($a in (WinCim 'Win32_NetworkAdapter')) { if ($a -and $a.PNPDeviceID) { $net["$($a.PNPDeviceID)"] = $a; if ($a.PNPDeviceID -like 'USB\*') { $usb += $a } } }
  foreach ($d in $pci) { if ($d.kind -ne 'net') { continue }
    $k++; $a = $net[$d.id]; $sp = ''; $on = 'not connected'; if ($a -and $a.NetConnectionStatus -eq 2) { $on = 'in use'; if ($a.Speed -and [double]$a.Speed -lt 1e13) { $sp = (WinNum ([double]$a.Speed / 1e9) 2) + ' Gbit/s' } }
    $nm = WinClean $d.name; if (($d.class -like '0280*' -or $nm -match 'Wireless|WLAN|802\.11') -and $nm -notmatch 'Wi-?Fi') { $nm = "Wi-Fi, $nm" }
    WinAdd 'slot' "Network $k" 'Network' $d.cpu $d.lmax $sp "$nm, $on" $d.lnow $d.gnow $d.via $d.addr }
  foreach ($a in $usb) { $k++; $on = 'not connected'; if ($a.NetConnectionStatus -eq 2) { $on = 'in use' }; $nm = 'network adapter'; if ("$($a.Name)" -match 'Wi-?Fi|Wireless|WLAN|802\.11') { $nm = 'Wi-Fi adapter' }; WinAdd 'slot' "Network $k" 'Network' 1 '' '' "$nm on USB, $on" '' '' '' '' }
  foreach ($d in $pci) { if ($d.label -and $sys.ContainsKey($d.id) -and (WinReal $sys[$d.id][0])) { $names += "$($d.label) is $($sys[$d.id][0])" } }
  if ($names.Count) { WinAdd 'note' 'tip' "Slot names the BIOS gives: $($names -join ', ')." }
  if ($left.Count -and -not $laptop) { WinAdd 'unknown' "Whether these slots really exist and are free: the BIOS lists $(($left | Select-Object -Unique) -join ', ') as available, but such lists are often copied from another board" 'Look at the board or in its manual' }
}

function WinGpus($pci) {
  $vc = @{}; $other = @(); foreach ($v in (WinCim 'Win32_VideoController')) { if ($v -and $v.PNPDeviceID) { $vc["$($v.PNPDeviceID)"] = $v; if ($v.PNPDeviceID -like 'ACPI\*') { $other += $v } } }
  $smi = @{}; $f = WinFind 'nvidia-smi'; if (-not $f) { foreach ($x in "$env:SystemRoot\System32\nvidia-smi.exe", "$env:ProgramFiles\NVIDIA Corporation\NVSMI\nvidia-smi.exe") { if (-not $f -and (Test-Path -LiteralPath $x)) { $f = $x } } }
  if ($f) { $script:WinClock.Restart(); foreach ($l in ((WinRun $f '--query-gpu=pci.bus_id,name,memory.total,driver_version,pcie.link.width.max,pcie.link.gen.max --format=csv,noheader,nounits' 10000) -split "`r?`n")) { $a = @($l -split ',\s*'); if ($a.Count -ge 6 -and $a[0] -match '([0-9A-F]{4}):([0-9A-F]{2}:[0-9A-F]{2}\.\d)\s*$') { $q = $Matches[2].ToLower(); if ($Matches[1] -ne '0000') { $q = $Matches[1].ToLower() + ':' + $q }; $smi[$q] = $a } } }
  $g = 0; $nv = 0; $half = ''; if ($script:WinRamGb) { $half = [math]::Floor([double]$script:WinRamGb / 2) }
  foreach ($first in $true, $false) { foreach ($d in $pci) { if ($d.kind -ne 'gpu' -or ($d.ve -eq '10de') -ne $first) { continue }
      $v = $vc[$d.id]; $s = $smi[$d.addr]; $nm = $d.name; $m = ''; $drv = ''; $uni = 'no'; if ($d.integ) { $uni = 'yes' }
      if ($v) { $nm = "$($v.Name)"; if ($first -and "$($v.DriverVersion)" -match '(\d)\.(\d{2})(\d{2})$') { $drv = "$($Matches[1])$($Matches[2]).$($Matches[3])" } }
      $pn = $script:WinPnp[$d.id]; $basic = $nm -match 'Basic Display|Standard VGA|Video Controller' -or "$($pn.Service)" -match '^(BasicDisplay|vga|vgapnp|vgasave)$' -or $pn.ConfigManagerErrorCode -eq 28; $qw = 0
      if ($d.drv -match '^\{[0-9a-f-]+\}\\\d{4}$') { $r = WinReg "HKLM:\SYSTEM\CurrentControlSet\Control\Class\$($d.drv)"; if ($r) { $q = $r.'HardwareInformation.qwMemorySize'; if ($q -is [byte[]]) { if ($q.Length -ge 8) { $qw = [double][BitConverter]::ToUInt64($q, 0) } } elseif ($q) { $qw = [double]$q } } }
      if ($s) { $nm = $s[1]; $nv++; $drv = $s[3]; if ($s[2] -match '^\d+') { $m = [double]$Matches[0] / 1024; $uni = 'no' } else { $uni = 'yes' }; if (-not $d.lmax -and $s[4] -match '^\d+$') { $d.lmax = $s[4] }; if (-not $d.gmax -and $s[5] -match '^\d$') { $d.gmax = $s[5] } }
      if ($uni -eq 'no' -and $m -eq '' -and -not $basic) { if ($qw -gt 0) { $m = $qw / 1GB } elseif ($v -and $v.AdapterRAM -and [double]$v.AdapterRAM -lt 4e9) { $m = [double]$v.AdapterRAM / 1GB } }
      $nm = (WinClean $nm) -replace '^NVIDIA ', ''; $scr = $v -and $v.CurrentHorizontalResolution -gt 0; $use = ''
      if ($uni -eq 'yes') { $m = $script:WinRamGb; $use = $half; if ($half -ne '' -and $qw / 1GB -gt $half) { $use = [math]::Floor($qw / 1GB) } } elseif ($m -ne '') { $m = [math]::Round([double]$m); $use = $m - 0.5; if ($scr) { $use = $m - 1.5 }; $use = [math]::Max([double]0, [double]$use) } else { WinAdd 'unknown' "Memory size of GPU $g" 'Open Task Manager, Performance, GPU: "Dedicated GPU memory"' }
      if ($basic) { $nm = "unknown graphics chip $($d.ve):$($d.de)"; WinAdd 'note' 'bad' "GPU $g has no driver from its maker, so AI programs cannot use it." }
      $api = 'Vulkan or DirectML'; if ($first) { $api = 'CUDA'; if ($drv) { $api = "CUDA, driver $drv" } }; if ($basic) { $api = 'no driver loaded'; $use = '' }
      WinAdd 'gpu' $g $nm (WinNum $m 1) '' $d.cpu $d.label $d.lnow $d.lmax (WinMin $d.gmax $d.wgen) $api (WinNum $use 1) $uni
      if ($scr) { WinAdd 'note' 'tip' "GPU $g runs the screen, so some of its memory is always taken." }
      if ($first -and $drv) { $script:WinNvDriver = $drv }
      $g++ } }
  foreach ($v in $other) { WinAdd 'gpu' $g (WinClean $v.Name) (WinNum $script:WinRamGb 1) '' 1 '' '' '' '' 'Vulkan or DirectML' $half 'yes'; if ($v.CurrentHorizontalResolution -gt 0) { WinAdd 'note' 'tip' "GPU $g runs the screen, so some of its memory is always taken." }; $g++ }
  if ($f -and -not $nv -and @($pci | Where-Object { $_.kind -eq 'gpu' -and $_.ve -eq '10de' }).Count) { WinAdd 'note' 'bad' 'nvidia-smi does not work right now. Restart the computer, or install the NVIDIA driver again.' }
}

function WinShare($pci) {
  $w = @(); $root = $null
  foreach ($d in $pci) { if ($d.via -ne 'chipset' -or $d.kind -in 'empty', 'skip') { continue }
    $x = $d.label; if (-not $x) { $x = switch ($d.kind) { 'usb' { 'all USB ports' } 'net' { 'network' } 'storage' { 'all SATA ports' } default { '' } } }
    if ($x -and $w -notcontains $x) { $w += $x }; if ($d.chain.Count -ge 3 -and $d.id -match 'PCI' -and -not $root) { $root = $d.chain[0] } }
  if ($w.Count) { $gb = ''; $h = @{}
    if ($root -and $root -match 'VEN_1022') { $h = WinCached $root }   # Intel does not show this link as a device
    $n = $h['CurrentLinkWidth']; if (-not $n) { $n = $h['MaxLinkWidth'] }; if ($n -and $h['MaxLinkSpeed']) { $gb = WinNum ([double]$n * (WinLane $h['MaxLinkSpeed'])) 1 }
    WinAdd 'share' 'chipset link' $gb ($w -join ', ')
    if (-not $gb) { WinAdd 'unknown' 'Speed of the link between processor and chipset' "Look up the chipset name on the maker's site" } }
  $grp = @{}; foreach ($d in $pci) { if ($d.sw -and $d.label) { if (-not $grp.ContainsKey($d.sw)) { $grp[$d.sw] = @() }; $grp[$d.sw] += $d.label } }
  foreach ($k in $grp.Keys) { if ($grp[$k].Count -gt 1) { WinAdd 'share' 'PCIe switch, one link to the processor' '' ($grp[$k] -join ', ') } }
  if ($script:WinCpus -gt 1) { WinAdd 'share' 'link between the processors' '' 'everything that goes from one processor side to the other: far RAM, far GPUs, far drives' }
}

function WinDiskRead {   # drives with the PCI device they hang on; fills the table controller -> drive name
  $pd = @{}; try { foreach ($p in @(Get-PhysicalDisk -ErrorAction Stop)) { if ($p) { $pd["$($p.DeviceId)"] = $p } } } catch { $pd = @{} }
  $res = @()
  foreach ($d in (WinCim 'Win32_DiskDrive')) {
    if (-not $d -or -not $d.Size) { continue }
    $p = $pd["$($d.Index)"]; $bus = ''; $med = ''; $spin = 0; $model = "$($d.Model)".Trim(); $port = -1
    if ($p) { $bus = "$($p.BusType)"; $med = "$($p.MediaType)"; if ($p.SpindleSpeed -and $p.SpindleSpeed -lt 100000) { $spin = $p.SpindleSpeed }; if (WinReal $p.FriendlyName) { $model = "$($p.FriendlyName)".Trim() }; if ("$($p.PhysicalLocation)" -match 'Port (\d+)') { $port = [int]$Matches[1] } }
    $bus = switch ($bus) { '7' { 'USB' } '8' { 'RAID' } '11' { 'SATA' } '12' { 'SD' } '13' { 'MMC' } '19' { 'UFS' } '15' { 'File Backed Virtual' } '17' { 'NVMe' } default { $bus } }
    if ($bus -eq 'File Backed Virtual') { continue }
    $up = "$((WinProps "$($d.PNPDeviceID)")['Parent'])"
    if ($d.InterfaceType -eq 'USB' -or $d.PNPDeviceID -like 'USBSTOR*' -or $up -like 'USB\*') { $bus = 'USB' }
    if (-not $bus -and $script:WinPnp.ContainsKey($up)) { $cc = "$($script:WinPnp[$up].CompatibleID)"; if ($cc -match 'CC_0108') { $bus = 'NVMe' } elseif ($cc -match 'CC_0106') { $bus = 'SATA' } }
    $hdd = $med -eq 'HDD' -or $med -eq '3' -or $spin -gt 0; $ssd = $med -eq 'SSD' -or $med -eq '4'
    $kind = 'drive'; if ($bus -eq 'USB') { $kind = 'USB drive' } elseif ($bus -eq 'NVMe' -or $model -match 'NVMe') { $kind = 'NVMe SSD' } elseif ($hdd) { $kind = 'hard disk (HDD)' } elseif ($ssd -and $bus -eq 'SATA') { $kind = 'SATA SSD' } elseif ($ssd) { $kind = 'SSD' } elseif ($bus -eq 'SATA') { $kind = 'SATA drive' }
    if ($bus -eq 'MMC') { $kind = 'eMMC' } elseif ($bus -eq 'UFS') { $kind = 'UFS' } elseif ($bus -eq 'SD') { $kind = 'SD card'; if ("$($d.MediaType)" -like 'Fixed*') { $kind = 'SD card or eMMC' } }   # some drivers call built-in eMMC an SD card
    $res += New-Object PSObject -Property @{ index = [int]$d.Index; gb = [double]$d.Size / 1e9; kind = $kind; bus = $bus; model = ($model -replace '^NVMe ', ''); up = $up; port = $port }
    if ($kind -eq 'NVMe SSD' -and $up) { $script:WinDiskOf[$up] = $model }
  }
  return @($res | Sort-Object -Property index)
}

function WinDisks($disks, $pci) {
  $free = @{}; $sysd = @{}; $size = @{}; $on = @{}
  foreach ($v in (WinCim 'Win32_LogicalDisk' 'DriveType=2 OR DriveType=3')) { if ($v -and $null -ne $v.FreeSpace) { $size["$($v.DeviceID)"] = [double]$v.FreeSpace } }
  foreach ($a in (WinCim 'Win32_LogicalDiskToPartition')) { if ($a -and "$($a.Antecedent.DeviceID)" -match '#(\d+),') { $n = [int]$Matches[1]; $l = "$($a.Dependent.DeviceID)"; if (-not $on.ContainsKey($l)) { $on[$l] = @() }; if ($on[$l] -notcontains $n) { $on[$l] += $n } } }
  foreach ($l in $on.Keys) { foreach ($n in $on[$l]) { if ($l -eq $env:SystemDrive) { $sysd[$n] = 1 }; if ($on[$l].Count -eq 1 -and $size.ContainsKey($l)) { $free[$n] = [double]$free[$n] + $size[$l] } } }
  $used = 0; $rows = @()
  foreach ($d in $disks) {
    $lab = ''; $link = ''; $role = 'data'; $nm = $d.model; $c = $null
    if ($d.kind -eq 'USB drive') { $role = 'external'; $nm = 'external drive' }
    elseif ($d.kind -eq 'NVMe SSD') { $c = $pci | Where-Object { $_.id -eq $d.up } | Select-Object -First 1; if ($c) { $lab = $c.label; if ($c.lnow -and $c.gmax) { $link = WinNum ([double]$c.lnow * (WinLane (WinMin $c.gmax $c.wgen))) 2 } } }
    elseif ($d.bus -eq 'SATA') { $used++; $q = $used; if ($d.port -ge 0) { $q = $d.port + 1 }; $lab = "SATA $q"; $link = '0.55'; $c = $pci | Where-Object { $_.id -eq $d.up } | Select-Object -First 1; $cpu = 1; $via = ''; $ad = ''; if ($c) { $cpu = $c.cpu; $via = $c.via; $ad = $c.addr }; WinAdd 'slot' $lab 'SATA' $cpu '' '' $nm '' '' $via $ad }
    if ($sysd[$d.index]) { $role = 'system' }
    if (-not $lab -and $role -ne 'external' -and $d.kind -eq 'NVMe SSD') { WinAdd 'unknown' "Slot and link of the drive $nm`: a RAID or VMD driver hides it" 'Look in the BIOS under storage, or at the board' }
    $fr = ''; if ($free.ContainsKey($d.index)) { $fr = WinNum ($free[$d.index] / 1e9) }
    $rows += , @('disk', $lab, $nm, (WinNum $d.gb), $d.kind, $lab, $fr, $role, $link)
  }
  foreach ($r in $rows) { WinAdd @r }
}

function WinSoftware($isArm) {
  $apps = @(); foreach ($k in 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall\*', 'HKLM:\SOFTWARE\WOW6432Node\Microsoft\Windows\CurrentVersion\Uninstall\*', 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Uninstall\*') { $apps += @(WinReg $k | Where-Object { $_.DisplayName }) }
  if ($script:WinNvDriver) { WinAdd 'sw' 'NVIDIA driver' $script:WinNvDriver }
  $v = ''; try { $v = @(Get-ChildItem -Path "$env:ProgramFiles\NVIDIA GPU Computing Toolkit\CUDA" -ErrorAction SilentlyContinue | Where-Object { $_.Name -match '^v[\d.]+$' } | ForEach-Object { $_.Name.Substring(1) }) -join ', ' } catch { $v = '' }
  if ($v) { WinAdd 'sw' 'CUDA toolkit' $v } elseif ($script:WinNvDriver) { WinAdd 'sw' 'CUDA toolkit' 'not installed' }
  $v = 'not installed'; try { $ds = @(WinReg 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Lxss\*' | Where-Object { $_.DistributionName })
    $app = $apps | Where-Object { $_.DisplayName -eq 'Windows Subsystem for Linux' } | Select-Object -First 1; if ($app) { $v = "$($app.DisplayVersion)" }
    if ($ds.Count) { $n = @($ds | ForEach-Object { $q = 'another Linux'; if ($_.DistributionName -match '^(Ubuntu|Debian|kali-linux|Fedora|openSUSE|SUSE|AlmaLinux|Arch|OracleLinux|docker-desktop)') { $q = $Matches[1]; if ($_.DistributionName -match '^Ubuntu-\d\d\.\d\d$') { $q = $_.DistributionName } }; "$q (WSL $($_.Version))" }); if ($v -eq 'not installed') { $v = 'installed' }; $v = "$v, with $($n -join ', ')" } elseif ($v -ne 'not installed') { $v = "$v, no Linux in it yet" } } catch { }
  WinAdd 'sw' 'WSL' $v
  $list = @(@('Python', 'python', '--version', '^Python \d[\d.]* \('), @('git', 'git', '--version', '^Git( version.*)?$'), @('CMake', 'cmake', '--version', '^CMake'), @('Docker', 'docker', '--version', '^Docker Desktop'), @('Node', 'node', '--version', '^Node\.js'), @('Ollama', 'ollama', '--version', '^Ollama'), @('LM Studio', '', '', '^LM Studio'), @('Claude Code', 'claude', '--version', '^Claude Code'))
  $script:WinClock.Restart(); $py = ''; $late = @()   # late: programs that did not answer in time, never called "not installed"
  foreach ($p in $list) { $v = ''; $f = ''; $script:WinNoAnswer = $false
    if ($p[1]) { $f = WinFind $p[1]; if (-not $f -and $p[1] -eq 'claude') { $x = "$env:USERPROFILE\.local\bin\claude.exe"; if (Test-Path -LiteralPath $x) { $f = $x } } }
    if ($p[1] -eq 'python') { $f = ''; foreach ($x in @(@((WinFind 'python' $true), (WinFind 'py'), (WinFind 'python')) | Where-Object { $_ } | Select-Object -Unique)) { if (-not $v) { $v = WinVersion $x $p[2]; if ($v) { $py = $x } } } }
    elseif ($f) { $v = WinVersion $f $p[2] }
    if (-not $v -and $script:WinNoAnswer) { $late += $p[0]; continue }
    if (-not $v) { $app = $apps | Where-Object { $_.DisplayName -match $p[3] } | Select-Object -First 1; if ($app) { $v = "$($app.DisplayVersion)"; if (-not $v) { $v = 'installed' }; if ($p[1]) { $v = "$v (not on the PATH)" } } }
    if (-not $v) { $v = 'not installed' }; WinAdd 'sw' $p[0] $v }
  if ($py) { $script:WinNoAnswer = $false; $t = WinRun $py '-c "import importlib.metadata as m; print(''torch='' + m.version(''torch''))"' 8000; $v = 'not installed'; if ($t -match 'torch=(\S+)') { $v = $Matches[1] }; if ($v -eq 'not installed' -and $script:WinNoAnswer) { $late += 'PyTorch' } else { WinAdd 'sw' 'PyTorch (system Python)' $v } }
  $script:WinNoAnswer = $false; $v = 'not installed'; $f = "${env:ProgramFiles(x86)}\Microsoft Visual Studio\Installer\vswhere.exe"
  if (Test-Path -LiteralPath $f) { $t = WinRun $f '-latest -products * -requiresAny -requires Microsoft.VisualStudio.Component.VC.Tools.x86.x64 Microsoft.VisualStudio.Component.VC.Tools.ARM64 -property catalog_productDisplayVersion'; if ($t -match '\d+\.\d+[\d.]*') { $v = $Matches[0] } }
  if ($v -eq 'not installed' -and $script:WinNoAnswer) { $late += 'Visual Studio Build Tools (C++)' } else { WinAdd 'sw' 'Visual Studio Build Tools (C++)' $v }
  $ls = @(); $f = WinFind 'llama-server'; if ($f) { $ls += $f }
  try { $ls += @(Get-ChildItem -Path "$env:USERPROFILE\llama*\llama-server.exe", "$env:USERPROFILE\llama*\build*\bin\llama-server.exe", "$env:USERPROFILE\llama*\build*\bin\Release\llama-server.exe" -ErrorAction SilentlyContinue | ForEach-Object { $_.FullName }) } catch { }
  foreach ($f in @($ls | Select-Object -Unique -First 3)) { $script:WinNoAnswer = $false; $t = WinRun $f '--version' 8000; if (-not $t -and $script:WinNoAnswer) { $late += 'llama.cpp'; continue }; $b = 'unknown'; if ($t -match '(version|build):?\s*b?(\d+)') { $b = $Matches[2] }; $q = 'CPU'; $dir = $f -replace '\\[^\\]*$', ''; foreach ($x in 'Vulkan', 'SYCL', 'HIP', 'CUDA') { if (Test-Path -LiteralPath "$dir\ggml-$($x.ToLower()).dll") { $q = $x } }; WinAdd 'sw' 'llama.cpp' "build $b, $q" }
  if (-not $ls.Count) { WinAdd 'sw' 'llama.cpp' 'not found on the PATH or in the home folder' }
  if ($late.Count) { WinAdd 'unknown' "Whether these programs work and which version they are: $(@($late | Select-Object -Unique) -join ', ') did not answer in time" 'Run the script again' }
}

function WinStep($what, [scriptblock]$do) { try { & $do } catch { WinAdd 'unknown' "$what (reading it failed: $($_.Exception.GetType().Name))" 'Ask the user' } }

function Get-MachineFacts {
  $ErrorActionPreference = 'Stop'; $ProgressPreference = 'SilentlyContinue'
  $script:WinOut = New-Object System.Collections.Generic.List[string]; $script:WinPropCache = @{}; $script:WinPnp = @{}; $script:WinDiskOf = @{}; $script:WinSlotOf = @{}; $script:WinUpRam = @(); $script:WinLate = $false; $script:WinNoAnswer = $false; $script:WinNoNode = $false
  $script:WinClock = [System.Diagnostics.Stopwatch]::StartNew(); $script:WinPropClock = New-Object System.Diagnostics.Stopwatch
  $script:WinCpus = 1; $script:WinArm = $false; $script:WinRamGb = ''; $script:WinNvDriver = ''; $script:WinCpuName = ''
  $script:WinKind = 'unknown'; $script:WinVm = $false; $script:WinPci = @(); $script:WinDrives = @()
  WinStep 'Computer model' {
    $cs = @(WinCim 'Win32_ComputerSystem')[0]; $bb = @(WinCim 'Win32_BaseBoard')[0]; $bi = @(WinCim 'Win32_BIOS')[0]; $en = @(WinCim 'Win32_SystemEnclosure')[0]
    $maker = "$($cs.Manufacturer)"; $prod = "$($cs.Model)"; if (-not (WinReal $maker)) { $maker = "$($bb.Manufacturer)" }; if (-not (WinReal $prod)) { $prod = "$($bb.Product)" }
    $script:WinVm = "$maker $prod" -match 'Virtual Machine|VMware|VirtualBox|innotek|QEMU|KVM|Bochs|Xen|Parallels|Standard PC \(|OpenStack|Google Compute|Amazon EC2|HVM domU'
    $ct = 0; if ($en -and $en.ChassisTypes) { $ct = [int]@($en.ChassisTypes)[0] }
    $k = 'unknown'; if ($ct -in 3, 4, 5, 6, 7, 13, 15, 16, 24, 35, 36) { $k = 'desktop' } elseif ($ct -in 8, 9, 10, 11, 14, 30, 31, 32) { $k = 'laptop' } elseif ($ct -in 17, 23, 25, 28, 29) { $k = 'server' }
    if ($cs.PCSystemType -eq 2) { $k = 'laptop' }; if ($script:WinVm) { $k = 'unknown' }; $script:WinKind = $k
    if ("$maker" -match '^LENOVO' -and (WinReal $cs.SystemFamily)) { $prod = "$($cs.SystemFamily) ($prod)" }
    $name = "$maker $prod".Trim(); if ($prod.StartsWith($maker)) { $name = $prod }
    $mid = ''; if (WinReal $cs.SystemSKUNumber) { $mid = $cs.SystemSKUNumber }
    $board = ''; if (WinReal $bb.Product) { $board = "$($bb.Manufacturer) $($bb.Product)"; if (WinReal $bb.Version) { $board = "$board, version $($bb.Version)" } }
    $fw = ''; if ($bi.SMBIOSBIOSVersion) { $fw = "$($bi.Manufacturer) $($bi.SMBIOSBIOSVersion)"; if ($bi.ReleaseDate -is [datetime]) { $fw = "$fw, " + $bi.ReleaseDate.ToUniversalTime().ToString('yyyy-MM-dd', [Globalization.CultureInfo]::InvariantCulture) } }
    if (-not $name) { throw 'empty' }
    WinAdd 'machine' $k $name $mid $board $fw ''
  }
  WinStep 'Processor and Windows version' {
    $cp = @(WinCim 'Win32_Processor' | Where-Object { $_ }); if ($cp.Count) { $script:WinCpus = $cp.Count; $script:WinArm = $cp[0].Architecture -eq 12; $script:WinCpuName = "$($cp[0].Name)" }
    $os = @(WinCim 'Win32_OperatingSystem')[0]; $cv = WinReg 'HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion'
    $n = 'Windows'; if ("$($os.Caption)" -match 'Windows.*') { $n = (WinClean $Matches[0]) }; $dv = ''; if ($cv) { $dv = $cv.DisplayVersion }
    $ar = ''; if ($cp.Count) { if ($script:WinArm) { $ar = 'arm64' } elseif ($cp[0].Architecture -eq 9) { $ar = 'x86_64' } }; if (-not $os.Caption) { $n = ''; WinAdd 'unknown' 'Windows version' 'Press the Windows key and R, then type winver' }
    if (-not $ar) { WinAdd 'unknown' 'Processor architecture (x86_64 or arm64)' 'Open Settings, System, About' }
    WinAdd 'os' "$n $dv" $os.BuildNumber $ar ''
    $i = 0
    foreach ($c in $cp) { $i++; $desc = @(); $l3 = ''; $p = [int]$c.NumberOfCores; $t = [int]$c.NumberOfLogicalProcessors
      if ($c.L3CacheSize) { $l3 = [double]$c.L3CacheSize / 1024 } elseif ($c.L2CacheSize) { $l3 = [double]$c.L2CacheSize / 1024 }
      # fast Intel cores run two threads, efficient ones run one; so a mix of both can be worked out exactly
      if ($c.Manufacturer -match 'Intel' -and -not $script:WinVm -and $t -gt $p -and $t -lt 2 * $p) { $desc += "$($t - $p) fast cores with 2 threads each and $(2 * $p - $t) efficient cores with 1 thread each" }
      if ($c.MaxClockSpeed) { $desc += "base speed $(WinNum ([double]$c.MaxClockSpeed / 1000) 1) GHz" }
      WinAdd 'cpu' $i (WinClean $c.Name) $p $t '' (WinNum $l3 1) '' ($desc -join '; ') }
    if (-not $cp.Count) { WinAdd 'unknown' 'Processor' 'Open Task Manager, Performance, CPU' } else { WinAdd 'unknown' 'Highest speed of the processor in GHz: Windows only tells the base speed' "Look up the processor name on the maker's site" }
  }
  WinStep 'RAM' { WinRam $script:WinKind $script:WinVm }
  WinStep 'List of devices' { foreach ($e in (WinCim 'Win32_PnPEntity')) { if ($e -and $e.PNPDeviceID) { $script:WinPnp["$($e.PNPDeviceID)"] = $e } } ; if (-not $script:WinPnp.Count) { throw 'empty' } }
  WinStep 'Drives' { $script:WinDrives = @(WinDiskRead) }
  WinStep 'PCIe wiring' { $script:WinPci = @(WinPciRead | Where-Object { $_ }) }
  WinStep 'Slots' { WinSlots $script:WinPci ($script:WinKind -eq 'laptop') }
  WinStep 'Graphics' { WinGpus $script:WinPci }
  WinStep 'Shared links' { WinShare $script:WinPci }
  WinStep 'Free space and place of the drives' { WinDisks $script:WinDrives $script:WinPci }
  WinStep 'What can be replaced' { WinUpgrade }
  WinStep 'Software' { WinSoftware $script:WinArm }
  if (Test-Path -LiteralPath 'function:WinMore') { WinMore }
  if ($script:WinVm) { WinAdd 'note' 'limit' 'This is a virtual machine, so the real wiring is hidden.' }
  if ($script:WinLate) { WinAdd 'unknown' 'Wiring of some devices: Windows answered too slowly' 'Run the script again' }
  if ($script:WinNoNode) { WinAdd 'unknown' 'Which processor some cards and drives belong to: the BIOS does not tell Windows' 'Look in the manual of the board' }
  WinAdd 'unknown' 'Which physical slot (top, middle, bottom) each card and drive sits in' 'Look inside, or follow the monitor cable: the card it is plugged into is the one that runs the screen'
  if ($script:WinKind -ne 'laptop' -and -not $script:WinVm) { WinAdd 'unknown' 'Free SATA, M.2 and other connectors: Windows does not list them all' 'Look at the board or in its manual' }
  WinAdd 'unknown' 'Power supply, cooling and case' 'Ask the user'
  return $script:WinOut.ToArray()
}
