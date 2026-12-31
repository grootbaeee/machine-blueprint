# ===================== PDF: PRINT THE PAGE WITH A BROWSER THAT IS ALREADY HERE =====================
mp_fill() { # facts report: the page with both texts filled in
  local p a b c; p=$(page_html); a=${p%%@@FACTS@@*}; b=${p#*@@FACTS@@}; c=${b#*@@REPORT@@}; b=${b%%@@REPORT@@*}
  printf '%s' "$a"; printf '%s\n' "$1" | grep -v "^x$T" | sed 's#</#<\\/#g'; printf '%s' "$b"; printf '%s\n' "$2" | sed 's#</#<\\/#g'; printf '%s\n' "$c"
}
mp_url() { # path -> file:// address, byte by byte because the locale is C
  local s=$1 o= c i n; n=${#s}
  for ((i=0;i<n;i++)); do c=${s:i:1}; case $c in [a-zA-Z0-9/._~-]) o=$o$c;; *) printf -v c '%d' "'$c"; printf -v c '%%%02X' $((c & 255)); o=$o$c;; esac; done
  printf 'file://%s' "$o"
}
mp_real() { # follows links, also where readlink has no -f
  local p=$1 l n=0; while [ -L "$p" ] && [ $n -lt 20 ]; do l=$(readlink "$p"); case $l in /*) p=$l;; *) p=${p%/*}/$l;; esac; n=$((n+1)); done; printf '%s\n' "$p"
}
mp_browsers() { # one line each: kind, TAB, program or app id
  local n p d r seen='
'
  if [ "$(uname -s)" = Darwin ]; then
    for n in "Google Chrome" "Microsoft Edge" Chromium "Brave Browser" Vivaldi; do for d in /Applications "$HOME/Applications"; do
      p="$d/$n.app/Contents/MacOS/$n"; [ -x "$p" ] && printf 'plain\t%s\n' "$p"; done; done; return 0
  fi
  for n in google-chrome google-chrome-stable chrome chromium chromium-browser microsoft-edge microsoft-edge-stable brave-browser brave vivaldi vivaldi-stable chrome-headless-shell; do
    p=$(type -P "$n"); [ -n "$p" ] || { p=/snap/bin/$n; [ -x "$p" ] || continue; }
    case $p in /*) ;; *) p=$PWD/$p;; esac
    r=$(mp_real "$p"); d=plain
    case $p:$r in /snap/bin/*|*:*/snap) d=snap; r=/snap/bin/${p##*/};; esac
    if [ $d = plain ] && [ "$(head -c 2 "$r" 2>/dev/null | tr -d '\0')" = '#!' ]; then   # Ubuntu's chromium-browser is a small script that starts the snap
      n=$(sed -n 's#.*\(/snap/bin/[a-z-]*\).*#\1#p' "$r" 2>/dev/null | head -1); [ -n "$n" ] && { [ -x "$n" ] || continue; d=snap; r=$n; p=$n; }
    fi
    case $seen in *"
$r
"*) continue;; esac; seen="$seen$r
"
    printf '%s\t%s\n' $d "$p"
  done
  type -P flatpak >/dev/null || return 0
  for n in com.google.Chrome org.chromium.Chromium com.microsoft.Edge com.brave.Browser com.vivaldi.Vivaldi; do
    if [ -d "/var/lib/flatpak/app/$n" ] || [ -d "$HOME/.local/share/flatpak/app/$n" ]; then printf 'flatpak\t%s\n' "$n"; fi
  done
}
MP_DIR=; MP_PID=
mp_clean() { # stops our own browser, found by its process group and by its private profile folder, and removes that folder
  local n l
  if [ -n "$MP_PID" ]; then kill -TERM -- "-$MP_PID" 2>/dev/null; n=0; while kill -0 -- "-$MP_PID" 2>/dev/null && [ $n -lt 10 ]; do sleep 0.2; n=$((n+1)); done; kill -KILL -- "-$MP_PID" 2>/dev/null; wait "$MP_PID" 2>/dev/null; fi
  if [ -n "$MP_DIR" ]; then
    ps -A -ww -o pid= -o args= 2>/dev/null | while read -r n l; do case $l in *"$MP_DIR/profile"*) [ "$n" = $$ ] || kill -KILL "$n" 2>/dev/null;; esac; done
    n=0; while ! rm -rf "$MP_DIR" 2>/dev/null && [ $n -lt 10 ]; do sleep 0.2; n=$((n+1)); done
  fi
  MP_PID=; MP_DIR=
}
mp_done() { [ "$(tail -c 32 "$MP_DIR/page.pdf" 2>/dev/null | tr -d '\0' | grep -c '%%EOF')" != 0 ]; }
mp_print() { # kind program seconds: page.html -> machine-profile.pdf
  local kind=$1 prog=$2 end=$((SECONDS+$3)) base=${TMPDIR:-/tmp} left=3 ok=1; local run
  case $kind in   # snap and flatpak browsers see only a few folders; these they can always use
    snap) base=$HOME/snap/${prog##*/}/common; mkdir -p "$base" 2>/dev/null; run=("$prog");;
    flatpak) base=$HOME/.var/app/$prog/cache; mkdir -p "$base" 2>/dev/null; run=(flatpak run --die-with-parent "$prog");;
    *) run=("$prog");;
  esac
  MP_DIR=$(mktemp -d "${base%/}/machine-profile.XXXXXX" 2>/dev/null); [ -n "$MP_DIR" ] || return 1
  case $MP_DIR in /*) ;; *) MP_DIR=$PWD/$MP_DIR;; esac
  cat machine-profile.html >"$MP_DIR/page.html" 2>/dev/null || { mp_clean; return 1; }
  set -m   # gives the browser its own process group, so that it can be stopped as a whole
  "${run[@]}" --headless --disable-gpu --no-first-run --no-default-browser-check --disable-extensions --disable-sync --disable-background-networking \
    --disable-component-update --disable-breakpad --password-store=basic --use-mock-keychain '--host-resolver-rules=MAP * ~NOTFOUND' \
    "--user-data-dir=$MP_DIR/profile" --no-pdf-header-footer --print-to-pdf-no-header "--print-to-pdf=$MP_DIR/page.pdf" "$(mp_url "$MP_DIR/page.html")" </dev/null >/dev/null 2>&1 &
  MP_PID=$!; set +m
  while kill -0 "$MP_PID" 2>/dev/null && [ $SECONDS -lt $end ]; do   # some browsers stay open after printing
    if mp_done; then left=$((left-1)); [ $left -gt 0 ] || break; fi; sleep 0.4; done
  if mp_done && cp "$MP_DIR/page.pdf" machine-profile.pdf.new 2>/dev/null && mv -f machine-profile.pdf.new machine-profile.pdf 2>/dev/null; then ok=0; else rm -f machine-profile.pdf.new; fi
  mp_clean; return $ok
}
mp_pdf() { # facts report
  local list kind prog end=$((SECONDS+40)) t
  if ! { mp_fill "$1" "$2" >machine-profile.html; } 2>/dev/null; then echo "Could not write machine-profile.html in this folder." >&2; return 1; fi
  echo "Saved machine-profile.html in this folder."
  trap 'mp_clean; trap - EXIT; exit 130' INT TERM HUP; trap mp_clean EXIT
  list=$(mp_browsers)
  while IFS=$T read -r kind prog <&3; do
    [ -n "$prog" ] || continue; t=$((end-SECONDS)); [ $t -gt 3 ] || break; [ $t -le 25 ] || t=25   # time is left for a second browser
    if mp_print "$kind" "$prog" $t 2>/dev/null; then trap - INT TERM HUP EXIT; echo "Saved machine-profile.pdf in this folder."; return 0; fi
  done 3<<LIST
$list
LIST
  trap - INT TERM HUP EXIT
  if [ -n "$list" ]; then t="The browser on this computer did not make the PDF"; else t="No browser that can make the PDF by itself was found"; fi
  echo "$t: open machine-profile.html and choose Print, then Save as PDF."
  if [ -e machine-profile.pdf ]; then echo "The machine-profile.pdf in this folder is from an earlier run."; fi
  return 0
}

# ===================== BOARDS WITH CHECKED LIMITS =====================
mp_boards() { # facts on stdin: adds what the maker says about a known computer, in place of the BIOS number
  { board_table | sed 's/^/spec|/'; cat; } | awk '
    /^spec\|/{ split($0,a,"|"); n++; pa[n]=a[2]; mx[n]=a[3]; sl[n]=a[4]; so[n]=a[5]; no[n]=a[6]; next }
    BEGIN{ FS=OFS="\t" }
    { $0=$0; L[++m]=$0 }
    $1=="machine"{ b=tolower($3 " ; " $5) }
    $1=="cpu" && c==""{ c=tolower($3) }
    $1=="ramtotal"{ have=$2+0 }
    END{ b=b " ; " c " ;"; for(i=1;i<=n && !k;i++) if(b ~ pa[i]) k=i
      if(k){ top=mx[k]; x=top; sub(/^.* /,"",x); if(x!="" && have>x+0) top="" }   # it already holds more than the list says: the list is wrong
      for(i=1;i<=m;i++){ $0=L[i]
        if(k && top!=""){
          if($1=="ramtotal" && top ~ /^[0-9]+$/) $6=top
          if($1=="unknown" && $2 ~ /^Most RAM the board takes/) continue
          if($1=="upgrade" && $2=="RAM" && $3!="soldered"){ if($3=="unknown"){ $3=sl[k]==1?"partly":"replaceable"; $4=sl[k] (sl[k]==1?" slot":" slots") }
            sub(/, (most GB not known: the BIOS number is wrong here, so look up the board|the BIOS claims up to [0-9.]+ GB, check the maker.s manual)$/,"",$4); $4=$4 ", up to " top " GB" (top ~ / /?", depending on the version,":"") " according to " so[k] } }
        if(k && sl[k]=="0" && $1=="upgrade" && $2=="RAM" && $3=="unknown"){ $3="soldered"; $4="soldered, according to " so[k] }
        print }
      if(k && no[k]!="") print "note","limit",no[k] " (" so[k] ")" }'
}

# ===================== START =====================
main() {
  local facts out err prob a raw= nofile= pdf= page= noup=
  for a in "$@"; do case $a in -h|--help) sed -n '2,17s/^# \{0,1\}//p' "$0"; return 0;; --facts) raw=1;; --no-file) nofile=1;; --pdf) pdf=1;; --page) page=1;; --no-upgrade) noup=1;; esac; done
  err=$(mktemp 2>/dev/null) || err=/dev/null
  case $(uname -s) in
    Linux) facts=$(collect_linux 2>"$err"); facts="$facts
$(health_linux "$facts" 2>/dev/null)
$(more_linux 2>/dev/null)";;
    Darwin) facts=$(collect_mac 2>"$err"); facts="$facts
$(health_mac 2>/dev/null)
$(more_mac 2>/dev/null)";;
    *) echo "This script reads Linux and macOS. This system calls itself: $(uname -s)." >&2; rm -f "$err"; return 1;;
  esac
  prob=$(awk 'BEGIN{h=ENVIRON["HOME"]; if(h=="/") h=""} NF{ s=$0; o=""; if(h!="") while(i=index(s,h)){ o=o substr(s,1,i-1) "~"; s=substr(s,i+length(h)) } print substr(o s,1,160) }' "$err" 2>/dev/null | head -8); [ "$err" = /dev/null ] || rm -f "$err"
  facts=$(printf '%s\n' "$facts" | mp_boards)
  [ -z "$noup" ] || facts=$(printf '%s\n' "$facts" | grep -v "^upgrade$T")
  if [ -n "$raw" ]; then printf '%s\n' "$facts" | grep -v "^x$T"; return 0; fi
  out=$({ gpu_table | sed 's/^/spec|/'; printf '%s\n' "$facts"; } | report "$(date '+%Y-%m-%d')" "$prob")
  if [ -n "$page" ]; then mp_fill "$facts" "$out" >machine-profile.html; return; fi   # for the app: only the page
  if [ -n "$pdf" ]; then mp_pdf "$facts" "$out"; return; fi
  printf '%s\n' "$out"
  if [ -z "$nofile" ] && { printf '%s\n' "$out" >machine-profile.md; } 2>/dev/null; then echo "(Saved as machine-profile.md in this folder.)" >&2; fi
}
main "$@"
