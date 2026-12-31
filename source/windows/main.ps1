# ===================== PDF: PRINT THE PAGE WITH A BROWSER THAT IS ALREADY HERE =====================
function Get-MpFilledPage([string]$FactText, [string]$ReportText) {
  $a = $MpPage.IndexOf('@@FACTS@@'); $b = $MpPage.IndexOf('@@REPORT@@')
  $MpPage.Substring(0, $a) + $FactText.Replace('</', '<\/') + $MpPage.Substring($a + 9, $b - $a - 9) + $ReportText.Replace('</', '<\/') + $MpPage.Substring($b + 10)
}
function Get-MpFileUrl([string]$Path) {   # spaces, # and % and non-English letters become %XX
  $u = $Path.Replace('\', '/'); $lead = 'file:///'
  if ($u.StartsWith('//')) { $lead = 'file://' }
  $lead + ((@($u.Trim('/').Split('/')) | ForEach-Object { if ($_ -match '^[A-Za-z]:$') { $_ } else { [Uri]::EscapeDataString($_) } }) -join '/')
}
function Get-MpBrowsers {
  $seen = @{}; $list = @()
  $places = @('Microsoft\Edge\Application\msedge.exe', 'Google\Chrome\Application\chrome.exe', 'Chromium\Application\chrome.exe', 'BraveSoftware\Brave-Browser\Application\brave.exe', 'Vivaldi\Application\vivaldi.exe')
  $roots = @(${env:ProgramFiles(x86)}, $env:ProgramFiles, $env:ProgramW6432, $env:LOCALAPPDATA) | Where-Object { $_ }
  foreach ($p in $places) { foreach ($r in $roots) { $list += (Join-Path $r $p) } }
  foreach ($n in 'msedge.exe', 'chrome.exe', 'brave.exe', 'vivaldi.exe') {
    foreach ($k in 'HKCU:\SOFTWARE', 'HKLM:\SOFTWARE', 'HKLM:\SOFTWARE\WOW6432Node') {
      try { $i = Get-Item -LiteralPath "$k\Microsoft\Windows\CurrentVersion\App Paths\$n" -ErrorAction Stop; $v = [string]$i.GetValue(''); if ($v) { $list += [Environment]::ExpandEnvironmentVariables($v).Trim('"') } } catch { }
    }
  }
  foreach ($f in $list) { if (-not $seen.ContainsKey($f) -and (Test-Path -LiteralPath $f -PathType Leaf)) { $seen[$f] = 1; $f } }
}
function Get-MpOwnProcesses([string]$Mark) {   # only processes that carry the name of our private folder
  try { @(Get-CimInstance Win32_Process -OperationTimeoutSec 5 -ErrorAction Stop | Where-Object { $_.CommandLine -and $_.CommandLine.Contains($Mark) -and $_.ProcessId -ne $PID } | ForEach-Object { [int]$_.ProcessId }) } catch { @() }
}
function Test-MpPdf([string]$Path) {   # true when the file is complete
  try {
    $s = New-Object IO.FileStream($Path, [IO.FileMode]::Open, [IO.FileAccess]::Read, ([IO.FileShare]::ReadWrite -bor [IO.FileShare]::Delete))
    try { if ($s.Length -lt 64) { return $false }; [void]$s.Seek(-32, [IO.SeekOrigin]::End); $b = New-Object byte[] 32; $n = $s.Read($b, 0, 32); [Text.Encoding]::ASCII.GetString($b, 0, $n).Contains('%%EOF') } finally { $s.Dispose() }
  } catch { $false }
}
function Invoke-MpPrint([string]$Browser, [string]$Html, [string]$Target, [int]$Seconds) {
  $mark = 'machine-profile-' + [Guid]::NewGuid().ToString('N'); $dir = Join-Path ([IO.Path]::GetTempPath()) $mark; $p = $null
  try {
    [void][IO.Directory]::CreateDirectory($dir)
    $page = Join-Path $dir 'page.html'; $made = Join-Path $dir 'page.pdf'
    [IO.File]::WriteAllText($page, $Html)
    $i = New-Object Diagnostics.ProcessStartInfo
    $i.FileName = $Browser; $i.UseShellExecute = $false; $i.CreateNoWindow = $true; $i.RedirectStandardOutput = $true; $i.RedirectStandardError = $true; $i.WorkingDirectory = $dir
    $i.Arguments = '--headless --disable-gpu --no-first-run --no-default-browser-check --disable-extensions --disable-sync --disable-background-networking --disable-component-update --disable-breakpad ' +
      '"--host-resolver-rules=MAP * ~NOTFOUND" "--user-data-dir=' + (Join-Path $dir 'profile') + '" --no-pdf-header-footer --print-to-pdf-no-header "--print-to-pdf=' + $made + '" "' + (Get-MpFileUrl $page) + '"'
    $clock = [Diagnostics.Stopwatch]::StartNew(); $p = [Diagnostics.Process]::Start($i); $p.BeginOutputReadLine(); $p.BeginErrorReadLine()
    $left = 3; $look = 0
    while ($clock.Elapsed.TotalSeconds -lt $Seconds) {
      if (Test-MpPdf $made) { $left--; if ($p.HasExited -or $left -le 0) { break } }   # some browsers stay open after printing
      elseif ($p.HasExited) { $look++; if ($look % 4 -eq 0 -and @(Get-MpOwnProcesses $mark).Count -eq 0) { break } }   # Edge may hand over to a second process
      Start-Sleep -Milliseconds 400
    }
    if (-not (Test-MpPdf $made)) { return $false }
    try { [IO.File]::Copy($made, $Target, $true); return $true } catch { $script:MpLocked = $true; return $false }
  } catch { return $false }
  finally {
    if ($p) {
      try { if (-not $p.HasExited) { if ($PSVersionTable.PSVersion.Major -ge 7) { $p.Kill($true) } else { & "$env:SystemRoot\System32\taskkill.exe" /T /F /PID $p.Id 2>&1 | Out-Null }; [void]$p.WaitForExit(3000) } } catch { }
      foreach ($o in @(Get-MpOwnProcesses $mark)) { Stop-Process -Id $o -Force -ErrorAction SilentlyContinue }
    }
    for ($n = 0; $n -lt 15 -and [IO.Directory]::Exists($dir); $n++) { try { [IO.Directory]::Delete($dir, $true) } catch { Start-Sleep -Milliseconds 300 } }
  }
}
function Write-MpPdf([string]$FactText, [string]$ReportText) {
  $here = [string](Get-Location -PSProvider FileSystem).ProviderPath; $target = Join-Path $here 'machine-profile.pdf'; $page = Get-MpFilledPage $FactText $ReportText
  try { [IO.File]::WriteAllText((Join-Path $here 'machine-profile.html'), $page) } catch { 'Could not write machine-profile.html in this folder.'; return }
  'Saved machine-profile.html in this folder.'
  $clock = [Diagnostics.Stopwatch]::StartNew(); $found = @(Get-MpBrowsers)
  foreach ($b in $found) {
    $t = 40 - [int]$clock.Elapsed.TotalSeconds; if ($t -le 3) { break }   # 25 seconds at most for one, so that time is left for a second browser
    if (Invoke-MpPrint $b $page $target ([Math]::Min($t, 25))) { 'Saved machine-profile.pdf in this folder.'; return }
    if ($script:MpLocked) { 'machine-profile.pdf could not be replaced. Close it if it is open, then run this again.'; return }
  }
  $(if ($found.Count) { 'The browser on this computer did not make the PDF' } else { 'No browser that can make the PDF by itself was found' }) + ': open machine-profile.html and choose Print, then Save as PDF.'
  if (Test-Path -LiteralPath $target) { 'The machine-profile.pdf in this folder is from an earlier run.' }
}

# ===================== BOARDS WITH CHECKED LIMITS =====================
function Set-MpBoard([string[]]$Lines) {   # adds what the maker says about a known computer, in place of the BIOS number
  $k = $null; $b = ''; $cpu = ''; $have = 0.0; $inv = [Globalization.CultureInfo]::InvariantCulture
  foreach ($l in $Lines) {
    $f = $l.Split("`t")
    if ($f[0] -eq 'machine' -and $f.Count -gt 4) { $b = $f[2] + ' ; ' + $f[4] }
    if ($f[0] -eq 'cpu' -and -not $cpu -and $f.Count -gt 2) { $cpu = $f[2] }
    if ($f[0] -eq 'ramtotal' -and $f.Count -gt 1) { [void][double]::TryParse($f[1], [Globalization.NumberStyles]::Float, $inv, [ref]$have) }
  }
  $b = "$b ; $cpu ;".ToLowerInvariant()
  foreach ($t in $BoardTable) { $c = $t.Split('|'); if (-not $k -and $c.Count -ge 5 -and $b -match $c[0]) { $k = $c } }
  if (-not $k) { return $Lines }
  $top = $k[1]; if ($top -and $have -gt [double]($top -replace '^.* ', '')) { $top = '' }   # it already holds more than the list says: the list is wrong
  foreach ($l in $Lines) {
    $f = $l.Split("`t"); $ram = $f[0] -eq 'upgrade' -and $f[1] -eq 'RAM' -and $f.Count -gt 3
    if ($top) {
      if ($f[0] -eq 'ramtotal' -and $f.Count -gt 5 -and $top -match '^[0-9]+$') { $f[5] = $top }
      if ($f[0] -eq 'unknown' -and $f[1] -like 'Most RAM the board takes*') { continue }
      if ($ram -and $f[2] -ne 'soldered') {
        if ($f[2] -eq 'unknown') { if ($k[2] -eq '1') { $f[2] = 'partly'; $f[3] = '1 slot' } else { $f[2] = 'replaceable'; $f[3] = "$($k[2]) slots" } }
        $v = ''; if ($top -match ' ') { $v = ', depending on the version,' }
        $f[3] = ($f[3] -replace ", (most GB not known: the BIOS number is wrong here, so look up the board|the BIOS claims up to [0-9.]+ GB, check the maker's manual)$", '') + ", up to $top GB$v according to $($k[3])"
      }
    }
    if ($ram -and $k[2] -eq '0' -and $f[2] -eq 'unknown') { $f[2] = 'soldered'; $f[3] = "soldered, according to $($k[3])" }
    $f -join "`t"
  }
  if ($k[4]) { "note`tlimit`t$($k[4]) ($($k[3]))" }
}

# ===================== START =====================
$Error.Clear()
$ErrorActionPreference = 'SilentlyContinue'
$MpFacts = @(Set-MpBoard @(Get-MachineFacts))
$MpProblems = ''
if ($MpFacts.Count -lt 3) { $MpProblems = (@($Error | Select-Object -First 8 | ForEach-Object { if ($env:USERPROFILE) { ([string]$_) -replace [regex]::Escape($env:USERPROFILE), '~' } else { [string]$_ } }) -join "`n") }
$MpFacts += @(Get-MpHealth)
if ($NoUpgrade) { $MpFacts = @($MpFacts | Where-Object { $_ -notmatch '^upgrade\t' }) }
if ($Facts) { $MpFacts | Where-Object { $_ -notmatch '^x\t' }; return }
$MpText = Write-MachineReport -Facts $MpFacts -Table $GpuTable -Today ((Get-Date).ToString('yyyy-MM-dd', [Globalization.CultureInfo]::InvariantCulture)) -Problems $MpProblems
if ($Page) { [IO.File]::WriteAllText((Join-Path (Get-Location -PSProvider FileSystem).ProviderPath 'machine-profile.html'), (Get-MpFilledPage ((@($MpFacts | Where-Object { $_ -notmatch '^x\t' })) -join "`n") $MpText)); return }   # for the app: only the page
if ($Pdf) { Write-MpPdf ((@($MpFacts | Where-Object { $_ -notmatch '^x\t' })) -join "`n") $MpText; return }
$MpText
if (-not $NoFile) {
  try { [IO.File]::WriteAllText((Join-Path (Get-Location -PSProvider FileSystem).ProviderPath 'machine-profile.md'), $MpText); Write-Host '(Saved as machine-profile.md in this folder.)' } catch { Write-Host '(Could not save a copy in this folder.)' }
}
