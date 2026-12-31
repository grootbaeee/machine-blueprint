# ===================== HEALTH: ONLY WHAT ANY USER MAY READ, NEVER WITH ADMIN RIGHTS =====================
# health <TAB> what <TAB> result <TAB> ok | look | unknown
hl_t() { if command -v timeout >/dev/null 2>&1; then timeout "$@"; else shift; "$@"; fi; }
hl() { printf 'health\t%s\t%s\t%s\n' "$1" "$2" "$3"; }
hl_smart() { # drives as the desktop's drive service (UDisks) knows them; its paths hold serial numbers and are never printed
  local p m i a w e h x st b=org.freedesktop.UDisks2 n=0
  command -v busctl >/dev/null 2>&1 || return 1
  for p in $(hl_t 4 busctl --system --no-pager tree --list $b 2>/dev/null | grep '/drives/.'); do
    m=$(hl_t 3 busctl --system get-property $b "$p" $b.Drive Model 2>/dev/null | sed 's/^s "//; s/"$//; s/_/ /g'); [ -n "$m" ] || continue
    i=$b.NVMe.Controller; x=$(hl_t 3 busctl --system get-property $b "$p" $i SmartUpdated SmartPowerOnHours SmartCriticalWarning 2>/dev/null)
    if [ -n "$x" ]; then
      [ "$(printf '%s\n' "$x" | awk 'NR==1{print $2}')" != 0 ] || continue
      h=$(printf '%s\n' "$x" | awk 'NR==2{print $2}'); st=$(printf '%s\n' "$x" | awk 'NR==3{print $2}')
      a=$(hl_t 4 busctl --system --allow-interactive-authorization=no call $b "$p" $i SmartGetAttributes 'a{sv}' 0 2>/dev/null)
      w=$(printf '%s\n' "$a" | sed -n 's/.*"percent_used" y \([0-9]*\).*/\1/p'); e=$(printf '%s\n' "$a" | sed -n 's/.*"media_errors" t \([0-9]*\).*/\1/p')
      x="${w:+$w% worn, }${e:+$e media errors, }$h hours on"; n=1
      if [ "${st:-0}" != 0 ]; then hl "Drive $m" "the drive reports a warning; $x" look; elif [ "${e:-0}" != 0 ] || [ "${w:-0}" -ge 80 ]; then hl "Drive $m" "$x" look; else hl "Drive $m" "$x" ok; fi; continue
    fi
    x=$(hl_t 3 busctl --system get-property $b "$p" $b.Drive.Ata SmartUpdated SmartFailing SmartNumBadSectors SmartPowerOnSeconds 2>/dev/null); [ -n "$x" ] || continue
    x=$(printf '%s\n' "$x" | awk 'NR==1{u=$2} NR==2{f=$2} NR==3{b=$2} NR==4{h=$2} END{if(u>0) printf "%s%s%d hours on|%s",(f=="true"?"the drive says it is FAILING, ":""),(b>=0?b " bad sectors, ":""),h/3600,(f=="true"||b>0?"look":"ok")}')
    [ -n "$x" ] && { hl "Drive $m" "${x%|*}" "${x##*|}"; n=1; }
  done
  [ $n = 1 ]
}
hl_nvidia() { # graphics cards, one question at a time so that one missing field does not break the rest
  local n t r w l i=0 a
  command -v nvidia-smi >/dev/null 2>&1 || return 0
  n=$(hl_t 6 nvidia-smi --query-gpu=name --format=csv,noheader 2>/dev/null) || { hl "NVIDIA cards" "nvidia-smi does not answer; after a driver update a restart helps" look; return 0; }
  t=$(hl_t 6 nvidia-smi --query-gpu=temperature.gpu --format=csv,noheader 2>/dev/null)
  r=$(hl_t 6 nvidia-smi --query-gpu=clocks_event_reasons.active --format=csv,noheader 2>/dev/null) || r=$(hl_t 6 nvidia-smi --query-gpu=clocks_throttle_reasons.active --format=csv,noheader 2>/dev/null)
  w=$(hl_t 6 nvidia-smi --query-gpu=ecc.errors.uncorrected.volatile.total --format=csv,noheader 2>/dev/null)
  while IFS= read -r a; do [ -n "$a" ] || continue; i=$((i+1)); l=ok
    x=$(printf '%s\n' "$t" | sed -n "${i}p"); case $x in ""|*[!0-9]*) x=;; *) [ "$x" -lt 85 ] || l=look; x="$x C";; esac
    a="GPU $((i-1)), ${a#NVIDIA }"
    v=$(printf '%s\n' "$r" | sed -n "${i}p"); case $v in 0x*[0-9a-fA-F]) if [ $((v & 0xE8)) != 0 ]; then x="${x:+$x, }slowed down by heat or power protection"; l=look; else x="${x:+$x, }not slowed down by heat"; fi;; esac
    v=$(printf '%s\n' "$w" | sed -n "${i}p"); case $v in ""|*[!0-9]*) ;; 0) x="${x:+$x, }no memory errors";; *) x="${x:+$x, }$v memory errors that were not corrected"; l=look;; esac
    [ -n "$x" ] && hl "$a" "$x" $l
  done <<L
$n
L
}
health_linux() { # facts as text: names of the PCIe devices
  local x y v
  # transfer errors on PCIe links, counted by the kernel
  x=$(cd /sys/bus/pci/devices 2>/dev/null && grep -s '^TOTAL' -- */aer_dev_correctable */aer_dev_nonfatal */aer_dev_fatal)
  if [ -z "$x" ]; then hl "Transfer errors on PCIe" "this computer does not count them" unknown; else
    { printf '%s\n' "$1" | awk -F'\t' '$1=="slot" && $11!="" && $7!=""{print "N\t" $11 "\t" $2 " (" $7 ")"}'
      for y in /sys/bus/pci/devices/*; do v=$(readlink "$y"); printf '%s\n' "$v" | awk -F/ '{a=$NF; b=$(NF-1); sub(/^0000:/,"",a); sub(/^0000:/,"",b); if(b ~ /\.[0-7]$/) print "P\t" b "\t" a}'; done
      printf '%s\n' "$x" | sed 's/^0000://; s#/aer_dev_#\t#; s/:TOTAL[^ ]* /\t/' | sed 's/^/E\t/'
    } | awk -F'\t' '$1=="N"{n[$2]=$3} $1=="P"{ if(!($2 in k) || ($3 in n && !(k[$2] in n))) k[$2]=$3 } $1=="E" && $4>0{ if($3=="correctable") c[$2]+=$4; else u[$2]+=$4; s[$2]=1 }
      END{ for(d in s){ x=(d in n)?n[d]:(k[d] in n)?n[k[d]]:"PCIe device " d; if(u[d]) o[x]=1; cc[x]+=c[d]; uu[x]+=u[d] }
        for(x in cc) if(cc[x]>=10 || uu[x]>0){ any=1; printf "health\tTransfer errors, %s\t%d corrected%s\tlook\n",x,cc[x],(uu[x]?", " uu[x] " not corrected":", so no data was lost by them; if the number keeps growing, reseat the part") } else few+=cc[x]
        if(!any) printf "health\tTransfer errors on PCIe\t%s\tok\n",(few?few " in total, all corrected":"none") }' | sort
  fi
  x=$(cat /sys/devices/system/edac/mc/mc[0-9]*/ce_count 2>/dev/null | awk '{s+=$1; n++} END{if(n) print s}'); y=$(cat /sys/devices/system/edac/mc/mc[0-9]*/ue_count 2>/dev/null | awk '{s+=$1} END{print s+0}')
  if [ -z "$x" ]; then hl "RAM errors" "only counted on RAM with ECC" unknown; elif [ "$x$y" = 00 ]; then hl "RAM errors" none ok; else hl "RAM errors" "$x corrected, $y not corrected" look; fi
  hl_smart || hl "Drive health" "the system does not tell it without admin rights" unknown
  hl_nvidia
  # the kernel log since the last start; counts only, no lines of it
  x=$(hl_t 8 journalctl -q -k -b -o cat --no-pager 2>/dev/null | awk '/^Linux version/{ok=1} /NVRM: Xid/{g++} /nvme.*(timeout|resetting controller|controller is down)|I\/O error, dev (sd|nvme|mmc|md)/{d++} /\[Hardware Error\]|[Mm]achine check events logged/{m++} /^Out of memory: Killed/{o++} END{if(NR) print g+0,d+0,m+0,o+0,ok+0}'; exit ${PIPESTATUS[0]}); y=$?   # y: not 0 when the time was up before the end of the log
  if [ -z "$x" ]; then hl "Faults in the system log" "the log cannot be read by this user" unknown; else set -- $x
    if [ "$1$2$3$4" = 0000 ]; then if [ "$5$y" = 10 ]; then hl "Faults in the system log" "none since the last start" ok; else hl "Faults in the system log" "none in the part of the log that could be read" unknown; fi; fi
    [ "$1" = 0 ] || hl "Graphics card faults in the log" "$1" look; [ "$2" = 0 ] || hl "Drive errors in the log" "$2" look; [ "$3" = 0 ] || hl "Processor or RAM faults in the log" "$3" look; [ "$4" = 0 ] || hl "Programs stopped because the RAM was full" "$4" look
  fi
  awk '/^SwapTotal/{t=$2} /^SwapFree/{f=$2} END{if(t) printf "health\tSwap in use\t%.1f of %.1f GB\t%s\n",(t-f)/1048576,t/1048576,((t-f)>t*0.8?"look":"ok")}' /proc/meminfo 2>/dev/null
}
health_mac() {
  local d x n=0 s m
  for d in $(mac_run 5 diskutil list physical 2>/dev/null | awk '/^\/dev\/disk/{print $1}'); do
    x=$(mac_run 5 diskutil info "$d" 2>/dev/null); s=$(printf '%s\n' "$x" | sed -n 's/^ *SMART Status: *//p'); m=$(printf '%s\n' "$x" | sed -n 's/^ *Device \/ Media Name: *//p')
    case $s in Verified) hl "Drive ${m:-${d#/dev/}}" "macOS says it is fine (SMART verified)" ok; n=1;; *[Ff]ail*) hl "Drive ${m:-${d#/dev/}}" "macOS says it is FAILING" look; n=1;; esac
  done
  [ $n = 1 ] || hl "Drive health" "macOS does not tell it for these drives" unknown
  x=$(mac_run 4 pmset -g therm 2>/dev/null | sed -n 's/.*CPU_Speed_Limit[^0-9]*\([0-9]*\).*/\1/p'); case $x in "") ;; 100) hl "Slowed down by heat" no ok;; *) hl "Slowed down by heat" "yes, the processor runs at up to $x%" look;; esac
  x=$(mac_run 4 sysctl -n vm.swapusage 2>/dev/null | sed -n 's/.*used = \([0-9.]*\)M.*/\1/p'); [ -n "$x" ] && hl "Swap in use" "$(awk -v x="$x" 'BEGIN{printf "%.1f GB",x/1024}')" ok
}
