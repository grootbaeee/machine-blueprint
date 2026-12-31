#!/bin/bash
# Unpacks a finished download the way people do, starts it and clicks through it.   download.sh FILE RESULT-FOLDER
F=$1; R=$2; [ -f "$F" ] && mkdir -p "$R" || exit 1; T=$(mktemp -d); N="Machine Blueprint"; rm -f "$R/log.txt"
case $F in *.tar.gz) tar xzf "$F" -C "$T"; X="$T/$N-linux-x64/$N";;
  *windows*) powershell -NoProfile -Command "\$ProgressPreference='SilentlyContinue'; Expand-Archive -LiteralPath '$(cygpath -w "$F")' -DestinationPath '$(cygpath -w "$T")'"; X="$T/$N-win32-x64/$N.exe";;
  *) ditto -x -k "$F" "$T"; X=$(ls -d "$T/$N"-darwin-*/"$N.app"); codesign --verify --deep --strict "$X" || { echo "the signature is broken"; exit 1; }; X="$X/Contents/MacOS/$N";; esac
[ -f "$X" ] || { echo "the program is missing in $F"; exit 1; }
export BLUEPRINT_TEST=$R; [ "${OS:-}" = Windows_NT ] && BLUEPRINT_TEST=$(cygpath -w "$R")
if [ "$(uname -s)" = Linux ]; then x=""; [ -z "$DISPLAY$WAYLAND_DISPLAY" ] && x="xvfb-run -a"; $x "$X" ${CI:+--no-sandbox --disable-gpu} >/dev/null 2>&1 & else "$X" >/dev/null 2>&1 & fi; P=$!
for i in $(seq 240); do [ -s "$R/log.txt" ] && break; sleep 1; done; [ -s "$R/log.txt" ] || { echo "the app did not finish in 4 minutes"; kill $P 2>/dev/null; exit 1; }
wait $P; cat "$R/log.txt"; v=$(sed -n '2s/.*version \([^ ]*\).*/\1/p' "$(dirname "$0")/../../machine-profile.sh" | tr -d '\r'); bad=0
for w in "version: Version $v, always offline" "packed: true" "drawing: yes" "pdf bytes: " "ram button works: true" "upgrade off: true"; do grep -qF "$w" "$R/log.txt" || { echo "MISSING: $w"; bad=1; }; done
grep -q '^ERROR' "$R/log.txt" && bad=1; [ $bad = 0 ] && echo "PASS: $(basename "$F")"; exit $bad
