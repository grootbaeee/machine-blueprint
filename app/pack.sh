#!/bin/bash
# Packs the app as the downloads people get, into dist/ (or the folder in OUT).
#   pack.sh                     all four            pack.sh win32 x64     only one (linux x64, win32 x64, darwin arm64, darwin x64)
# Needs node. A Mac app is signed without a name: by codesign on a Mac, elsewhere by rcodesign (its path in RCODESIGN).
# The scan engine is always taken fresh from the folder above, and its version is the only one: app, PDF and file details use it.
cd "$(dirname "$0")" || exit 1; A=$PWD; N="Machine Blueprint"; D=${OUT:-$A/dist}; mkdir -p "$D"; O=$(mktemp -d) || exit 1; trap 'rm -rf "$O"' EXIT
PY=$(command -v python3 || command -v python); [ "${OS:-}" = Windows_NT ] && PY=python
ver() { sed -n '1,3s/^# machine-profile\.[a-z0-9]*, version \([^ ]*\).*/\1/p' "$1" | tr -d '\r'; }
V=$(ver ../machine-profile.sh); W=$(ver ../machine-profile.ps1)
[ -n "$V" ] && [ "$V" = "$W" ] || { echo "STOP: the two scripts have different versions: '$V' and '$W'. Build them again."; exit 1; }
for src in ../source ../profile-build; do [ -f "$src/VERSION" ] || continue
  [ "$(tr -d '\r\n' <"$src/VERSION")" = "$V" ] || { echo "STOP: the scripts are version $V, but $src/VERSION says $(cat "$src/VERSION"). Build them again."; exit 1; }
  for f in common/more.sh common/report.sh linux/collect_linux.sh mac/collect_mac.sh; do   # every line of the source has to be in the script
    "$PY" -I -c 'import sys; a,b,v=sys.argv[1:]; r=lambda f: open(f,encoding="utf-8",newline="").read().replace("\r",""); sys.exit(r(a).replace("@@VERSION@@",v).strip() not in r(b))' "$src/$f" ../machine-profile.sh "$V" || { echo "STOP: $src/$f is newer than machine-profile.sh. Build the scripts again."; exit 1; }; done
  for f in more.ps1 collect_windows.ps1 health.ps1; do
    "$PY" -I -c 'import sys; a,b,v=sys.argv[1:]; r=lambda f: open(f,encoding="utf-8",newline="").read().replace("\r",""); sys.exit(r(a).replace("@@VERSION@@",v).strip() not in r(b))' "$src/windows/$f" ../machine-profile.ps1 "$V" || { echo "STOP: $src/windows/$f is newer than machine-profile.ps1. Build the scripts again."; exit 1; }; done; done
mkdir -p engine && cp ../machine-profile.sh ../machine-profile.ps1 engine/ || exit 1
one() { local p=$1 a=$2 f=$3 t="$O/$N-$1-$2"
  node node_modules/@electron/packager/bin/electron-packager.mjs . "$N" --platform=$p --arch=$a --out="$O" --overwrite --app-version="${V%%-*}" --extra-resource=engine --icon="icon/icon" --ignore='^/(engine|dist|icon|pack.sh)($|/)' --prune=true >"$O/$p-$a.log" 2>&1 || { echo "$f failed"; tail -5 "$O/$p-$a.log"; return 1; }
  cp LICENSE "$t/Machine Blueprint license.txt" || { echo "$f license missing"; return 1; }
  if [ $p = darwin ]; then if command -v codesign >/dev/null; then codesign --force --deep --sign - "$t/$N.app"; else "${RCODESIGN:?path of rcodesign}" sign "$t/$N.app"; fi >"$O/sign-$a.log" 2>&1 || { echo "$f signing failed"; tail -5 "$O/sign-$a.log"; return 1; }; fi
  if [ $p = linux ]; then tar czf "$D/$f.new" -C "$O" "$N-$p-$a"; else "$PY" -I - "$t" "$D/$f.new" <<'P'
import os,sys,zipfile
src,out=sys.argv[1:]; base=os.path.dirname(src)
with zipfile.ZipFile(out,'w',zipfile.ZIP_DEFLATED,compresslevel=6) as z:
    for d,ds,fs in os.walk(src):
        for n in ds+fs:
            p=os.path.join(d,n); a=os.path.relpath(p,base)
            if os.path.islink(p):
                i=zipfile.ZipInfo(a); i.create_system=3; i.external_attr=(0o120777<<16); z.writestr(i,os.readlink(p))
            elif os.path.isfile(p): z.write(p,a)
P
  fi && mv "$D/$f.new" "$D/$f" && echo "$f ok, version $V"; }
name() { case "$1 $2" in "linux x64") echo machine-blueprint-linux-x64.tar.gz;; "win32 x64") echo machine-blueprint-windows-x64.zip;; "darwin arm64") echo machine-blueprint-mac-apple-chip.zip;; "darwin x64") echo machine-blueprint-mac-intel.zip;; *) return 1;; esac; }
if [ $# = 2 ]; then f=$(name "$1" "$2") || { echo "not known: $1 $2"; exit 1; }; one "$1" "$2" "$f"; exit; fi
bad=0; for x in "linux x64" "win32 x64" "darwin arm64" "darwin x64"; do one $x "$(name $x)" & done; for j in $(jobs -p); do wait "$j" || bad=1; done; exit $bad
