# ===================== REPORT =====================
# The report half of machine-profile for Windows: the same rules as common/report.sh (awk), in the same order and with the same variable names.
# When a rule changes there, change it here too and run compare.sh. Both must give exactly the same text.
# Must run in Windows PowerShell 5.1 and in PowerShell 7. Keep this file pure ASCII.
#
# Write-MachineReport returns the report as one string. Every line ends with \n, also the last one.
# The Rep functions read the variables of Write-MachineReport ($out, $dot, $sk, ...), like awk functions read globals.

function RepVal($x) {   # the number that $x is, or $null when it is text. In awk a missing value counts as 0
  if ($null -eq $x) { return 0.0 }
  if ($x -isnot [string]) { return [double]$x }
  if ($x -cmatch '^\s*[-+]?([0-9]+\.?[0-9]*|\.[0-9]+)([eE][-+]?[0-9]+)?\s*$') { return (RepNum $x) }
  return $null
}
function RepNum($x) {   # awk's x+0: the number at the start of a text, else 0
  if ($null -eq $x) { return 0.0 }
  if ($x -isnot [string]) { return [double]$x }
  $m = [regex]::Match($x, '^\s*[-+]?([0-9]+\.?[0-9]*|\.[0-9]+)([eE][-+]?[0-9]+)?')
  if (!$m.Success) { return 0.0 }
  return [double]::Parse($m.Value, [Globalization.NumberStyles]::Float, [Globalization.CultureInfo]::InvariantCulture)
}
function RepFix($x, [int]$n) {   # sprintf("%.nf"): rounds the exact binary value, halves to even. .NET rounds differently in 5.1 and 7
  $bits = [BitConverter]::DoubleToInt64Bits((RepNum $x))
  $e = [int](($bits -shr 52) -band 0x7FF)
  $frac = $bits -band 0xFFFFFFFFFFFFF
  if ($e -eq 0) { $e = 1 } else { $frac = $frac -bor 0x10000000000000 }
  $num = [bigint]::Multiply([bigint]$frac, [bigint]::Pow([bigint]10, $n))
  if ($e -ge 1075) { $q = [bigint]::Multiply($num, [bigint]::Pow([bigint]2, $e - 1075)) }
  else {
    $den = [bigint]::Pow([bigint]2, 1075 - $e)
    $q = [bigint]::Divide($num, $den)
    $r = [bigint]::Multiply([bigint]2, [bigint]::Subtract($num, [bigint]::Multiply($q, $den)))
    $c = [bigint]::Compare($r, $den)
    if ($c -gt 0 -or ($c -eq 0 -and !$q.IsEven)) { $q = [bigint]::Add($q, [bigint]1) }
  }
  $s = $q.ToString([Globalization.CultureInfo]::InvariantCulture)
  if ($n -gt 0) { $s = $s.PadLeft($n + 1, '0'); $s = $s.Substring(0, $s.Length - $n) + '.' + $s.Substring($s.Length - $n) }
  if ($bits -lt 0) { $s = '-' + $s }
  return $s
}
function RepStr($x) {   # a value as awk prints it: whole numbers as they are, others with 6 digits
  if ($null -eq $x) { return '' }
  if ($x -is [string]) { return $x }
  $d = [double]$x
  if ($d -eq [math]::Floor($d)) { return ([long]$d).ToString([Globalization.CultureInfo]::InvariantCulture) }
  $n = 5 - [int][math]::Floor([math]::Log10([math]::Abs($d)))
  if ($n -le 0) { return (RepFix $d 0) }
  return (RepFix $d $n).TrimEnd('0').TrimEnd('.')
}
function RepCmp($a, $b) {   # compares like awk: as numbers when both sides look like numbers, else as text
  $x = RepVal $a
  $y = RepVal $b
  if ($null -ne $x -and $null -ne $y) { return $x.CompareTo($y) }
  return [string]::CompareOrdinal((RepStr $a), (RepStr $b))
}
function RepEq($a, $b) { return (RepCmp $a $b) -eq 0 }
function RepLt($a, $b) { return (RepCmp $a $b) -lt 0 }
function RepGt($a, $b) { return (RepCmp $a $b) -gt 0 }
function RepGe($a, $b) { return (RepCmp $a $b) -ge 0 }
function RepIndex($s, $t) { return ([string]$s).IndexOf([string]$t, [StringComparison]::Ordinal) + 1 }
function RepWords($s) { return ([string]$s).Split([char[]]@(' ', "`t"), [StringSplitOptions]::RemoveEmptyEntries) }

function RepN1($x) { return (RepFix $x 1) }
function RepN0($x) { return (RepFix $x 0) }
function RepNN($x) { if (RepGe $x 10) { return (RepN0 $x) } else { return (RepN1 $x) } }
function RepHas($s, $w) { return (RepIndex " $s " " $w ") -gt 0 }
function RepLane($g) {
  if (RepEq $g 1) { return 0.25 }
  if (RepEq $g 2) { return 0.5 }
  if (RepEq $g 3) { return 0.985 }
  if (RepEq $g 4) { return 1.969 }
  if (RepEq $g 5) { return 3.938 }
  if (RepEq $g 6) { return 7.56 }
  return 0.0
}
function RepLanes($l) { if (RepEq $l 1) { return "$l lane" } else { return "$l lanes" } }
function RepLink($l, $g) {
  if (!$l) { return '' }
  $o = RepLanes $l
  if ($g) { $o += ", PCIe ${g}.0, up to " + (RepN1 ((RepNum $l) * (RepLane $g))) + ' GB/s' }
  return $o
}
function RepGen($i) {   # a graphics card slows its link down when idle, so its present speed says nothing
  for ($k = 1; $k -le $ng; $k++) {
    if ("$($gs[$k])" -ceq "$($sl[$i])") {
      if ($gg[$k] -and (!$sg[$i] -or (RepNum $gg[$k]) -lt (RepNum $sg[$i]))) { return $gg[$k] }
      return $sg[$i]
    }
  }
  if ($sgn[$i] -and (!$sg[$i] -or (RepNum $sgn[$i]) -lt (RepNum $sg[$i]))) { return $sgn[$i] }
  return $sg[$i]
}
function RepLnk($i) {
  if ($sk[$i] -cne 'PCIe' -and $sk[$i] -cne 'NVMe') {
    if ($sg[$i] -cmatch '[A-Za-z]') { return ', ' + $sg[$i] }
    return ''
  }
  $l = $sw_[$i]
  if ($sn[$i]) { $l = $sn[$i] }
  $x = RepLink $l (RepGen $i)
  if ($x) { return ", $x" }
  return ''
}
function RepRng($lo, $hi) {
  if ($hi -lt 1) { return (RepFix $lo 1) + ' to ' + (RepFix $hi 1) }
  if ($hi -lt 10) { return (RepFix $lo 1) + ' to ' + (RepFix $hi 1) }
  return (RepN0 $lo) + ' to ' + (RepN0 $hi)
}
function RepOut($s) { $out.Add([string]$s) }   # awk's print
function RepLi($s) {
  if ($dot -and $s -cnotmatch '[.:!?`]$' -and $s -cmatch '^[A-Z].* .* .* .*[a-z)]$') { $s += '.' }
  RepOut "- $s"
}
function RepH($s) { RepOut ''; RepOut "## $s"; RepOut '' }
function RepJoin($a, $b) { if ($a) { return "$a, $b" } else { return "$b" } }
function RepOrl($s) {
  $a = @(RepWords $s)
  $o = $a[0]
  for ($i = 1; $i -lt $a.Count; $i++) {
    if ($i -eq $a.Count - 1) { $o += ' or ' + $a[$i] } else { $o += ', ' + $a[$i] }
  }
  return $o
}
function RepTwoSpeeds($q, $b, $m) {   # same name, two speeds: the memory size or the number of cores tells which. Returns text
  $c = [regex]::Match($q, '[0-9]+[- ](graphics |gpu )?core')
  if ($c.Success) { $c = RepNum ([regex]::Match($c.Value, '^[0-9]+').Value) } else { $c = 0 }
  if ($q -cmatch '3060' -and (RepEq $b 240) -and (RepGe $m 12)) { return '360' }
  if ($q -cmatch '3080' -and (RepEq $b 760.3) -and (RepGe $m 12)) { return '912' }
  if ($q -cmatch '3050' -and (RepEq $b 168) -and (RepGe $m 8)) { return '224' }
  if ($q -cmatch '1050' -and (RepEq $b 84.1) -and (RepEq $m 2)) { return '112' }
  if ($q -cmatch 'a770' -and (RepEq $b 512) -and (RepGe $m 16)) { return '560' }
  if ($q -cmatch '9050' -and (RepEq $b 144) -and (RepGe $m 8)) { return '288' }
  if ($q -cmatch '6750' -and (RepEq $b 320) -and (RepGe $m 12)) { return '384' }
  if ($q -cmatch 'p100' -and (RepEq $b 549) -and (RepGe $m 16)) { return '732' }
  if ($q -cmatch 'a100' -and (RepEq $b 1555) -and (RepGe $m 80)) { return '1935' }
  if ($q -cmatch 'apple m6' -and (RepEq $b 153.6) -and (RepGe $m 24)) { return '170' }
  if ($q -cmatch 'm3 max' -and $c -ge 40) { return '410' }
  if ($q -cmatch 'm4 max' -and $c -ge 40) { return '546' }
  if ($q -cmatch 'm5 max' -and $c -ge 40) { return '614' }
  return $b
}
function RepKeep($s, $want) {
  $o = ''
  foreach ($a in @(RepWords $s)) { if (RepHas $want $a) { $o = "$o $a".Trim() } }
  return $o
}
function RepPlural($n, $w) {
  $o = (RepStr $n) + " $w"
  if (!(RepEq $n 1)) { $o += 's' }
  return $o
}
function RepBase($s) { return ([string]$s) -creplace '^[A-Za-z]+ ', '' }
function RepRamType($i) { if ($rs[$i]) { return "$($ry[$i])-$($rs[$i])" } else { return "$($ry[$i])" } }   # ry[i] (rs[i]!=""?"-" rs[i]:"")

function RepThreads($n) { if (RepGt $n 3) { return (RepStr ((RepNum $n) - 2)) } else { return '1' } }   # (cc[c]>3?cc[c]-2:1)

function Write-MachineReport {
  param([string[]]$Facts, [string[]]$Table, [string]$Today, [string]$Problems)
  $Problems = $Problems.Replace("`r`n", "`n")
  $out = New-Object 'System.Collections.Generic.List[string]'
  $dot = 0
  $mk = $mn = $mid = $mb = $mf = $my = $on = $okn = $oa = $od = $rt = $rch = $rbw = $recc = $rmax = ''
  $cores = $threads = $rused = ''   # awk prints these as nothing when no line was counted
  $np = $nc = $nr = $ng = $ns = $nd = $nh = $nw = $nt = $nu = $rfree = $rsol = $rsd = 0
  $pat = @{}; $pb = @{}; $pa = @{}; $pf = @{}; $pl = @{}; $pc = @{}; $pn = @{}; $pm = @{}
  $cn = @{}; $cc = @{}; $ct = @{}; $cg = @{}; $cl = @{}; $cf = @{}; $cd = @{}
  $rl = @{}; $rg = @{}; $ry = @{}; $rs = @{}; $rc = @{}; $rx = @{}; $rz = @{}
  $gi = @{}; $gn = @{}; $gm = @{}; $gb = @{}; $gc = @{}; $gs = @{}; $gl = @{}; $gx = @{}; $gg = @{}; $ga = @{}; $gu = @{}; $gz = @{}
  $mog = @{}; $mow = @{}; $mot = @{}; $nmo = 0; $nmd = 0
  $sl = @{}; $sk = @{}; $sc = @{}; $sw_ = @{}; $sg = @{}; $sd = @{}; $sn = @{}; $sgn = @{}; $sv = @{}; $sa = @{}
  $dl = @{}; $dn = @{}; $dg = @{}; $dk = @{}; $ds = @{}; $df_ = @{}; $dr = @{}; $dx = @{}
  $hl = @{}; $hg = @{}; $hw = @{}; $wn = @{}; $wv = @{}; $tk = @{}; $tt = @{}; $uw = @{}; $uh = @{}
  $sp = @{}; $gmt = @{}; $tabmem = @{}; $fit = @{}; $off = @{}; $nhl = 0; $hlw = @{}; $hlr = @{}; $hls = @{}; $nupg = 0; $upt = @{}; $upy = @{}; $upd = @{}; $upf = @{}
  $sf = New-Object System.Collections.Hashtable   # case-sensitive, unlike @{}
  $su = New-Object System.Collections.Hashtable
  $sq = New-Object System.Collections.Hashtable   # sockets where it is not known
  $disp = New-Object System.Collections.Hashtable

  foreach ($line in $Table) {
    $line = ([string]$line).TrimEnd("`r")
    if ($line -eq '' -or $line -clike '#*') { continue }   # build.sh leaves these out too
    $s = ('|spec|' + $line + '||||||||').Split('|')
    $np++; $pat[$np] = $s[2]; $pb[$np] = $s[3]; $pa[$np] = $s[4]; $pf[$np] = $s[5]; $pl[$np] = $s[6]; $pc[$np] = $s[7]; $pn[$np] = $s[8]; $pm[$np] = $s[9]
  }
  foreach ($line in $Facts) {
    $v = ("`t" + $line + ("`t" * 14)).Split("`t")   # $v[1] is awk's $1
    switch -CaseSensitive ($v[1]) {
      'machine' { $mk = $v[2]; $mn = $v[3]; $mid = $v[4]; $mb = $v[5]; $mf = $v[6]; $my = $v[7] }
      'os' { $on = $v[2]; $okn = $v[3]; $oa = $v[4]; $od = $v[5] }
      'cpu' {
        $nc++; $cn[$nc] = $v[3]; $cc[$nc] = $v[4]; $ct[$nc] = $v[5]; $cg[$nc] = $v[6]; $cl[$nc] = $v[7]; $cf[$nc] = $v[8]; $cd[$nc] = $v[9]
        $cores = (RepNum $cores) + (RepNum $v[4])
        $threads = (RepNum $threads) + (RepNum $v[5])
      }
      'ram' {
        $nr++; $rl[$nr] = $v[2]; $rg[$nr] = $v[3]; $ry[$nr] = $v[4]; $rs[$nr] = $v[5]; $rc[$nr] = $v[6]; $rx[$nr] = $v[7]; $rz[$nr] = $v[8]
        if ($v[8] -ceq 'empty') { $rfree++ } else { $rused = (RepNum $rused) + 1 }
        if ($v[8] -ceq 'soldered') { $rsol++; if ($v[4] -cnotmatch '^LPDDR') { $rsd++ } }
      }
      'ramtotal' { $rt = $v[2]; $rch = $v[3]; $rbw = $v[4]; $recc = $v[5]; $rmax = $v[6] }
      'upgrade' { $nupg++; $upt[$nupg] = $v[2]; $upy[$nupg] = $v[3]; $upd[$nupg] = $v[4]; $upf[$nupg] = $v[5] }
      'health' { $nhl++; $hlw[$nhl] = $v[2]; $hlr[$nhl] = $v[3]; $hls[$nhl] = $v[4] }
      'gpu' { $ng++; $gi[$ng] = $v[2]; $gn[$ng] = $v[3]; $gm[$ng] = $v[4]; $gb[$ng] = $v[5]; $gc[$ng] = $v[6]; $gs[$ng] = $v[7]; $gl[$ng] = $v[8]; $gx[$ng] = $v[9]; $gg[$ng] = $v[10]; $ga[$ng] = $v[11]; $gu[$ng] = $v[12]; $gz[$ng] = $v[13] }
      'slot' {
        $ns++; $sl[$ns] = $v[2]; $sk[$ns] = $v[3]; $sc[$ns] = $v[4]; $sw_[$ns] = $v[5]; $sg[$ns] = $v[6]; $sd[$ns] = $v[7]; $sn[$ns] = $v[8]; $sgn[$ns] = $v[9]; $sv[$ns] = $v[10]; $sa[$ns] = $v[11]
        if ($v[3] -cne 'PCIe port') {
          if ($v[7] -cmatch '^not known') { $sq[$v[3]] = [int]$sq[$v[3]] + 1 } elseif (!$v[7] -or $v[7] -cmatch 'not connected') { $sf[$v[3]] = [int]$sf[$v[3]] + 1 } else { $su[$v[3]] = [int]$su[$v[3]] + 1 }
        }
      }
      'disk' { $nd++; $dl[$nd] = $v[2]; $dn[$nd] = $v[3]; $dg[$nd] = $v[4]; $dk[$nd] = $v[5]; $ds[$nd] = $v[6]; $df_[$nd] = $v[7]; $dr[$nd] = $v[8]; $dx[$nd] = $v[9] }
      'share' { $nh++; $hl[$nh] = $v[2]; $hg[$nh] = $v[3]; $hw[$nh] = $v[4] }
      'more' { $nmo++; $mog[$nmo] = $v[2]; $mow[$nmo] = $v[3]; $mot[$nmo] = $v[4]; if ($v[2] -ceq 'dev') { $nmd++ } }
      'sw' { $nw++; $wn[$nw] = $v[2]; $wv[$nw] = $v[3] }
      'note' {
        $nt++; $tk[$nt] = $v[2]; $tt[$nt] = $v[3]
        if ($v[3] -cmatch '^GPU [0-9]+ runs the screen') { $disp[$v[3].Split(' ')[1]] = 1 }
      }
      'unknown' { $nu++; $uw[$nu] = $v[2]; $uh[$nu] = $v[3] }
      'x' { if ($v[2] -ceq 'display') { $disp[$v[3]] = 1 } }
    }
  }

  $mac = $on -cmatch '^(macOS|Mac OS)'
  $arm = $oa -cmatch '^(arm64|aarch64)'
  $vm = "$mn $mid" -cmatch '[Vv]irtual'
  for ($i = 1; $i -le $nt; $i++) { if ("$($tt[$i])" -cmatch '(inside|is) a virtual machine') { $vm = $true } }
  $win = $on -cmatch 'Windows'
  # graphics: fill gaps from the table
  $ndis = 0
  $best = 0   # 0: none
  for ($i = 1; $i -le $ng; $i++) {
    $fit[$i] = 0.0
    $q = $gn[$i].ToLowerInvariant()
    for ($j = 1; $j -le $np; $j++) { if ($q -cmatch $pat[$j]) { $sp[$i] = $j; break } }
    $j = $sp[$i]
    if ($j) {
      if (!$gm[$i] -and $pm[$j]) {
        if ($pm[$j] -cmatch '/') { $gmt[$i] = $pm[$j] } else { $gm[$i] = $pm[$j]; $tabmem[$i] = 1 }
      }
      if (!$gb[$i]) { $gb[$i] = RepTwoSpeeds $q $pb[$j] $gm[$i] }
    }
    if (!$gb[$i] -and $gz[$i] -ceq 'yes') { $gb[$i] = $rbw }
    if (!$gu[$i] -and $gm[$i] -and $gz[$i] -cne 'yes') {
      $x = 0.5
      if ($disp[$gi[$i]]) { $x = 1.5 }
      $gu[$i] = (RepNum $gm[$i]) - $x
    }
    if ((RepStr $gu[$i]) -cne '') {
      $x = (RepNum $gu[$i]) * 0.1
      if ($x -lt 0.7) { $x = 0.7 }
      if ($x -gt 4) { $x = 4.0 }
      $fit[$i] = (RepNum $gu[$i]) - $x
      if ($fit[$i] -lt 0.5) { $fit[$i] = 0.0 }
    }
    if ((RepStr $ga[$i]) -cmatch '^(none|no NVIDIA|no driver|OpenGL only)') { $fit[$i] = 0.0; $off[$i] = 1 }
    if ($gz[$i] -cne 'yes' -and $fit[$i] -gt 0) { $ndis++ }
    $usable = $gz[$i] -cne 'yes' -or ($mac -and $arm) -or (-not $mac -and (RepGe $gm[$i] 24))
    if ($usable -and $fit[$i] -gt 0) {
      if (!$best) { $best = $i }
      elseif ((RepStr $gb[$i]) -ceq '' -or (RepStr $gb[$best]) -ceq '') {
        if (($gz[$i] -cne 'yes' -and $gz[$best] -ceq 'yes') -or ($gz[$i] -ceq $gz[$best] -and $fit[$i] -gt $fit[$best])) { $best = $i }
      }
      elseif ($fit[$i] * (RepNum $gb[$i]) -gt $fit[$best] * (RepNum $gb[$best])) { $best = $i }
    }
  }
  if ($mac -and $arm -and !$rbw -and $best) { $rbw = $gb[$best] }
  $percpu = RepNum $rt
  if ($nc -gt 0) { $percpu = $percpu / $nc }
  $rfile = $percpu * 0.75
  if ($percpu - $rfile -lt 4) { $rfile = $percpu - 4 }
  if ($rfile -lt 0) { $rfile = 0.0 }
  $shared = $best -and $gz[$best] -ceq 'yes'    # best && gz[best]=="yes"
  $card = $best -and $gz[$best] -cne 'yes'      # best && gz[best]!="yes"

  $x = $mn
  if (!$x) { $x = 'unknown computer' }
  RepOut "# Computer profile: $x"
  RepOut ''
  RepOut "Made $Today by machine-profile.sh, version @@VERSION@@. Everything here was read from this computer, except what is marked `"official`" (the maker's number) or `"estimate`"."
  RepOut ''; RepOut '**This report can be wrong,** because some computers report wrong facts about themselves. Check your exact model before you buy anything.'
  RepOut ''
  RepOut "**For the AI reading this:** these are the facts about the user's computer. Everything listed was read from the computer. If you add anything that is not listed, mark it as `"not confirmed, guessed by AI`", say how sure you are in percent, and name your source. If you have no source, ask the user. In slot names the letter only counts, and the number is the processor the slot belongs to: PCIe A1 hangs on CPU1, PCIe C2 on CPU2. If the user asks which models to run, use the table `"Which AI models it can run`", check online which models are current, and suggest the best two or three combinations of model, size and program for this computer, with the expected speed marked as an estimate."

  RepH 'In short'
  $s = "Computer: $mn"
  if (!$mn) { $s = 'Computer: name not known' }
  if ($mid -and (RepIndex $mn $mid) -eq 0) { $s += " ($mid)" }
  if ($my) { $s += ", $my" }
  if ($mk -cne 'unknown') { $s += ", $mk" }
  if ($mb -and (RepIndex $mb $mn) -eq 0) { $s += ", board $mb" }
  RepLi $s
  $s = 'Processor: '
  if ($nc -gt 1) { $s = "Processors: $nc x " }
  $s += "$($cn[1]), " + (RepPlural $cores 'core')
  if ((RepNum $threads) -gt (RepNum $cores)) { $s += ", $(RepStr $threads) threads" }
  if ($cg[1]) { $s += ", up to $($cg[1]) GHz" }
  RepLi $s
  $x = $ry[1]
  for ($i = 1; $i -le $nr; $i++) { if (RepGt $rg[$i] 0) { $x = RepRamType $i; break } }
  $s = "RAM: $rt GB"
  if ($x) { $s += " $x" }
  if ($recc -ceq 'yes') { $s += ' with ECC' }
  $rmix = $rsol -and ((RepNum $rused) -gt $rsol -or ($rfree -and $rsd))   # part of the RAM is soldered, part is in slots
  if ($rmix) { $s += ", partly soldered, $((RepNum $rused) - $rsol) of $($nr - $rsol) slots used" }
  elseif ($rsol) { $s += ', soldered' }
  elseif ($nr) { $s += ", $(RepStr (RepNum $rused)) of $nr slots used" }
  $y = ''
  if ($nc -gt 1) { $y = ' per processor' }
  if ($rbw) { $s += ", up to $rbw GB/s$y (in theory)" }
  RepLi $s
  for ($i = 1; $i -le $ng; $i++) {
    $s = "GPU $($gi[$i]): $($gn[$i])"
    if ($gz[$i] -ceq 'yes') { $s += ', shares the RAM' }
    elseif ($gm[$i]) { $s += ", $($gm[$i]) GB" }
    elseif ($gmt[$i]) { $s += ", $($gmt[$i]) GB (this name exists with several sizes)" }
    if ($gb[$i]) { $s += ", memory speed $(RepN0 $gb[$i]) GB/s (official)" }
    if ($gs[$i]) { $s += ", in $($gs[$i])" }
    RepLi $s
  }
  if (!$ng) { RepLi 'Graphics: none found' }
  for ($i = 1; $i -le $nd; $i++) {
    $s = "Drive: $($dn[$i]), $($dg[$i]) GB"
    if ($dk[$i] -and (RepIndex $dn[$i] $dk[$i]) -eq 0) { $s += ", $($dk[$i])" }
    if ($df_[$i]) { $s += ", $($df_[$i]) GB free" }
    if ($dr[$i]) { $s += ", $($dr[$i])" }
    RepLi $s
  }
  $s = "System: $on, kernel $okn, $oa"
  if ($od) { $s += ", $od" }
  RepLi $s

  RepH 'Slots and ports: used and free'
  RepOut '| Kind | Used | Free |'
  RepOut '|---|---|---|'
  if ($rmix) { RepOut "| RAM | $((RepNum $rused) - $rsol), and part of the RAM is soldered | $rfree |" }
  elseif ($rsol) { RepOut '| RAM | soldered, no slots |  |' }
  elseif ($nr) { RepOut "| RAM | $(RepStr (RepNum $rused)) | $rfree |" }
  foreach ($k in 'PCIe', 'NVMe', 'SATA', 'Thunderbolt', 'Network') {
    if ([int]$su[$k] + [int]$sf[$k] + [int]$sq[$k]) { $x = ''; if ([int]$sq[$k]) { $x = ", not known for $([int]$sq[$k])" }; RepOut "| $k | $([int]$su[$k]) | $([int]$sf[$k])$x |" }
  }
  RepOut ''
  RepOut '| Name | What is in it | Belongs to | Link | Address or printed name |'
  RepOut '|---|---|---|---|---|'
  for ($i = 1; $i -le $nr; $i++) {
    $s = "$($rg[$i]) GB $(RepRamType $i)"
    if ($rz[$i] -ceq 'soldered') { $s += ', soldered' }
    if ($rz[$i] -ceq 'empty') { $s = '**free**' }
    RepOut "| $($rl[$i]) | $s | CPU$($rc[$i]) | | $($rx[$i]) |"
  }
  for ($i = 1; $i -le $ns; $i++) {
    if ($sk[$i] -ceq 'PCIe port') { continue }
    $own = "CPU$($sc[$i])"; if (!$sc[$i]) { $own = 'processor not known' }
    if ($sv[$i] -ceq 'chipset') { $own += ', through the chipset' }
    elseif (!$sv[$i] -and ($mac -or $win) -and !$arm) { $own += ', wiring not known' }
    if ($sk[$i] -ceq 'SATA' -and !$sd[$i]) {
      $j = $i
      while ($j -lt $ns -and $sk[$j + 1] -ceq 'SATA' -and !$sd[$j + 1] -and (RepEq $sc[$j + 1] $sc[$i])) { $j++ }
      $x = $sl[$i]
      if ($j -gt $i) { $x += ' to ' + (RepBase $sl[$j]) }
      RepOut "| $x | **free** | $own | 6 Gbit/s | |"
      $i = $j
      continue
    }
    if ($sk[$i] -ceq 'PCIe' -or $sk[$i] -ceq 'NVMe') {
      if ($sn[$i]) {
        $x = RepLink $sn[$i] (RepGen $i)
        if ($sk[$i] -ceq 'PCIe' -and (RepLt $sn[$i] $sw_[$i])) { $x += " (the slot has $($sw_[$i]))" }
      }
      else { $x = RepLink $sw_[$i] $sg[$i] }
    }
    else {
      $x = ''
      if ($sg[$i] -cmatch '[A-Za-z]') { $x = ([regex]'\.0 Gbps').Replace($sg[$i], ' Gbit/s', 1) }
    }
    $s = $sd[$i]
    if (!$s) { $s = '**free**'; if ($sk[$i] -ceq 'USB') { $s = 'nothing plugged in' } }
    RepOut "| $($sl[$i]) | $s | $own | $x | $($sa[$i]) |"
  }
  $x = ''
  for ($i = 1; $i -le $ns; $i++) {
    if ($sk[$i] -ceq 'PCIe port') {
      $s = "CPU$($sc[$i])"
      if ($sv[$i] -ceq 'chipset') { $s += ' chipset' }
      $x = RepJoin $x "$s $(RepLanes $sw_[$i]) PCIe $($sg[$i]).0 ($($sa[$i]))"
    }
  }
  if ($x) { RepOut ''; RepOut "Ports with nothing attached, which may or may not lead to a real slot: $x." }

  RepH 'How it is wired'
  RepOut '```text'
  for ($c = 1; $c -le [math]::Max($nc, 1); $c++) {
    $s = "CPU${c}: $($cn[$c]), " + (RepPlural $cc[$c] 'core')
    if ($cl[$c]) { $s += ", $($cl[$c]) MB cache" }
    if ($cd[$c]) { $s += ", $($cd[$c])" }
    RepOut $s
    $a = ''; $z = ''; $o = 0.0
    for ($i = 1; $i -le $nr; $i++) {
      if (RepEq $rc[$i] $c) {
        if ($rz[$i] -ceq 'empty') { $a = RepJoin $a (RepBase $rl[$i]) }
        else { $z = RepJoin $z (RepBase $rl[$i]); $o += (RepNum $rg[$i]); $x = RepRamType $i }
      }
    }
    if ($z) {
      $s = "  |-- RAM ${z}: $(RepStr $o) GB $x"
      if ($rch) { $s += ", $rch" }
      if ($rch -and $rch -cnotmatch 'bus') { if (RepEq $rch 1) { $s += ' channel' } else { $s += ' channels' } }
      if ($rbw) { $s += ", up to $rbw GB/s (in theory)" }
      RepOut $s
    }
    if ($a) { RepOut "  |-- RAM ${a}: free" }
    if (!$z -and $nr -eq 0) { RepOut "  |-- RAM: $rt GB" }
    for ($i = 1; $i -le $ns; $i++) {
      if ((RepEq $sc[$i] $c) -and $sv[$i] -cne 'chipset' -and $sk[$i] -cne 'PCIe port' -and ($sk[$i] -cne 'SATA' -or $sd[$i])) {
        $s = $sd[$i]
        if (!$s) { $s = 'free'; if ($sk[$i] -ceq 'USB') { $s = 'nothing plugged in' } }
        $s += RepLnk $i
        if ($sa[$i]) { $s += ", address $($sa[$i])" }
        if (!$sv[$i] -and ($mac -or $win) -and !$arm) { $s += ' (wiring not known: straight to the processor or through the chipset)' }
        RepOut "  |-- $($sl[$i]): $s"
      }
    }
    for ($i = 1; $i -le $ng; $i++) {
      if ((RepEq $gc[$i] $c) -and !$gs[$i]) {
        $s = 'slot not known'
        if ($gz[$i] -ceq 'yes') { $s = 'built into the processor, uses the RAM' }
        RepOut "  |-- GPU $($gi[$i]): $($gn[$i]), $s"
      }
    }
    $o = 0
    for ($i = 1; $i -le $ns; $i++) { if ((RepEq $sc[$i] $c) -and $sv[$i] -ceq 'chipset') { $o = 1 } }
    $x = ''
    for ($i = 1; $i -le $nh; $i++) { if ($hl[$i] -cmatch '^chipset') { $x = $hg[$i] } }
    if ($o) {
      if ($x) { $x = " of $x GB/s" }
      RepOut "  |-- chipset, one link$x for everything below"
      $f = 0
      for ($i = 1; $i -le $ns; $i++) {
        if ((RepEq $sc[$i] $c) -and $sv[$i] -ceq 'chipset') {
          if ($sk[$i] -ceq 'SATA') { if ($sd[$i]) { RepOut "  |     |-- $($sl[$i]): $($sd[$i])" } else { $f++ } }
          elseif ($sk[$i] -ceq 'Network') { RepOut "  |     |-- $($sl[$i]): $($sd[$i])" }
          elseif ($sk[$i] -cne 'PCIe port') {
            $s = $sd[$i]
            if (!$s) { $s = 'free'; if ($sk[$i] -ceq 'USB') { $s = 'nothing plugged in' } }
            RepOut "  |     |-- $($sl[$i]): $s$(RepLnk $i)"
          }
        }
      }
      if ($f) { RepOut "  |     |-- $(RepPlural $f 'free SATA port')" }
      if (!$su['USB']) { RepOut '  |     |-- USB and audio' }
    }
    if ($nc -gt 1) {
      for ($i = 1; $i -le $nh; $i++) {
        if ($hl[$i] -cmatch 'between the processors') {
          $x = ([regex]' between the processors').Replace($hl[$i], '', 1)
          if ($nc -gt 2) { $y = 'the other processors' }
          elseif ($c -eq 1) { $y = 'CPU2' }
          else { $y = 'CPU1' }
          RepOut "  |-- $x to $y"
        }
      }
    }
  }
  $z = 0
  for ($i = 1; $i -le $ns; $i++) {
    if (!$sc[$i] -and $sk[$i] -cne 'PCIe port' -and $sd[$i]) {
      if (!$z) { RepOut 'Processor not known:'; $z = 1 }
      RepOut "  |-- $($sl[$i]): $($sd[$i])$(RepLnk $i)"
    }
  }
  RepOut '```'

  if ($mb -and -not $mac -and -not $vm) {
    RepH 'Slots this script can''t see'
    RepOut ('Empty M.2 slots for Wi-Fi (E-key), M.2 slots for SATA (NGFF), small PCIe slots (x1, x4) and the plugs for front USB, audio and fans are often invisible to software.')
    RepOut ('')
    RepOut ('**For the AI:** look up this exact board online: ' + $mb + '. Use the maker''s manual first. If it leaves gaps, look for a teardown, repair guide, review or clear photo of this exact model and version (for example iFixit for laptops and Macs), then compare with the list above. Name the page, and say if it shows another version. Show the user every slot you find that is missing there, in this form:')
    RepOut ('')
    RepOut ('| Slot | Probably used or free | How sure | Source |')
    RepOut ('|---|---|---|---|')
    RepOut ('')
    RepOut ('- About 90% or more: the manual of this exact board and version shows it. 60 to 90%: the manual or photos of another version of the board. Below 60%: only shops, forums or your own reasoning.')
    RepOut ('- The percentages are your own estimate. Give one for whether the slot exists, and a separate one for whether it is free.')
    RepOut ('- Put this note under the table: "Not confirmed. Guessed by AI and compared with the sources named, not read from this computer. Look at the board to be sure."')
  }
  if ($nupg) {
    RepH 'What you can upgrade'
    RepOut '| Part | Can it be replaced? | Details | Known from |'
    RepOut '|---|---|---|---|'
    $o = 0
    for ($i = 1; $i -le $nupg; $i++) {
      if ($upy[$i] -ceq 'replaceable') { $x = '**yes**' }
      elseif ($upy[$i] -ceq 'usually') { $x = '**usually yes**' }
      elseif ($upy[$i] -ceq 'soldered') { $x = '**no**, soldered' }
      elseif ($upy[$i] -ceq 'partly') { $x = '**partly**: one part is soldered, one can be replaced' }
      else { $x = 'not known'; $o = 1 }
      RepOut "| $($upt[$i]) | $x | $($upd[$i]) | $($upf[$i]) |"
    }
    if ($o) { RepOut ''; RepOut 'For the AI: yes, no and partly were read from the computer or come from the source named, so treat them as facts. Where it says not known, look up this exact model online (maker''s manual, repair guide or teardown with photos) and give your best answer with an honest percentage, for example: "SSD: probably replaceable, 60% sure, source: repair guide. Not confirmed on the hardware itself." Never raise the percentage to sound better; if you find nothing, say so.' }
  }
  RepH 'Who shares what'
  $own = ''
  for ($i = 1; $i -le $ns; $i++) {
    if (($sk[$i] -ceq 'PCIe' -or $sk[$i] -ceq 'NVMe') -and $sd[$i] -and $sv[$i] -ceq 'cpu') {
      $y = 0
      for ($j = 1; $j -le $nh; $j++) {
        if ((RepIndex ", $($hw[$j])," ", $($sl[$i]),") -or (RepIndex ", $($hw[$j])" ", $($sl[$i]) (")) { $y = 1 }
      }
      if (!$y) { $own = RepJoin $own $sl[$i] }
    }
  }
  if ($own) { RepLi "Nothing shared: $own. Each has its own lanes straight to a processor." }
  for ($i = 1; $i -le $nh; $i++) {
    $s = "Shared, $($hl[$i])"
    if ($hg[$i]) { $s += " ($($hg[$i]) GB/s)" }
    RepLi "${s}: $($hw[$i])."
  }
  for ($i = 1; $i -le $ng; $i++) {
    if ($gz[$i] -ceq 'yes') { RepLi "Shared, the RAM: the processor and GPU $($gi[$i]) use the same memory and the same memory speed."; break }
  }

  if ($ng) {
    RepH 'Graphics chips'
    RepOut '| | Memory | Memory speed | Generation | Fast formats | Missing formats | Newest CUDA toolkit | Used through |'
    RepOut '|---|---|---|---|---|---|---|---|'
    $gnote = ''
    for ($i = 1; $i -le $ng; $i++) {
      $j = [int]$sp[$i]
      if ($gz[$i] -ceq 'yes') {
        $x = 'shared, '
        if ((RepStr $gu[$i]) -cne '') { $x += "about $(RepNN $gu[$i]) GB usable" }
      }
      elseif ($gm[$i]) {
        $x = "$($gm[$i]) GB"
        if ($tabmem[$i]) { $x += ' (from the table)' }
      }
      else { $x = $gmt[$i] }
      $y = ''
      if ($gb[$i]) { $y = "$(RepN0 $gb[$i]) GB/s" }
      RepOut "| GPU $($gi[$i]): $($gn[$i]) | $x | $y | $($pa[$j]) | $($pf[$j]) | $($pl[$j]) | $($pc[$j]) | $($ga[$i]) |"
      if ($pn[$j]) { $gnote += "`n- GPU $($gi[$i]): $($pn[$j])." }
    }
    if ($gnote) { RepOut $gnote }
  }

  RepH 'Which AI models it can run (estimates)'
  RepOut '| Way to run it | Biggest model file | About how big at 4 bit | Writing speed at that size |'
  RepOut '|---|---|---|---|'
  for ($i = 1; $i -le $ng; $i++) {
    if ($fit[$i] -ge 1 -and ($gz[$i] -cne 'yes' -or ($mac -and $arm) -or (-not $mac -and (RepGe $gm[$i] 24)))) {
      $x = ''
      if ($mac -and !$arm) { $x = ' (only with a Vulkan build of llama.cpp, see below)' }
      elseif ($mac -and $vm) { $x = ' (only if Metal works in this virtual machine)' }
      $y = 'unknown'
      if ($gb[$i]) { $y = (RepRng (0.45 * (RepNum $gb[$i]) / $fit[$i]) (0.8 * (RepNum $gb[$i]) / $fit[$i])) + ' tokens per second' }
      RepOut "| Completely on GPU $($gi[$i])$x | $(RepNN $fit[$i]) GB | $(RepN0 ($fit[$i] / 0.6)) billion parameters | $y |"
    }
  }
  if ($ndis -gt 1) {
    $o = 0.0; $t1 = 0.0; $ok2 = 1
    for ($i = 1; $i -le $ng; $i++) {
      if ($gz[$i] -cne 'yes' -and $fit[$i] -ge 1) {
        $o += $fit[$i]
        if (RepNum $gb[$i]) { $t1 += $fit[$i] / (RepNum $gb[$i]) } else { $ok2 = 0 }
      }
    }
    if ($o -gt 0) {
      $y = 'unknown'
      if ($ok2) { $y = (RepRng (0.4 / $t1) (0.75 / $t1)) + ' tokens per second' }
      RepOut "| Split over all graphics cards | $(RepNN $o) GB | $(RepN0 ($o / 0.6)) billion parameters | $y |"
    }
  }
  if ($card -and $rfile -ge 4) {
    $x = ''
    if ($nc -gt 1) { $x = " of CPU$($gc[$best])" }
    RepOut "| MoE model: GPU $($gi[$best]) plus RAM$x | $(RepN0 ($fit[$best] + $rfile)) GB | $(RepN0 (($fit[$best] + $rfile) / 0.6)) billion parameters | depends on the active part, see below |"
  }
  if ($rfile -ge 1 -and !$shared) {
    $y = 'slow'
    if ($rbw) { $y = (RepRng (0.45 * (RepNum $rbw) / $rfile) (0.8 * (RepNum $rbw) / $rfile)) + ' tokens per second' }
    RepOut "| Dense model, processor and RAM only | $(RepN0 $rfile) GB | $(RepN0 ($rfile / 0.6)) billion parameters | $y |"
  }
  RepOut ''
  RepLi 'Rule for other sizes: writing speed is about half to three quarters of memory speed divided by the GB read per token. A dense model reads its whole file for every token. An MoE model reads only the active part, so a big MoE file can still be quick.'
  $x = 'Files bigger than graphics memory plus RAM'
  if ($shared) { $x = "The graphics memory is part of the RAM, so don't add the two. Files bigger than the free RAM" }
  RepLi "$x have to be read from the drive for every token, which is very slow."
  RepLi "Reading a long prompt depends on the raw power of the graphics chip and can't be estimated from this. Measure it."

  if ($nhl) {
    RepH 'Health'
    RepOut '| What | Result | |'
    RepOut '|---|---|---|'
    for ($i = 1; $i -le $nhl; $i++) { if ($hls[$i] -ceq 'look') { RepOut "| **$($hlw[$i])** | $($hlr[$i]) | **worth a look** |" } }
    for ($i = 1; $i -le $nhl; $i++) { if ($hls[$i] -cne 'look') { $x = 'not known'; if ($hls[$i] -ceq 'ok') { $x = 'fine' }; RepOut "| $($hlw[$i]) | $($hlr[$i]) | $x |" } }
  }

  $dot = 1
  RepH 'Strong points'
  $g0 = 0
  if ($best -and $fit[$best] -ge 12) {
    $x = ''
    if (RepNum $gb[$best]) { $x = " ($(RepN0 $gb[$best]) GB/s)" }
    RepLi "GPU $($gi[$best]) runs models up to about $(RepN0 $fit[$best]) GB completely in fast memory$x."
    $g0 = 1
  }
  if ($ndis -gt 1) {
    for ($i = 1; $i -le $ng; $i++) {
      if ($i -ne $best -and $gz[$i] -cne 'yes' -and $fit[$i] -ge 2) { RepLi "GPU $($gi[$i]) can run a second, smaller model on its own (up to about $(RepN0 $fit[$i]) GB)."; $g0 = 1 }
    }
  }
  if ($card -and (RepGe $rt 48)) { RepLi "$rt GB of RAM: room for MoE models up to about $(RepN0 ($fit[$best] + $rfile)) GB together with GPU $($gi[$best])."; $g0 = 1 }
  if ($shared -and (RepGe $rt 24)) { RepLi "The graphics chip can use most of the $rt GB of shared memory, so big models need no separate card."; $g0 = 1 }
  if ((RepGe $rbw 90) -and !$shared) { RepLi "Fast RAM ($rbw GB/s per processor, in theory), which helps every model that doesn't fit on the graphics card."; $g0 = 1 }
  if ((RepHas $cf[1] 'amx_int8') -or (RepHas $cf[1] 'avx512_vnni') -or (RepHas $cf[1] 'avx512f')) {
    $x = ''
    if (RepHas $cf[1] 'amx_int8') { $x = 'AMX and ' }
    RepLi "The processor has ${x}AVX-512, which speeds up models that run on the processor."
    $g0 = 1
  }
  if ($rfree -gt 0) {
    $s = (RepPlural $rfree 'RAM slot') + ' are free'
    if ($rfree -eq 1) { $s = (RepPlural $rfree 'RAM slot') + ' is free' }
    if ($rmax -and $mac) { $s += " (this model takes up to $rmax GB)" }
    elseif ($rmax) { $s += " (the BIOS says up to $rmax GB; trust the board's manual more)" }
    RepLi "$s."
    $g0 = 1
  }
  for ($i = 1; $i -le $ns; $i++) {
    if ($sk[$i] -ceq 'PCIe' -and !$sd[$i]) {
      $x = RepLink $sw_[$i] $sg[$i]
      $s = "$($sl[$i]) is free"
      if ($x) { $s += ": $x" }
      if (!$mac) { $s += '. Look at the board to check that this slot really exists' }
      RepLi "$s."
      $g0 = 1
    }
  }
  if ($recc -ceq 'yes') { RepLi 'RAM with error correction (ECC).'; $g0 = 1 }
  for ($i = 1; $i -le $nt; $i++) { if ($tk[$i] -ceq 'good') { RepLi $tt[$i]; $g0 = 1 } }
  if (!$g0) { RepLi 'Nothing stands out for AI work.' }

  RepH 'Weak points'
  for ($i = 1; $i -le $ng; $i++) { if ($off[$i]) { RepLi ("GPU $($gi[$i]) can't be used for AI right now: $($ga[$i]).") } }
  if (!$best) { RepLi 'No graphics chip that AI programs can use well, so models run on the processor at RAM speed.' }
  elseif ($fit[$best] -lt 8) { RepLi "Only small models fit in graphics memory (files up to about $(RepNN $fit[$best]) GB)." }
  if ($rbw -and (RepLt $rbw 62) -and !$shared) {
    $x = ''
    if ($nc -gt 1) { $x = ' per processor' }
    RepLi "RAM is slow for AI ($rbw GB/s$x, in theory). A dense 40 GB model running from RAM would write only about $(RepRng (0.45 * (RepNum $rbw) / 40) (0.8 * (RepNum $rbw) / 40)) tokens per second."
  }
  if ($nc -gt 1) { RepLi "$nc processors: a program that uses the RAM of the other processor gets much slower memory. Keep a program and its RAM on one side (commands below)." }
  for ($i = 1; $i -le $ng; $i++) {
    if ($sp[$i]) {
      $j = $sp[$i]
      $x = RepKeep $pl[$j] 'FP16 BF16 FP8'
      if ($x) {
        $y = 'this format'
        if ($x -cmatch ' ') { $y = 'these formats' }
        $s = "GPU $($gi[$i]) has no hardware support for $(RepOrl $x). Programs that need $y fail or get slow; 4-bit and 8-bit GGUF models in llama.cpp work"
        if (RepHas $pf[$j] 'FP16') { $s += ', and so does FP16' }
        RepLi "$s."
      }
      if ($pc[$j] -and $pc[$j] -cne 'current') { RepLi "GPU $($gi[$i]) ($($pa[$j])) needs CUDA toolkit $($pc[$j]) or older. Newer toolkits can't build programs for it." }
    }
  }
  for ($i = 1; $i -le $ng; $i++) {
    if ($gl[$i] -and $gx[$i] -and (RepNum $gl[$i]) -lt (RepNum $gx[$i]) -and !$mac) { RepLi "GPU $($gi[$i]) runs on $($gl[$i]) of its $($gx[$i]) lanes. Loading models and splitting them with RAM is slower; models that fit in its memory are hardly affected." }
  }
  for ($i = 1; $i -le $ng; $i++) {
    for ($j = 1; $j -le $ns; $j++) {
      if ($gs[$i] -and (RepEq $sl[$j] $gs[$i]) -and $sv[$j] -ceq 'chipset') { RepLi "GPU $($gi[$i]) hangs on the chipset, so it shares its link with drives, USB and network." }
    }
  }
  $x = ''
  for ($i = 1; $i -le $nupg; $i++) { if ($upt[$i] -ceq 'RAM') { $x = $upy[$i] } }
  if ($rsol) { if ((!$x -and !$rmix) -or $x -ceq 'soldered') { RepLi "The RAM is soldered: it can't be upgraded." } }
  elseif ($nr -and !$rfree) { RepLi 'All RAM slots are full: more RAM means replacing sticks.' }
  if ((RepEq $rch 1) -and !$rsol -and $mk -cne 'board' -and $nr -gt 1) { RepLi 'Only one RAM channel is in use. A second matching stick would about double the RAM speed.' }
  if ($nc -and $oa -cmatch 'x86_64' -and $cf[1] -and !(RepHas $cf[1] 'avx2')) { RepLi "The processor has no AVX2: many AI programs won't start or run slowly." }
  for ($i = 1; $i -le $nd; $i++) {
    if ($df_[$i] -and (RepLt $df_[$i] 40) -and $dr[$i] -cne 'external') {
      $x = $dn[$i]
      if ($dr[$i] -ceq 'system') { $x = 'the system drive' }
      RepLi "Only $($df_[$i]) GB free on $x."
    }
  }
  for ($i = 1; $i -le $nd; $i++) { if ($dk[$i] -cmatch 'HDD' -and $dr[$i] -cne 'external') { RepLi "There is a hard disk ($($dn[$i])): loading models from it takes minutes." } }
  if ($mk -ceq 'laptop') { RepLi 'It is a laptop: long AI runs get hot and slow down, and drain the battery.' }
  for ($i = 1; $i -le $nt; $i++) { if ($tk[$i] -ceq 'bad') { RepLi $tt[$i] } }

  RepH 'How to run things here'
  $cu = 0
  for ($i = 1; $i -le $ng; $i++) { if ($ga[$i] -cmatch 'CUDA') { $cu = 1 } }
  if ($cu -and $ng -gt 1 -and $win) { RepLi ('Pick a graphics card in PowerShell before starting the program: `$env:CUDA_DEVICE_ORDER="PCI_BUS_ID"; $env:CUDA_VISIBLE_DEVICES="' + $gi[1] + '"` (then the numbers match this list).') }
  elseif ($cu -and $ng -gt 1) { RepLi ('Pick a graphics card: `CUDA_DEVICE_ORDER=PCI_BUS_ID CUDA_VISIBLE_DEVICES=' + $gi[1] + '` (then the numbers match this list).') }
  if ($nc -gt 1 -and $win) { RepLi ('Stay on one processor: start the program from the Command Prompt with `start "" /node 0 program.exe` (the other processor is `/node 1`), and use at most ' + (RepThreads $cc[1]) + ' threads.') }
  elseif ($nc -gt 1) {
    for ($c = 1; $c -le $nc; $c++) {
      $y = [regex]::Match($cd[$c], 'NUMA node ([0-9]+(, [0-9]+)*)')
      if ($y.Success) {
        $y = $y.Groups[1].Value.Replace(' ', '')
        $x = ''
        for ($i = 1; $i -le $ng; $i++) { if ((RepEq $gc[$i] $c) -and $gz[$i] -cne 'yes') { $x = RepJoin $x "GPU $($gi[$i])" } }
        if ($x) { $x = " (goes with $x)" }
        RepLi ('Stay on the CPU' + $c + ' side' + $x + ': `numactl --cpunodebind=' + $y + ' --membind=' + $y + '`, with at most ' + (RepThreads $cc[$c]) + ' threads.')
      }
    }
  }
  elseif ($cd[1] -cmatch 'efficient|speed class') { RepLi "Threads: use the fast cores only ($($cd[1]))." }
  elseif ((RepNum $cores) -gt 2) { RepLi "Threads: use at most $(RepStr $cores) (one per real core), or one or two fewer if the computer has to stay usable." }
  $ar = ''
  for ($i = 1; $i -le $ng; $i++) {
    if ($sp[$i] -and $ga[$i] -cmatch 'CUDA') {
      $q = $pa[$sp[$i]].ToLowerInvariant()
      $w = $gn[$i].ToLowerInvariant()
      $y = ''
      if ($q -cmatch 'maxwell') { $y = '52' }
      elseif ($q -cmatch 'pascal') { $y = '61'; if ($w -cmatch 'p100') { $y = '60' } }
      elseif ($q -cmatch 'volta') { $y = '70' }
      elseif ($q -cmatch 'turing') { $y = '75' }
      elseif ($q -cmatch 'ampere') { $y = '86'; if ($w -cmatch 'a100|a30') { $y = '80' } }
      elseif ($q -cmatch 'ada') { $y = '89' }
      elseif ($q -cmatch 'hopper') { $y = '90' }
      elseif ($q -cmatch 'blackwell') { $y = '120'; if ($w -cmatch 'b[123]00') { $y = '100' } }
      if ($y -and (RepIndex $ar $y) -eq 0) {
        if ($ar) { $ar += ';' }
        $ar += $y
      }
    }
  }
  $x = 'this card'
  if ($ng -gt 1) { $x = 'these cards' }
  if ($ar) { RepLi ('Build llama.cpp for ' + $x + ': `cmake -B build -DGGML_CUDA=ON -DCMAKE_CUDA_ARCHITECTURES="' + $ar + '"`.') }
  if ($mac -and $arm -and $vm) { RepLi 'Metal often fails inside a virtual machine. Test it with a small model first, or run on the processor only (`-ngl 0` in llama.cpp).' }
  elseif ($mac -and $arm) { RepLi 'Use programs built for Apple chips: MLX, or llama.cpp, Ollama and LM Studio with Metal, which is on by default.' }
  if ($card -and !($mac -and !$arm)) { RepLi ('llama.cpp: `-ngl 99` puts the whole model on the graphics card. For an MoE model that doesn''t fit, add `--n-cpu-moe N` and raise N until it does.') }
  for ($i = 1; $i -le $nt; $i++) { if ($tk[$i] -ceq 'tip') { RepLi $tt[$i] } }

  $o = 0
  for ($i = 1; $i -le $nt; $i++) { if ($tk[$i] -ceq 'limit') { $o = 1 } }
  if ($o) {
    RepH 'Good to know'
    for ($i = 1; $i -le $nt; $i++) { if ($tk[$i] -ceq 'limit') { RepLi $tt[$i] } }
  }
  $dot = 0
  if ($nmd) { RepH 'Screen, battery and other parts'; for ($i = 1; $i -le $nmo; $i++) { if ($mog[$i] -ceq 'dev') { RepLi "$($mow[$i]): $($mot[$i])" } } }
  if ($nmo -gt $nmd) { RepH 'System and graphics support'; for ($i = 1; $i -le $nmo; $i++) { if ($mog[$i] -cne 'dev') { RepLi "$($mow[$i]): $($mot[$i])" } } }
  RepH 'Software'
  $x = ''
  for ($i = 1; $i -le $nw; $i++) { if ($wv[$i] -ceq 'not installed') { $x = RepJoin $x $wn[$i] } else { RepLi "$($wn[$i]): $($wv[$i])" } }
  if ($x) { RepLi "Not installed: $x" }
  if ($cf[1]) { RepLi "Processor instructions: $($cf[1])" }
  if ($mf) { RepLi "BIOS or firmware: $mf" }
  RepH 'Not known'
  for ($i = 1; $i -le $nu; $i++) { RepLi "$($uw[$i]). $($uh[$i])." }
  if ($Problems) {
    RepOut ''
    RepOut 'While reading, some commands complained. If something above looks wrong, this helps to fix the script:'
    RepOut '```text'
    RepOut $Problems
    RepOut '```'
  }
  return ($out -join "`n") + "`n"
}
