#!/bin/bash
# Packs the app for Linux, Windows and both kinds of Mac into dist/. Usage: pack.sh WORKFOLDER RCODESIGN  (needs node in PATH)
cd "$(dirname "$0")" || exit 1; A=$PWD; O=$1; R=$2; N="Machine Blueprint"
one() { local p=$1 a=$2 f=$3
  node_modules/.bin/electron-packager . "$N" --platform=$p --arch=$a --out="$O" --overwrite --extra-resource=engine --icon="$A/icon/icon" --ignore='^/(engine|test|dist|icon|pack.sh)($|/)' --prune=true >"$O/$p-$a.log" 2>&1 || { echo "$f failed"; return 1; }
  cp "$A/LICENSE" "$O/$N-$p-$a/Machine Blueprint license.txt" || { echo "$f license missing"; return 1; }
  [ $p != darwin ] || "$R" sign "$O/$N-$p-$a/$N.app" >"$O/sign-$a.log" 2>&1 || { echo "$f signing failed"; return 1; }
  if [ $p = linux ]; then tar czf "$A/dist/$f" -C "$O" "$N-$p-$a"; else python3 -I - "$O/$N-$p-$a" "$A/dist/$f.new" <<'P' && mv "$A/dist/$f.new" "$A/dist/$f"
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
  fi && echo "$f ok"; }
one linux x64 machine-blueprint-linux-x64.tar.gz & one win32 x64 machine-blueprint-windows-x64.zip & one darwin arm64 machine-blueprint-mac-apple-chip.zip & one darwin x64 machine-blueprint-mac-intel.zip & wait
