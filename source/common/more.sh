# ===================== SCREEN, BATTERY, WIRELESS, SOUND, SECURITY AND MORE PROGRAMS =====================
# more <TAB> dev|sys|gfx <TAB> what <TAB> value. Only what any user may read. No serial numbers, addresses, network names or names of people.
mo() { [ -n "$3" ] && printf 'more\t%s\t%s\t%s\n' "$1" "$2" "$3"; return 0; }
mo_join() { awk 'NF && !s[$0]++{r=r (r==""?"":", ") $0} END{print r}'; }   # lines to one line, every name once
mo_safe() { awk '{ if($0 ~ /(\047|\342\200\231)[sS]?([ )]|$)|iPhone|iPad|AirPods|Galaxy|Pixel/) print "a phone or wireless headset"; else print }'; }   # such names often hold the name of a person
mo_days() { awk -v s="$1" 'BEGIN{ if(s=="") exit; d=int(s/86400); if(d<1) print "today"; else if(d==1) print "1 day ago"; else print d " days ago" }'; }
mo_v() { local x; x=$(hl_t 4 "$@" 2>&1 </dev/null) || return 0; printf '%s\n' "$x" | head -8 | grep -oE '[0-9]+(\.[0-9]+)+' | head -1; }
mo_lmp() { case $1 in 6|06) echo 4.0;; 7|07) echo 4.1;; 8|08) echo 4.2;; 9|09) echo 5.0;; a|A|0a|0A) echo 5.1;; b|B|0b|0B) echo 5.2;; c|C|0c|0C) echo 5.3;; d|D|0d|0D) echo 5.4;; e|E|0e|0E) echo 6.0;; esac; }   # the number a Bluetooth chip gives for its version
mo_find() { # full path of a program; on a Mac never the stand-ins in /usr/bin that open an install window
  local d IFS=:
  for d in $PATH "$HOME/.local/bin" "$HOME/.cargo/bin" "$HOME/.bun/bin" /opt/homebrew/bin /usr/local/bin; do
    [ -n "$MO_MAC" ] && [ "$d" = /usr/bin ] && continue
    [ -f "$d/$1" ] && [ -x "$d/$1" ] && { printf '%s\n' "$d/$1"; return; }; done
  if [ -n "$MO_MAC" ] && [ "$1" = java ]; then for d in "${MAC_ROOT:-}"/Library/Java/JavaVirtualMachines/*/Contents/Home/bin/java; do [ -x "$d" ] && { printf '%s\n' "$d"; return; }; done; fi; }
mo_apps() { # Folder name:Name ... : the apps of a Mac that are there, for all users or only for this one
  local y a x; for y in "$@"; do for a in "${MAC_ROOT:-}/Applications/${y%%:*}.app" "$HOME/Applications/${y%%:*}.app"; do [ -d "$a" ] || continue; x=$(mac_app_version "$a"); case $x in inst*) x="";; esac; printf '%s\n' "${y#*:}${x:+ $x}"; break; done; done; }
mo_sw() { # title, then Name:program ... : one line with all that are there, asked at the same time
  local t="$1" p i=0 r; shift
  r=$( { [ -n "$MO_EXTRA" ] && printf '%s\n' "$MO_EXTRA" | awk '{print "0\t" $0}'
    for p in "$@"; do i=$((i+1)); ( f=$(mo_find "${p#*:}"); [ -n "$f" ] || exit 0
      case ${p#*:} in (go) v=$(mo_v "$f" version);; (ffmpeg|java) v=$(mo_v "$f" -version);; (dotnet) v=$(mo_v "$f" --version); [ -n "$v" ] || exit 0;; (*) v=$(mo_v "$f" --version);; esac
      printf '%s\t%s\n' "$i" "${p%%:*}${v:+ $v}" ) & done; wait; } 2>/dev/null | sort -n | cut -f2- | awk '{k=$0; sub(/ [0-9].*/,"",k)} !s[k]++' | mo_join)
  printf 'sw\t%s\t%s\n' "$t" "${r:-not installed}"; }
mo_programs() { # MO_B and MO_E: browsers and editors that were found as apps
  local dev="Java:java .NET:dotnet FFmpeg:ffmpeg Conda:conda GitHub_CLI:gh pnpm:pnpm Bun:bun"; [ -n "$MO_MAC" ] && dev="$dev Rust:rustc Go:go uv:uv"
  if [ -n "$MO_MAC" ]; then printf 'sw\tBrowsers\t%s\n' "${MO_B:-not installed}"; else MO_EXTRA=$MO_B mo_sw "Browsers" Firefox:firefox Chrome:google-chrome Chrome:google-chrome-stable Chromium:chromium Chromium:chromium-browser Brave:brave-browser Edge:microsoft-edge Edge:microsoft-edge-stable Vivaldi:vivaldi Opera:opera; fi
  MO_EXTRA=$MO_E mo_sw "Code editors" "VS Code:code" VSCodium:codium Cursor:cursor Windsurf:windsurf Zed:zed Zed:zeditor Neovim:nvim Emacs:emacs
  MO_EXTRA="" mo_sw "AI coding tools" "Codex CLI:codex" "Gemini CLI:gemini" OpenCode:opencode Aider:aider "Copilot CLI:copilot"
  # shellcheck disable=SC2086
  MO_EXTRA="" mo_sw "More developer tools" $dev | sed 's/GitHub_CLI/GitHub CLI/'; }

# ---- Linux ----
mo_edid() { # model|inches|HDR from the data every screen sends about itself (the serial number in it is not read)
  od -An -v -tu1 "$1" 2>/dev/null | awk '{for(i=1;i<=NF;i++) b[n++]=$i} END{ if(n<128) exit
    for(i=54;i<=108;i+=18) if(!b[i] && !b[i+1] && b[i+3]==252){ m=""; for(j=i+5;j<i+18;j++){ if(b[j]==10) break; if(b[j]>31 && b[j]<127) m=m sprintf("%c",b[j]) } }
    w=b[21]; h=b[22]; if(w>18 && h>9 && !(w==160 && (h==90||h==100))) z=int(sqrt(w*w+h*h)/2.54+0.5)
    v=(b[66]+int(b[68]/16)*256)/10; if(z && b[54]+b[55]>0 && v>18 && (v>w*1.1 || v<w*0.9)) z=""   # two different sizes: one is wrong
    for(e=128;e+127<n;e+=128) if(b[e]==2) for(i=e+4;i<e+b[e+2] && i<e+126;i+=l+1){ l=b[i]%32; if(int(b[i]/32)==7 && b[i+1]==6) hdr=(int(b[i+2]/4)%2)?1:0 }
    gsub(/^ +| +$/,"",m); print m "|" z "|" hdr+0 }'; }
mo_modes() { # connector|width|height|Hz now|best Hz at this size|HDR on, off or none. Asks the desktop, because only it knows the current mode
  local x=""
  command -v kscreen-doctor >/dev/null 2>&1 && x=$(hl_t 5 kscreen-doctor -o 2>/dev/null | sed "s/$(printf '\033')\[[0-9;]*m//g" | awk '
    function out(){ if(c!="" && cw) print c "|" cw "|" ch "|" cr "|" mr "|" hd; c=cw="" }
    /^Output:/{ out(); c=$3; hd=""; mr=0 }
    /Modes:/{ k=split($0,a," "); for(i=1;i<=k;i++) if(a[i] ~ /^[0-9]+:[0-9]+x[0-9]+@/){ s=a[i]; sub(/^[0-9]+:/,"",s); split(s,q,/[x@]/); r=q[3]; cur=(r ~ /\*/); gsub(/[*!]/,"",r); N++; W[N]=q[1]; H[N]=q[2]; F[N]=r+0; if(cur){ cw=q[1]; ch=q[2]; cr=r+0 } } for(i=1;i<=N;i++) if(W[i]==cw && H[i]==ch && F[i]>mr) mr=F[i]; N=0 }
    /HDR:/{ hd=$NF=="enabled"?"on":$NF=="disabled"?"off":$NF=="incapable"?"none":"" } END{ out() }')
  if [ -z "$x" ] && command -v gdbus >/dev/null 2>&1; then x=$(hl_t 5 gdbus call --session --dest org.gnome.Mutter.DisplayConfig --object-path /org/gnome/Mutter/DisplayConfig --method org.gnome.Mutter.DisplayConfig.GetCurrentState 2>/dev/null |
    grep -oE "\(\('[^']*', '|\('[^']*', [0-9]+, [0-9]+, [0-9.]+, [0-9.]+, \[[^]]*\], (@a\{sv\} )?\{[^}]*\}" | awk -F, '
    function out(){ if(c!="" && cw){ for(i=1;i<=N;i++) if(W[i]==cw && H[i]==ch && F[i]>mr) mr=F[i]; print c "|" cw "|" ch "|" cr "|" mr "|" } cw=N=mr=0 }
    /^\(\(/{ out(); c=$1; gsub(/[(\047]/,"",c); next } { N++; W[N]=$2+0; H[N]=$3+0; F[N]=$4+0; if($0 ~ /is-current[^,}]*true/){ cw=$2+0; ch=$3+0; cr=$4+0 } } END{ out() }'); fi
  if [ -z "$x" ] && command -v wlr-randr >/dev/null 2>&1; then x=$(hl_t 5 wlr-randr 2>/dev/null | awk '
    function out(){ if(c!="" && cw){ for(i=1;i<=N;i++) if(W[i]==cw && H[i]==ch && F[i]>mr) mr=F[i]; print c "|" cw "|" ch "|" cr "|" mr "|" } cw=N=mr=0 }
    /^[^ ]/{ out(); c=$1 } / px, /{ split($1,q,"x"); N++; W[N]=q[1]; H[N]=q[2]; F[N]=$3+0; if(/current/){ cw=q[1]; ch=q[2]; cr=$3+0 } } END{ out() }'); fi
  if [ -z "$x" ] && [ "$XDG_SESSION_TYPE" != wayland ] && [ -n "$DISPLAY" ] && command -v xrandr >/dev/null 2>&1; then x=$(hl_t 5 xrandr 2>/dev/null | awk '
    function out(){ if(c!="" && cw) print c "|" cw "|" ch "|" cr "|" mr "|"; cw=0 }
    /^[^ ]/{ out(); c=$2=="connected"?$1:""; next } /\*/{ split($1,q,/[xi]/); cw=q[1]; ch=q[2]; mr=0; for(i=2;i<=NF;i++){ r=$i+0; if($i ~ /\*/) cr=r; if(r>mr) mr=r } } END{ out() }'); fi
  printf '%s\n' "$x"; }
mo_screen_text() { awk -F'|' '{ t=$1; if($2) t=t (t==""?"":", ") $2 " inch"; if($3) t=t (t==""?"":", ") $3 " x " $4; else if($8) t=t (t==""?"":", ") "best size " $8 ", the current one is not known"
  if($5) t=t ", " int($5+0.5) " Hz"; if($6>$5+1) t=t " (this screen can do " int($6+0.5) " Hz at this resolution)"
  if($7=="on") t=t ", HDR supported, on"; else if($7=="off") t=t ", HDR supported, off"; else if($7=="none") t=t ", no HDR"; else if($7=="yes") t=t ", HDR supported"; print t }'; }
more_linux() {
  local R=${PROFILE_ROOT:-} one f d c n=0 e m x y a b t modes MO_MAC="" MO_B="" MO_E="" vm=""
  [ -r "$R/proc/cpuinfo" ] && grep -q '^flags.* hypervisor' "$R/proc/cpuinfo" && vm=1; grep -qi microsoft "$R/proc/version" 2>/dev/null && vm=1
  # screens
  modes=$(mo_modes); one=0; for d in "$R"/sys/class/drm/card*-*; do rdv x "$d/status"; [ "$x" = connected ] && one=$((one+1)); done
  for d in "$R"/sys/class/drm/card*-*; do [ -r "$d/status" ] || continue; rdv x "$d/status"; [ "$x" = connected ] || continue
    c=${d##*/card}; c=${c#*-}; n=$((n+1)); e=$(mo_edid "$d/edid"); [ -n "$e" ] || e="||0"
    a=${e%%|*}; case $c in eDP*|LVDS*|DSI*) a="built-in screen";; esac; y=${e#*|}; b=${y#*|}; y=${y%%|*}
    m=$(printf '%s\n' "$modes" | awk -F'|' -v c="$c" -v one="$one" 'BEGIN{h=c; sub(/^HDMI-[A-Z]-/,"HDMI-",h); g=h; sub(/-/,"",g)} NF{n++; l=$0} $1==c||$1==h||$1==g{print; f=1; exit} END{if(!f && n==1 && one==1) print l}'); rdv x "$d/modes"
    if [ -n "$m" ]; then m=${m#*|}; t=${m##*|}; m=${m%|*}; else m="|||"; t=""; fi
    if [ "$b" != 1 ]; then [ "$t" = on ] || t=""; [ "$e" = "||0" ] || [ -n "$t" ] || t=none; elif [ -z "$t" ]; then t=yes; fi
    mo dev "Screen $n" "$(printf '%s|%s|%s|%s|%s\n' "$a" "$y" "$m" "$t" "$(printf '%s' "$x" | sed 's/x/ x /')" | mo_screen_text)"; done
  # battery of the computer itself, not of a mouse or keyboard
  n=0; for d in "$R"/sys/class/power_supply/*; do rdv x "$d/type"; [ "$x" = Battery ] || continue; rdv x "$d/scope"; [ "$x" = Device ] && continue
    rdv a "$d/energy_full"; rdv b "$d/energy_full_design"; [ -n "$a" ] || { rdv a "$d/charge_full"; rdv b "$d/charge_full_design"; }; rdv c "$d/cycle_count"; n=$((n+1)); x="Battery"; [ $n -gt 1 ] && x="Battery $n"
    mo dev "$x" "$(awk -v a="$a" -v b="$b" -v c="$c" 'BEGIN{ if(a>0 && b>0){ p=int(a*100/b+0.5); t=(p>100?100:p) "% of its original capacity" } if(c>0) t=t (t==""?"":", ") c " charge cycles"; print t }')"; done
  # wireless
  x=""; for f in "$R"/sys/class/ieee80211/phy*; do [ -e "$f" ] && x=1; done
  if [ -n "$x" ]; then f=$(command -v iw || ls /usr/sbin/iw /sbin/iw 2>/dev/null | head -1); y=""; [ -n "$f" ] && y=$(hl_t 4 "$f" phy 2>/dev/null | awk '/EHT Iftypes/{be=1} /HE Iftypes/{ax=1} /Band 4:/{six=1} /VHT Capabilities/{ac=1} /HT20|HT TX.RX MCS/{n=1}
      END{ print be?"Wi-Fi 7 (802.11be)":ax?(six?"Wi-Fi 6E (802.11ax)":"Wi-Fi 6 (802.11ax)"):ac?"Wi-Fi 5 (802.11ac)":n?"Wi-Fi 4 (802.11n)":"" }'); mo dev "Wi-Fi" "${y:-yes, version not known}"; fi
  x=""; for f in "$R"/sys/class/bluetooth/hci*; do [ -e "$f" ] && x=1; done
  if [ -n "$x" ]; then y=""; command -v bluetoothctl >/dev/null 2>&1 && y=$(hl_t 3 bluetoothctl show 2>/dev/null </dev/null | sed -n 's/^[[:space:]]*Version: 0x\([0-9a-fA-F]*\).*/\1/p' | head -1)
    y=$(mo_lmp "$y"); mo dev "Bluetooth" "${y:-yes, version not known}"; fi
  # camera and sound
  mo dev "Camera" "$(for d in "$R"/sys/class/video4linux/video*; do rdv x "$d/name"; [ -n "$x" ] || continue; case $(readlink -f "$d/device/subsystem" 2>/dev/null)$x in (*usb*|*[Cc]am*) printf '%s\n' "${x%%:*}";; esac; done | mo_safe | mo_join)"
  for a in "playback:Sound output" "capture:Microphone input"; do
    mo dev "${a#*:}" "$( { sed -n 's/^ *\([0-9]*\) \[[^]]*\]: [^ ]* - \(.*\)/C|\1|\2/p' "$R/proc/asound/cards" 2>/dev/null; sed -n "/${a%%:*}/s/^\([0-9]*\)-[0-9]*: \([^:]*\) : .*/P|\1|\2/p" "$R/proc/asound/pcm" 2>/dev/null; } | awk -F'|' '$1=="C"{c[$2+0]=$3} $1=="P"{ x=$3; if(x ~ /HDMI|DisplayPort/) x="HDMI or DisplayPort"; else if(x ~ /DMIC/) x="built-in microphone"; else if(x ~ / (Alt )?(Analog|Digital)/) sub(/ (Alt )?(Analog|Digital).*/,"",x); else if(c[$2+0]!="") x=c[$2+0]; print x }' | mo_safe | mo_join)"; done
  # restart, Secure Boot, TPM
  rdv x "$R/proc/uptime"; [ -e "$R/.dockerenv" ] || [ -e "$R/run/.containerenv" ] || mo sys "Last restart" "$(mo_days "${x%% *}")"
  if [ -z "$vm" ]; then
    if [ -d "$R/sys/firmware/efi" ]; then for f in "$R"/sys/firmware/efi/efivars/SecureBoot-8be4df61*; do [ -r "$f" ] && { x=$(od -An -v -tu1 "$f" 2>/dev/null | awk '{x=$NF} END{print x}'); case $x in 1) mo sys "Secure Boot" on;; 0) mo sys "Secure Boot" off;; esac; }; done
    elif [ -d "$R/sys/class/dmi/id" ]; then mo sys "Secure Boot" "off (started in the old BIOS mode)"; fi
    x=""; for f in "$R"/sys/class/tpm/tpm[0-9]; do [ -e "$f" ] && { rdv x "$f/tpm_version_major"; case $x in 2) x=2.0;; 1) x=1.2;; *) x="yes, version not known";; esac; }; done
    if [ -n "$x" ]; then mo sys TPM "$x"; elif [ -d "$R/sys/class/dmi/id" ]; then mo sys TPM "not found or switched off"; fi; fi
  # graphics support
  x=""; for f in "$R"/usr/lib/*/libvulkan.so.1.* "$R"/usr/lib64/libvulkan.so.1.* "$R"/usr/lib/libvulkan.so.1.*; do [ -e "$f" ] && { x=${f##*libvulkan.so.}; break; }; done
  if [ -n "$x" ]; then y=""; command -v vulkaninfo >/dev/null 2>&1 && y=$(hl_t 6 vulkaninfo --summary 2>/dev/null)
    a=$(printf '%s\n' "$y" | awk '/apiVersion/{v=$NF; gsub(/[()]/,"",v)} /deviceName/ && !/llvmpipe/ && v!=""{print v; exit}')
    if [ -n "$a" ]; then x=$a; elif printf '%s\n' "$y" | grep -q llvmpipe; then x="installed, but no graphics card answers right now"; else x="installed, version of the graphics card not known"; fi; fi
  mo gfx Vulkan "${x:-not installed}"
  command -v glxinfo >/dev/null 2>&1 && { y=$(hl_t 6 glxinfo -B 2>/dev/null); x=$(printf '%s\n' "$y" | sed -n 's/.*Max core profile version: \([0-9.]*\).*/\1/p; s/^OpenGL core profile version string: \([0-9.]*\).*/\1/p' | head -1); [ -n "$x" ] && printf '%s\n' "$y" | grep -q 'renderer string: llvmpipe' && x="$x, done by the processor, not by a graphics card"; mo gfx OpenGL "$x"; }
  # programs; Flatpak apps are asked once
  command -v flatpak >/dev/null 2>&1 && { x=$(hl_t 5 flatpak list --app --columns=application,version 2>/dev/null)
    MO_B=$(printf '%s\n' "$x" | awk -F'\t' '{n=""} $1=="org.mozilla.firefox"{n="Firefox"} $1=="com.google.Chrome"{n="Chrome"} $1=="org.chromium.Chromium"{n="Chromium"} $1=="com.brave.Browser"{n="Brave"} $1=="com.microsoft.Edge"{n="Edge"} n!=""{print n ($2!=""?" " $2:"")}')
    MO_E=$(printf '%s\n' "$x" | awk -F'\t' '{n=""} $1=="com.visualstudio.code"{n="VS Code"} $1=="com.vscodium.codium"{n="VSCodium"} $1=="dev.zed.Zed"{n="Zed"} n!=""{print n ($2!=""?" " $2:"")}'); }
  mo_programs; }

# ---- Mac ----
more_mac() {
  local t x y n a MO_MAC=1 MO_B="" MO_E="" vm=0
  [ "$(sysctl -n kern.hv_vmm_present 2>/dev/null)" = 1 ] && vm=1
  t=$(mac_run 12 system_profiler -timeout 10 SPDisplaysDataType SPPowerDataType SPBluetoothDataType SPAirPortDataType SPCameraDataType SPAudioDataType SPiBridgeDataType) || :
  # what AppKit says about each screen: name|most pictures per second|brighter than normal white possible
  n=$(mac_run 5 osascript -l JavaScript -e 'ObjC.import("AppKit"); var r=[], s=$.NSScreen.screens; for (var i=0;i<s.count;i++){ var q=s.objectAtIndex(i), f=0, h=0; try{f=q.maximumFramesPerSecond}catch(e){} try{h=q.maximumPotentialExtendedDynamicRangeColorComponentValue}catch(e){} r.push(ObjC.unwrap(q.localizedName)+"|"+f+"|"+h) } r.join("\n")') || :
  { printf '%s\n' "$n" | awk 'NF{print "NS|" $0}'; printf '%s\n' "$t"; } | awk '
    function out(  o,s,j){ if(res!=""){ N++; s=builtin?"built-in screen":nm; o=s ", " res; if(hz) o=o ", " int(hz+0.5) " Hz"; k=nm; if(!(k in F) && s=="built-in screen") for(j in F) if(j ~ /Built-[Ii]n/) k=j; if(!(k in F) && nns==1) k=one
      if(F[k]>0){ if(!hz) o=o ", up to " F[k] " Hz"; else if(F[k]>hz+1) o=o " (this screen can do " F[k] " Hz)" } if(E[k]>1) o=o ", HDR supported"; print "more\tdev\tScreen " N "\t" o } res=hz=""; builtin=0 }
    /^NS\|/{ split($0,q,"|"); F[q[2]]=q[3]+0; E[q[2]]=q[4]+0; one=q[2]; nns++; next }
    /^[^ ].*:$/{ out(); sec=$0; ind=0; next } sec !~ /^Graphics/{ next }
    /^ +Displays:/{ match($0,/^ +/); ind=RLENGTH; next }
    ind && /:$/{ match($0,/^ +/); if(RLENGTH==ind+2){ out(); nm=$0; gsub(/^ +|:$/,"",nm) } else if(RLENGTH<=ind){ out(); ind=0 } next }
    ind && /Resolution:/{ if(match($0,/[0-9]+ x [0-9]+/)) res=substr($0,RSTART,RLENGTH) } ind && /@ *[0-9.]+ *Hz/{ x=$0; sub(/.*@ */,"",x); hz=x+0 }
    ind && (/Built-[Ii]n/ || /Connection Type: Internal/){ builtin=1 } END{ out() }' | mo_safe_line
  mo dev Battery "$(printf '%s\n' "$t" | awk '/^[^ ]/{s=$0} s ~ /^Power/ && /Cycle Count:/{c=$NF} s ~ /^Power/ && /Maximum Capacity:/{m=$NF} s ~ /^Power/ && /Condition:/{k=$0; sub(/.*Condition: */,"",k)} END{ if(m!="") r=m " of its original capacity"; if(c!="") r=r (r==""?"":", ") c " charge cycles"; if(k!="") r=r (r==""?"":", ") "macOS says: " k; print r }')"
  x=$(printf '%s\n' "$t" | sed -n 's/^ *Supported PHY Modes: *//p' | head -1); y=$(printf '%s\n' "$t" | grep -c '^ *Supported Channels:.*6GHz')
  case $x in *be*) x="Wi-Fi 7 (802.11be)";; *ax*) x="Wi-Fi 6 (802.11ax)"; [ "$y" -gt 0 ] && x="Wi-Fi 6E (802.11ax)";; *ac*) x="Wi-Fi 5 (802.11ac)";; *n*) x="Wi-Fi 4 (802.11n)";; *) x="";; esac; mo dev Wi-Fi "$x"
  if printf '%s\n' "$t" | grep -qE '^ *Bluetooth Controller:|Bluetooth Low Energy Supported|^ *Chipset: *BCM'; then x=$(printf '%s\n' "$t" | sed -nE 's/^ *(LMP Version|Bluetooth Core Spec): *([0-9]+\.[0-9]+).*/\2/p' | head -1); [ -n "$x" ] || x=$(mo_lmp "$(printf '%s\n' "$t" | sed -nE 's/^ *LMP Version: *0x([0-9a-fA-F]+).*/\1/p' | head -1)"); mo dev Bluetooth "${x:-yes, version not known}"; fi
  mo dev Camera "$(printf '%s\n' "$t" | awk '/^[^ ]/{s=$0; next} s ~ /^Camera/ && /^    [^ ].*:$/{ gsub(/^ +|:$/,""); print }' | mo_safe | mo_join)"
  for a in "Output:Sound output" "Input:Microphone input"; do mo dev "${a#*:}" "$(printf '%s\n' "$t" | awk -v k="${a%%:*} Channels:" 'function out(){ if(hit && n !~ /^Null Audio/) print (bt?"a phone or wireless headset":n); hit=bt=0 }
    /^[^ ]/{out(); s=$0; next} s ~ /^Audio/ && /^        [^ ].*:$/{ out(); n=$0; gsub(/^ +|:$/,"",n) } s ~ /^Audio/ && index($0,k){ hit=1 } s ~ /^Audio/ && /Transport: *Bluetooth/{ bt=1 } END{ out() }' | mo_safe | mo_join)"; done
  x=$(sysctl -n kern.boottime 2>/dev/null | sed -n 's/.*{ *sec = \([0-9]*\).*/\1/p'); [ -n "$x" ] && mo sys "Last restart" "$(mo_days $(( $(date +%s) - x )))"
  if [ $vm = 0 ]; then x=$(printf '%s\n' "$t" | sed -n 's/^ *Secure Boot: *//p' | head -1); mo sys "Secure Boot" "$x"
    if [ "$(uname -m)" = arm64 ] || printf '%s\n' "$t" | grep -q 'Apple T[12]'; then mo sys TPM "none, Macs use the Secure Enclave of Apple for this"; fi; fi
  x="not installed (macOS itself uses Metal)"; for y in "${MAC_ROOT:-}"/opt/homebrew/lib/libMoltenVK.dylib "${MAC_ROOT:-}"/usr/local/lib/libMoltenVK.dylib; do [ -e "$y" ] && x="through MoltenVK"; done; mo gfx Vulkan "$x"
  MO_B=$(mo_apps "Safari:Safari" "Google Chrome:Chrome" "Firefox:Firefox" "Microsoft Edge:Edge" "Brave Browser:Brave" "Arc:Arc" "Opera:Opera" "Vivaldi:Vivaldi" | mo_join)
  MO_E=$(mo_apps "Xcode:Xcode" "Visual Studio Code:VS Code" "Cursor:Cursor" "Windsurf:Windsurf" "Zed:Zed" "IntelliJ IDEA:IntelliJ IDEA" "IntelliJ IDEA CE:IntelliJ IDEA CE" "PyCharm:PyCharm" "PyCharm CE:PyCharm CE" "CLion:CLion" "WebStorm:WebStorm")
  mo_programs; }
mo_safe_line() { awk -F'\t' 'BEGIN{OFS="\t"} { if($4 ~ /(\047|\342\200\231)[sS]?([^A-Za-z]|$)|iPhone|iPad|MacBook/ && match($4,/, [0-9]+ x [0-9]+/)) $4="a screen" substr($4,RSTART); print }'; }
