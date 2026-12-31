#!/bin/bash
# Puts the Windows parts together into one file: ../machine-profile.ps1
cd "$(dirname "$0")" || exit 1; w=windows; for f in collect_windows.ps1 report.ps1; do [ -s $w/$f ] || { echo "missing: $w/$f"; exit 1; }; done
for p in @@FACTS@@ @@REPORT@@; do [ "$(grep -o "$p" page/page.html | wc -l)" = 1 ] || { echo "page/page.html must hold $p exactly once"; exit 1; }; done
if LC_ALL=C grep -nP '[^\x00-\x7F]' page/page.html | cut -c1-160 | head -3 | grep .; then echo "page/page.html is not pure ASCII (lines above); write such characters as &#...; or \\u...."; exit 1; fi
if grep -n "^'@" page/page.html; then echo "page/page.html: no line may start with '@ (it would end the PowerShell text)"; exit 1; fi
{ cat $w/top.ps1; echo; echo '# ===================== TABLE OF GRAPHICS CHIPS ====================='; echo "\$GpuTable = @'"; grep -v '^#' specs/gpus.txt | grep .; echo "'@ -split \"\`r?\`n\""; echo; echo "\$BoardTable = @'"; grep -v '^#' specs/boards.txt | grep .; echo "'@ -split \"\`r?\`n\""; echo; cat $w/collect_windows.ps1; echo; cat $w/health.ps1; echo; cat $w/more.ps1; echo; sed "s/by machine-profile\.sh/by machine-profile.ps1/" $w/report.ps1; echo; echo '# ===================== THE PAGE FOR -Pdf ====================='; echo "\$MpPage = @'"; cat page/page.html; echo; echo "'@"; echo; cat $w/main.ps1; } > ../machine-profile.ps1.new
if LC_ALL=C grep -nP '[^\x00-\x7F]' ../machine-profile.ps1.new | head -3 | grep .; then echo "not pure ASCII"; exit 1; fi
sed "s/@@VERSION@@/$(cat VERSION)/g; s/\r$//; s/\$/\r/" ../machine-profile.ps1.new > ../machine-profile.ps1 && rm ../machine-profile.ps1.new && wc -lc ../machine-profile.ps1
