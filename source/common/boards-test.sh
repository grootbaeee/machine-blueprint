#!/bin/bash
# Checks specs/boards.txt: names as real computers report them must hit the right line, similar names must not. The shell and the PowerShell version must agree.
#   bash boards-test.sh        needs pwsh in PWSH for the second half; AWK and OLD_BASH can name other versions
cd "$(dirname "$0")/.." || exit 1; T=$(mktemp -d); bad=0
{ sed -n '/^mp_boards() {/,/^}/p' common/main.sh; echo "board_table() { grep -v '^#' specs/boards.txt | grep .; }"; } >"$T/f.sh"
# name | board | processor | GB inside | state before | want: state, part of the text, part of the note ("-" = no change)
cat >"$T/cases" <<'X'
LENOVO ThinkPad T480 (20L5CTO1WW)|LENOVO 20L5CTO1WW, version SDK0J40697 WIN|Intel Core i5-8350U|16|replaceable|replaceable|up to 32 GB according to Lenovo|mobile network card
LENOVO ThinkPad T480s (20L7001SUS)|LENOVO 20L7001SUS|Intel Core i5-8350U|16|replaceable|replaceable|-|-
LENOVO ThinkPad T14 Gen 1 (20UD0013US)|LENOVO 20UD0013US|AMD Ryzen 5 PRO 4650U|16|partly|partly|up to 24 or 32 GB, depending on the version, according to Lenovo|-
LENOVO ThinkPad T14 Gen 1 (20S0002PUS)|LENOVO 20S0002PUS|Intel Core i5-10210U|16|partly|partly|up to 40 or 48 GB|-
LENOVO ThinkPad T14s Gen 1 (20UH001AUS)|LENOVO 20UH001AUS|AMD Ryzen 5 PRO 4650U|16|unknown|unknown|-|-
LENOVO ThinkPad T14 Gen 4 (21K3000AUS)|LENOVO 21K3000AUS|AMD Ryzen 5 PRO 7540U|16|unknown|soldered|soldered, according to Lenovo|-
LENOVO ThinkPad T14 Gen 4 (21HD000AUS)|LENOVO 21HD000AUS|Intel Core i5-1335U|16|unknown|unknown|-|-
LENOVO ThinkPad T14 Gen 5 (21MC000AUS)|LENOVO 21MC000AUS|AMD Ryzen 5 PRO 8540U|16|unknown|replaceable|2 slots, up to 64 GB according to Lenovo|-
LENOVO Yoga 7 2-in-1 14IML9 (83DJ)|LENOVO LNVNB161216|Intel Core Ultra 7 155H|16|unknown|soldered|soldered, according to Lenovo|M.2 2242
Dell Inc. Latitude 3410|Dell Inc. 0ABCDE, version A00|Intel Core i5-10210U|8|replaceable|replaceable|up to 32 GB according to Dell|-
Dell Inc. Inspiron 5509|Dell Inc. 0ABCDE, version A00|Intel Core i5-1135G7|8|replaceable|replaceable|up to 32 GB according to Dell|-
Alienware m15 R3|Alienware 0ABCDE, version A00|Intel Core i7-10750H|16|unknown|soldered|soldered, according to Dell|-
HP ProBook 450 15.6 inch G10 Notebook PC|HP 8B2F, version KBC Version 40.2C.00|Intel Core i5-1335U|8|replaceable|replaceable|up to 32 GB according to HP|-
ASUSTeK COMPUTER INC. ASUS Zenbook 14 UX3405MA_UX3405MA|ASUSTeK COMPUTER INC. UX3405MA, version 1.0|Intel Core Ultra 7 155H|16|unknown|soldered|soldered, according to ASUS|-
ASUSTeK COMPUTER INC. ASUS TUF Gaming A15 FA507NU_FA507NU|ASUSTeK COMPUTER INC. FA507NU, version 1.0|AMD Ryzen 7 7735HS|16|replaceable|replaceable|up to 32 GB according to ASUS|-
ASUSTeK COMPUTER INC. ASUS TUF Gaming A15 FA507NU_FA507NU|ASUSTeK COMPUTER INC. FA507NU, version 1.0|AMD Ryzen 7 7735HS|64|replaceable|replaceable|-|-
ASUSTeK COMPUTER INC. ASUS TUF Gaming A15 FA507NVR_FA507NVR|ASUSTeK COMPUTER INC. FA507NVR, version 1.0|AMD Ryzen 7 7435HS|16|replaceable|replaceable|up to 64 GB according to ASUS|-
ASUS System Product Name|ASUSTeK COMPUTER INC. PRIME X870-P, version Rev 1.xx|AMD Ryzen 7 9700X|32|replaceable|replaceable|up to 256 GB according to ASUS|slots PCIEX16(G4)_1 and _2
ASUS System Product Name|ASUSTeK COMPUTER INC. PRIME X870-P WIFI, version Rev 1.xx|AMD Ryzen 7 9700X|32|replaceable|replaceable|up to 256 GB according to ASUS|PCIEX16(G4)_2 and _3
ASUS System Product Name|ASUSTeK COMPUTER INC. PRIME Z790-P WIFI D4, version Rev 1.xx|Intel Core i5-13600K|32|replaceable|replaceable|up to 128 GB according to ASUS|-
ASUS System Product Name|ASUSTeK COMPUTER INC. PRIME Z790-P WIFI|Intel Core i5-13600K|32|replaceable|replaceable|up to 192 GB according to ASUS|-
ASUS System Product Name|ASUSTeK COMPUTER INC. ROG STRIX B550-F GAMING WIFI II, version Rev X.0x|AMD Ryzen 5 5600X|32|replaceable|replaceable|up to 128 GB according to ASUS|SATA ports 5 and 6
ASUS System Product Name|ASUSTeK COMPUTER INC. ROG STRIX B550-F GAMING, version Rev X.0x|AMD Ryzen 5 5600X|32|replaceable|replaceable|-|-
HUANANZHI X99-T8D|HUANANZHI X99-T8D, version V2.6|Intel Xeon E5-2696 v4|128|replaceable|replaceable|up to 256 GB according to the maker's manual|-
X
n=0; while IFS='|' read -r name board cpu gb st w1 w2 w3; do n=$((n+1)); d="2 slots, the BIOS claims up to 999 GB, check the maker's manual"; [ "$st" = unknown ] && d="look up the exact model"
  printf 'machine\tlaptop\t%s\t\t%s\tx\t\ncpu\t1\t%s\t4\t8\t\t\t\t\nramtotal\t%s\t2\t\tyes\t999\nupgrade\tRAM\t%s\t%s\tread from this computer\n' "$name" "$board" "$cpu" "$gb" "$st" "$d" >"$T/in.$n"
  printf '%s|%s|%s\n' "$w1" "$w2" "$w3" >"$T/want.$n"; done <"$T/cases"
check() { # folder ending
  for i in $(seq $n); do IFS='|' read -r w1 w2 w3 <"$T/want.$i"; u=$(grep '^upgrade' "$T/$1.$i"); o=$(grep '^note' "$T/$1.$i"); ok=1
    [ "$(printf '%s' "$u" | cut -f3)" = "$w1" ] || ok=0; if [ "$w2" = - ]; then case $u in *"according to"*) ok=0;; esac; else case $u in *"$w2"*) ;; *) ok=0;; esac; fi
    if [ "$w3" = - ]; then [ -z "$o" ] || ok=0; else case $o in *"$w3"*) ;; *) ok=0;; esac; fi
    [ $ok = 1 ] || { echo "WRONG ($1): $(cut -f3 "$T/in.$i" | head -1)"; echo "  $u"; echo "  $o"; bad=1; }; done; }
for i in $(seq $n); do "${OLD_BASH:-bash}" -c '. "$1"; mp_boards' x "$T/f.sh" <"$T/in.$i" >"$T/sh.$i"; done; check sh
P=${PWSH:-$(command -v pwsh)}; if [ -n "$P" ]; then
  { echo "\$BoardTable = @(Get-Content specs/boards.txt | Where-Object { \$_ -and \$_ -notmatch '^#' })"; sed -n '/^function Set-MpBoard/,/^}/p' windows/main.ps1; echo "[Threading.Thread]::CurrentThread.CurrentCulture = 'de-DE'; 1..$n | ForEach-Object { [IO.File]::WriteAllText(\"$T/ps.\$_\", ((Set-MpBoard @([IO.File]::ReadAllLines(\"$T/in.\$_\"))) -join \"\`n\") + \"\`n\") }"; } >"$T/r.ps1"
  "$P" -NoProfile -File "$T/r.ps1"; check ps; for i in $(seq $n); do cmp -s "$T/sh.$i" "$T/ps.$i" || { echo "shell and PowerShell differ: $i"; diff "$T/sh.$i" "$T/ps.$i"; bad=1; }; done; else echo "(PowerShell half skipped)"; fi
[ $bad = 0 ] && echo "PASS: $n computers against the maker's list"; exit $bad
