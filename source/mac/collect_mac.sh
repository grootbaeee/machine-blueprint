# Mac half of machine-profile.sh. Defines collect_mac, which prints fact lines (fields split by one TAB).
# Needs only what a clean macOS 12 or newer has: bash 3.2, awk, sysctl, system_profiler, ioreg, diskutil, df, osascript.
# Reads only. No sudo, no network, no temporary files. Never prints serial numbers, UUIDs, or names of people, disks or networks.
# MAC_ROOT is only for tests: a folder put in front of /Applications, /opt/homebrew, /usr/local and the system folders.

mac_out() { # join the arguments with TABs
  local IFS
  IFS=$(printf '\t')
  printf '%s\n' "$*"
}

mac_run() { # seconds command... : run a command, stop it after that many seconds, print its output
  local limit="$1" pid killer rc=0
  shift
  command -v "$1" >/dev/null 2>&1 || return 127
  "$@" 2>/dev/null </dev/null &
  pid=$!
  (
    # one second at a time: when this timer is stopped early, its last sleep ends by itself right away
    while [ "$limit" -gt 0 ]; do sleep 1; limit=$((limit - 1)); done
    kill "$pid" 2>/dev/null
  ) >/dev/null 2>&1 &
  killer=$!
  wait "$pid" 2>/dev/null || rc=$?
  kill "$killer" 2>/dev/null || :
  wait "$killer" 2>/dev/null || :
  return $rc
}

mac_sys() { # value of one sysctl name
  printf '%s\n' "$MAC_SYSCTL" | awk -v k="$1" 'index($0, k ": ") == 1 && !f { v = substr($0, length(k) + 3); f = 1 } END { print v }'
}

mac_sp() { # section key : first value of that key in that system_profiler section
  printf '%s\n' "$MAC_FLAT" | awk -F'\t' -v s="$1" -v k="$2" '$1 == "K" && $2 == s && $4 == k && !f { v = $5; f = 1 } END { print v }'
}

mac_meta() { # key : value of one META line
  printf '%s\n' "$MAC_META" | awk -F'\t' -v k="$1" '$1 == "META" && $2 == k { v = $3 } END { print v }'
}

# system_profiler text -> one line per block and per field:
#   H section id parent-id name        K section id key value
mac_flatten() {
  awk '
    { sub(/\r$/, "") }
    /^[ \t]*$/ { next }
    {
      match($0, /^[ \t]*/); ind = RLENGTH
      line = substr($0, ind + 1); sub(/[ \t]+$/, "", line); gsub(/\t/, " ", line)
      while (top > 0 && at[top] >= ind) top--
      if (line ~ /:$/ && line !~ /: [^ ]/) {
        name = substr(line, 1, length(line) - 1)
        if (ind == 0) { sec = name; top = 0 }
        id++; parent = (top > 0) ? num[top] : 0
        top++; at[top] = ind; num[top] = id
        print "H\t" sec "\t" id "\t" parent "\t" name
      } else {
        p = index(line, ": ")
        if (p == 0) next
        val = substr(line, p + 2); sub(/^[ \t]+/, "", val)
        print "K\t" sec "\t" ((top > 0) ? num[top] : 0) "\t" substr(line, 1, p - 1) "\t" val
      }
    }'
}

# ioreg text of all PCI devices -> one line per device, with the link that limits it:
#   id root kind name address lanes-now gen-now lanes-max gen-max via slot-name device-id model in-thunderbolt GB/s
# Links: status and capability words hold the speed in bits 0-3 and the lane count in bits 4-9.
mac_pci() { # arch
  awk -v arch="$1" '
    BEGIN { for (i = 32; i < 127; i++) code[sprintf("%c", i)] = i }
    function id16(v,  a, b) { # little-endian number; ioreg shows bytes as text when all are printable: 0x7340 is <"@s">
      if (v ~ /^<"/) { a = code[substr(v, 3, 1)]; b = substr(v, 4, 1); b = (b == "\"" && substr(v, 5, 1) != "\"") ? 0 : code[b]; return h2(b + 0) h2(a + 0) }
      if (v ~ /^<[0-9a-f][0-9a-f][0-9a-f][0-9a-f]/) return substr(v, 4, 2) substr(v, 2, 2)
      return ""
    }
    function h2(n) { return substr("0123456789abcdef", int(n / 16) + 1, 1) substr("0123456789abcdef", n % 16 + 1, 1) }
    function clean(s) { gsub(/[<>"]/, "", s); return s }
    function rate(g) { return (g == 1) ? 0.25 : (g == 2) ? 0.5 : (g == 3) ? 0.985 : (g == 4) ? 1.969 : (g == 5) ? 3.938 : (g == 6) ? 7.56 : 0 }
    function low(a, b) { if (a == 0) return b; if (b == 0) return a; return (a < b) ? a : b }
    /\+-o / {
      d = index($0, "+-o ")
      while (top > 0 && at[top] >= d) top--
      cur = 0
      if ($0 ~ /<class IOPCIDevice[,>]/) {
        n++; cur = n; par[n] = (top > 0) ? num[top] : 0
        nm = substr($0, d + 4); sub(/ .*$/, "", nm); name[n] = nm
        top++; at[top] = d; num[top] = n
      }
      next
    }
    cur == 0 { next }
    {
      p = index($0, "\" = "); if (p == 0) next
      q = index($0, "\""); key = substr($0, q + 1, p - q - 1); val = substr($0, p + 4)
      if (key == "pcidebug") dbg[cur] = clean(val)
      else if (key == "class-code") { v = clean(val); cls[cur] = substr(v, 5, 2) substr(v, 3, 2) }
      else if (key == "vendor-id") { v = id16(val); if (v != "") ven[cur] = v }
      else if (key == "device-id") { v = id16(val); if (v != "") dev[cur] = v }
      else if (key == "IOPCIExpressLinkStatus") { sw[cur] = int(val / 16) % 64; ss[cur] = val % 16 }
      else if (key == "IOPCIExpressLinkCapabilities") { cw[cur] = int(val / 16) % 64; cs[cur] = val % 16 }
      else if (key == "AAPL,slot-name") slot[cur] = clean(val)
      else if (key == "model") model[cur] = clean(val)
    }
    function tunnel(i,  x) { for (x = i; x; x = par[x]) if (name[x] ~ /^(UPSB|DSB|pcic)/) return 1; return 0 }
    function show(i, kind, j,   root, r, a, b, c, via, t, x, lim, nw, ns, mw, ms, w, s, best, now, tb) {
      # j: the device whose link counts (the controller itself, or the front of a Thunderbolt chip)
      root = i; while (par[root]) root = par[root]
      tb = tunnel(par[i])
      nw = ns = mw = ms = 0; best = -1; lim = -1
      for (x = j; par[x]; x = par[x]) {
        w = sw[x] ? sw[x] : sw[par[x]]; s = sw[x] ? ss[x] : ss[par[x]]
        now = w * rate(s); if (now > 0 && (best < 0 || now < best)) { best = now; nw = w; ns = s }
        w = low(cw[x], cw[par[x]]); s = low(cs[x], cs[par[x]])
        now = w * rate(s); if (now > 0 && (lim < 0 || now < lim)) { lim = now; mw = w; ms = s }
      }
      if (!par[j]) { nw = sw[j]; ns = ss[j]; mw = cw[j]; ms = cs[j]; best = nw * rate(ns) }
      split(dbg[i], a, /[:(]/); split(dbg[root], r, /[:(]/)
      via = ""
      if (arch == "arm64") via = "soc"
      else if (ven[root] == "8086" || ven[root] == "") {
        if (dbg[root] == "") via = ""
        else if (r[1] + 0 != 0) via = "cpu"
        else if (r[2] + 0 >= 18) via = "chipset"
        else via = "cpu"
      }
      if (kind == "thunderbolt") for (x = i; x; x = par[x]) if (slot[x] != "") slot[i] = slot[x]
      t = (dbg[i] == "") ? "" : h2(a[1] + 0) ":" h2(a[2] + 0) "." (a[3] + 0)
      print i "\t" root "\t" kind "\t" name[i] "\t" t "\t" (nw ? nw : "") "\t" (nw ? ns : "") "\t" (mw ? mw : "") "\t" (mw ? ms : "") "\t" via "\t" slot[i] "\t" dev[i] "\t" model[i] "\t" tb "\t" ((best > 0) ? sprintf("%.1f", best) : "")
    }
    END {
      for (i = 1; i <= n; i++) if (name[i] ~ /^NHI/) for (x = par[i]; x; x = par[x]) if (slot[x] != "" && !(slot[x] in tbslot)) tbslot[slot[x]] = 1
      for (i = 1; i <= n; i++) {
        c = cls[i]; b = substr(c, 1, 2)
        if (b == "03") show(i, "gpu", i)
        else if (c == "0106") show(i, "sata", i)
        else if (c == "0108" || c == "0180") show(i, "nvme", i)
        else if (c == "0200") show(i, "ethernet", i)
        else if (c == "0280" && name[i] !~ /^bluetooth/) show(i, "wifi", i)
        else if (c == "0c03") show(i, "usb", i)
        else if (c == "0880" && name[i] ~ /^NHI/) { x = par[i] ? (par[par[i]] ? par[par[i]] : par[i]) : i; show(i, "thunderbolt", x) }
        else if (c == "0600" && cw[i] > 0) show(i, "dmi", i)
        if (slot[i] != "" && !(slot[i] in seen) && !tunnel(i)) {
          seen[slot[i]] = 1; kids = 0
          for (x = 1; x <= n; x++) if (par[x] == i && b == "06") kids++
          if (b != "06") kids = 1
          root = i; while (par[root]) root = par[root]
          split(dbg[root], r, /[:(]/)
          via = (arch == "arm64") ? "soc" : (dbg[root] == "") ? "" : (r[1] + 0 == 0 && r[2] + 0 >= 18) ? "chipset" : "cpu"
          print i "\t" root "\tslot\t" name[i] "\t" kids "\t" (kids && sw[i] ? sw[i] : "") "\t" (kids && sw[i] ? ss[i] : "") "\t" cw[i] "\t" cs[i] "\t" via "\t" slot[i] "\t" ((slot[i] in tbslot) ? "card with Thunderbolt sockets" : "") "\t" name[root] "\t0\t" sprintf("%.1f", cw[root] * rate(cs[root]))
        }
      }
    }'
}

mac_tool() { # name [all] : first real program with that name, or all; skips the Apple stubs that would open an install window
  local dir seen=: IFS=:
  for dir in $PATH "${MAC_ROOT:-}/opt/homebrew/bin" "${MAC_ROOT:-}/usr/local/bin" "${HOME:-/nonexistent}/.local/bin"; do
    while [ "${dir%/}" != "$dir" ]; do dir=${dir%/}; done # "/usr/bin/" must not get past the stub check below
    case "$seen" in *":$dir:"*) continue ;; esac
    seen="$seen$dir:"
    [ -n "$dir" ] && [ -f "$dir/$1" ] && [ -x "$dir/$1" ] || continue
    if [ "$dir" = "${MAC_ROOT:-}/usr/bin" ] && [ -z "$MAC_CLT" ]; then continue; fi
    printf '%s\n' "$dir/$1"
    [ -n "${2:-}" ] || return 0
  done
  return 0
}

mac_version() { # first version-like word of the text on stdin
  awk '!f && match($0, /[0-9]+\.[0-9]+[0-9A-Za-z.+-]*/) { v = substr($0, RSTART, RLENGTH); f = 1 } END { sub(/[.,]$/, "", v); print v }'
}

mac_app_version() { # path of an app
  local v
  [ -d "$1" ] || return 0
  v=$(mac_run 3 defaults read "$1/Contents/Info" CFBundleShortVersionString) || :
  printf '%s\n' "${v:-installed, version not read}"
}

mac_software() { # metal version text
  local p v app="${MAC_ROOT:-}/Applications"
  mac_out sw Metal "${1:-}"
  if [ -n "$MAC_CLT" ]; then
    case "$MAC_CLT" in
      *.app/*) v="part of Xcode $(mac_app_version "${MAC_CLT%%.app/*}.app")" ;;
      *) v=$(mac_run 3 pkgutil --pkg-info=com.apple.pkg.CLTools_Executables | awk '/^version:/ { split($2, a, "."); print a[1] "." a[2] }') || : ;;
    esac
    mac_out sw "Command Line Tools" "${v:-installed, version not read}"
  else
    mac_out sw "Command Line Tools" "not installed"
  fi
  mac_sw_cli Python python3 --version
  p=$(mac_tool brew)
  v="not installed"
  if [ -n "$p" ]; then
    v=
    # brew calls git, so only ask it when git is real
    if [ -n "$MAC_CLT" ]; then v=$(HOMEBREW_NO_AUTO_UPDATE=1 HOMEBREW_NO_ANALYTICS=1 mac_run 4 "$p" --version | mac_version) || :; fi
  fi
  mac_out sw Homebrew "${v:-installed, version not read}"
  mac_sw_cli git git --version
  p=$(mac_tool cmake)
  if [ -z "$p" ] && [ -x "$app/CMake.app/Contents/bin/cmake" ]; then p="$app/CMake.app/Contents/bin/cmake"; fi
  v="not installed"
  if [ -n "$p" ]; then v=$(mac_run 4 "$p" --version | mac_version) || :; fi
  mac_out sw CMake "${v:-installed, version not read}"
  mac_sw_cli Docker docker --version "$app/Docker.app"
  mac_sw_cli Node node --version
  mac_sw_cli Ollama ollama --version "$app/Ollama.app"
  p=$(mac_tool llama-server)
  v="not installed"
  if [ -n "$p" ]; then v=$(mac_run 5 /bin/sh -c '"$0" --version 2>&1' "$p" | awk '/^version:/ && !f { v = $2; f = 1 } END { print v }') || :; fi
  mac_out sw "llama.cpp (llama-server)" "${v:-installed, version not read}"
  v=$(mac_app_version "$app/LM Studio.app")
  mac_out sw "LM Studio" "${v:-not installed}"
  v=
  while read -r p; do # MLX is a Python package: ask every Python there is
    if [ -n "$p" ] && [ -z "$v" ]; then v=$(mac_run 5 "$p" -c 'import importlib.metadata as m; print(m.version("mlx"))' | mac_version) || :; fi
  done <<EOF
$(mac_tool python3 all)
EOF
  mac_out sw MLX "${v:-not installed}"
  mac_sw_cli "Claude Code" claude --version
}

mac_sw_cli() { # name program version-flag [app folder]
  local p v="not installed"
  p=$(mac_tool "$2")
  if [ -n "$p" ]; then
    v=$(mac_run 5 "$p" "$3" | mac_version) || :
    if [ -z "$v" ] && [ -n "${4:-}" ]; then v=$(mac_app_version "$4"); fi
    v="${v:-installed, version not read}"
  elif [ -n "${4:-}" ] && [ -d "$4" ]; then
    v=$(mac_app_version "$4")
  fi
  mac_out sw "$1" "$v"
}

# Names Apple uses for the Intel models that run macOS 12 or newer. Apple chips tell their name themselves.
mac_intel_name() { # model id
  case "$1" in
    iMac16,1) echo "iMac (21.5-inch, Late 2015)" ;;
    iMac16,2) echo "iMac (21.5-inch or Retina 4K 21.5-inch, Late 2015)" ;;
    iMac17,1) echo "iMac (Retina 5K, 27-inch, Late 2015)" ;;
    iMac18,1) echo "iMac (21.5-inch, 2017)" ;;
    iMac18,2) echo "iMac (Retina 4K, 21.5-inch, 2017)" ;;
    iMac18,3) echo "iMac (Retina 5K, 27-inch, 2017)" ;;
    iMac19,1) echo "iMac (Retina 5K, 27-inch, 2019)" ;;
    iMac19,2) echo "iMac (Retina 4K, 21.5-inch, 2019)" ;;
    iMac20,1 | iMac20,2) echo "iMac (Retina 5K, 27-inch, 2020)" ;;
    iMacPro1,1) echo "iMac Pro (2017)" ;;
    MacBook9,1) echo "MacBook (Retina, 12-inch, Early 2016)" ;;
    MacBook10,1) echo "MacBook (Retina, 12-inch, 2017)" ;;
    MacBookAir7,1) echo "MacBook Air (11-inch, Early 2015)" ;;
    MacBookAir7,2) echo "MacBook Air (13-inch, Early 2015 or 2017)" ;;
    MacBookAir8,1) echo "MacBook Air (Retina, 13-inch, 2018)" ;;
    MacBookAir8,2) echo "MacBook Air (Retina, 13-inch, 2019)" ;;
    MacBookAir9,1) echo "MacBook Air (Retina, 13-inch, 2020)" ;;
    MacBookPro11,4 | MacBookPro11,5) echo "MacBook Pro (Retina, 15-inch, Mid 2015)" ;;
    MacBookPro12,1) echo "MacBook Pro (Retina, 13-inch, Early 2015)" ;;
    MacBookPro13,1 | MacBookPro13,2) echo "MacBook Pro (13-inch, 2016)" ;;
    MacBookPro13,3) echo "MacBook Pro (15-inch, 2016)" ;;
    MacBookPro14,1 | MacBookPro14,2) echo "MacBook Pro (13-inch, 2017)" ;;
    MacBookPro14,3) echo "MacBook Pro (15-inch, 2017)" ;;
    MacBookPro15,1 | MacBookPro15,3) echo "MacBook Pro (15-inch, 2018 or 2019)" ;;
    MacBookPro15,2) echo "MacBook Pro (13-inch, 2018 or 2019)" ;;
    MacBookPro15,4) echo "MacBook Pro (13-inch, 2019)" ;;
    MacBookPro16,1 | MacBookPro16,4) echo "MacBook Pro (16-inch, 2019)" ;;
    MacBookPro16,2 | MacBookPro16,3) echo "MacBook Pro (13-inch, 2020)" ;;
    Macmini7,1) echo "Mac mini (Late 2014)" ;;
    Macmini8,1) echo "Mac mini (2018)" ;;
    MacPro6,1) echo "Mac Pro (Late 2013)" ;;
    MacPro7,1) echo "Mac Pro (2019)" ;;
  esac
}

# Most memory Apple lists: support.apple.com/108317 (iMac), support.apple.com/102742 (Mac Pro 2019)
mac_ram_max() { # model id, cores
  case "$1" in
    iMac20,1 | iMac20,2) echo 128 ;;
    iMac18,3 | iMac19,1) echo 64 ;;
    iMac14,2 | iMac15,1 | iMac17,1) echo 32 ;;
    MacPro7,1) if [ "${2:-0}" -ge 24 ]; then echo 1536; elif [ "${2:-0}" -gt 0 ]; then echo 768; fi ;;
  esac
}

# What can be replaced in a Mac, sources in fixtures/SOURCES.md. One string, two kinds of lines:
#   model identifiers|RAM|SSD|hard disk|Wi-Fi card     each a code from below, - = this Mac has no such part, ? = not confirmed
#   =code|answer|detail|source
mac_upgrade_table() {
  printf '%s\n' '
MacBook5,1|m4x8|s25|h25|w
MacBook5,2|m4x6d2|s25|h25|w
MacBook6,1|m4x8|s25|h25|w
MacBook7,1|m4x16|s25|h25|w
MacBook8,1 MacBook9,1 MacBook10,1|mb|ss|-|?
MacBookAir2,1|ma|s18|h18|w
MacBookAir3,1 MacBookAir3,2 MacBookAir4,1 MacBookAir4,2|ma|a10|-|w
MacBookAir5,1 MacBookAir5,2|ma|a12|-|w
MacBookAir6,1 MacBookAir6,2 MacBookAir7,1 MacBookAir7,2|ma|a13|-|w
MacBookAir8,1 MacBookAir8,2 MacBookAir9,1|ma|st2|-|?
MacBookPro5,1|p4x8|s25|h25|w
MacBookPro5,5|p8a|s25|h25|w
MacBookPro5,2 MacBookPro6,1 MacBookPro6,2|p8a|s25|h25|w
MacBookPro5,3 MacBookPro5,4|p8a|s25|h25|?
MacBookPro7,1|p8x16a|s25|h25|w
MacBookPro8,1 MacBookPro8,2 MacBookPro8,3|p8x16b|s25|h25|w
MacBookPro9,1 MacBookPro9,2|p8x16c|s25|h25|w
MacBookPro10,1 MacBookPro10,2|mp|b12|-|w
MacBookPro11,1 MacBookPro11,2 MacBookPro11,3 MacBookPro11,4 MacBookPro11,5 MacBookPro12,1|mp|b13|-|w
MacBookPro13,1 MacBookPro14,1|mp|b16|-|?
MacBookPro13,2 MacBookPro13,3 MacBookPro14,2 MacBookPro14,3|mp|ss|-|?
MacBookPro15,1 MacBookPro15,2 MacBookPro15,3 MacBookPro15,4 MacBookPro16,1 MacBookPro16,2 MacBookPro16,3 MacBookPro16,4|mp|st2|-|?
Macmini3,1|n09|sn09|hn09|w
Macmini4,1|n10|sn|hn|w
Macmini5,1 Macmini5,2 Macmini5,3|n11|sn|hn|w
Macmini6,1 Macmini6,2|n12|sn|hn|w
Macmini7,1|n14|sn14|hn|w
Macmini8,1|n18|st2|-|?
iMac9,1|i09|si|hi|w20
iMac10,1|i10|si|hi|w
iMac11,1|i10x32|si|hi|w
iMac11,2|i11|si|hi|w
iMac11,3 iMac12,1 iMac12,2|i11x32|si|hi|w
iMac13,1|k16|sk12|hk|w
iMac14,1 iMac14,3|k16|sk|hk|w
iMac14,4|k14|sk|hk|w
iMac16,1 iMac16,2|k15|sk|hk|w
iMac18,1|k17|sk|hk|w
iMac18,2|k17b|sk|hk|w
iMac19,2|k19|sk19|hk|?
iMac13,2|l12|sl12|hl|w
iMac14,2 iMac15,1|l12|sl|hl|w
iMac17,1|l15|sl15|hl|w
iMac18,3|l17|sl|hl|?
iMac19,1|l19|sl|hl|ws
iMac20,1 iMac20,2|l20|s20|-|ws
iMacPro1,1|ip|sip|-|?
MacPro4,1 MacPro5,1|t09|st|ht|?
MacPro6,1|t13|b13t|-|w
MacPro7,1|t19|sip|-|?
=m4x8|replaceable|2 slots for DDR3-1066 laptop modules (SO-DIMM, PC3-8500), most 4 GB by Apple, 8 GB reported to work (EveryMac); easy, under the bottom cover|repair guide
=m4x6d2|replaceable|2 slots for DDR2 laptop modules (SO-DIMM, 667 or 800 MHz: match the old ones), most 4 GB by Apple, 6 GB reported to work (EveryMac); easy to reach|repair guide
=m4x16|replaceable|2 slots for DDR3-1066 laptop modules (SO-DIMM, PC3-8500), most 4 GB by Apple, 16 GB reported to work (EveryMac); easy, under the bottom cover|repair guide
=mb|soldered|the memory is part of the main board, so choose a used one by the size it already has|repair guide
=ma|soldered|every MacBook Air has its memory on the main board, so choose a used one by the size it already has|repair guide
=mp|soldered|the memory is part of the main board, so choose a used one by the size it already has|Apple
=p4x8|replaceable|2 slots for DDR3-1066 laptop modules (SO-DIMM, PC3-8500), most 4 GB by Apple, 8 GB reported to work (EveryMac); easy, under the bottom cover|Apple
=p8a|replaceable|2 slots for DDR3-1066 laptop modules (SO-DIMM, PC3-8500), most 8 GB; easy, under the bottom cover|Apple
=p8x16a|replaceable|2 slots for DDR3-1066 laptop modules (SO-DIMM, PC3-8500), most 8 GB by Apple, 16 GB reported to work (EveryMac); easy, under the bottom cover|Apple
=p8x16b|replaceable|2 slots for DDR3-1333 laptop modules (SO-DIMM, PC3-10600), most 8 GB by Apple, 16 GB reported to work (EveryMac); easy, under the bottom cover|Apple
=p8x16c|replaceable|2 slots for DDR3-1600 laptop modules (SO-DIMM, PC3-12800), most 8 GB by Apple, 16 GB reported to work (EveryMac); easy, under the bottom cover|Apple
=n09|replaceable|2 slots for DDR3-1066 laptop modules (SO-DIMM, PC3-8500), most 4 GB by Apple, 8 GB reported to work (EveryMac); the case has to be opened, Apple sends owners to a repair shop|repair guide
=n10|replaceable|2 slots for DDR3-1066 laptop modules (SO-DIMM, PC3-8500), most 8 GB by Apple, 16 GB reported to work (EveryMac); very easy, twist off the bottom cover|Apple
=n11|replaceable|2 slots for DDR3-1333 laptop modules (SO-DIMM, PC3-10600), most 8 GB by Apple, 16 GB reported to work (EveryMac); very easy, twist off the bottom cover|Apple
=n12|replaceable|2 slots for DDR3-1600 laptop modules (SO-DIMM, PC3-12800), most 16 GB; very easy, twist off the bottom cover|Apple
=n14|soldered|the memory is part of the main board, so choose a used one by the size it already has|Apple
=n18|replaceable|2 slots for DDR4-2666 laptop modules (SO-DIMM, PC4-21300), most 64 GB; medium hard, the main board has to come out, Apple sends owners to a repair shop|repair guide
=i09|replaceable|2 slots for DDR3-1066 laptop modules (SO-DIMM, PC3-8500), most 8 GB; easy, small door in the bottom edge|Apple
=i10|replaceable|4 slots for DDR3-1066 laptop modules (SO-DIMM, PC3-8500), most 16 GB; easy, small door in the bottom edge|Apple
=i10x32|replaceable|4 slots for DDR3-1066 laptop modules (SO-DIMM, PC3-8500), most 16 GB by Apple, 32 GB reported to work (EveryMac); easy, small door in the bottom edge|Apple
=i11|replaceable|4 slots for DDR3-1333 laptop modules (SO-DIMM, PC3-10600), most 16 GB; easy, small door in the bottom edge|Apple
=i11x32|replaceable|4 slots for DDR3-1333 laptop modules (SO-DIMM, PC3-10600), most 16 GB by Apple, 32 GB reported to work (EveryMac) on most versions; easy, small door in the bottom edge|Apple
=k16|replaceable|2 slots for DDR3-1600 laptop modules (SO-DIMM, PC3-12800), most 16 GB; hard, there is no door: the glued screen has to come off|repair guide
=k14|soldered|8 GB on the main board, cannot be changed|repair guide
=k15|soldered|the memory is part of the main board and cannot be upgraded|Apple
=k17|replaceable|2 slots for DDR4-2133 laptop modules (SO-DIMM, PC4-17000), 16 GB as sold, 32 GB reported to work (iFixit); hard, there is no door: the glued screen has to come off|repair guide
=k17b|replaceable|2 slots for DDR4-2400 laptop modules (SO-DIMM, PC4-19200), most 32 GB; hard, there is no door: the glued screen has to come off|repair guide
=k19|replaceable|2 slots for DDR4 laptop modules (SO-DIMM, 2400 or 2666 MHz: match the old ones), most 32 GB; hard, there is no door: the glued screen has to come off|repair guide
=l12|replaceable|4 slots for DDR3-1600 laptop modules (SO-DIMM, PC3-12800), most 32 GB; very easy, door on the back|Apple
=l15|replaceable|4 slots for DDR3-1867 laptop modules (SO-DIMM, PC3-14900), most 32 GB by Apple, 64 GB reported to work (EveryMac); very easy, door on the back|Apple
=l17|replaceable|4 slots for DDR4-2400 laptop modules (SO-DIMM, PC4-19200), most 64 GB; very easy, door on the back|Apple
=l19|replaceable|4 slots for DDR4-2666 laptop modules (SO-DIMM, PC4-21300), most 64 GB by Apple, 128 GB reported to work (EveryMac); very easy, door on the back|Apple
=l20|replaceable|4 slots for DDR4-2666 laptop modules (SO-DIMM, PC4-21300), most 128 GB; very easy, door on the back|Apple
=ip|replaceable|full-size DDR4 ECC modules (288 pins), sold with up to 128 GB; very hard, the screen and the main board have to come out, Apple sends owners to a repair shop|repair guide
=t09|replaceable|DDR3 ECC modules, 4 slots with one processor or 8 with two, 48 GB and more reported to work (EveryMac); very easy, the side panel opens|repair guide
=t13|replaceable|4 slots for DDR3-1866 ECC modules (PC3-15000), most 64 GB by Apple, 128 GB reported to work (EveryMac); very easy, the outer case lifts off|repair guide
=t19|replaceable|12 slots for DDR4-2933 ECC modules (288 pins, R-DIMM or LR-DIMM, never mixed), most 768 GB, or 1536 GB with 24 or 28 cores; very easy|Apple
=arm|soldered|the memory is part of the Apple chip on every Mac of this kind, so choose a used one by the size it already has|Apple
=s25|replaceable|any 2.5-inch SATA SSD (up to 9.5 mm high) fits in the place of the hard disk; easy to medium, under the bottom cover|repair guide
=s18|replaceable|small 1.8-inch SATA drive, 5 mm high, not the usual 2.5-inch size and hard to find; medium hard|repair guide
=a10|replaceable|thin SSD card with a connector only the MacBook Air of 2010 and 2011 has: buy one made for this model, a normal M.2 SSD does not fit directly; medium hard|repair guide
=a12|replaceable|SSD card with a connector only the MacBook Air of 2012 has in this shape: buy one made for this model, a normal M.2 SSD does not fit directly; medium hard|repair guide
=a13|replaceable|SSD card with an Apple connector (12+16 pins): buy one made for this model, a normal M.2 SSD needs an adapter; medium hard|repair guide
=b12|replaceable|SSD card with an Apple connector (7+17 pins): buy one made for the Retina MacBook Pro of 2012 or early 2013, a normal M.2 SSD does not fit directly; medium hard|repair guide
=b13|replaceable|SSD card with an Apple connector (12+16 pins): buy one made for this model, a normal M.2 SSD needs an adapter; medium hard|repair guide
=b16|replaceable|SSD card with a rare Apple connector (22+34 pins) used only in the 13-inch model with function keys: buy one made for this model; medium hard|repair guide
=b13t|replaceable|SSD card with an Apple connector (12+16 pins): buy one made for this model, a normal M.2 SSD needs an adapter; easy, one screw|repair guide
=ss|soldered|the SSD is part of the main board, so choose a used one by the size it already has or add a USB-C drive|repair guide
=st2|soldered|the SSD chips sit on the main board and are tied to the Apple T2 chip; only an outside USB-C or Thunderbolt drive adds space|repair guide
=sn09|replaceable|any 2.5-inch SATA SSD fits in the place of the hard disk; medium hard, the case has to be opened|repair guide
=sn|replaceable|any 2.5-inch SATA SSD fits in the place of the hard disk; medium hard|repair guide
=sn14|replaceable|either a 2.5-inch SATA SSD in the place of the hard disk, or an Apple SSD card (12+16 pins), which needs a special flat cable if the Mac was sold without one; medium hard|repair guide
=si|replaceable|a 2.5-inch SATA SSD fits in the place of the 3.5-inch hard disk with a mounting frame; medium hard, the screen has to come off|repair guide
=sk12|replaceable|a 2.5-inch SATA SSD in the place of the hard disk, or an Apple SSD card (7+17 pins); hard, the glued screen has to come off|repair guide
=sk|replaceable|a 2.5-inch SATA SSD in the place of the hard disk; the socket for an Apple SSD card may be missing if the Mac was sold without one; hard, the glued screen has to come off|repair guide
=sk19|replaceable|a 2.5-inch SATA SSD fits in the place of the hard disk; hard, the glued screen has to come off|repair guide
=sl12|replaceable|a 2.5-inch SATA SSD with a mounting frame in the place of the hard disk, or an Apple SSD card (7+17 pins); hard, the glued screen has to come off|repair guide
=sl|replaceable|a 2.5-inch SATA SSD with a mounting frame in the place of the hard disk, or an Apple SSD card behind the main board; hard, the glued screen has to come off|repair guide
=sl15|replaceable|a 2.5-inch SATA SSD with a mounting frame in the place of the hard disk, or an Apple SSD card (12+16 pins) made for 2015 models, later ones cause crashes; hard, the glued screen has to come off|repair guide
=s20|soldered|the SSD chips sit on the main board and are tied to the Apple T2 chip (4 and 8 TB versions add a card that holds half); only an outside drive adds space|repair guide
=sip|partly|the storage cards come out, but they are made only by Apple and tied to the T2 chip, so a normal M.2 SSD does not fit; add an outside drive instead|repair guide
=st|replaceable|any SATA SSD fits in the drive bays with a 2.5 to 3.5-inch frame; very easy, the side panel opens|repair guide
=arms|soldered|the SSD is part of the main board, so choose a used one by the size it already has or add a USB-C drive|repair guide
=mini24|partly|one storage card comes out, but it is a special Apple type, a normal M.2 SSD does not fit; medium hard, and a second Mac is needed to set it up again|repair guide
=studio|partly|the storage cards come out, but they are a special Apple type, a normal M.2 SSD does not fit; medium hard, and a second Mac is needed to set it up again|Apple
=pro23|partly|two storage cards come out easily, but they are a special Apple type, and a second Mac is needed to set it up again; normal SSDs fit on a PCIe card|Apple
=h25|replaceable|2.5-inch SATA disk, up to 9.5 mm high; easy to medium, but an SSD in its place is far faster|repair guide
=h18|replaceable|1.8-inch SATA disk, 5 mm high, or an SSD of that size; medium hard and hard to find|repair guide
=hn09|replaceable|2.5-inch SATA disk; medium hard, but an SSD in its place is far faster|repair guide
=hn|replaceable|2.5-inch SATA disk, if the Mac has one; medium hard, but an SSD in its place is far faster|repair guide
=hi|replaceable|3.5-inch SATA disk; medium hard, the screen has to come off|repair guide
=hk|replaceable|2.5-inch SATA disk, if the Mac has one; hard, the glued screen has to come off|repair guide
=hl|replaceable|3.5-inch SATA disk, if the Mac has one; hard, the glued screen has to come off|repair guide
=ht|replaceable|four 3.5-inch SATA disks on sleds; very easy, the side panel opens|repair guide
=w|replaceable|separate card inside: buy the same Apple part for this model|repair guide
=w20|replaceable|separate card inside, shown for the 20-inch version: buy the same Apple part for this model|repair guide
=ws|soldered|the Wi-Fi chip is part of the main board; a USB adapter is the only way to change it|repair guide'
}

mac_upgrades() { # model id, product name, architecture, answer of macOS to "Upgradeable Memory", laptop or desktop : upgrade lines
  local row= part answer detail from tab
  tab=$(printf '\t')
  if [ "$3" = arm64 ]; then
    case "$1" in
      Mac16,10 | Mac16,11) row="arm|mini24|-|?" ;;
      Mac13,1 | Mac13,2 | Mac14,13 | Mac14,14 | Mac15,14 | Mac16,9 | Mac17,14 | Mac17,15) row="arm|studio|-|?" ;;
      Mac14,8) row="arm|pro23|-|?" ;;
      Macmini9,1 | Mac14,3 | Mac14,12 | iMac21,1 | iMac21,2 | Mac15,4 | Mac15,5) row="arm|arms|-|?" ;;
      *)
        # every laptop with an Apple chip so far has its SSD on the main board; other new desktops are not confirmed
        case "$1 $2" in *MacBook*) row="arm|arms|-|?" ;; *) row="arm|?|-|?" ;; esac ;;
    esac
  fi
  mac_upgrade_table | awk -F'|' -v id="$1" -v row="$row" -v says="$4" -v kind="$5" '
    /^=/ { k = substr($1, 2); a[k] = $2; d[k] = $3; s[k] = $4; next }
    row == "" && id != "" && NF == 5 { n = split($1, m, " "); for (i = 1; i <= n; i++) if (m[i] == id) { row = substr($0, length($1) + 2); break } }
    END {
      known = (row != "")
      if (!known) row = "?|?|-|?"
      split(row, c, "|"); split("RAM|SSD|hard disk|Wi-Fi card", part, "|")
      look = (id == "") ? "the model identifier is not known: open the Apple menu, About This Mac, System Report, and look it up on ifixit.com" : "not confirmed for this model: look up " id " on ifixit.com or support.apple.com"
      for (i = 1; i <= 4; i++) {
        if (c[i] == "-") continue
        if (c[i] in a) print part[i] "\t" a[c[i]] "\t" d[c[i]] "\t" s[c[i]]
        else if (i == 1 && !known && kind == "laptop" && says == "No") print part[i] "\tsoldered\tmacOS says that the memory of this laptop cannot be upgraded\tread from this computer"
        else print part[i] "\tunknown\t" look "\tno source yet"
      }
    }' | while IFS="$tab" read -r part answer detail from; do
    mac_out upgrade "$part" "$answer" "$detail" "$from"
  done
}

# RAM modules as finished "ram" lines, one per slot the system lists, then META lines with the totals
mac_ram_slots() { # 1 if soldered, number of slots this model has if known
  printf '%s\n' "$MAC_FLAT" | awk -F'\t' -v soldered="$1" -v total="${2:-0}" '
    function gb(s,  a) { gsub(/,/, ".", s); split(s, a, " "); return (a[2] == "TB") ? a[1] * 1024 : (a[2] == "MB") ? a[1] / 1024 : a[1] + 0 }
    function letter(n) { return ((n > 26) ? substr(abc, int((n - 1) / 26), 1) : "") substr(abc, (n - 1) % 26 + 1, 1) }
    BEGIN { abc = "ABCDEFGHIJKLMNOPQRSTUVWXYZ" }
    $2 != "Memory" { next }
    $1 == "H" { name[$3] = $5; ord[++n] = $3 }
    $1 == "K" { v[$3, $4] = $5 }
    END {
      for (i = 1; i <= n; i++) {
        id = ord[i]; if (!((id, "Size") in v)) continue
        used = (v[id, "Size"] ~ /^[0-9]/); sp = v[id, "Speed"]; sub(/ .*/, "", sp); m = name[id]
        # memory channel: the letter after "Channel" (a bank number is not a channel)
        ch = ""; if (match(m, /Channel ?[A-Z]/)) ch = substr(m, RSTART + RLENGTH - 1, 1)
        if (ch != "" && !(ch in seen)) { seen[ch] = 1; chan++ }
        if (used) { nu++; if (sp + 0 > mts) mts = sp + 0; if (ch != "" && !(ch in full)) { full[ch] = 1; filled++ } } else ne++
        if (m == "Location") m = "not named by macOS"   # virtual Macs give this word instead of a slot name
        print "ram\tRAM " letter(++k) "1\t" (used ? gb(v[id, "Size"]) : 0) "\t" (used ? v[id, "Type"] : "") "\t" (used ? sp : "") "\t1\t" m "\t" (used ? (soldered ? "soldered" : "used") : "empty")
      }
      while (k > 0 && k < total) { ne++; print "ram\tRAM " letter(++k) "1\t0\t\t\t1\tnot listed by this macOS\tempty" }
      print "META\tramslots\t" (k + 0); print "META\tramused\t" (nu + 0); print "META\tramempty\t" (ne + 0)
      print "META\tchannels\t" ((chan > 1) ? chan : ""); print "META\tchannelsfilled\t" filled; print "META\tmts\t" (mts ? mts : "")
    }'
}

# Graphics chips: name GB lanes API device-id slot-name built-in
mac_gpus() {
  printf '%s\n' "$MAC_FLAT" | awk -F'\t' '
    $2 != "Graphics/Displays" { next }
    $1 == "H" { ord[++n] = $3 }
    $1 == "K" { v[$3, $4] = $5 }
    END {
      for (i = 1; i <= n; i++) {
        id = ord[i]; if (!((id, "Chipset Model") in v)) continue
        m = v[id, "VRAM (Total)"]; if (m == "") m = v[id, "VRAM (Dynamic, Max)"]; if (m == "") m = v[id, "VRAM (Max)"]
        if (m != "") { gsub(/,/, ".", m); split(m, a, " "); m = (a[2] == "MB") ? a[1] / 1024 : a[1] + 0 }
        w = v[id, "PCIe Lane Width"]; sub(/^x/, "", w)
        api = v[id, "Metal Support"]
        if (api == "") { api = v[id, "Metal Family"]; if (api == "") api = v[id, "Metal"]; if (sub(/^Supported, /, "", api)) { sub(/^Metal GPUFamily/, "Metal, GPU family", api); sub(/^feature set/, "Metal, feature set", api) } }
        d = v[id, "Device ID"]; sub(/^0x/, "", d); s = v[id, "Slot"]; sub(/@.*/, "", s)
        print "GPU\t" v[id, "Chipset Model"] "\t" m "\t" w "\t" api "\t" d "\t" s "\t" ((v[id, "Bus"] == "Built-In") ? 1 : 0) "\t" v[id, "Total Number of Cores"]
      }
    }'
}

# Drives. Reads system_profiler (flat), diskutil list and df; prints one line per part or drive:
#   part kind model GB lanes gen negotiated-GB/s BSD-name      drive kind model GB free role GB/s parts
mac_disks() {
  printf '%s\n@@DISKUTIL\n%s\n@@DF\n%s\n' "$MAC_FLAT" "$MAC_DISKUTIL" "$MAC_DF" | awk '
    BEGIN { FS = "\t" }
    function bytes(s,  p) { p = index(s, "("); if (p) { s = substr(s, p); gsub(/[^0-9]/, "", s); return s + 0 } return size(s) }
    function size(s,  a, k) {
      sub(/^[ *+]*/, "", s); k = split(s, a, " "); gsub(/,/, ".", a[1])
      return a[1] * ((a[2] == "TB") ? 1e12 : (a[2] == "GB") ? 1e9 : (a[2] == "MB") ? 1e6 : (a[2] == "KB") ? 1e3 : 1)
    }
    function whole(s) { if (match(s, /^disk[0-9]+/)) return substr(s, 1, RLENGTH); return s }
    function rate(g) { return (g == "2.5") ? 0.25 : (g == "5.0" || g == "5") ? 0.5 : (g == "8.0" || g == "8") ? 0.985 : (g == "16.0" || g == "16") ? 1.969 : (g == "32.0" || g == "32") ? 3.938 : 0 }
    function gen(g) { return (g == "2.5") ? 1 : (g + 0 == 5) ? 2 : (g + 0 == 8) ? 3 : (g + 0 == 16) ? 4 : (g + 0 == 32) ? 5 : "" }
    function gbs(s) { return (s ~ /Gb\/s/) ? sprintf("%.1f", (s + 0) * ((s + 0 >= 10) ? 0.12 : 0.1)) : (s ~ /Mb\/s/) ? sprintf("%.2f", (s + 0) / 8000) : "" }
    function add(d) { if (!(d in known)) { known[d] = 1; disk[++nd] = d } }
    $0 == "@@DISKUTIL" { mode = 1; FS = " "; next }
    $0 == "@@DF" { mode = 2; next }
    !mode && $1 == "H" { par[$3] = $4; name[$3] = $5; ord[++n] = $3; sec[$3] = $2; next }
    !mode && $1 == "K" { v[$3, $4] = $5; next }
    mode == 1 && /^\/dev\/disk/ {
      cur = $1; sub(/^\/dev\//, "", cur); attr[cur] = $0; virt = ($0 ~ /virtual/)
      if ($0 !~ /synthesized|virtual|disk image/) add(cur)
      next
    }
    mode == 1 && /(Physical Stores?|Logical Volume on) disk/ {
      k = split($0, w, /[ ,]+/)
      for (i = 1; i <= k; i++) if (w[i] ~ /^disk[0-9]/ && index(" " store[cur] " ", " " whole(w[i]) " ") == 0) store[cur] = store[cur] " " whole(w[i])
      next
    }
    mode == 1 && $1 == "0:" && $NF == cur { if (virt && $2 ~ /partition_scheme/) add(cur); s = $(NF - 2) " " $(NF - 1); sz[cur] = size(s); next }
    mode == 2 && $1 ~ /^\/dev\/disk/ { d = $1; sub(/^\/dev\//, "", d); dfree[d] = $4 * 1024; mnt[d] = ($NF == "/") ? "/" : ($0 ~ / \/System\/Volumes\/Data$/) ? "data" : ""; next }
    END {
      # internal drives as the NVMe and SATA reports list them
      for (i = 1; i <= n; i++) {
        id = ord[i]; nv = (sec[id] == "NVMExpress"); sa = (sec[id] ~ /SATA|Serial-ATA/)
        if (!(nv || sa) || !((id, "Model") in v) || !((id, "Capacity") in v)) continue
        d = v[id, "BSD Name"]; if (d == "") d = "?" i
        if (d in kind) continue
        m = v[id, "Model"]; gsub(/  +/, " ", m); sub(/ $/, "", m); mod[d] = m; cap[d] = bytes(v[id, "Capacity"])
        if (nv) {
          kind[d] = "NVMe SSD"; x = v[id, "Link Width"]; sub(/^x/, "", x); y = v[id, "Link Speed"]; sub(/ .*/, "", y); gsub(/,/, ".", y)
          lw[d] = x; lg[d] = gen(y); if (x != "" && rate(y)) lk[d] = sprintf("%.1f", x * rate(y))
        } else {
          kind[d] = (v[id, "Medium Type"] ~ /Rotational/) ? "HDD" : "SATA SSD"
          if (name[par[id]] ~ /^Intel .*Chipset/) cs[d] = "chipset"
          x = v[par[id], "Negotiated Link Speed"]; if (x == "") x = v[par[id], "Link Speed"]
          if (x ~ /igabit/) lk[d] = sprintf("%.2f", (x + 0) / 10)
        }
        add(d); listed[++nl] = d
      }
      # USB drives: speed of the device that carries the disk
      for (i = 1; i <= n; i++) if (sec[ord[i]] == "USB" && v[ord[i], "BSD Name"] ~ /^disk[0-9]+$/) {
        x = ord[i]; while (x && !((x, "Speed") in v) && !((x, "Link Speed") in v)) x = par[x]
        s = v[x, "Speed"]; if (s == "") s = v[x, "Link Speed"]; sub(/^Up to /, "", s); usb[v[ord[i], "BSD Name"]] = gbs(s)
      }
      # mounted volumes -> free space and role of the drives below them
      for (i = 1; i <= n; i++) {
        id = ord[i]; if (sec[id] != "Storage" || !((id, "Mount Point") in v)) continue
        d = v[id, "BSD Name"]; w0 = whole(d); base = (w0 in store) ? store[w0] : " " w0
        phys = 0; for (j = i + 1; j <= n && par[ord[j]] == id; j++) if (name[ord[j]] ~ /^Physical Drive/) { phys = ord[j]; break }
        k = split(base, w, " ")
        for (j = 1; j <= k; j++) {
          f = v[id, "Free"]; if (f == "") f = v[id, "Available"]
          if (f != "") { spfree[w[j]] = 1; if (free[w[j]] == "" || bytes(f) > free[w[j]] + 0) free[w[j]] = bytes(f) }
          mp = v[id, "Mount Point"]; if (mp == "/" || mp == "/System/Volumes/Data") sys[w[j]] = 1
          if (phys) { proto[w[j]] = v[phys, "Protocol"]; if (v[phys, "Internal"] == "No") ext[w[j]] = 1; med[w[j]] = v[phys, "Medium Type"]; if (mod[w[j]] == "" && v[phys, "Internal"] == "Yes") mod[w[j]] = v[phys, "Device Name"] }
        }
      }
      for (d in dfree) {
        w0 = whole(d); base = (w0 in store) ? store[w0] : " " w0; k = split(base, w, " ")
        for (j = 1; j <= k; j++) { if (free[w[j]] == "" || dfree[d] > free[w[j]]) if (!(w[j] in spfree)) free[w[j]] = dfree[d]; if (mnt[d] != "") sys[w[j]] = 1 }
      }
      for (i = 1; i <= nl; i++) { d = listed[i]; print "part\t" kind[d] "\t" mod[d] "\t" sprintf("%.0f", cap[d] / 1e9) "\t" lw[d] "\t" lg[d] "\t" lk[d] "\t" d "\t" ((ext[d] || attr[d] ~ /external/) ? 1 : 0) "\t" cs[d] }
      # two drives below one volume are a Fusion Drive
      for (c in store) {
        k = split(store[c], w, " "); if (k < 2) continue
        hd = ss = 0; for (j = 1; j <= k; j++) { if (kind[w[j]] == "HDD") hd = w[j]; if (kind[w[j]] ~ /SSD/) ss = w[j] }
        if (!hd || !ss) continue
        gone[hd] = 1; gone[ss] = 1
        print "drive\tFusion\t" mod[ss] " + " mod[hd] "\t" sprintf("%.0f", (cap[ss] + cap[hd]) / 1e9) "\t" ((free[hd] != "") ? sprintf("%.0f", free[hd] / 1e9) : "") "\t" ((sys[hd] || sys[ss]) ? "system" : "data") "\t" lk[hd] "\t" ss " " hd "\t" sprintf("%.0f", cap[ss] / 1e9)
      }
      for (i = 1; i <= nd; i++) {
        d = disk[i]; if (d in gone) continue
        e = (ext[d] || attr[d] ~ /external/)
        t = kind[d]; p = proto[d]
        if (t == "") t = (p == "USB") ? "USB drive" : (med[d] ~ /Rotational/) ? "HDD" : (p ~ /PCI-Express|Apple Fabric|NVMe/) ? "NVMe SSD" : (p ~ /SATA/) ? "SATA SSD" : (e && (d in usb)) ? "USB drive" : ""
        if (p == "Disk Image" || p == "Secure Digital") continue
        c = cap[d] ? cap[d] : sz[d]
        print "drive\t" t "\t" (e ? "external drive" : mod[d]) "\t" (c ? sprintf("%.0f", c / 1e9) : "") "\t" ((free[d] != "") ? sprintf("%.0f", free[d] / 1e9) : "") "\t" (e ? "external" : sys[d] ? "system" : "data") "\t" (lk[d] != "" ? lk[d] : usb[d]) "\t" d
      }
    }'
}

# Sockets for cables: Thunderbolt ports and USB controllers
#   tb receptacle bus Gb/s in-use        usb name driver pci-id devices fastest
mac_ports() {
  printf '%s\n' "$MAC_FLAT" | awk -F'\t' '
    $1 == "H" { par[$3] = $4; name[$3] = $5; ord[++n] = $3; sec[$3] = $2 }
    $1 == "K" { v[$3, $4] = $5 }
    END {
      for (i = 1; i <= n; i++) {
        id = ord[i]
        if (sec[id] ~ /^Thunderbolt/ && ((id, "Receptacle") in v)) {
          s = v[id, "Speed"]; g = ""; if (match(s, /[0-9]+ Gb\/s/)) { g = substr(s, RSTART, RLENGTH); sub(/ .*/, "", g) }
          b = name[par[id]]; if (!sub(/^.*Bus /, "", b)) b = 0
          print "tb\t" v[id, "Receptacle"] "\t" b "\t" g "\t" (!((id, "Status") in v) ? "?" : (v[id, "Status"] ~ /^No device/) ? 0 : 1)
        }
        if (sec[id] == "USB" && sec[par[id]] == "USB" && par[par[id]] == 0) {
          bus[++nb] = id
        }
        if (sec[id] == "USB" && name[id] !~ /(^|[^A-Za-z])[Hh][Uu][Bb]([^A-Za-z]|$)/ && (((id, "Product ID") in v) || ((id, "USB Product ID") in v)) && v[id, "Built-In"] != "Yes") {
          x = id; while (par[par[x]]) x = par[x]
          dev[x]++; s = v[id, "Speed"]; if (s == "") s = v[id, "Link Speed"]; sub(/^Up to /, "", s)
          r = s + 0; if (s ~ /Gb\/s/) r = r * 1000; if (r > top[x]) { top[x] = r; txt[x] = s }
        }
      }
      for (i = 1; i <= nb; i++) {
        id = bus[i]; d = v[id, "Host Controller Driver"]; if (d == "") d = v[id, "Driver"]
        if (d ~ /VHCI/ || name[id] ~ /T2|iBridge/) continue # the bus inside the T2 chip
        p = v[id, "PCI Device ID"]; gsub(/^0x| +$/, "", p); m = name[id]; sub(/ Bus$/, "", m)
        print "usb\t" m "\t" d "\t" p "\t" (dev[id] + 0) "\t" txt[id]
      }
    }' | sort -t "$(printf '\t')" -k1,1 -k2,2n
}

# Cards in named PCIe slots and Ethernet chips, by the names system_profiler gives them
mac_cards() {
  printf '%s\n' "$MAC_FLAT" | awk -F'\t' '
    $1 == "H" { name[$3] = $5; ord[++n] = $3; sec[$3] = $2 }
    $1 == "K" { v[$3, $4] = $5 }
    END {
      for (i = 1; i <= n; i++) {
        id = ord[i]
        if (sec[id] == "PCI" && ((id, "Slot") in v) && v[id, "Type"] !~ /Audio/) {
          s = v[id, "Slot"]; sub(/@.*/, "", s); w = v[id, "Link Width"]; sub(/^x/, "", w); g = v[id, "Link Speed"] + 0
          print "CARD\t" s "\t" ((name[id] ~ /^pci/) ? "" : name[id]) "\t" v[id, "Type"] "\t" w "\t" ((g == 2.5) ? 1 : (g == 5) ? 2 : (g == 8) ? 3 : (g == 16) ? 4 : (g == 32) ? 5 : "")
        }
        if (sec[id] ~ /^Ethernet/ && v[id, "Bus"] ~ /^PCI/) {
          w = v[id, "Link Width"]; if (w == "") w = v[id, "PCIe Link Width"]; sub(/^x/, "", w); g = v[id, "PCIe Link Speed"] + 0
          print "ETH\t" name[id] "\t" v[id, "Maximum Link Speed"] "\t" w "\t" ((g == 2.5) ? 1 : (g == 5) ? 2 : (g == 8) ? 3 : (g == 16) ? 4 : "")
        }
      }
    }'
}

# Puts the tables together: prints finished gpu, slot, disk and share lines, and META lines for the notes
mac_compose() {
  awk '
    BEGIN { FS = "\t"; abc = "ABCDEFGHIJKLMNOPQRSTUVWXYZ" }
    function letter(n) { return ((n > 26) ? substr(abc, int((n - 1) / 26), 1) : "") substr(abc, (n - 1) % 26 + 1, 1) }
    function slot(label, type, wired, speed, what, now, gen, via, addr) { print "slot\t" label "\t" type "\t1\t" wired "\t" speed "\t" what "\t" now "\t" gen "\t" via "\t" addr; if (via == "chipset") chip = chip (chip == "" ? "" : ", ") label }
    function put(list, item) { return (list == "") ? item : list ", " item }
    function norm(s) { s = tolower(s); gsub(/\(r\)|\(tm\)|amd|intel| /, "", s); return s }
    $1 == "VAR" { var[$2] = $3 }
    $1 == "GPU" { ng++; for (i = 2; i <= 9; i++) g[ng, i - 1] = $i }
    $1 == "LIM" { lim[norm($2)] = $3 }
    # p: 1 id 2 root 3 kind 4 name 5 address 6 lanes 7 gen 8 most lanes 9 best gen 10 via 11 slot 12 device id 13 model 14 on Thunderbolt 15 GB/s
    $1 == "PCI" { np++; for (i = 2; i <= 16; i++) p[np, i - 1] = $i }
    $1 == "CARD" { if (!($2 in card)) { card[$2] = $3; cardtype[$2] = $4; cardw[$2] = $5; cardg[$2] = $6 }; ncard++ }
    $1 == "ETH" { ne++; eth[ne] = $2; ethmax[ne] = $3; ethw[ne] = $4; ethg[ne] = $5 }
    $1 == "part" { nd++; for (i = 2; i <= 10; i++) part[nd, i - 1] = $i }
    $1 == "drive" { nv++; for (i = 2; i <= 9; i++) drv[nv, i - 1] = $i }
    $1 == "tb" { nt++; for (i = 2; i <= 5; i++) tb[nt, i - 1] = $i }
    $1 == "usb" { nu++; for (i = 2; i <= 6; i++) usb[nu, i - 1] = $i }
    END {
      arm = (var["arch"] == "arm64"); soc = arm ? "soc" : ""

      # named PCIe slots (Mac Pro), in the order of their numbers, empty ones too
      for (i = 1; i <= np; i++) if (p[i, 3] == "slot") {
        s = p[i, 11]; gsub(/[^0-9]/, "", s); k = ++ns
        while (k > 1 && num[k - 1] > s + 0) { num[k] = num[k - 1]; sl[k] = sl[k - 1]; k-- }
        num[k] = s + 0; sl[k] = i
      }
      for (k = 1; k <= ns; k++) {
        i = sl[k]; s = p[i, 11]; lab[s] = "PCIe " letter(++npc) "1"
        what = ""; if (p[i, 5] + 0 > 0) what = (card[s] != "") ? card[s] : (p[i, 12] != "") ? p[i, 12] : (cardtype[s] != "") ? cardtype[s] : "a card"
        if (what == "") free++
        # a switch below the processor can carry several slots
        r = p[i, 2]; onroot[r] = put(onroot[r], lab[s]); cnt[r]++; rootname[r] = p[i, 13]; rootrate[r] = p[i, 15]
        line[k] = lab[s] "\t" "PCIe" "\t" p[i, 8] "\t" p[i, 9] "\t" what "\t" (what == "" ? "" : p[i, 6]) "\t" (what == "" ? "" : p[i, 7]) "\t" p[i, 10] "\t" s
      }
      for (i = 1; i <= np; i++) if (p[i, 3] == "thunderbolt" && p[i, 11] == "" && (p[i, 2] in cnt)) { r = p[i, 2]; onroot[r] = put(onroot[r], "the Thunderbolt controller outside the slots"); cnt[r]++ }
      # slots known only by the card in them (Apple chip Mac Pro)
      if (!ns) for (s in card) if (s ~ /^Slot/) { n2++; key[n2] = s }
      for (i = 2; i <= n2; i++) { s = key[i]; for (k = i; k > 1 && key[k - 1] > s; k--) key[k] = key[k - 1]; key[k] = s }
      for (i = 1; i <= n2; i++) { s = key[i]; lab[s] = "PCIe " letter(++npc) "1"; line[++ns] = lab[s] "\tPCIe\t\t\t" ((card[s] != "") ? card[s] : cardtype[s]) "\t" cardw[s] "\t" cardg[s] "\t" soc "\t" s }

      # graphics
      for (i = 1; i <= ng; i++) {
        nm = g[i, 1]; use = (norm(nm) in lim) ? lim[norm(nm)] : ""
        if (nm ~ /AMD|ATI|Radeon|FirePro/) amd = 1
        if (api == "") api = g[i, 4]
        if (arm) {
          if (use == "") use = var["usable"]; if (best == "") best = use
          out[i] = "gpu\t" (i - 1) "\t" nm (g[i, 8] != "" ? " (" g[i, 8] " graphics cores)" : "") "\t" var["ram"] "\t\t1\t\t\t\t\t" g[i, 4] "\t" use "\tyes"
          continue
        }
        if (use == "") use = g[i, 2]
        if (g[i, 7] == 1) { out[i] = "gpu\t" (i - 1) "\t" nm "\t" g[i, 2] "\t\t1\t\t\t\t\t" g[i, 4] "\t" use "\tyes"; continue }
        if (best == "") best = use
        d = 0; for (k = 1; k <= np && !d; k++) if (p[k, 3] == "gpu" && !taken[k] && tolower(p[k, 12]) == tolower(g[i, 5])) d = k
        if (d) taken[d] = 1
        s = g[i, 6]; now = (g[i, 3] != "") ? g[i, 3] : (d ? p[d, 6] : "")
        if (s in lab) l = lab[s]
        else {
          l = "PCIe " letter(++npc) "1"
          # soldered: the lanes in use are the lanes on the board, whatever the chips could do
          w = (now != "" && !(d && p[d, 14])) ? now : (d ? p[d, 8] : "")
          line[++ns] = l "\tPCIe\t" w "\t" (d ? p[d, 9] : "") "\t" nm ((d && p[d, 14]) ? " in an external box on Thunderbolt" : "") "\t" now "\t" (d ? p[d, 7] : "") "\t" (d ? p[d, 10] : "") "\t" (d ? p[d, 5] : s)
        }
        out[i] = "gpu\t" (i - 1) "\t" nm "\t" g[i, 2] "\t\t1\t" l "\t" now "\t" (d ? p[d, 8] : "") "\t" (d ? p[d, 9] : "") "\t" g[i, 4] "\t" use "\tno"
      }
      for (i = 1; i <= ng; i++) print out[i]
      for (k = 1; k <= ns; k++) { split(line[k], a, "\t"); slot(a[1], a[2], a[3], a[4], a[5], a[6], a[7], a[8], a[9]) }

      # built-in drives: the PCIe or SATA controller they hang on, in order
      for (i = 1; i <= nd; i++) {
        if (part[i, 8] == 1) continue
        if (part[i, 1] == "NVMe SSD") {
          l = "NVMe " letter(++nn) "1"; for (d = 1; d <= np; d++) if (p[d, 3] == "nvme" && !p[d, 14] && !taken[d]) break
          if (d <= np) taken[d] = 1; else d = 0
          if (part[i, 4] == "" && !d) nolink = 1
          slot(l, "NVMe", d ? p[d, 8] : part[i, 4], d ? p[d, 9] : part[i, 5], part[i, 2] ", " part[i, 3] " GB", (part[i, 4] != "") ? part[i, 4] : (d ? p[d, 6] : ""), (part[i, 5] != "") ? part[i, 5] : (d ? p[d, 7] : ""), d ? p[d, 10] : soc, d ? p[d, 5] : "")
        } else {
          l = "SATA " letter(++nsa) "1"; for (d = 1; d <= np; d++) if (p[d, 3] == "sata") break
          if (d > np) d = 0
          slot(l, "SATA", "", (part[i, 6] != "") ? (part[i, 6] * 10) " Gb/s" : "", part[i, 2] ", " part[i, 3] " GB", "", "", d ? p[d, 10] : part[i, 9], d ? p[d, 5] : "")
        }
        at[part[i, 7]] = l
      }
      for (d = 1; d <= np; d++) if (p[d, 3] == "sata" && !nsa) satafree = 1

      # Thunderbolt sockets; on Intel two of them share the PCIe lanes of one controller
      for (d = 1; d <= np; d++) if (p[d, 3] == "thunderbolt") { nh++; if (nh == 1) h = d; else if (p[d, 8] != p[h, 8] || p[d, 9] != p[h, 9] || p[d, 10] != p[h, 10]) mixed = 1 }
      if (arm || mixed) h = 0
      # laptops with 40 Gb/s sockets have no other USB sockets; a USB device there does not say which socket it is in
      for (i = 1; i <= nt; i++) if (var["kind"] == "laptop" && tb[i, 3] + 0 >= 40) conly = 1
      for (i = 1; i <= nu; i++) if (usb[i, 4] > 0 && (conly || usb[i, 2] ~ /XHCITR|AppleT[0-9]+USBXHCI/)) inc += usb[i, 4]
      for (i = 1; i <= nt; i++) {
        l = "Thunderbolt " letter(i) "1"
        slot(l, "Thunderbolt", h ? p[h, 8] : "", (tb[i, 3] != "") ? tb[i, 3] " Gb/s" : "", (tb[i, 4] == "?") ? "not known: macOS does not say" : tb[i, 4] ? "a Thunderbolt device" : inc ? "not known: no Thunderbolt device, but " inc " USB " (inc == 1 ? "device is" : "devices are") " in the USB-C sockets" : "", h ? p[h, 6] : "", h ? p[h, 7] : "", h ? p[h, 10] : soc, "socket " tb[i, 1] ", controller " tb[i, 2])
        c = tb[i, 2]; if (!(c in ports)) order[++nc] = c; ports[c] = put(ports[c], l); nport[c]++
      }

      # network chips
      for (d = 1; d <= np; d++) if (p[d, 3] == "ethernet" && !p[d, 14]) {
        e++; what = (e in eth) ? eth[e] : p[d, 13]
        slot("Network " letter(++nw) "1", "Network", p[d, 8], p[d, 9], "Ethernet" (what != "" ? " " what : "") ((e in eth) && ethmax[e] != "" ? ", " ethmax[e] : ""), p[d, 6], p[d, 7], p[d, 10], p[d, 5])
      }
      if (!np) for (e = 1; e <= ne; e++) slot("Network " letter(++nw) "1", "Network", ethw[e], ethg[e], "Ethernet " eth[e] (ethmax[e] != "" ? ", " ethmax[e] : ""), ethw[e], ethg[e], soc, "")
      for (d = 1; d <= np; d++) if (p[d, 3] == "wifi" && !p[d, 14]) {
        if (p[d, 2] in wifi) continue
        wifi[p[d, 2]] = 1; slot("Network " letter(++nw) "1", "Network", p[d, 8], p[d, 9], "Wi-Fi chip", p[d, 6], p[d, 7], p[d, 10], p[d, 5])
      }

      # USB controllers; those inside a Thunderbolt chip or an Apple chip serve the USB-C sockets
      for (i = 1; i <= nu; i++) {
        for (d = 1; d <= np; d++) if (p[d, 3] == "usb" && !taken[d] && usb[i, 3] != "" && tolower(p[d, 12]) == tolower(usb[i, 3])) break
        if (d <= np) taken[d] = 1; else d = 0
        c = (conly || usb[i, 2] ~ /XHCITR/ || (d && p[d, 14]) || usb[i, 2] ~ /AppleT[0-9]+USBXHCI/)
        n = usb[i, 4]; what = n ? n (n == 1 ? " device" : " devices") (c ? " in the USB-C sockets" : "") (usb[i, 5] != "" ? ", fastest " usb[i, 5] : "") : ""
        if (c && !n) continue
        if (c) usbinc = 1
        slot("USB " letter(++nb) "1", "USB", (d && !c) ? p[d, 8] : "", usb[i, 1], what, (d && !c) ? p[d, 6] : "", (d && !c) ? p[d, 7] : "", d ? p[d, 10] : (usb[i, 3] ~ /^(a36d|06ed)$/) ? "chipset" : soc, d ? p[d, 5] : "")
      }

      # drives, the system drive first
      for (k = 1; k <= 3; k++) for (i = 1; i <= nv; i++) {
        r = drv[i, 5]; if ((k == 1 && r != "system") || (k == 2 && r != "data") || (k == 3 && r != "external")) continue
        if (drv[i, 2] == "" && var["vm"] == 1) drv[i, 2] = "virtual disk"
        m = split(drv[i, 7], a, " "); l = ""; for (c = 1; c <= m; c++) if (a[c] in at) l = (l == "") ? at[a[c]] : l " + " at[a[c]]
        print "disk\tDisk " letter(++nk) "1\t" drv[i, 2] "\t" drv[i, 3] "\t" drv[i, 1] "\t" l "\t" drv[i, 4] "\t" r "\t" drv[i, 6]
        if (r == "system") { sfree = drv[i, 4]; if (drv[i, 1] == "Fusion") fusion = drv[i, 8]; if (drv[i, 1] == "HDD") hdd = 1 }
      }

      # links that several parts share
      if (arm) print "share\tunified memory\t\tprocessor, graphics"
      for (d = 1; d <= np; d++) if (p[d, 3] == "dmi") dmi = p[d, 15] ? p[d, 15] : dmi
      if (chip ~ /,/) print "share\tchipset link to the processor (DMI)\t" dmi "\t" chip
      for (i = 1; i <= np; i++) if (p[i, 3] == "slot" && cnt[p[i, 2]] > 1) { r = p[i, 2]; print "share\tprocessor port " rootname[r] " (PCIe switch)\t" ((rootrate[r] + 0 > 0) ? rootrate[r] : "") "\t" onroot[r]; cnt[r] = 0 }
      if (!arm) for (i = 1; i <= nc; i++) if (nport[order[i]] > 1) print "share\tThunderbolt controller " order[i] "\t" (h ? p[h, 15] : "") "\t" ports[order[i]]

      print "META\tgpus\t" ng; print "META\tapi\t" api; print "META\tusable\t" best; print "META\tamd\t" amd
      print "META\tnolink\t" nolink; print "META\tsatafree\t" satafree; print "META\tusbinc\t" usbinc; print "META\tfusion\t" fusion
      print "META\thddsystem\t" hdd; print "META\tsystemfree\t" sfree; print "META\tdmi\t" ((chip ~ /,/ && dmi == "") ? 1 : "")
    }'
}

# Highest speed of the fast cores in GHz, from the table Apple chips keep in the device tree (Hz up to M3, kHz from M4)
mac_arm_ghz() {
  mac_run 5 ioreg -r -k voltage-states5-sram -d 1 -l -w0 | awk '
    function byte(s) { return (index("0123456789abcdef", substr(s, 1, 1)) - 1) * 16 + index("0123456789abcdef", substr(s, 2, 1)) - 1 }
    /"voltage-states5-sram" = </ && !f {
      f = 1; s = tolower($0); sub(/^.*= </, "", s); sub(/>.*$/, "", s)
      for (i = 1; i + 15 <= length(s); i += 16) {
        x = byte(substr(s, i, 2)) + 256 * byte(substr(s, i + 2, 2)) + 65536 * byte(substr(s, i + 4, 2)) + 16777216 * byte(substr(s, i + 6, 2))
        if (x > m) m = x
      }
    }
    END { if (m > 100000000) m = m / 1e9; else m = m / 1e6; if (m >= 1 && m <= 9) printf "%.2f\n", m }'
}

# What Metal lets each graphics chip hold: name GB, read with the JavaScript that is part of macOS
mac_metal_limits() {
  mac_run 6 osascript -l JavaScript -e '
    ObjC.import("Metal");
    var out = [];
    function add(d) { out.push(ObjC.unwrap(d.name) + "\t" + Number(d.recommendedMaxWorkingSetSize)); }
    try {
      if (typeof $.MTLCopyAllDevices !== "function") ObjC.bindFunction("MTLCopyAllDevices", ["id", []]);
      var all = $.MTLCopyAllDevices();
      for (var i = 0; i < all.count; i++) add(all.objectAtIndex(i));
    } catch (e) { out = []; }
    if (!out.length) { var d = $.MTLCreateSystemDefaultDevice(); if (!d.isNil()) add(d); }
    out.join("\n");' | awk -F'\t' '$2 + 0 > 0 { printf "%s\t%.1f\n", $1, $2 / 1073741824 }'
}

# Share of unified memory the graphics may use by default, from llama.cpp logs of real Macs (see fixtures/SOURCES.md)
mac_default_share() { # RAM GB, macOS major version
  awk -v r="$1" -v m="$2" 'BEGIN {
    if (r <= 0 || m == "") exit
    if (r >= 512) s = 0.90625
    else if (m >= 26) s = (r <= 8) ? 0.6667 : (r <= 24) ? 0.74 : (r <= 48) ? 0.78 : (r <= 96) ? 0.81 : (r <= 192) ? 0.84 : 0.87
    else s = (r <= 32) ? 0.6667 : 0.75
    if (s) printf "%.1f\n", r * s
  }'
}

collect_mac() {
  local LC_ALL=C arch uarch rosetta=0 osver osbuild osmajor osname model name year kind fw vm=0 usb types want t b i n
  local cores threads packages ghz cache feat desc cpu ram_gb ecc upg max bw state soldered=0 slots empty filled chan mts
  local pci limits limitset usable estimate metal
  local PATH="${PATH:-}:${MAC_ROOT:-}/usr/bin:${MAC_ROOT:-}/bin:${MAC_ROOT:-}/usr/sbin:${MAC_ROOT:-}/sbin"
  export LC_ALL PATH
  osname= name= year= fw= kind= b= i=1 t= want= state= bw= max= ecc= ghz= cache= feat= desc= slots= empty= filled= chan= mts= usable= metal=
  MAC_SYSCTL="" MAC_FLAT="" MAC_DISKUTIL="" MAC_DF="" MAC_CLT="" MAC_META=""

  # ---- read everything once ----
  uarch=$(uname -m 2>/dev/null) || uarch=
  MAC_SYSCTL=$(mac_run 5 sysctl -a) || :
  arch="$uarch"
  if [ "$(mac_sys hw.optional.arm64)" = 1 ] && [ "$uarch" != arm64 ]; then
    # an Intel shell on an Apple chip: ask again without the emulation
    rosetta=1 arch=arm64
    t=$(mac_run 5 arch -arm64 sysctl -a) || t=
    [ -n "$t" ] && MAC_SYSCTL="$t"
  fi
  osver=$(mac_run 3 sw_vers -productVersion) || osver=
  osbuild=$(mac_run 3 sw_vers -buildVersion) || osbuild=
  osmajor="${osver%%.*}"
  case "$osmajor" in '' | *[!0-9]*) osmajor= ;; esac
  types=$(mac_run 6 system_profiler -listDataTypes) || types=
  # macOS 26 replaced SPUSBDataType with SPUSBHostDataType
  usb=SPUSBDataType
  case "$types" in
    *SPUSBHostDataType*) usb=SPUSBHostDataType ;;
    *SPUSBDataType*) usb=SPUSBDataType ;;
    *) if [ "${osmajor:-0}" -ge 26 ]; then usb=SPUSBHostDataType; fi ;;
  esac
  want=
  for t in SPHardwareDataType SPMemoryDataType SPDisplaysDataType SPNVMeDataType SPSerialATADataType SPStorageDataType SPThunderboltDataType SPPCIDataType SPEthernetDataType $usb; do
    case "$types" in '' | *"$t"*) want="$want $t" ;; esac
  done
  MAC_FLAT=$(mac_run 14 system_profiler -timeout 12 $want | mac_flatten) || :
  pci=$(mac_run 6 ioreg -r -c IOPCIDevice -l -w0 | mac_pci "$arch") || :
  MAC_DISKUTIL=$(mac_run 5 diskutil list) || :
  MAC_DF=$(mac_run 5 df -k) || :
  limits=$(mac_metal_limits) || :
  if t=$(xcode-select -p 2>/dev/null) && [ -n "$t" ]; then MAC_CLT="$t"; fi

  # ---- machine ----
  model=$(mac_sp Hardware "Model Identifier")
  [ -n "$model" ] || model=$(mac_sys hw.model)
  name=$(mac_run 4 ioreg -r -k product-name -d 1 -l -w0 | awk '/"product-name" = <"/ && !f { f = 1; sub(/^.*= <"/, ""); sub(/".*$/, ""); print }') || name=
  [ -n "$name" ] || name=$(mac_intel_name "$model")
  [ -n "$name" ] || name=$(mac_sp Hardware "Model Name")
  year=$(printf '%s\n' "$name" | awk '{ n = 0; s = $0; while (match(s, /20[0-9][0-9]/)) { y = substr(s, RSTART, 4); n++; s = substr(s, RSTART + 4) } if (n == 1) print y }')
  fw=$(mac_sp Hardware "System Firmware Version")
  [ -n "$fw" ] || fw=$(mac_sp Hardware "Boot ROM Version")
  if [ "$(mac_sys kern.hv_vmm_present)" = 1 ]; then vm=1; fi
  case "$model$name$(mac_sp Hardware Chip)" in *VirtualMac* | *"Virtual Machine"* | *"(Virtual)"*) vm=1 ;; esac
  case "$model $name" in
    *VirtualMac*) kind=unknown ;;
    *MacBook*) kind=laptop ;;
    *iMac* | *"Mac mini"* | *"Mac Studio"* | *"Mac Pro"* | *Macmini* | *MacPro*) kind=desktop ;;
    *) kind=unknown ;;
  esac
  case "$name" in Apple*) ;; ?*) name="Apple $name" ;; esac
  mac_out machine "$kind" "$name" "$model" "" "$fw" "$year"

  # ---- os ----
  case "$osmajor" in
    11) osname="macOS Big Sur" ;; 12) osname="macOS Monterey" ;; 13) osname="macOS Ventura" ;; 14) osname="macOS Sonoma" ;; 15) osname="macOS Sequoia" ;;
    26) osname="macOS Tahoe" ;; 27) osname="macOS Golden Gate" ;; *) osname="macOS" ;;
  esac
  mac_out os "${osver:+$osname $osver${osbuild:+ ($osbuild)}}" "$(uname -r 2>/dev/null)" "$arch" ""

  # ---- cpu ----
  cores=$(mac_sys hw.physicalcpu_max) threads=$(mac_sys hw.logicalcpu_max) packages=$(mac_sys hw.packages)
  [ -n "$cores" ] || cores=$(mac_sys hw.physicalcpu)
  [ -n "$cores" ] || cores=$(mac_sp Hardware "Total Number of Cores" | awk '{ print $1 }')
  [ -n "$threads" ] || threads=$(mac_sys hw.logicalcpu)
  case "$packages" in '' | *[!0-9]* | 0) packages=1 ;; esac
  cpu=$(mac_sys machdep.cpu.brand_string)
  t=$(mac_sp Hardware Chip)
  if [ "$arch" = arm64 ] && [ -n "$t" ]; then cpu="$t"; fi
  [ -n "$cpu" ] || cpu=$(mac_sp Hardware "Processor Name")
  desc=""
  if [ "$arch" = arm64 ]; then
    ghz=$(mac_arm_ghz) || ghz=
    cache=$(mac_sys hw.perflevel0.l2cachesize)
    # core types carry the names the system gives them (Super, Performance, Efficiency ...), fastest first
    desc=$(printf '%s\n' "$MAC_SYSCTL" | awk -F': ' '
      match($1, /^hw\.perflevel[0-9]\.name$/) { l = substr($1, 13, 1) + 0; nm[l] = tolower($2); if (l > m) m = l; ok = 1 }
      match($1, /^hw\.perflevel[0-9]\.physicalcpu_max$/) { l = substr($1, 13, 1) + 0; c[l] = $2 }
      END {
        if (!ok) exit
        for (l = 0; l <= m; l++) { x = nm[l]; if (x == "performance" && l == 0) x = "fast"; if (x == "efficiency") x = "efficient"; s = s (l ? " + " : "") c[l] " " x }
        print s
      }')
    [ -n "$desc" ] || desc=$(mac_sp Hardware "Total Number of Cores" | awk 'match($0, /\(.*\)/) { s = substr($0, RSTART + 1, RLENGTH - 2); sub(/ and /, " + ", s); sub(/[Pp]erformance/, "fast", s); sub(/[Ee]fficiency/, "efficient", s); print s }')
    if [ -n "$desc" ] && [ -n "$cache" ]; then 
      t=$(mac_sys hw.perflevel0.cpusperl2) n=$(mac_sys hw.perflevel0.physicalcpu_max)
      if [ "${t:-0}" -gt 0 ] && [ "${n:-0}" -gt "${t:-0}" ]; then desc="$desc; cache shown is the L2 of each group of $t of the fastest cores, not the total"
      else desc="$desc; cache shown is the L2 of the fastest cores"; fi
    fi
    feat=$(printf '%s\n' "$MAC_SYSCTL" | awk -F': ' '$2 == 1 || $1 ~ /amx_version/ { v[$1] = $2 } END {
      if (v["hw.optional.neon"] || v["hw.optional.AdvSIMD"] || v["hw.optional.arm.AdvSIMD"]) s = s " neon"
      if (v["hw.optional.arm.FEAT_DotProd"]) s = s " dotprod"; if (v["hw.optional.arm.FEAT_I8MM"]) s = s " i8mm"
      if (v["hw.optional.arm.FEAT_BF16"]) s = s " bf16"; if (v["hw.optional.arm.FEAT_SME"]) s = s " sme"
      if (v["hw.optional.amx_version"] + 0 > 0) s = s " amx"; print substr(s, 2) }')
  else
    # the brand text holds the base speed; the power management keeps the highest turbo step in units of 100 MHz
    b=$(printf '%s\n' "$cpu" | awk 'match($0, /@ *[0-9.]+ *GHz/) { s = substr($0, RSTART + 1, RLENGTH - 1); sub(/ *GHz/, "", s); print s + 0 }')
    [ -n "$b" ] || b=$(mac_sp Hardware "Processor Speed" | awk '{ gsub(/,/, "."); if ($2 == "GHz") print $1 }')
    ghz=$(mac_sys machdep.xcpm.hard_plimit_max_100mhz_ratio | awk '$1 >= 8 && $1 <= 70 { print $1 / 10 }')
    cache=$(mac_sys hw.l3cachesize)
    cpu=$(printf '%s\n' "$cpu" | awk '{ gsub(/\((R|TM|r|tm)\)/, ""); sub(/ *@.*$/, ""); sub(/ CPU *$/, ""); gsub(/  +/, " "); print }')
    desc="${cores:+$((cores / packages)) equal cores}${b:+, base speed $b GHz}"
    feat=$(printf '%s\n' "$MAC_SYSCTL" | awk -F': ' '$2 == 1 { v[$1] = 1 } END {
      if (v["hw.optional.avx2_0"]) s = s " avx2"; if (v["hw.optional.fma"]) s = s " fma"
      if (v["hw.optional.f16c"]) s = s " f16c"; if (v["hw.optional.avx512f"]) s = s " avx512f"; print substr(s, 2) }')
  fi
  cache=$(printf '%s\n' "$cache" | awk '$1 + 0 > 0 { print int($1 / 104857.6 + 0.5) / 10 }')
  i=1
  while [ "$i" -le "$packages" ]; do
    mac_out cpu "$i" "$cpu" "${cores:+$((cores / packages))}" "${threads:+$((threads / packages))}" "$ghz" "$cache" "$feat" "$desc"
    i=$((i + 1))
  done

  # ---- memory ----
  ram_gb=$(mac_sys hw.memsize | awk '$1 + 0 > 0 { print int($1 / 107374182.4 + 0.5) / 10 }')
  [ -n "$ram_gb" ] || ram_gb=$(mac_sp Hardware Memory | awk 'NF { gsub(/,/, "."); v = ($2 == "TB") ? $1 * 1024 : $1 + 0; if (v > 0) print v }')
  upg=$(mac_sp Memory "Upgradeable Memory")
  ecc=
  case "$(mac_sp Memory ECC)" in Enabled*) ecc=yes ;; Disabled*) ecc=no ;; esac
  max=$(mac_ram_max "$model" "$cores")
  if [ "$vm" = 1 ]; then soldered=0; elif [ "$arch" = arm64 ] || { [ "$upg" = No ] && [ "$kind" = laptop ]; }; then soldered=1; fi
  t=0 # slot counts: support.apple.com/108317 and /102742
  case "$model" in iMac14,2 | iMac15,1 | iMac17,1 | iMac18,3 | iMac19,1 | iMac20,1 | iMac20,2) t=4 ;; MacPro7,1) t=12 ;; esac
  MAC_META=$(mac_ram_slots "$soldered" "$t") || MAC_META=
  slots=$(mac_meta ramslots)
  if [ "${slots:-0}" -gt 0 ]; then
    printf '%s\n' "$MAC_META" | awk '/^ram\t/'
  elif [ -n "$ram_gb" ]; then
    state=used
    if [ "$soldered" = 1 ]; then state=soldered; fi
    [ "$vm" = 1 ] || mac_out ram "RAM A1" "$ram_gb" "$(mac_sp Memory Type)" "" 1 "" "$state"
  fi
  chan=$(mac_meta channels) mts=$(mac_meta mts) empty=$(mac_meta ramempty) filled=$(mac_meta channelsfilled)
  bw=
  if [ -n "$chan" ] && [ -n "$mts" ]; then bw=$(awk -v c="${filled:-$chan}" -v m="$mts" 'BEGIN { printf "%.1f", c * m * 8 / 1000 }'); fi
  if [ -z "$max" ] && [ "$soldered" = 1 ]; then max="$ram_gb"; fi
  mac_out ramtotal "$ram_gb" "$chan" "$bw" "$ecc" "$max"

  # ---- graphics, slots, drives, shared links ----
  usable= estimate=0 limitset=0
  case "$(mac_sys iogpu.wired_limit_mb)" in '' | 0 | *[!0-9]*) ;; *) limitset=1 ;; esac
  if [ "$arch" = arm64 ] && [ -z "$limits" ]; then
    usable=$(mac_sys iogpu.wired_limit_mb | awk '$1 + 0 > 0 { printf "%.1f", $1 / 1024 }')
    if [ -z "$usable" ] && [ "$vm" = 0 ]; then usable=$(mac_default_share "${ram_gb:-0}" "$osmajor"); estimate=1; fi
  fi
  MAC_META=$({
    mac_out VAR arch "$arch"
    mac_out VAR ram "$ram_gb"
    mac_out VAR vm "$vm"
    mac_out VAR kind "$kind"
    mac_out VAR usable "$usable"
    mac_gpus
    printf '%s\n' "$limits" | awk 'NF { print "LIM\t" $0 }'
    printf '%s\n' "$pci" | awk 'NF { print "PCI\t" $0 }'
    mac_cards
    mac_disks
    mac_ports
  } | mac_compose) || :
  printf '%s\n' "$MAC_META" | awk 'NF && !/^META\t/'

  # ---- what can be replaced ----
  if [ "$vm" = 0 ]; then mac_upgrades "$model" "$name" "$arch" "$upg" "$kind"; fi

  # ---- software ----
  metal=$(mac_meta api)
  # from / because Python would load files of the current folder
  (cd / && mac_software "$(printf '%s\n' "$metal" | awk '{ sub(/^Metal,? */, ""); print }')")

  # ---- notes ----
  mac_notes
  mac_unknowns
}

mac_notes() { # uses the variables of collect_mac
  if [ "$vm" = 1 ]; then mac_out note limit "macOS runs inside a virtual machine here, so the hardware shown is what the host passes on, not the real computer."; fi
  if [ "$rosetta" = 1 ]; then mac_out note bad "This terminal runs in Intel emulation (Rosetta) on an Apple chip: start a native terminal before installing AI software, or everything runs slower."; fi
  usable=$(mac_meta usable)
  if [ "$arch" = arm64 ]; then
    mac_out note good "Processor and graphics share one memory, so a model does not have to be copied to a separate card."
    if [ -n "$usable" ] && [ -n "$ram_gb" ]; then
      if [ "$estimate" = 1 ]; then t="about $usable"; else t="$usable"; fi
      if [ "$limitset" = 1 ]; then t="$t GB of the $ram_gb GB memory (someone changed the limit)"; else t="$t GB of the $ram_gb GB memory by default"; fi
      mac_out note limit "The graphics may use $t, so a model plus its context must fit in that."
      if [ "${ram_gb%%.*}" -ge 16 ] 2>/dev/null; then mac_out note tip "macOS limits how much of the memory the graphics part may use, so keep some room when choosing a model."; fi
    fi
    if [ "$vm" = 0 ]; then
      mac_out note limit "The memory is part of the chip package and cannot be upgraded."
      mac_out note good "macOS 27 Golden Gate, the newest version at the end of 2026, runs on every Mac with an Apple chip (official spec)"
    fi
    if [ "$vm" = 0 ]; then mac_out note good "llama.cpp, Ollama, LM Studio and MLX can all use the graphics of an Apple chip through Metal."; fi
  elif [ -n "$model" ]; then
    case "$model" in
      iMac20,1 | iMac20,2 | MacBookPro16,1 | MacBookPro16,2 | MacBookPro16,4 | MacPro7,1)
        mac_out note limit "macOS 26 Tahoe is the last version for this Mac, macOS 27 needs an Apple chip (official spec)" ;;
      iMac* | MacBook* | Macmini* | MacPro*)
        if [ "$vm" = 0 ]; then mac_out note limit "This Mac cannot run macOS 26 Tahoe or newer (official spec)"; fi ;;
    esac
    if [ "$(mac_meta amd)" = 1 ]; then
      mac_out note bad "The Metal version of llama.cpp gives wrong text on AMD graphics in Intel Macs, so do not use it there."
      t=
      case "$osver" in 10.[0-9] | 10.[0-9].* | 10.1[0-4] | 10.1[0-4].*) t="After an update to macOS 10.15 or newer, the" ;; esac
      mac_out note tip "${t:-The} AMD graphics can run models with llama.cpp built for Vulkan through MoltenVK (GGML_METAL=OFF, GGML_VULKAN=ON) and flash attention off (-fa off): on a Radeon Pro 5500M a 3B model read 92-168 and wrote 46-54 tokens per second, against 87 and 13 on the processor."
    fi
    mac_out note limit "On Intel Macs Ollama uses only the processor, and LM Studio and MLX do not run at all: they need an Apple chip."
  fi
  if [ "${empty:-0}" -gt 0 ]; then mac_out note tip "$empty of $slots memory slots are empty, so memory can be added without taking any out."; fi
  if [ -n "$chan" ] && [ -n "$filled" ] && [ "$filled" -lt "$chan" ]; then mac_out note bad "Only $filled of $chan memory channels have memory in them, so the memory is slower than this computer allows."; fi
  case "$model" in
    iMac14,2 | iMac15,1 | iMac17,1 | iMac18,3 | iMac19,1 | iMac20,1 | iMac20,2) mac_out note good "The memory sits in 4 slots that the owner can open and fill, up to $max GB (official spec)" ;;
    MacPro7,1) mac_out note good "The memory sits in 12 slots; with this processor the most is $max GB (official spec)" ;;
    Mac14,8) mac_out note good "This Mac Pro has seven PCIe slots: two x16 and four x8 of generation 4, and one x4 of generation 3 that holds the Apple I/O card; graphics cards do not work in them (official spec)" ;;
  esac
  case "$model" in
    iMac20,1 | iMac20,2) mac_out note tip "The back has four USB-A sockets, two Thunderbolt 3 sockets, Ethernet and an SD card slot (official spec)" ;;
    MacBookAir10,1) mac_out note tip "There are two Thunderbolt / USB 4 sockets and no other data ports (official spec)" ;;
  esac
  t=$(mac_meta fusion)
  if [ -n "$t" ]; then mac_out note bad "The system drive is a Fusion Drive: only $t GB of it is fast SSD, the rest is a slow hard disk, so big model files load slowly."; fi
  if [ "$(mac_meta hddsystem)" = 1 ]; then mac_out note bad "macOS runs from a hard disk, so big model files load very slowly; an SSD on Thunderbolt or USB is much faster."; fi
  t=$(mac_meta systemfree)
  if [ -n "$t" ] && [ "$t" -lt 30 ]; then mac_out note limit "Only $t GB is free on the system drive, which leaves little room for model files."; fi
  if [ "$(mac_meta dmi)" = 1 ]; then
    case "$(mac_sys machdep.cpu.model)" in
      # 4 lanes: Intel datasheet 615211, section 6.3; 8 GT/s: Intel product page of the i5-10600
      165) mac_out note limit "Everything marked chipset shares one link to the processor: 4 lanes at 8 GT/s, about 3.9 GB/s for all of it together (official spec)" ;;
      *) mac_out unknown "speed of the link between processor and chipset" "look up the processor on ark.intel.com" ;;
    esac
  fi
  return 0
}

mac_unknowns() { # uses the variables of collect_mac
  if [ -z "$MAC_SYSCTL" ]; then mac_out unknown "processor details (sysctl gave nothing)" "run: sysctl -a"; fi
  if [ -z "$MAC_FLAT" ]; then mac_out unknown "memory, graphics, drives and ports (system_profiler gave nothing)" "open System Settings, General, About, System Report"; fi
  if [ -z "$osver" ]; then mac_out unknown "macOS version" "open the Apple menu, About This Mac"; fi
  if [ -z "$model" ]; then mac_out unknown "model of this Mac" "open the Apple menu, About This Mac"; fi
  if [ -z "$year" ] && [ -n "$model" ] && [ "$vm" = 0 ]; then mac_out unknown "model year" "look up $model on support.apple.com"; fi
  if [ -z "$ghz" ] && [ "$vm" = 0 ]; then mac_out unknown "highest processor speed" "look up ${cpu:-the processor} on the maker's website"; fi
  if [ -z "$ram_gb" ]; then mac_out unknown "amount of memory" "open the Apple menu, About This Mac"; fi
  if [ -z "$mts" ] && [ -n "$ram_gb" ] && [ "$vm" = 0 ]; then mac_out unknown "memory speed in MT/s" "macOS does not show it on this Mac; look up ${model:-the model} on support.apple.com"; fi
  if [ -z "$max" ] && [ -n "$ram_gb" ] && [ "$vm" = 0 ]; then mac_out unknown "most memory this Mac accepts" "look up ${model:-the model} on support.apple.com"; fi
  if [ -z "$(mac_meta gpus)" ]; then mac_out unknown "graphics" "open System Report, Graphics/Displays"; fi
  if [ "$estimate" = 1 ] && [ -n "$usable" ]; then mac_out unknown "exact graphics memory limit (shown: the usual default for this size)" "install llama.cpp and run: llama-server --list-devices"; fi
  if [ -z "$pci" ]; then mac_out unknown "which parts share a PCIe link (ioreg gave nothing)" "run: ioreg -r -c IOPCIDevice -l -w0"; fi
  if [ "$(mac_meta nolink)" = 1 ]; then mac_out unknown "link speed of the built-in SSD" "macOS does not show it on Apple chips; measure it with a disk speed app"; fi
  if [ "$model" = Mac14,8 ]; then mac_out unknown "which PCIe slots are empty" "macOS lists only filled slots on this model; open System Report, PCI, or look inside"; fi
  if [ "$(mac_meta satafree)" = 1 ]; then mac_out unknown "free SATA connectors on the board" "the controller is there without a drive; look inside or in the manual"; fi
  if [ "$(mac_meta usbinc)" = 1 ]; then mac_out unknown "which USB-C socket each USB device uses" "macOS does not tell the socket; look at the cables"; fi
  mac_out unknown "number of free USB sockets" "macOS lists USB devices, not sockets; look at the case"
  return 0
}
