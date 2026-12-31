#!/bin/bash
# Puts the parts together into one file: ../machine-profile.sh
cd "$(dirname "$0")" || exit 1; tab=specs/gpus.txt; [ -s "$tab" ] || tab=common/gpus-start.txt; mac=mac/collect_mac.sh
B32=${OLD_BASH:-bash}   # set OLD_BASH to a bash 3.2 to check that Macs can read the result
for p in @@FACTS@@ @@REPORT@@; do [ "$(grep -o "$p" page/page.html | wc -l)" = 1 ] || { echo "page/page.html must hold $p exactly once"; exit 1; }; done
{ cat common/top.sh common/head.sh; echo; echo '# ===================== TABLE OF GRAPHICS CHIPS ====================='; echo '# name|memory GB/s|generation|fast formats|missing formats|newest CUDA toolkit|remark|memory GB. The first match wins.'; echo "gpu_table() { cat <<'TABLE'"; grep -v '^#' "$tab" | grep .; echo TABLE; echo '}'; echo; echo "board_table() { cat <<'TABLE'"; grep -v '^#' specs/boards.txt | grep .; echo TABLE; echo '}'; echo
  cat linux/collect_linux.sh; echo; [ -s "$mac" ] && cat "$mac" || echo 'collect_mac() { fact unknown "Everything" "The Mac part is not in this build"; }'; echo; cat common/health.sh; echo; cat common/more.sh; echo; cat common/report.sh; echo
  echo '# ===================== THE PAGE FOR --pdf ====================='; echo "page_html() { cat <<'MACHINE_PROFILE_PAGE'"; cat page/page.html; echo; echo MACHINE_PROFILE_PAGE; echo '}'; echo; cat common/main.sh; } | sed "s/@@VERSION@@/$(cat VERSION)/g" >../machine-profile.sh.new && "$B32" -n ../machine-profile.sh.new && mv ../machine-profile.sh.new ../machine-profile.sh && chmod +x ../machine-profile.sh && wc -lc ../machine-profile.sh
