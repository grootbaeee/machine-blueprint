# ===================== LINUX =====================
# Reads /sys, /proc and a few standard tools. Works on Intel, AMD and ARM; no admin rights needed.
# bash 3.2 on Macs must be able to parse this: inside $( ) no "case" without a "(" before each pattern.
# awk must work in mawk, gawk and busybox awk: no ^ for powers, no {n} in patterns.
R=${PROFILE_ROOT:-}   # only for tests: a folder holding another computer's /sys and /proc
case $R in ""|/*) ;; *) R=$PWD/$R;; esac

rdv() { eval "$1="; [ -r "$2" ] && { IFS= read -r "$1" <"$2"; } 2>/dev/null; return 0; }   # first line of a file into a variable
lx_gen() { case $1 in 2.5*) G=1;; 5.0*|5\ *) G=2;; 8.0*|8\ *) G=3;; 16*) G=4;; 32*) G=5;; 64*) G=6;; *) G="";; esac; }   # PCIe generation of a link speed, into G
lx_wid() { case $1 in ""|0|63|255) W="";; *) W=$1;; esac; }   # number of lanes into W, empty when the chip gives no real answer
lx_clean() { sed -E 's/\((R|r|TM|tm)\)//g; s/ @ .*//; s/ CPU//; s/ with Radeon.*//; s/ w\/ Radeon.*//; s/ [0-9]+-Cores?( Processor)?.*//; s/ (Processor|processor)$//; s/[Tt]o [Bb]e [Ff]illed [Bb]y O\.?E\.?M\.?//; s/  +/ /g; s/^ +| +$//g'; }
lx_real() { case $1 in ""|*[Tt]"o be filled"*|*"To Be Filled"*|"Default string"|"System manufacturer"|"System Product Name"|"System Version"|"Not Applicable"|"Not Specified"|OEM|INVALID|Unknown|None|"Type1"*|0123456789*) return 1;; esac; return 0; }

lx_virt() {   # LX_VM: kind of virtual machine, LX_BOX: kind of container, both empty on a real computer
  local v p x
  LX_VM=""; LX_BOX=""
  if command -v systemd-detect-virt >/dev/null 2>&1; then
    LX_VM=$(systemd-detect-virt -v 2>/dev/null); LX_BOX=$(systemd-detect-virt -c 2>/dev/null); [ "$LX_VM" = none ] && LX_VM=""; [ "$LX_BOX" = none ] && LX_BOX=""
  else
    rdv v "$R/sys/class/dmi/id/sys_vendor"; rdv p "$R/sys/class/dmi/id/product_name"
    case "$v $p" in *QEMU*|*KVM*) LX_VM=kvm;; *VMware*) LX_VM=vmware;; *VirtualBox*) LX_VM=virtualbox;; *"Virtual Machine"*) LX_VM="Hyper-V";; *Xen*) LX_VM=xen;; *Parallels*) LX_VM=parallels;; *"Google Compute Engine"*) LX_VM=google;; "Amazon EC2 "*.metal*) ;; "Amazon EC2 "*) LX_VM=amazon;; *OpenStack*) LX_VM=openstack;; "Apple Inc. Apple Virtualization"*) LX_VM=apple;; esac
    if [ -z "$LX_VM" ]; then x=$(sed -nE '/^flags/{p;q;}' "$R/proc/cpuinfo" 2>/dev/null); case "$x " in *" hypervisor "*) LX_VM="unknown kind";; esac; fi
  fi
  if [ -z "$LX_BOX" ]; then if [ -e "$R/.dockerenv" ]; then LX_BOX=docker; elif [ -e "$R/run/.containerenv" ]; then LX_BOX=podman; elif [ -n "${KUBERNETES_SERVICE_HOST:-}" ]; then LX_BOX=kubernetes; fi; fi
  if [ -z "$LX_VM" ]; then for x in "$R"/sys/bus/virtio/devices/virtio*; do [ -e "$x" ] && LX_VM="unknown kind"; done; fi   # ARM has no processor flag for this; virtio parts only exist in virtual machines
  rdv v "$R/proc/version"; case $v in *icrosoft*) LX_VM=wsl; LX_BOX="";; *linuxkit*) LX_VM=${LX_VM:-"unknown kind"};; esac
}

lx_cpus() {   # one line per processor, fields separated by |: number, package id, cores, threads, max GHz, cache MB, CPU numbers, remark when some cores are much slower. "one" = count everything as one processor
  local d i p sib f sz sh lvl
  for d in "$R"/sys/devices/system/cpu/cpu[0-9]*; do
    [ -d "$d/topology" ] || continue
    i=${d##*/cpu}; rdv p "$d/topology/physical_package_id"; rdv sib "$d/topology/thread_siblings_list"; rdv f "$d/cpufreq/cpuinfo_max_freq"
    rdv sz "$d/cache/index3/size"; rdv sh "$d/cache/index3/shared_cpu_list"; lvl=3
    [ -n "$sz" ] || { rdv sz "$d/cache/index2/size"; rdv sh "$d/cache/index2/shared_cpu_list"; lvl=2; }
    printf '%s\t%s\t%s\t%s\t%s\t%s\t%s\n' "$i" "$p" "${sib:-$i}" "$f" "$sz" "$sh" "$lvl"
  done | sort -n | awk -F'\t' -v one="$1" -v nofreq="$2" -v vm="$LX_VM" '
    function rng(p,lo,hi, j,c,s,a,b){ s=""; a=""; for(j=1;j<=th[p];j++) if(fr[p,j]>=lo && fr[p,j]<=hi){ c=cp[p,j]; if(a=="") a=b=c; else if(c==b+1) b=c; else { s=s a (a==b?"":"-" b) ","; a=b=c } } return s a (a==b?"":"-" b) }
    function ghz(k, t){ t=sprintf("%.2f",k/1e6); sub(/0$/,"",t); return t }
    { p=$2; if(one && vm!="" && !(p in pk)){ pk[p]=1; npk++ } if(p==""||p<0||one) p=0; if(!(p in s)){ s[p]=++n; id[n]=p; lo[p]=1e12 }
      th[p]++; fr[p,th[p]]=$4+0; cp[p,th[p]]=$1; if(!((p,$3) in c)){ c[p,$3]=1; co[p]++ } if($4+0>f[p]) f[p]=$4+0; if($4+0<lo[p]) lo[p]=$4+0
      z=$5; m=(z~/M/)?1024:1; sub(/[KM].*/,"",z); if($5!="" && $7>lv[p]){ lv[p]=$7+0; l[p]=0 } if($5!="" && $7==lv[p] && !((p,$6) in k)){ k[p,$6]=1; l[p]+=z*m } }
    END { for(i=1;i<=n;i++){ p=id[i]; x=""; h=0
        if(lo[p]>0 && lo[p]<f[p]*0.85){ for(j=1;j<=th[p];j++) if(fr[p,j]<f[p]*0.85 && fr[p,j]>h) h=fr[p,j]; x=sprintf("CPUs %s reach %.1f GHz, CPUs %s reach %.1f GHz",rng(p,h+1,1e12),f[p]/1e6,rng(p,0,h),h/1e6) }
        printf "%d|%s|%d|%d|%s|%s|%s|%s\n",i,p,co[p],th[p],(f[p]&&!nofreq?ghz(f[p]):""),(l[p] && npk<2?sprintf("%g",l[p]/1024):""),rng(p,0,1e12),x } }'
}

lx_arm() {   # ARM core types: names, then a remark with the CPU numbers of each type, fastest first
  local d x y
  { for d in "$R"/sys/devices/system/cpu/cpu[0-9]*; do [ -d "$d" ] || continue; rdv x "$d/cpu_capacity"; rdv y "$d/cpufreq/cpuinfo_max_freq"; printf 'C:%s:%s:%s\n' "${d##*/cpu}" "$x" "$y"; done; cat "$R/proc/cpuinfo" 2>/dev/null; } | awk -F'[ \t]*:[ \t]*' '
    BEGIN { n=split("41d03 Cortex-A53,41d04 Cortex-A35,41d05 Cortex-A55,41d07 Cortex-A57,41d08 Cortex-A72,41d09 Cortex-A73,41d0a Cortex-A75,41d0b Cortex-A76,41d0c Neoverse-N1,41d0d Cortex-A77,41d40 Neoverse-V1,41d41 Cortex-A78,41d42 Cortex-A78AE,41d44 Cortex-X1,41d46 Cortex-A510,41d47 Cortex-A710,41d48 Cortex-X2,41d49 Neoverse-N2,41d4b Cortex-A78C,41d4d Cortex-A715,41d4e Cortex-X3,41d4f Neoverse-V2,41d80 Cortex-A520,41d81 Cortex-A720,41d82 Cortex-X4,41d84 Neoverse-V3,41d85 Cortex-X925,41d87 Cortex-A725,41d8e Neoverse-N3,48d01 Kunpeng 920 (TaiShan v110),4e004 NVIDIA Carmel,51001 Qualcomm Oryon,c0ac3 AmpereOne,c0ac4 AmpereOne",a,","); for(i=1;i<=n;i++){ p=index(a[i]," "); nm[substr(a[i],1,p-1)]=substr(a[i],p+1) } }
    $1=="C" { v[$2]=($3!=""?$3*1e7:$4)+0; next } $1=="processor" { c=$2+0 } $1=="CPU implementer" { im=$2; sub(/^0x/,"",im) }
    $1=="CPU part" { t=$2; sub(/^0x/,"",t); t=im t; if(!(t in cnt)) ty[++m]=t; cnt[t]++; sum[t]+=v[c]
      if(cnt[t]==1){ a1[t]=c; b1[t]=c } else if(c==b1[t]+1) b1[t]=c; else { r[t]=r[t] a1[t] (a1[t]==b1[t]?"":"-" b1[t]) ","; a1[t]=c; b1[t]=c } }
    END { if(!m) exit; for(i=1;i<=m;i++) for(j=i+1;j<=m;j++) if(sum[ty[j]]/cnt[ty[j]]>sum[ty[i]]/cnt[ty[i]]){ x=ty[i]; ty[i]=ty[j]; ty[j]=x }
      for(i=1;i<=m;i++){ t=ty[i]; if(!(t in nm)) bad=1; s=s (i>1?" + ":"") nm[t]; d=d (i>1?", ":"") cnt[t] " x " nm[t] " (CPUs " r[t] a1[t] (a1[t]==b1[t]?"":"-" b1[t]) ")" }
      if(!bad) print s "\t" (m>1?"core types: " d:"") }'
}

lx_pci() {   # one line per interesting device: kind, processor, address, ids, link, how it is connected
  local q="$R/sys/bus/pci/devices" I=$IFS G W d b cl kind isa=" " c rv num fn n k e via node cpu L P x y z s sw swl swg integ onb drv vram gtt bar disp model ve de re lnow lmax gnow gmax wired wgen st
  for d in "$q"/*; do rdv cl "$d/class"; case $cl in 0x0601*) rdv de "$d/device"; case $de in 0x7e0*|0x77*|0xa80*|0xae*|0xe3*|0xe4*) continue;; esac; b=${d##*/}; isa="$isa${b%:*} ";; esac; done   # the Intel chips in this list have no separate chipset
  for d in "$q"/*; do
    [ -e "$d/class" ] || continue
    b=${d##*/}; rdv cl "$d/class"; [ -e "$d/physfn" ] && continue   # a virtual copy of another device
    case $cl in 0x03*) kind=gpu;; 0x0108*) kind=nvme;; 0x0106*|0x0101*) kind=sata;; 0x0104*|0x0107*|0x0100*) kind=storage;; 0x0c03*) kind=usb;; 0x02*) kind=net;; 0x0403*|0x0401*) kind=audio;; 0x12*) kind=accel;; 0x0604*) kind=bridge;; 0x0400*|0x0480*|0x0b40*) kind=card;; 0x1180*) kind=npu;; *) continue;; esac
    rdv ve "$d/vendor"; rdv de "$d/device"; rdv re "$d/revision"
    if [ "$kind" = npu ]; then case $ve$de in 0x10220x1502|0x10220x17f0) ;; *) continue;; esac; fi
    # the chain of ports from the processor to the device
    cd -P "$d" 2>/dev/null || continue
    set --; IFS=/; for c in $PWD; do case $c in *:??:??.?) set -- "$@" "$c";; esac; done; IFS=$I
    [ $# -ge 2 ] && { rdv x "$q/$1/class"; case $x in 0x0104*) shift;; esac; }   # Intel VMD puts the drives behind a software controller; the real port comes after it
    n=$#; [ "$n" -gt 0 ] || continue
    rdv rv "$q/$1/vendor"; num=${1##*:}; fn=${num#*.}; num=$((0x${num%.*})); via=cpu; k=1; integ=0; [ "$n" -eq 1 ] && integ=1   # k: last port that belongs to the board itself
    case $LX_ARCH in
      x86_64|i?86) case $rv in
        0x8086) case "$isa" in *" ${1%:*} "*) [ "$num" -ge 17 ] && via=chipset;; esac; case $1 in 1????:*) [ "$num" -ge 17 ] && via=chipset;; esac;;
        0x1022|0x1002) [ "$num" -ge 16 ] && via=chipset
          if [ "$n" -ge 2 ]; then rdv x "$q/$2/vendor"; rdv y "$q/$2/class"; case $x$y in
            0x10220x0604*) via=chipset; k=2; while [ "$k" -lt "$n" ]; do eval "x=\${$((k+1))}"; rdv y "$q/$x/vendor"; rdv z "$q/$x/class"; case $y$z in 0x10220x0604*) k=$((k+1));; *) break;; esac; done;;
            0x1022*) rdv x "$q/${2%.*}.2/vendor"; rdv y "$q/${2%.*}.2/class"; case $x$y in 0x10220x0604*) via=chipset; integ=1;; esac;;   # USB and SATA inside a 300 to 500 series chipset
          esac; fi
          [ "$n" -eq 2 ] && [ "$fn" != 0 ] && { [ "$num" -eq 7 ] || [ "$num" -eq 8 ]; } && integ=1   # ports 7.x and 8.x lead to parts inside the processor
          [ "$ve" = 0x1022 ] && [ "$via" = chipset ] && integ=1;;
        esac;;
      *) via=soc;;
    esac
    [ "$ve" = 0x1de4 ] && continue   # the input/output chip of a Raspberry Pi 5; its network port is found below /sys/class/net
    lnow=""; lmax=""; gnow=""; gmax=""; wired=""; wgen=""; sw=""; swl=""; swg=""; vram=""; gtt=""; bar=""; disp=""; model=""; drv=""; onb=""
    if [ "$kind" = bridge ]; then   # keep only ports with nothing behind them
      [ $((n%2)) -eq 1 ] && [ -z "$LX_VM" ] || continue
      [ "$n" -eq 1 ] && [ "$rv" = 0x1022 ] && [ "$fn" != 0 ] && { [ "$num" -eq 7 ] || [ "$num" -eq 8 ]; } && continue
      case $ve$de in 0x10020x14*|0x80860x4fa*|0x80860xe2f*) continue;; esac   # ports on a graphics card
      s=0; for x in "$d"/*:??:??.?; do [ -e "$x" ] && s=1; done; [ "$s" = 1 ] && continue
      rdv x "$d/max_link_width"; lx_wid "$x"; wired=$W; [ -n "$wired" ] || continue
      rdv x "$d/max_link_speed"; lx_gen "$x"; wgen=$G; kind=empty; [ "$n" -gt "$k" ] && eval "sw=\${$((k+1))}"
    elif [ "$integ" = 0 ]; then
      e=$n   # graphics cards from AMD and Intel carry their own switch: the real link is at the first port of the card
      if [ "$n" -ge 4 ]; then eval "x=\${$((n-1))}; y=\${$((n-2))}"; rdv x "$q/$x/vendor"; rdv y "$q/$y/vendor"
        case $ve$x$y in 0x10020x10020x1002) e=$((n-2));; 0x80860x80860x8086) [ "$kind" = gpu ] && e=$((n-2));; esac; fi
      eval "L=\${$e}; P=\${$((e-1))}"; rdv x "$q/$P/current_link_width"
      if [ "$x" != 0 ]; then   # 0 lanes at the port above although something is there: not a real PCIe link (NVIDIA GB10)
        rdv x "$q/$L/current_link_width"; lx_wid "$x"; lnow=$W; rdv x "$q/$L/max_link_width"; lx_wid "$x"; lmax=$W; rdv x "$q/$L/current_link_speed"; lx_gen "$x"; gnow=$G; rdv x "$q/$L/max_link_speed"; lx_gen "$x"; gmax=$G
        rdv x "$q/$P/max_link_width"; lx_wid "$x"; wired=$W; rdv x "$q/$P/max_link_speed"; lx_gen "$x"; wgen=$G
      fi
      if [ $((e-1)) -gt "$k" ]; then   # a PCIe switch between the board's port and the card
        eval "sw=\${$((k+1))}; x=\${$k}"; rdv y "$q/$sw/current_link_width"; lx_wid "$y"; swl=$W; rdv y "$q/$sw/max_link_speed"; lx_gen "$y"; swg=$G; rdv y "$q/$x/max_link_speed"; lx_gen "$y"; [ -n "$G" ] && [ "$G" -lt "${swg:-9}" ] && swg=$G
      fi
    fi
    rdv node "$d/numa_node"; cpu=1; [ "$LX_NCPU" -gt 1 ] && cpu=0; for x in $LX_NODES; do [ "${x%%:*}" = "$node" ] && cpu=${x##*:}; done
    x=$(readlink "$d/driver" 2>/dev/null); drv=${x##*/}
    for x in index acpi_index; do rdv y "$d/$x"; case $y in ""|0|*[!0-9]*) ;; *) [ "$y" -le 16383 ] && onb=1;; esac; done   # the BIOS says it is soldered to the board
    case $kind in
      gpu) rdv vram "$d/mem_info_vram_total"; rdv gtt "$d/mem_info_gtt_total"
        bar=0; [ -r "$d/resource" ] && while read -r x y z; do [ "$y" != 0x0000000000000000 ] && e=$((y-x+1)) && [ "$e" -gt "$bar" ] && bar=$e; done <"$d/resource"
        for x in "$d"/drm/card*/card*-*/status; do rdv st "$x"; [ "$st" = connected ] && disp=1; done
        [ -r "$R/proc/driver/nvidia/gpus/$b/information" ] && model=$(sed -n 's/^Model:[[:space:]]*//p' "$R/proc/driver/nvidia/gpus/$b/information");;
      nvme) for x in "$d"/nvme/nvme*/model; do rdv model "$x"; done;;
      net) st=""; y=""; [ -z "$drv" ] && [ -z "$LX_BOX" ] && st=none; for x in "$d"/net/* "$d"/virtio*/net/*; do [ -e "$x" ] || continue; case $st in ""|none) st=free;; esac; rdv z "$x/operstate"; [ "$z" = up ] && { st="in use"; rdv y "$x/speed"; }; { [ -e "$x/wireless" ] || [ -e "$x/phy80211" ]; } && model=Wi-Fi; done; disp=$st; vram=$y;;
    esac
    printf D; printf '\t%s' "$kind" "$cpu" "$b" "${ve#0x}" "${de#0x}" "${re#0x}" "$lnow" "$lmax" "$gnow" "$gmax" "$wired" "$wgen" "$via" "$1" "$sw" "$integ" "$vram" "$gtt" "$bar" "$disp" "$model" "$drv" "$swl" "$swg" "${2:-}" "$onb"; echo
  done
}

lx_label() {   # turns the raw list into slot, gpu and share facts; names come from lspci or the pci.ids file
  { if [ -n "$LX_LSPCI" ]; then printf '%s\n' "$LX_LSPCI" | awk -F'"' '{split($1,a," "); print "N\t" a[1] "\t" $4 "\t" $6}'
    else for f in "$R/usr/share/hwdata/pci.ids" "$R/usr/share/misc/pci.ids"; do [ -r "$f" ] && { awk -F'  ' '/^[0-9a-f]/{v=$1; print "V\t" v "\t" $2} /^\t[0-9a-f]/{sub(/^\t/,"",$1); print "I\t" v ":" $1 "\t" $2} /^C /{exit}' "$f"; break; }; done; fi
    [ -r "$R/usr/share/libdrm/amdgpu.ids" ] && awk -F',[ \t]*' '/^[0-9A-Fa-f]+,/{print "A\t" tolower($1) ":" tolower($2) "\t" $3}' "$R/usr/share/libdrm/amdgpu.ids"
    printf '%s\n' "$LX_SMI" | awk -F', ' 'NF>=5{b=tolower($1); if(index(b,":")==9) b=substr(b,5); print "S\t" b "\t" $2 "\t" $3 "\t" $4 "\t" $5}'
    printf '%s\n' "$LX_RAW"; } | awk -F'\t' -v ncpu="$1" -v nv="$2" -v linkname="$3" -v links="$4" -v ramgb="$5" -v api_amd="$6" -v mk="$7" -v vm="$LX_VM" -v memtotal="$8" -v hassmi="$9" -v igp="$LX_IGP" -v nogpu="$LX_NOGPU" '
    function lett(n, s){ s=""; while(n>0){ n--; s=substr("ABCDEFGHIJKLMNOPQRSTUVWXYZ",n%26+1,1) s; n=int(n/26) } return s }
    function lane(g){ return g==1?0.25:g==2?0.5:g==3?0.985:g==4?1.969:g==5?3.938:g==6?7.56:0 }
    function mn(a,b){ if(a=="") return b; if(b=="") return a; return a+0<b+0?a:b }
    function short(b){ sub(/^0000:/,"",b); return b }
    function base(b){ return substr(b,1,length(b)-1) }
    function num(c){ return c>0?c:"" }
    function brk(s, a){ if(match(s,/\[[^]]*\]/)) return substr(s,RSTART+1,RLENGTH-2); return s }
    function tb(b){ return N[b] ~ /Thunderbolt|USB4/ }
    function name(i, s,v){ if(kind[i]=="gpu" && SN[bdf[i]]!=""){ s=SN[bdf[i]]; sub(/^NVIDIA /,"",s); return s }
      if(model[i]!="" && kind[i]!="net") { s=model[i]; gsub(/_/," ",s); sub(/^NVIDIA /,"",s); sub(/ +$/,"",s); return s }
      if(kind[i]=="gpu" && ve[i]=="1002" && integ[i] && igp!="") return "AMD " igp
      if(kind[i]=="gpu" && ve[i]=="1002" && (de[i] ":" re[i]) in A) return A[de[i] ":" re[i]]
      s=N[bdf[i]]; v=V[bdf[i]]; if(s==""){ s=I[ve[i] ":" de[i]]; v=VN[ve[i]] }
      if(s=="" || s ~ /^Device [0-9a-f]+$/){ if(ve[i]=="10de") v="NVIDIA"; if(ve[i]=="1002"||ve[i]=="1022") v="AMD"; if(ve[i]=="8086") v="Intel"; sub(/,? (Corporation|Corp\.|Co\.|Inc\.|Ltd).*/,"",v); return (v==""?"unknown":v) " device " ve[i] ":" de[i] }
      if(kind[i]=="gpu"){ s=brk(s); if(ve[i]=="1002" && s !~ /AMD/) s="AMD " s; if(ve[i]=="8086" && s !~ /Intel/) s="Intel " s; return s }
      sub(/ (Corporation|Co\., Ltd\.|Inc\.|Semiconductor Co\., Ltd\.).*/,"",v); sub(/,$/,"",v); return v " " brk(s) }
    function arc(i){ return de[i]=="e20b"?12:de[i]=="e20c"?10:de[i]=="56a1"?8:de[i]=="56a5"?6:de[i]=="56a6"?4:(de[i]=="56a0" && bar[i]>=8589934592)?bar[i]/1073741824:"" }   # memory of Intel Arc cards, the system does not tell
    function gpuline(nm,m,c,slot,a,b,g,ap,us,un){ printf "gpu\t%d\t%s\t%s\t\t%s\t%s\t%s\t%s\t%s\t%s\t%s\t%s\n",gk++,nm,(m!=""?sprintf("%.0f",m):""),num(c),slot,a,b,g,ap,(us!="" && us>0?us:""),un }
    $1=="N"{ N[$2]=$4; V[$2]=$3; next } $1=="V"{ VN[$2]=$3; next } $1=="I"{ I[$2]=$3; next } $1=="A"{ A[$2]=$3; next }
    $1=="S"{ smi=1; SB[++ns]=$2; if($4 ~ /^[0-9]/){ ST[$2]=$4/1024; SU[$2]=$5/1024 } else ST[$2]="shared"; SN[$2]=$3; SD[$2]=$6; next }
    $1=="D"{ n++; kind[n]=$2; cpu[n]=$3; bdf[n]=$4; ve[n]=$5; de[n]=$6; re[n]=$7; ln[n]=$8; lm[n]=$9; gn[n]=$10; gm[n]=$11; w[n]=$12; wg[n]=$13; via[n]=$14; root[n]=$15; sw[n]=$16; integ[n]=$17; vram[n]=$18; gtt[n]=$19; bar[n]=$20; disp[n]=$21; model[n]=$22; drv[n]=$23; swl[n]=$24; swg[n]=$25; chip[n]=$26; onb[n]=$27
      if($5=="8086" && $6=="8d02") hasS=1; if($5=="8086" && $6 ~ /^8d6/) hasSS=1 }
    END {
      # graphics chips of a server remote-control chip or a virtual machine are not useful for AI
      for(i=1;i<=n;i++) if(kind[i]=="gpu" && ve[i] ~ /^(1a03|102b|1af4|1234|15ad|1414|80ee|1b36|1013|1d0f|19e5|126f)$/){ kind[i]="skip"; if(ve[i] !~ /^(1a03|102b|19e5|126f)$/) fakegpu=1 }
      if(fakegpu && vm==""){ vm="unknown kind"; print "x\tvm" }
      if(vm!="") for(i=1;i<=n;i++){ via[i]=ln[i]=lm[i]=gn[i]=gm[i]=w[i]=wg[i]=sw[i]=""; if(kind[i]=="empty") kind[i]="skip" }
      for(i=1;i<=n;i++){ b=base(bdf[i]); if(kind[i]=="gpu") gb[b]=1; ext[i]=(sw[i]!="" && (tb(sw[i]) || tb(root[i])))
        if(vm!="" || integ[i]) continue
        if(kind[i]=="gpu" && ST[bdf[i]]!="shared") card[i]=1
        if(kind[i]=="accel"||kind[i]=="card") card[i]=(b in seen)?0:2
        # network, RAID and USB cards: only call it a card when the port is too wide for a chip on the board
        if((kind[i]=="net"||kind[i]=="storage"||kind[i]=="usb") && lm[i]>=8 && w[i]>=8 && !onb[i] && mk!="laptop" && (via[i]!="soc" || mk=="server") && !(b in seen)) card[i]=3
        if(ext[i] && card[i]!=1) card[i]=0
        if(card[i]) seen[b]=1 }
      L=0; M=0
      for(q=1;q<=ncpu+1;q++){ c=(q>ncpu?0:q)
        for(r=1;r<=3;r++) for(i=1;i<=n;i++) if(cpu[i]==c && card[i]==r){ g=mn(gm[i],wg[i]); lab[i]=(ext[i]?"Thunderbolt " lett(++TB):"PCIe " lett(++L)) num(c); if(ext[i]) w[i]=ln[i]=gn[i]=lm[i]=gm[i]=wg[i]=g=""
          printf "slot\t%s\t%s\t%s\t%s\t%s\t%s\t%s\t%s\t%s\t%s\n",lab[i],(ext[i]?"Thunderbolt":"PCIe"),num(c),w[i],g,name(i),ln[i],gn[i],via[i],short(bdf[i]) }
        for(i=1;i<=n;i++) if(cpu[i]==c && kind[i]=="empty" && w[i]>=16 && sw[i]=="" && mk!="laptop" && !tb(bdf[i])){ lab[i]="PCIe " lett(++L) num(c); free16++; printf "slot\t%s\tPCIe\t%s\t%s\t%s\t\t\t\t%s\t%s\n",lab[i],num(c),w[i],wg[i],via[i],short(bdf[i]) }
        for(i=1;i<=n;i++) if(cpu[i]==c && kind[i]=="nvme" && vm==""){ lab[i]="NVMe " lett(++M) num(c); printf "slot\t%s\tNVMe\t%s\t%s\t%s\t%s\t%s\t%s\t%s\t%s\n",lab[i],num(c),w[i],mn(gm[i],wg[i]),name(i),ln[i],gn[i],via[i],short(bdf[i]) } }
      for(i=1;i<=n;i++) if(kind[i]=="empty" && lab[i]==""){ if(tb(bdf[i])) printf "slot\tThunderbolt %s%s\tThunderbolt\t%s\t%s\t\t\t\t\t%s\t%s\n",lett(++TB),num(cpu[i]),num(cpu[i]),w[i],via[i],short(bdf[i]); else printf "slot\tunused port\tPCIe port\t%s\t%s\t%s\t\t\t\t%s\t%s\n",num(cpu[i]),w[i],wg[i],via[i],short(bdf[i]) }
      for(i=1;i<=n;i++) if(kind[i]=="net") printf "slot\tNetwork %d\tNetwork\t%s\t%s\t%s\t%s\t%s\t%s\t%s\t%s\n",++nn,num(cpu[i]),lm[i],(vram[i]>0?vram[i]/1000 " Gbit/s":""),(model[i]=="Wi-Fi"?"Wi-Fi, ":"") name(i) (disp[i]=="in use"?", in use":disp[i]=="free"?", not connected":disp[i]=="none"?", no driver loaded":""),ln[i],gn[i],via[i],short(bdf[i])
      # graphics chips: NVIDIA first, in address order, so the numbers match CUDA with CUDA_DEVICE_ORDER=PCI_BUS_ID
      gk=0; for(r=1;r<=2;r++) for(i=1;i<=n;i++) if(kind[i]=="gpu" && ((ve[i]=="10de")==(r==1))){ b=bdf[i]; nm=(SN[b]!=""?SN[b]:name(i)); if(nm !~ /^NVIDIA device /) sub(/^NVIDIA /,"",nm); m=""; us=""
        un=(integ[i] && ve[i]!="10de" && arc(i)=="")?"yes":"no"; if(vm!="" && ve[i]=="1002") un=""
        if(ST[b]=="shared"){ un="yes"; m=ramgb; us=int(memtotal) } else if(ST[b]!="") m=ST[b]
        else if(un=="yes"){ m=ramgb; if(ve[i]=="1002" && vram[i]!="") us=sprintf("%.0f",(vram[i]+gtt[i])/1073741824); else if(ve[i]=="8086") us=sprintf("%.0f",ramgb/2) }
        else if(vram[i]!="") m=vram[i]/1073741824; else if(ve[i]=="8086") m=arc(i); else if(match(nm,/[0-9]+ ?GB/)) m=substr(nm,RSTART,RLENGTH)+0
        if(un=="no" && m!=""){ m=sprintf("%.0f",m); us=m-(disp[i]?1.5:0.5) }
        d=drv[i]; if(d ~ /^(vfio-pci|pci-stub)$/) ap="none, set aside for a virtual machine"
        else if(ve[i]=="10de" && nogpu && SN[b]=="") ap="none in this container: it has no access to the NVIDIA driver"
        else if(ve[i]=="10de") ap=(nv!="" && d!="nouveau")?"CUDA, driver " nv:(SD[b]!="")?"CUDA, driver " SD[b]:"no NVIDIA driver loaded"
        else if(ve[i]=="1002") ap=(d=="radeon"?"OpenGL only (old radeon driver)":api_amd); else ap=ve[i]=="8086"?"Vulkan or SYCL":"Vulkan"
        used[b]=1; if(ve[i]=="10de") nvgpu++; if(disp[i]) printf "x\tdisplay\t%d\n",gk; if(SU[b]>1) printf "x\tused\t%d\t%.1f\n",gk,SU[b]
        gpuline(nm,m,cpu[i],lab[i],ln[i],lm[i],(card[i]?mn(gm[i],wg[i]):""),ap,us,un) }
      # NVIDIA chips that only nvidia-smi knows: Linux inside Windows, Jetson boards
      for(j=1;j<=ns;j++) if(!(SB[j] in used)){ b=SB[j]; nm=SN[b]; sub(/^NVIDIA /,"",nm); x=(ST[b]=="shared"); gpuline(nm,(x?ramgb:ST[b]),"","","","","","CUDA, driver " SD[b],(x?int(memtotal):sprintf("%.0f",ST[b])-0.5),(x?"yes":"no")); if(SU[b]>1) printf "x\tused\t%d\t%.1f\n",gk-1,SU[b] }
      if(nv!="" && nvgpu && !smi && hassmi) print "x\tsmibroken"
      # what shares a link
      for(i=1;i<=n;i++){ if((kind[i]=="usb"||kind[i]=="sata") && !(base(bdf[i]) in gb)){ tot[kind[i]]++; if(via[i]=="chipset") byc[kind[i]]++ } }
      for(i=1;i<=n;i++) if(via[i]=="chipset" && kind[i]!="empty" && kind[i]!="skip"){ k=kind[i]; if(k!="gpu" && (base(bdf[i]) in gb)) continue
        x=lab[i]!=""?lab[i]:k=="usb"?(byc[k]==tot[k]?"all":"some") " USB ports":k=="net"?"network":k=="audio"?"audio":k=="sata"?(byc[k]==tot[k]?"all":"some") " SATA ports":""; if(x!="" && !((x) in cs)){ cs[x]=1; cl=cl (cl==""?"":", ") x } if(bridgeroot==""){ bridgeroot=root[i]; up=chip[i] } }
      if(cl!=""){ x=""; for(i in N) if(N[i] ~ /LPC\/eSPI|eSPI Controller/) x=x " " N[i]; printf "x\tchipset\t%s\t%s\t%s\t%s\n",cl,bridgeroot,up,x }
      for(i=1;i<=n;i++) if(sw[i]!="" && lab[i]!="" && !ext[i]){ s=sw[i]; if(!(s in cnt)) sl[++nsw]=s; grp[s]=grp[s] (grp[s]==""?"":", ") lab[i] " (" name(i) ")"; cnt[s]++; gl[s]=swl[i]*lane(swg[i]); gv[s]=via[i] }
      for(j=1;j<=nsw;j++){ s=sl[j]; if(cnt[s]>1) printf "share\tswitch at %s, one link to the %s\t%s\t%s\n",short(s),(gv[s]=="chipset"?"chipset":"processor"),(gl[s]?sprintf("%.1f",gl[s]):""),grp[s] }
      if(ncpu>1 && vm=="") printf "share\t%s\t\teverything that goes from one processor side to the other: far RAM, far GPUs, far drives\n",(links>0?links " ":"") linkname
      for(i=1;i<=n;i++) if(kind[i]=="npu" || (kind[i]=="accel" && integ[i] && ve[i]=="8086" && vm=="")) np=1
      if(np) print "note\ttip\tThis processor also has an NPU, a small AI engine that only some programs can use."
      if(hasS && !hasSS && vm=="") print "note\tlimit\tThis chipset has a second SATA controller (4 more ports on many X99 and C612 boards) that is not visible now, probably switched off in the BIOS. A drive on those ports will not show up."
    }'
}

lx_ram() {   # RAM sticks and slots as the BIOS lists them, without admin rights where the system keeps a copy
  local src="" f a b c d x
  [ -z "$LX_VM" ] && src=$(udevadm info -q property -p /sys/devices/virtual/dmi/id 2>/dev/null | grep '^MEMORY_')
  if [ -z "$src$LX_VM" ] && [ "$(id -u)" = 0 ] && command -v dmidecode >/dev/null 2>&1; then
    src=$(dmidecode -t 16,17 2>/dev/null | awk '
      /^Handle/{t=0} /^Memory Device$/{t=17; i++; d=i-1; next} /^Physical Memory Array$/{t=16; next}
      { l=$0; sub(/^[ \t]+/,"",l); k=l; sub(/:.*/,"",k); v=l; sub(/^[^:]*: ?/,"",v) }
      t==16 && k=="Error Correction Type"{print "MEMORY_ARRAY_EC_TYPE=" v} t==16 && k=="Maximum Capacity"{split(v,a," "); printf "MEMORY_ARRAY_MAX_CAPACITY=%.0f\n",a[1]*(a[2]=="TB"?1099511627776:a[2]=="GB"?1073741824:a[2]=="MB"?1048576:a[2]=="kB"?1024:0)}
      t==17 && k=="Size" && v ~ /^[0-9]/{split(v,a," "); printf "MEMORY_DEVICE_%d_SIZE=%.0f\n",d,a[1]*(a[2]=="TB"?1099511627776:a[2]=="GB"?1073741824:a[2]=="MB"?1048576:a[2]=="kB"?1024:0)} t==17 && k=="Size" && v !~ /^[0-9]/{print "MEMORY_DEVICE_" d "_PRESENT=0"}
      t==17 && k=="Locator"{print "MEMORY_DEVICE_" d "_LOCATOR=" v} t==17 && k=="Bank Locator"{print "MEMORY_DEVICE_" d "_BANK_LOCATOR=" v} t==17 && k=="Type"{print "MEMORY_DEVICE_" d "_TYPE=" v}
      t==17 && k=="Form Factor"{print "MEMORY_DEVICE_" d "_FORM_FACTOR=" v} t==17 && k=="Total Width"{print "MEMORY_DEVICE_" d "_TOTAL_WIDTH=" v+0} t==17 && k=="Data Width"{print "MEMORY_DEVICE_" d "_DATA_WIDTH=" v+0} t==17 && k=="Speed"{print "MEMORY_DEVICE_" d "_SPEED_MTS=" v+0} t==17 && (k=="Configured Memory Speed" || k=="Configured Clock Speed"){print "MEMORY_DEVICE_" d "_CONFIGURED_SPEED_MTS=" v+0}')
  fi
  # the last awk part also says whether the RAM can be replaced; when form, type and names contradict each other the answer is unknown
  { for f in "$R"/sys/devices/system/edac/mc/mc*/dimm*; do [ -r "$f/dimm_label" ] || continue; rdv a "$f/dimm_label"; rdv b "$f/dimm_location"; rdv c "$f/size"; rdv d "$f/dimm_mem_type"; x=${f%/dimm*}; printf 'EDAC\t%s\t%s\t%s\t%s\t%s\n' "${x##*/}" "$a" "$b" "$c" "$d"; done
    printf '%s\n' "$src"; } | awk -v ncpu="$1" -v nodegb="$2" -v total="$3" -v kind="$4" -v model="$5" -v vm="$LX_VM" -v table="$6" -v box="$LX_BOX" '
    function lett(n, s){ s=""; while(n>0){ n--; s=substr("ABCDEFGHIJKLMNOPQRSTUVWXYZ",n%26+1,1) s; n=int(n/26) } return s }
    function nameless(s){ return s=="" || s=="NO DIMM" || s=="Unknown" || s=="Not Specified" || s=="None" || s=="[Empty]" }
    function tok(s,re, t){ if(!match(s,re)) return ""; t=substr(s,RSTART,RLENGTH); sub(/^[A-Z]+[ _-]*/,"",t); return t }
    function chan_of(loc,bank, s,c,t){   # which memory channel a stick is on, from the names the BIOS gives; empty = not told
      s=toupper(bank " " loc); c=tok(s,"CONTROLLER[ _-]*[0-9]+"); if(match(s,/NODE[ _-]*[0-9]+[ _-]+CHANNEL/)){ t=substr(s,RSTART,RLENGTH); gsub(/[^0-9]/,"",t); c=c "n" t }
      if(match(s,/CHANNEL[ _-]*[A-Z0-9]/)) return c ":" substr(s,RSTART+RLENGTH-1,1)
      gsub(/DIMM[ _-]*P[0-9]+[ _-]*/,"DIMM_",s); if(match(s,/DIMM[ _-]*[A-Z][0-9]/)) return c ":" substr(s,RSTART+RLENGTH-2,1); if(match(s,/DIMM[ _-]*[A-H]$/)) return c ":" substr(s,length(s),1)
      return c==""?"":c ":" }
    function upg(state,detail){ printf "upgrade\tRAM\t%s\t%s\tread from this computer\n",state,detail }
    function upgram( j,i,f,t,s,nc_,nm,why,odd,sol,rep,bad,free,form,type,lp,sg,out){   # sticks or soldered chips, from all positions the BIOS names
      for(j=1;j<=q;j++){ i=id[j]; if(!G[j]){ free++; continue }
        f=toupper(v[i,"FORM_FACTOR"]); t=toupper(v[i,"TYPE"]); s=toupper(v[i,"LOCATOR"] " " v[i,"BANK_LOCATOR"]); if(t ~ /DDR/) type=t; why=""
        nm=(s ~ /ON[ -]?BOARD|MOTHERBOARD|SOLDER/)
        if(f ~ /CHIP|DIE/){ if(s ~ /SO-?DIMM|CAMM/) why="the BIOS reports soldered chips but names the place " (s ~ /CAMM/?"CAMM":"SODIMM"); else { sol++; sg+=G[j]; if(t ~ /^LPDDR/) lp++ } }
        else if(f ~ /DIMM|CAMM/){ if(t ~ /^LPDDR/ && f !~ /CAMM/) why="the BIOS reports " t ", which is normally soldered, as a " f; else if(nm) why="the BIOS reports a " f " but names the place as soldered on the board"; else if(kind=="laptop" && f=="DIMM") why="the BIOS reports full-size DIMMs, which do not fit in a laptop"; else { rep++; if(form=="") form=f } }
        else if((t ~ /^LPDDR/ && f !~ /SPEC/) || nm){ sol++; sg+=G[j]; if(t ~ /^LPDDR/) lp++ } else odd++
        if(why!="") bad=why }
      if(!sol && !rep && !odd && bad=="") return
      if(bad=="" && sol && !rep && free && lp==sol) bad="the BIOS reports soldered " type " but also " free " empty slot" (free>1?"s":"")
      if(bad!=""){ upg("unknown",bad "; look up the exact model"); return }
      if(odd){ upg("unknown","the BIOS does not say whether the RAM is sticks or soldered chips; look up the exact model"); return }
      if(sol) out=sprintf("%g GB %s soldered",sg,type)
      if(sol && !rep && !free){ upg("soldered",out); return }
      if(sol && !rep) out=out sprintf(", %d empty slot%s",free,(free>1?"s":"")); else out=out (sol?", ":"") sprintf("%d %s slot%s (%s%s%s), %d free",rep+free,form,(rep+free>1?"s":""),type,(reg?" registered":""),(ecc=="yes"?" ECC":""),free)
      upg(sol?"partly":"replaceable",out (ghost && mx?", most GB not known: the BIOS number is wrong here, so look up the board":mx>=sum?sprintf(", the BIOS claims up to %g GB, check the maker\047s manual",mx):"")) }
    /^EDAC\t/{ if($0 ~ /Registered/) reg=1; split($0,e,"\t"); ed++; if(match(e[4],/channel [0-9]+/)){ ch=substr(e[4],RSTART,RLENGTH); if(e[5]>0 && !((e[2],ch) in ec)){ ec[e[2],ch]=1; nch++ } } esz[ed]=e[5]; ety[ed]=e[6]; next }
    /^MEMORY_ARRAY_EC_TYPE=/{ if($0 ~ /ECC/) ecc="yes"; else if($0 ~ /None/ && ecc=="") ecc="no" } /^MEMORY_ARRAY_MAX_CAPACITY=/{ x=$0; sub(/.*=/,"",x); mx+=x/1073741824 }
    /^MEMORY_DEVICE_[0-9]+_/{ k=$0; sub(/=.*/,"",k); val=substr($0,length(k)+2); sub(/^MEMORY_DEVICE_/,"",k); i=k+0; sub(/^[0-9]+_/,"",k); v[i,k]=val; if(i>m||m=="") m=i; dev=1 }
    END {
      ns=split(nodegb,ng," ")
      if(dev){ for(i=0;i<=m;i++){ gb=v[i,"SIZE"]/1073741824; loc=v[i,"LOCATOR"]; if(v[i,"TYPE"] ~ /^(Flash|ROM|EEPROM|FEPROM|EPROM)$/) continue; if(gb==0 && nameless(loc)){ ghost++; continue }
          q++; id[q]=i; G[q]=gb; sum+=gb; if(gb) used++
          if(gb && v[i,"TOTAL_WIDTH"]>0 && v[i,"DATA_WIDTH"]>0){ if(v[i,"TOTAL_WIDTH"]+0>v[i,"DATA_WIDTH"]+0 || v[i,"DATA_WIDTH"]==72) wide++; else narrow++ }
          x=loc " " v[i,"BANK_LOCATOR"]; c=0; if(match(toupper(x),/(^|[^A-Z0-9])(CPU|PROC|P)[ _-]*[0-9]/)){ t=substr(x,RSTART,RLENGTH); gsub(/[^0-9]/,"",t); c=t+0; if(t=="0") zero=1; C[q]=c; named++ } else if(ncpu==2 && loc ~ /^[AB][0-9]+$/){ C[q]=(loc ~ /^A/)?1:2; named++ } }
        if(ed || wide) ecc="yes"; else if(narrow) ecc="no"
        for(j=1;j<=q;j++) if(zero) C[j]++; ok=(named==q); for(j=1;j<=q;j++) if(C[j]<1||C[j]>ncpu) ok=0
        if(!ok){ c=1; cum=0; for(j=1;j<=q;j++){ if(c<ncpu && cum>=ng[c]*0.93 && G[j]>0){ c++; cum=0 } C[j]=c; cum+=G[j] } guess=(ncpu>1) }
        for(c=1;c<=ncpu;c++) for(j=1;j<=q;j++) if(C[j]==c){ i=id[j]; ty=v[i,"TYPE"]; if(ty ~ /^(Unknown|Other|DRAM|RAM)$/) ty=""; ff=v[i,"FORM_FACTOR"]; sp=v[i,"CONFIGURED_SPEED_MTS"]; if(sp==""||sp==0) sp=v[i,"SPEED_MTS"]; if(sp==0) sp=""; ex=v[i,"LOCATOR"]; if(nameless(ex)) ex=""
            sol=(ff ~ /[Cc]hip|[Dd]ie/ || (ty ~ /^LPDDR/ && ff !~ /CAMM/)); st=G[j]?(sol?"soldered":"used"):"empty"
            printf "ram\tRAM %s%d\t%g\t%s\t%s\t%d\t%s\t%s\n",lett(++L),c,G[j],(G[j]?ty:""),(G[j]?sp:""),c,ex,st
            if(G[j]){ w=v[i,"DATA_WIDTH"]+0; if(w==72||w==80) w=64; if(w==0){ w=64; if(sol) nobits=1 } bits+=w; if(sp>0 && (spd=="" || sp+0<spd+0)) spd=sp; anysol=anysol||sol
              t=chan_of(v[i,"LOCATOR"],v[i,"BANK_LOCATOR"]); if(t=="" || (t ~ /:$/ && ((c,t) in chs))) nolab=1; else if(!((c,t) in chs)){ chs[c,t]=1; nc[c]++ } } }
        chan=""; if(nch) chan=nch/ncpu; else if(!nolab && used){ chan=nc[1]; for(c=2;c<=ncpu;c++) if(nc[c]!=nc[1]) chan="" } else if(used==1) chan=1
        bw=""; if(spd>0){ if(anysol){ if(!nobits) bw=bits/8*spd/1000/ncpu } else if(chan!="") bw=chan*8*spd/1000 }
        printf "ramtotal\t%g\t%s\t%s\t%s\t%s\n",sum,(anysol?(nobits?"":sprintf("%d-bit bus",bits/ncpu)):chan),(bw?sprintf("%.1f",bw):""),ecc,(mx>=sum && !ghost?mx:"")
        upgram()
        if(!nch && nolab && used>1 && !anysol) print "unknown\tHow many memory channels are in use: the BIOS does not say which channel each stick is on\tLook in the manual of the board which slots belong together"
        if(ghost) printf "unknown\tWhether the board has more RAM slots: the BIOS lists %d more positions without a name, which usually do not exist\tLook at the board or in its manual\n",ghost; if(ghost && mx) print "unknown\tMost RAM the board takes: the BIOS counts positions that do not exist, so its number is not used\tLook in the manual of the board"
        if(ncpu>1 && guess) print "x\tramorder"
      } else { sold=(model ~ /Raspberry Pi|Jetson|^Apple|DGX Spark/)
        if(ed){ ecc="yes"; for(j=1;j<=ed;j++) printf "ram\tRAM %s%s\t%g\t%s\t\t%s\t\tused\n",lett(j),(ncpu>1?"":1),esz[j]/1024,ety[j],(ncpu>1?"":1) } else if(sold && total) printf "ram\tRAM A1\t%s\t\t\t1\t\tsoldered\n",total
        printf "ramtotal\t%s\t%s\t\t%s\t\n",total,(nch?nch/ncpu:""),(ed?"yes":"")
        if(sold && (model !~ /^Apple/ || !table)) upg("soldered",(total?total " GB, ":"") "this model has its RAM soldered"); else upg("unknown",(table?"this system does not show the BIOS list of the RAM":"this computer has no BIOS list of its RAM") "; look up the exact model")
        if(vm!="") print "unknown\tRAM type, speed and slots of the real computer\tRun the script on the computer itself, outside the virtual machine"
        else if(sold) print "unknown\tRAM type and speed\tLook up the model; the RAM of this one is soldered"
        else if(box!="") print "unknown\tRAM type, speed and number of slots\tRun the script on the computer itself, outside the container"
        else if(!table) print "unknown\tRAM type, speed and number of slots\tLook up the model or look at the board: this computer has no BIOS list of its RAM"
        else print "unknown\tRAM type, speed and number of slots\tLook at the sticks or the board, or look up the exact model" }
    }'
}

lx_base() {   # the physical drives below a partition, RAID or encrypted volume
  local b=$1 s; if [ -n "$(ls "$R/sys/class/block/$b/slaves" 2>/dev/null)" ]; then for s in "$R/sys/class/block/$b/slaves"/*; do lx_base "${s##*/}"; done
  elif [ -e "$R/sys/class/block/$b/partition" ]; then s=$(readlink -f "$R/sys/class/block/$b"); s=${s%/*}; lx_base "${s##*/}"; else printf '%s\n' "$b"; fi; }

lx_md() {   # the RAID volumes a mounted volume lies on, also through partitions, LVM and encryption
  local b=$1 s; if [ -e "$R/sys/class/block/$b/md/level" ]; then printf '%s\n' "$b"; elif [ -e "$R/sys/class/block/$b/partition" ]; then s=$(readlink -f "$R/sys/class/block/$b"); s=${s%/*}; lx_md "${s##*/}"
  else for s in "$R/sys/class/block/$b/slaves"/*; do [ -e "$s" ] && lx_md "${s##*/}"; done; fi; }
lx_mounts() {   # mounted volumes: block device, free KB, system|data, physical drives below it
  local x y p b m s all
  { lx_t 5 df -lPk 2>/dev/null || lx_t 5 df -Pk 2>/dev/null; } | awk 'NR>1 && $1 ~ /^\/dev\// {m=$6; for(i=7;i<=NF;i++) m=m " " $i; if(m ~ /^\/(boot|efi)/) next; if(!($1 in s) || m=="/" || (m=="/etc/hosts" && r[$1]!="/")){s[$1]=$4 "\t" m; r[$1]=m}} END{for(d in s) print d "\t" s[d]}' | while IFS="$T" read -r x y p; do
    b=$(readlink -f "$R$x" 2>/dev/null); b=${b##*/}; [ -n "$b" ] || b=${x##*/}
    if [ ! -e "$R/sys/class/block/$b" ]; then m=$(awk -v p="$p" '$5==p{print $3; exit}' "$R/proc/self/mountinfo" 2>/dev/null); m=$(readlink "$R/sys/dev/block/${m:-none}" 2>/dev/null); [ -n "$m" ] && b=${m##*/}; fi   # /dev/root and similar
    case $p in /|/etc/hosts) p=system;; /boot*|/efi*) continue;; *) p=data;; esac
    all=$b; for m in "$R"/sys/fs/btrfs/*/devices/"$b"; do [ -e "$m" ] && { all=""; for s in "${m%/*}"/*; do all="$all ${s##*/}"; done; }; done   # btrfs can span several drives
    printf '%s\t%s\t%s\t%s\t%s\n' "$b" "$y" "$p" "$(for s in $all; do lx_base "$s"; done | sort -u | tr '\n' ' ')" "$(for s in $all; do lx_md "$s"; done | sort -u | tr '\n' ' ')"; done
}

lx_pciof() { printf '%s\n' "$1" | grep -oE '[0-9a-f]+:[0-9a-f]{2}:[0-9a-f]{2}\.[0-7]' | tail -1; }   # the last PCI address in a path

lx_disks() {   # drives, what they hang on, free space. No mount paths or volume names, they can hold personal names
  local lk facts=$1 mounts d n b sz rot model tran lab link role free x y lvl mem form known=""
  mounts=$(lx_mounts); case $mounts in *"${T}system${T}"*) known=1;; esac
  for d in "$R"/sys/block/*; do
    n=${d##*/}; case $n in loop*|ram*|zram*|dm-*|md*|sr*|fd*|nbd*|zd*|rbd*|drbd*|bcache*|mtdblock*|nvme*c*n*|*boot[0-9]|*rpmb) continue;; esac
    rdv sz "$d/size"; [ "${sz:-0}" -gt 0 ] || continue
    rdv rot "$d/queue/rotational"; rdv model "$d/device/model"; model=$(printf '%s' "$model" | tr '_' ' ' | sed 's/ *$//'); x=$(readlink -f "$d"); lab=""; link=""; tran="drive"
    case $n in
      nvme*) tran="NVMe SSD"; for y in "$d"/device/nvme[0-9]*; do case $x in */nvme-subsystem/*) [ -e "$y" ] && x=$(readlink -f "$y");; esac; done; b=$(lx_pciof "$x"); [ -n "$model" ] || for y in "$d"/device/model "$d"/device/device/model; do [ -n "$model" ] || rdv model "$y"; done
        lab=$(printf '%s\n' "$facts" | awk -F'\t' -v a="${b#0000:}" '$1=="slot" && $3=="NVMe" && $11==a {l=$8; g=$6; print $2 "\t" l*(g==1?0.25:g==2?0.5:g==3?0.985:g==4?1.969:g==5?3.938:g==6?7.56:0); exit}'); link=${lab#*"$T"}; lab=${lab%%"$T"*}; [ "$link" = 0 ] && link="";;
      mmcblk*) rdv y "$d/device/type"; case $y in SD) tran="SD card";; MMC) tran=eMMC;; *) tran="SD card or eMMC";; esac; rdv model "$d/device/name";;
      vd*|xvd*) tran="virtual drive";;
      *) case $x in
        */usb*) tran="USB drive"; model=""; y=$x; while [ "$y" != "${y%/*}" ]; do [ -r "$y/speed" ] && { rdv link "$y/speed"; link=$(awk -v s="$link" 'BEGIN{printf "%.2f",s*0.8/8000}'); break; }; y=${y%/*}; done;;
        */ata[0-9]*) y=${x#*/ata}; y=${y%%/*}; [ -n "$LX_VM" ] || lab="SATA $y"; tran="SATA SSD"; [ "$rot" = 1 ] && tran="hard disk (HDD)"; lk=$y; link=""; for y in "$R/sys/class/ata_link/link$lk" "$R/sys/class/ata_link/link$lk".*; do rdv y "$y/sata_spd"; case $y in 6.0*) link=0.55;; 3.0*) link=0.28;; 1.5*) link=0.14;; esac; done;;
        */session[0-9]*) tran="network drive";;
        *ufshc*|*.ufs/*|*/ufs*) tran="UFS";;
        *) [ "$rot" = 1 ] && tran="hard disk (HDD)"; y=$(lx_pciof "$x"); rdv y "$R/sys/bus/pci/devices/${y:-none}/class"; case $y in 0x0109*) tran="UFS";; esac;; esac;;
    esac
    case $model in PERC*|MR[0-9]*|"LOGICAL VOLUME"*|ServeRAID*|SMC[0-9]*) tran="RAID controller volume";; QEMU*|*VBOX*|*[Vv]"irtual "[Dd]isk*|PersistentDisk*|"Amazon Elastic Block Store"*) tran="virtual drive"; link="";; *) [ -n "$LX_VM" ] && case $tran in "hard disk (HDD)"|"SATA SSD"|drive) tran="virtual drive"; link="";; esac;; esac
    form=""; case $n in sd*) form=$(od -An -tu1 -N8 "$d/device/vpd_pgb1" 2>/dev/null | awk 'NR==1{print $8%16}');; esac; case $model in "APPLE SSD"*) form=apple;; esac   # size of the drive as it tells itself: 2 = 3.5 inch, 3 = 2.5 inch, 6 = mSATA, 7 = M.2, 8 = chip
    case $n in sd*|nvme*|mmcblk*) printf 'x\tupdrive\t%s\t%s\n' "$tran" "$form";; esac
    role=${known:+data}; case $tran in USB*) role=external;; esac; free=""
    y=$(printf '%s\n' "$mounts" | awk -F'\t' -v n="$n" '{k=split($4,a," "); for(i=1;i<=k;i++) if(a[i]==n){if($3=="system") s=1; if(k==1){f+=$2; h=1}}} END{if(h) printf "%.0f",f*1024/1e9; if(s) printf " 1"}')
    free=${y% 1}; case $y in *" 1") role=system;; esac
    [ -n "$model" ] || case $tran in USB*) model="external drive";; *) model=$tran;; esac
    fact disk "$lab" "$model" "$(awk -v s="$sz" 'BEGIN{printf "%.0f",s*512/1e9}')" "$tran" "$lab" "$free" "$role" "$link"
  done
  for d in "$R"/sys/block/md*; do [ -r "$d/md/level" ] || continue
    n=${d##*/}; rdv lvl "$d/md/level"; rdv sz "$d/size"; [ "${sz:-0}" -gt 0 ] || continue; mem=""; for x in $(lx_base "$n" | sort -u); do b=$(lx_pciof "$(readlink -f "$R/sys/block/$x")")
      y=$(printf '%s\n' "$facts" | awk -F'\t' -v a="${b#0000:}" '$1=="slot" && $3=="NVMe" && $11==a {print $2; exit}'); [ -n "$y" ] || { y=$(readlink -f "$R/sys/block/$x"); case $y in */ata[0-9]*) y=${y#*/ata}; y="SATA ${y%%/*}";; *) y=$x;; esac; }; mem="$mem${mem:+ + }$y"; done
    y=$(printf '%s\n' "$mounts" | awk -F'\t' -v n="$n" '{k=split($5,a," "); for(i=1;i<=k;i++) if(a[i]==n){if(r!="system") r=$3; if(k==1){f+=$2; h=1}}} END{if(r!="") printf "%s\t%s",(h?sprintf("%.0f",f*1024/1e9):""),r}')
    fact disk "RAID" "RAID ${lvl#raid} of $mem" "$(awk -v s="$sz" 'BEGIN{printf "%.0f",s*512/1e9}')" "RAID ${lvl#raid}" "$mem" "${y%%"$T"*}" "${y#*"$T"}" ""
  done
}

lx_sata() {   # every SATA port: used or free. In a laptop only the used ones, most of its ports have no connector
  local p n l s used d m rp b c
  [ -n "$LX_VM" ] && return
  for p in "$R"/sys/class/ata_port/ata*; do [ -e "$p" ] || continue
    n=${p##*/ata}; used=""; for l in "$R/sys/class/ata_link/link$n" "$R/sys/class/ata_link/link$n".*; do rdv s "$l/sata_spd"; case $s in *Gbps) used=$s;; esac; done
    [ -z "$used" ] && [ "$1" = laptop ] && continue
    m=""; [ -n "$used" ] && { m="something that is not a drive"; for d in "$R"/sys/block/sd* "$R"/sys/block/sr*; do [ -e "$d" ] || continue; rp=$(readlink -f "$d"); case $rp in */ata$n/*) rdv m "$d/device/model"; m=$(printf '%s' "$m" | sed 's/ *$//');; esac; done; }
    b=$(lx_pciof "$(readlink -f "$p")"); c=$(printf '%s\n' "$LX_RAW" | awk -F'\t' -v b="$b" '$4==b{print ($3>0?$3:"") "\t" $14; exit}')
    printf '%s\tslot\tSATA %s\tSATA\t%s\t\t%s\t%s\t\t\t%s\t%s\n' "$n" "$n" "${c%%"$T"*}" "$used" "$m" "${c#*"$T"}" "${b#0000:}"
  done | sort -n | cut -f2-
}

lx_upgrade() {   # what can be replaced without a soldering iron; reads the facts, the x updrive lines and the kind of computer
  awk -F'\t' -v kind="$1" '
    function add(p,s,d){ if(!((p,d) in seen)){ seen[p,d]=1; n[p]++; dt[p,n[p]]=d; ds[p,n[p]]=s } if(st[p]=="") st[p]=s; else if(st[p]!=s) st[p]=(st[p]=="unknown"||s=="unknown")?"unknown":(st[p] s)~/^(usuallyreplaceable|replaceableusually)$/?"usually":"partly" }
    function put(p, i,t){ if(st[p]=="") return   # different drives: say behind each one what is known
      for(i=1;i<=n[p];i++) t=t (i>1?"; ":"") dt[p,i] (n[p]>1 && ds[p,i]!="unknown" && ds[p,i]!="usually"?" (" ds[p,i] ")":"")
      printf "upgrade\t%s\t%s\t%s\tread from this computer\n",p,st[p],t }
    BEGIN { size[2]="3.5 inch "; size[3]="2.5 inch "; size[4]="1.8 inch "; size[6]="mSATA "; size[7]="M.2 " }
    $1=="upgrade" && $2=="RAM" { print; next }
    $1=="x" && $2=="updrive" { t=$3; f=$4
      if(t=="eMMC"){ if(kind=="board") add("SSD","unknown","eMMC, soldered or a small plug-in module; look up the exact model"); else add("SSD","soldered","eMMC chip") }
      else if(t=="UFS") add("SSD","soldered","UFS chip")
      else if(t=="SD card or eMMC") add("SSD","unknown","SD card or eMMC chip; look up the exact model")
      else if(t=="NVMe SSD" && kind=="desktop" && f!="apple") add("SSD","usually","NVMe, on a desktop nearly always an M.2 card, not proven")
      else if(t=="NVMe SSD") add("SSD","unknown",f=="apple"?"Apple NVMe drive; look up the exact model":"NVMe, usually an M.2 card, not proven")
      else if(t=="SATA SSD"){ if(f=="apple") add("SSD","unknown","Apple drive with its own connector or soldered; look up the exact model"); else if(f==8) add("SSD","soldered","SATA chip"); else add("SSD","replaceable",(f in size)?size[f] "SATA":"SATA, size not readable: 2.5 inch or a small card") }
      else if(t=="hard disk (HDD)") add("hard disk","replaceable",(f in size)?size[f] "hard disk":"size not readable: 2.5 or 3.5 inch")
      else if(t=="drive") add("SSD","unknown","type of connection not readable; look up the exact model") }
    $1=="slot" && $3=="Network" && $7 ~ /Wi-Fi/ { add("Wi-Fi card","unknown",($7 ~ / on USB/?"on USB, a stick, card or soldered":$7 ~ /adapter on the board/?"card or soldered":"on PCIe, card or soldered") ", not proven; look up the exact model") }
    END { put("SSD"); put("hard disk"); put("Wi-Fi card") }'
}

lx_net() {   # network adapters that are not PCI devices: on USB, or part of the chip of an ARM board
  local n=$1 f x b v how what spd c
  for f in "$R"/sys/class/net/*; do [ -e "$f/device" ] || continue
    x=$(readlink -f "$f"); b=$(lx_pciof "$x"); how="on the board"
    rdv v "$f/type"; [ "$v" = 280 ] && continue   # CAN bus of an ARM board
    case $x in */virtual/*|*/gadget*) continue;; */usb[0-9]*) how="on USB";; *) rdv c "$R/sys/bus/pci/devices/${b:-none}/class"; rdv v "$R/sys/bus/pci/devices/${b:-none}/vendor"; case $c$v in 0x02*0x1de4) ;; 0x02*) continue;; esac;; esac
    n=$((n+1)); what="network adapter"; { [ -e "$f/wireless" ] || [ -e "$f/phy80211" ]; } && what="Wi-Fi adapter"; [ -n "$LX_VM" ] && [ "$how" != "on USB" ] && { what="virtual network adapter"; how="of the virtual machine"; }
    spd=""; rdv v "$f/operstate"; if [ "$v" = up ]; then v="in use"; [ "$how" = "on the board" ] && { rdv spd "$f/speed"; case $spd in ""|-*|0) spd="";; *) spd=$(awk -v s="$spd" 'BEGIN{print s/1000 " Gbit/s"}');; esac; }; else v="not connected"; fi
    c=$(printf '%s\n' "$LX_RAW" | awk -F'\t' -v b="${b:-none}" '$4==b{print $14; exit}'); case $LX_ARCH in x86_64|i?86) ;; *) c=soc;; esac
    fact slot "Network $n" Network 1 "" "$spd" "$what $how, $v" "" "" "$c" ""; done
}

lx_t() { if command -v timeout >/dev/null 2>&1; then timeout "$@"; else shift; "$@"; fi; }   # run a program with a time limit
v_of() { lx_t 4 "$@" 2>&1 </dev/null | head -5 | grep -oE '[0-9]+\.[0-9]+[0-9A-Za-z.+-]*' | head -1; }   # first version number a program prints
lx_sw1() {   # version of one program: "Name:command"
  local x=${1#*:} f v h=$HOME; f=$(command -v "$x"); [ -n "$f" ] || for f in "$h/.local/bin/$x" "$h/.cargo/bin/$x" "$h/.lmstudio/bin/$x" ""; do [ -x "$f" ] && break; done
  [ -n "$f" ] || return; case $x in go) v=$(v_of "$f" version);; *) v=$(v_of "$f" --version);; esac; fact sw "${1%%:*}" "${v:-installed}"
}
lx_llama() {   # one llama.cpp build: number, what it runs on, folder
  local f=$1 h=$HOME x x2 y="" p
  p=$(readlink -f "$f" 2>/dev/null); p=${p:-$f}; p=${p%/*}
  x=$(lx_t 8 "$f" --version 2>&1 </dev/null | grep -oE 'build:? *[0-9]+|version: *[0-9]+' | grep -oE '[0-9]+' | tail -1)
  for x2 in cuda:CUDA hip:ROCm vulkan:Vulkan sycl:SYCL; do { ls "$p"/libggml-${x2%%:*}* >/dev/null 2>&1 || ls "${p%/*}"/lib/libggml-${x2%%:*}* >/dev/null 2>&1; } && y="$y${y:+ + }${x2#*:}"; done; y=${y:-"no graphics library found next to it"}
  h=${h%/}; p=${f#"$h"/}; if [ -n "$h" ] && [ "$p" != "$f" ]; then p="~/$p"; else p=$f; case $p in /usr/*|/opt/*|/bin/*) ;; *) p="another folder";; esac; fi; fact sw "llama.cpp" "build ${x:-unknown}, $y, $p"
}
lx_sw() {   # programs that matter for AI work, all asked at the same time
  local f v h=$HOME p x i=0
  rdv v "$R/sys/module/nvidia/version"; [ -n "$v" ] && fact sw "NVIDIA driver" "$v"
  f=$(command -v nvcc); [ -n "$f" ] || for f in $(ls -d "$R"/usr/local/cuda/bin/nvcc "$R"/usr/local/cuda-*/bin/nvcc "$R"/opt/cuda/bin/nvcc 2>/dev/null | { if printf "1\n" | sort -V >/dev/null 2>&1; then sort -rV; else sort -r; fi; } | head -1); do :; done
  if [ -n "$f" ]; then v=$(lx_t 5 "$f" --version 2>/dev/null | sed -n 's/.*release \([0-9.]*\), V\(.*\)/\1 (\2)/p'); fact sw "CUDA toolkit" "$v"; elif [ -d "$R/sys/module/nvidia" ]; then fact sw "CUDA toolkit" "not installed"; fi
  for f in "$R/opt/rocm/.info/version" "$R/opt/rocm/.info/version-core"; do [ -r "$f" ] && { rdv v "$f"; fact sw ROCm "$v"; break; }; done
  { for p in "GCC:gcc" "Clang:clang" "CMake:cmake" "Python:python3" "uv:uv" "git:git" "Docker:docker" "Node:node" "Rust:rustc" "Go:go" "Ollama:ollama" "LM Studio:lms" "vLLM:vllm" "Claude Code:claude"; do
      i=$((i+1)); ( x=$(lx_sw1 "$p"); [ -n "$x" ] && printf '%s\t%s\n' "$i" "$x" ) & done
    i=$((i+1)); ( command -v python3 >/dev/null 2>&1 && x=$(cd / && lx_t 8 python3 -c 'import importlib.metadata as m
try: print(m.version("torch"))
except Exception: print("not installed")' 2>/dev/null) && [ -n "$x" ] && printf '%s\t%s\n' "$i" "$(fact sw "PyTorch (system Python)" "$x")" ) &
    i=$((i+1)); ( for f in "$(command -v blood)" "$h/.blood/bin/blood"; do [ -x "$f" ] && { printf '%s\t%s\n' "$i" "$(fact sw "Blood (programming language)" "$(v_of "$f" --version)")"; break; }; done ) &
    for f in "$(command -v llama-server)" "$h"/llama.cpp*/build*/bin/llama-server; do [ -x "$f" ] || continue; i=$((i+1)); ( printf '%s\t%s\n' "$i" "$(lx_llama "$f")" ) & done
    wait; } 2>/dev/null | sort -n | cut -f2-
  for x in strata colibri ktransformers ComfyUI vllm whisper.cpp stable-diffusion-webui text-generation-webui koboldcpp exllamav3; do [ -d "$h/$x" ] && fact sw "$x" "folder in the home directory"; done
}

lx_chiplink() {   # GB/s between the chipset and the processor, empty when not known: first port, second port (AMD), chipset name
  local q="$R/sys/bus/pci/devices" v G W a g
  rdv v "$q/$1/vendor"; a=""; g=""
  if [ "$v" = 0x1022 ] && [ -n "$2" ]; then rdv v "$q/$2/current_link_width"; lx_wid "$v"; a=$W; rdv v "$q/$2/max_link_speed"; lx_gen "$v"; g=$G; rdv v "$q/$1/max_link_speed"; lx_gen "$v"; [ -n "$g" ] && [ -n "$G" ] && [ "$G" -lt "$g" ] && g=$G
  elif [ "$v" = 0x8086 ]; then rdv v "$q/0000:00:00.0/max_link_width"; lx_wid "$v"; a=$W; rdv v "$q/0000:00:00.0/max_link_speed"; lx_gen "$v"; g=$G
    [ -n "$a$g" ] || case " $3 " in *" Z690 "*|*" H670 "*|*" Q670 "*|*" W680 "*|*" Z790 "*|*" H770 "*|*" Z890 "*|*" Q870 "*|*" W880 "*) a=8; g=4;; *" B660 "*|*" H610 "*|*" B760 "*|*" B860 "*|*" H810 "*) a=4; g=4;; *" Z170 "*|*" H170 "*|*" B150 "*|*" Z270 "*|*" H270 "*|*" B250 "*|*" Z370 "*|*" H370 "*|*" B360 "*|*" Z390 "*|*" B460 "*|*" H470 "*|*" Z490 "*|*" B560 "*) a=4; g=3;; esac
  fi
  [ -n "$a" ] && [ -n "$g" ] && awk -v w="$a" -v g="$g" 'BEGIN{printf "%.1f",w*(g==1?0.25:g==2?0.5:g==3?0.985:g==4?1.969:3.938)}'
}

collect_linux() {
  local vend prod bv bn bver ct kind model fw f v a b x y z n p i cores th ghz l3 rng slow name feats flags desk nodes ngb total mem desc one nofreq lname links pcif netf drvf raw swap ramf soc compat table hassmi carve
  LX_ARCH=${PROFILE_ARCH:-$(uname -m)}
  lx_virt
  # machine
  x="$R/sys/class/dmi/id"; rdv vend "$x/sys_vendor"; rdv prod "$x/product_name"; rdv v "$x/product_version"; rdv bv "$x/board_vendor"; rdv bn "$x/board_name"; rdv bver "$x/board_version"; rdv ct "$x/chassis_type"
  lx_real "$vend" || vend=$bv; lx_real "$prod" || prod=$bn; lx_real "$bver" || bver=""; case $vend in LENOVO) lx_real "$v" && prod="$v ($prod)";; esac
  case $ct in 3|4|5|6|7|13|15|16|24|35|36) kind=desktop;; 8|9|10|11|14|30|31|32) kind=laptop;; 17|23|25|28|29) kind=server;; *) kind=unknown;; esac
  [ "$kind" != laptop ] && for f in "$R"/sys/class/power_supply/BAT*; do [ -e "$f" ] && kind=laptop; done
  case "$prod" in *DGX?Spark*) kind=desktop; prod=$(printf '%s' "$prod" | tr '_' ' ');; esac   # its BIOS calls it a server
  [ -n "$LX_VM" ] && kind=unknown
  model="$vend $prod"; case $prod in "$vend"*) model=$prod;; esac; compat=""
  for f in "$R/proc/device-tree" "$R/sys/firmware/devicetree/base"; do [ -r "$f/compatible" ] && { compat=$(tr '\0' ' ' <"$f/compatible"); break; }; done
  if [ -z "$vend$prod" ]; then for f in "$R/proc/device-tree/model" "$R/sys/firmware/devicetree/base/model"; do [ -r "$f" ] && { model=$(tr -d '\0' <"$f"); kind=board; case $model in *MacBook*) kind=laptop;; Apple*) kind=desktop;; esac; break; }; done; fi
  model=$(printf '%s' "$model" | sed 's/^ *//;s/ *$//')
  rdv a "$x/bios_vendor"; rdv v "$x/bios_version"; rdv b "$x/bios_date"; fw=""; [ -n "$v" ] && fw="$a $v, $b"
  fact machine "$kind" "$model" "" "$(lx_real "$bn" && printf '%s' "$bv $bn${bver:+, version $bver}")" "$fw" ""
  # system
  v=$(sed -n 's/^PRETTY_NAME=//p' "$R/etc/os-release" 2>/dev/null | tr -d '"'); desk=${XDG_CURRENT_DESKTOP:-}
  case $desk in *KDE*) x=$(cat /usr/share/wayland-sessions/plasma*.desktop /usr/share/xsessions/plasma*.desktop 2>/dev/null | sed -n "s/^X-KDE-PluginInfo-Version=//p" | head -1); desk="KDE Plasma${x:+ $x}";; *GNOME*) x=$(v_of gnome-shell --version); desk="GNOME${x:+ $x}";; esac
  fact os "${v:-Linux}" "$(uname -r)" "$LX_ARCH" "$desk${desk:+${XDG_SESSION_TYPE:+, $XDG_SESSION_TYPE}}"
  # processors. ARM boards and virtual machines often report every core as a processor of its own
  nodes=0; for f in "$R"/sys/devices/system/node/node[0-9]*; do [ -e "$f" ] && nodes=$((nodes+1)); done
  rdv a "$R/sys/devices/system/node/node0/cpulist"; rdv b "$R/sys/devices/system/node/node1/cpulist"; [ -n "$a" ] && [ "$a" = "$b" ] && nodes=1   # made-up nodes (numa=fake, normal on a Raspberry Pi 5): each one lists all cores
  one=""; [ "$nodes" -le 1 ] && case $LX_ARCH in x86_64|i?86) [ -n "$LX_VM" ] && one=1;; *) one=1;; esac
  x="$R/sys/devices/system/cpu"; nofreq=""; rdv a "$x/cpu0/cpufreq/scaling_driver"; rdv b "$x/cpufreq/boost"; rdv v "$x/cpu0/cpufreq/scaling_available_frequencies"; rdv y "$x/cpu0/cpufreq/cpuinfo_max_freq"
  [ "$a" = acpi-cpufreq ] && [ "$b" = 1 ] && [ "${v%% *}" = "$y" ] && nofreq=1   # this driver hides the turbo speed
  raw=$(lx_cpus "$one" "$nofreq"); LX_NCPU=$(printf '%s\n' "$raw" | grep -c .); [ "$LX_NCPU" -gt 0 ] || LX_NCPU=1
  LX_NODES=""; ngb=""
  for f in "$R"/sys/devices/system/node/node[0-9]*; do [ -e "$f" ] || continue; n=${f##*/node}; rdv x "$f/cpulist"; x=${x%%[-,]*}; [ -n "$x" ] || continue; rdv p "$R/sys/devices/system/cpu/cpu$x/topology/physical_package_id"; [ -n "$one" ] && p=0; i=$(printf '%s\n' "$raw" | awk -F'|' -v p="$p" '$2==p{print $1}'); LX_NODES="$LX_NODES $n:${i:-1}"; v=$(awk '/MemTotal/{print $4/1048576}' "$f/meminfo" 2>/dev/null); ngb="$ngb${i:-1}:${v:-0} "; done
  ngb=$(printf '%s' "$ngb" | tr ' ' '\n' | awk -F: -v n="$LX_NCPU" 'NF==2{s[$1]+=$2} END{for(i=1;i<=n;i++) printf "%.1f ",s[i]}')
  name=$(sed -n 's/^model name[[:space:]]*: //p' "$R/proc/cpuinfo" 2>/dev/null | head -1 | lx_clean); desc=""
  if [ -z "$name" ]; then x=$(lx_arm); name=${x%%"$T"*}; case $x in *"$T"*) desc=${x#*"$T"};; esac
    [ -n "$name" ] || name=$(LC_ALL=C lscpu 2>/dev/null | sed -n 's/^ *Model name: *//p' | awk '$0!="-" && !s[$0]++' | paste -sd+ - | sed 's/+/ + /g' | lx_clean)
    x=$(LC_ALL=C lscpu 2>/dev/null | sed -n 's/^ *BIOS Model name: *//p' | head -1 | lx_clean); lx_real "$x" || x=""
    [ -n "$x" ] || for v in $compat; do case $v in brcm,bcm*|nvidia,tegra*|rockchip,rk*|amlogic,*|allwinner,*|qcom,*|apple,t*) x=$v;; esac; done
    case $x in brcm,*) x="Broadcom $(printf '%s' "${x#*,}" | tr a-z A-Z)";; nvidia,*) x="NVIDIA ${x#*,}";; rockchip,*) x="Rockchip $(printf '%s' "${x#*,}" | tr a-z A-Z)";; *,*) x="chip ${x#*,}";; esac
    [ -n "$x" ] && name="$x${name:+ ($name)}"; fi
  flags=" $(sed -nE '/^(flags|Features)[[:space:]]*: /{s/^[^:]*: //p;q;}' "$R/proc/cpuinfo" 2>/dev/null) "; feats=""
  for x in avx:avx avx2:avx2 fma:fma f16c:f16c avx512f:avx512f avx512_vnni:avx512_vnni avx512_bf16:avx512_bf16 avx_vnni:avx_vnni amx_int8:amx_int8 amx_bf16:amx_bf16 asimd:neon asimddp:dotprod i8mm:i8mm bf16:bf16 sve:sve sve2:sve2 sme:sme; do case "$flags" in *" ${x%%:*} "*) feats="$feats${feats:+ }${x#*:}";; esac; done
  rdv a "$R/sys/devices/cpu_core/cpus"; rdv b "$R/sys/devices/cpu_atom/cpus"; rdv v "$R/sys/devices/cpu_lowpower/cpus"
  [ -n "$a" ] && [ -n "$b" ] && desc="fast cores are CPUs $a, efficient cores are CPUs $b${v:+, low-power cores are CPUs $v}"
  printf '%s\n' "$raw" | while IFS='|' read -r i p cores th ghz l3 rng slow; do [ -n "$i" ] || { fact cpu 1 "${name:-unknown processor}" "" "" "" "" "$feats" ""; continue; }
    x=""; for f in $LX_NODES; do [ "${f##*:}" = "$i" ] && x="$x${x:+, }${f%%:*}"; done; v=""; [ "$nodes" -gt 1 ] && v="CPUs $rng, NUMA node $x"; x=${desc:-$slow}
    fact cpu "$i" "${name:-unknown processor}" "$cores" "$th" "$ghz" "$l3" "$feats" "$v${v:+${x:+; }}$x"; done
  # devices. lspci and nvidia-smi first: they wake up a sleeping laptop graphics chip, which gives no answers while it sleeps
  LX_LSPCI=$(lspci -D -mm 2>/dev/null); hassmi=""; command -v nvidia-smi >/dev/null 2>&1 && hassmi=1
  LX_SMI=$([ -n "$hassmi" ] && lx_t 10 nvidia-smi --query-gpu=pci.bus_id,name,memory.total,memory.used,driver_version --format=csv,noheader,nounits 2>/dev/null)
  LX_NOGPU=""; [ -n "$LX_BOX" ] && [ ! -e "$R/dev/nvidiactl" ] && LX_NOGPU=1
  LX_IGP=$(sed -nE '/^model name/{s/.* (w\/|with) (Radeon [0-9]+[A-Z]*).*/\2/p;q;}' "$R/proc/cpuinfo" 2>/dev/null)   # "w/ Radeon 8060S" in the processor name is more exact than the PCI list
  LX_RAW=$(lx_pci)
  # RAM. The system sees a little less than is built in, so round up to a usual size when that is close
  mem=$(awk '/^MemTotal/{printf "%.2f",$2/1048576; exit}' "$R/proc/meminfo" 2>/dev/null)
  carve=$(printf '%s\n' "$LX_RAW" | awk -F'\t' '$2=="gpu" && $5=="1002" && $17==1{s+=$18} END{printf "%.2f",s/1073741824}')   # taken by a built-in AMD graphics chip
  y=""; [ -n "$LX_VM" ] && [ -z "$LX_BOX" ] && { rdv v "$R/sys/devices/system/memory/block_size_bytes"; case $v in ""|*[!0-9a-f]*) ;; *) n=0; for f in "$R"/sys/devices/system/memory/memory[0-9]*/online; do rdv x "$f"; [ "$x" = 1 ] && n=$((n+1)); done; y=$(awk -v n="$n" -v b="$((0x$v))" 'BEGIN{printf "%.2f",n*b/1073741824}');; esac; }   # exact size of a virtual machine
  total=$(awk -v x="$mem" -v blk="$y" -v c="$carve" -v vm="$LX_VM" 'BEGIN{ if(x=="") exit; if(vm!=""){ if(blk>=x+0 && blk<=x*1.08+0.3){ printf "%g",blk; exit } s=(x<1?0.5:1); print int((x+s*0.99)/s)*s; exit } x+=c
    n=split("0.5 1 2 3 4 6 8 12 16 18 20 24 32 36 40 48 64 80 96 128 160 192 256 320 384 512 640 768 1024 1280 1536 2048 3072 4096 6144 8192",u," "); for(i=1;i<=n;i++) if(u[i]+0>=x){ if(x/u[i]>=0.92){ print u[i]; exit } break }
    s=1; if(x<1) s=0.5; if(x>12) s=4; if(x>60) s=8; if(x>250) s=32; print int((x+s*0.99)/s)*s }')
  table=""; [ -d "$R/sys/firmware/dmi/tables" ] && table=1
  ramf=$(lx_ram "$LX_NCPU" "$ngb" "$total" "$kind" "$model" "$table"); printf '%s\n' "$ramf" | grep -v "^upgrade"; x=$(printf '%s\n' "$ramf" | awk -F'\t' '$1=="ramtotal" && $2>0{print $2; exit}'); [ -n "$x" ] && total=$x
  # slots, graphics, sharing
  rdv v "$R/sys/module/nvidia/version"; links=0; lname="link between the processors"
  for f in "$R"/sys/bus/event_source/devices/uncore_qpi_[0-9]*; do [ -e "$f" ] && { links=$((links+1)); lname="QPI links between the processors"; }; done
  for f in "$R"/sys/bus/event_source/devices/uncore_upi_[0-9]*; do [ -e "$f" ] && { links=$((links+1)); lname="UPI links between the processors"; }; done
  case $name in *AMD*) lname="Infinity Fabric between the processors";; esac
  a="Vulkan (ROCm not installed)"; [ -d "$R/opt/rocm" ] && a="ROCm, Vulkan"
  pcif=$(lx_label "$LX_NCPU" "$v" "$lname" "$links" "$total" "$a" "$kind" "$mem" "$hassmi"); printf '%s\n' "$pcif" | grep -v '^x' | grep .
  lx_sata "$kind"
  netf=$(lx_net "$(printf '%s\n' "$pcif" | grep -c "^slot${T}Network")"); [ -n "$netf" ] && printf '%s\n' "$netf"
  x=$(printf '%s\n' "$pcif" | sed -n "s/^x${T}chipset${T}//p"); [ -n "$x" ] && fact share "chipset link" "$(lx_chiplink "$(printf '%s' "$x" | cut -f2)" "$(printf '%s' "$x" | cut -f3)" "$(printf '%s' "$x" | cut -f4)")" "$(printf '%s' "$x" | cut -f1)"
  # graphics chips that are not on PCIe (ARM boards)
  if ! printf '%s\n' "$pcif" | grep -q '^gpu'; then case $compat in
    *nvidia,tegra*) x=$(sed -nE '1s/^# R([0-9]+) .*REVISION: ([0-9.]+).*/\1.\2/p' "$R/etc/nv_tegra_release" 2>/dev/null); fact gpu 0 "NVIDIA Jetson GPU" "$total" "" 1 "" "" "" "" "${x:+CUDA, Jetson Linux $x}" "${mem%.*}" yes;;
    *) for f in "$R"/sys/class/drm/card[0-9]; do [ -e "$f/device" ] || continue; x=$(readlink "$f/device/driver"); x=${x##*/}; case $x in v3d) v="VideoCore (Raspberry Pi)";; panfrost|panthor|lima|mali*) v="Arm Mali";; msm*) v="Qualcomm Adreno";; asahi) v="Apple GPU (Asahi Linux)";; *) continue;; esac; fact gpu 0 "$v" "$total" "" 1 "" "" "" "" "Vulkan" "" yes; break; done;; esac; fi
  drvf=$(lx_disks "$pcif"); printf '%s\n' "$drvf" | grep -v "^x${T}updrive" | grep .
  [ -z "$LX_VM$LX_BOX" ] && ! printf '%s\n' "$pcif" | grep -q "^x${T}vm" && printf '%s\n' "$ramf" "$drvf" "$pcif" "$netf" | lx_upgrade "$kind"
  lx_sw
  # remarks
  printf '%s\n' "$pcif" | awk -F'\t' '$1=="x" && $2=="display"{print "note\ttip\tGPU " $3 " runs the screen, so some of its memory is always taken."} $1=="x" && $2=="used"{print "note\ttip\tRight now " $4 " GB of GPU " $3 " is in use, probably by a program or a loaded model."} $1=="x" && $2=="smibroken"{print "note\tbad\tnvidia-smi does not work right now. Usually the NVIDIA driver was updated and the computer has not been restarted since."}'
  [ "$kind" = laptop ] && printf '%s\n' "$pcif" | grep -q "^slot${T}PCIe [A-Z]" && fact note limit "In most laptops the graphics chip is soldered to the board, so it cannot be swapped for a faster one."
  [ -z "$LX_VM" ] && printf '%s\n' "$pcif" | grep -q "^x${T}vm" && LX_VM=unknown
  case $LX_VM in "") ;; wsl) fact note limit "This is Linux inside Windows (WSL): slots, drives and wiring of the real computer are hidden.";; unknown*) fact note limit "This is a virtual machine, so the real wiring is hidden.";; *) fact note limit "This is a virtual machine ($LX_VM), so the real wiring is hidden.";; esac
  if [ -n "$LX_BOX" ]; then fact note limit "This runs inside a container ($LX_BOX): some hardware can be hidden."
    rdv x "$R/sys/fs/cgroup/memory.max"; case $x in ""|max|*[!0-9]*) ;; *) fact note limit "This container may use at most $(awk -v x="$x" 'BEGIN{printf "%.1f",x/1073741824}') GB of the RAM.";; esac; fi
  swap=$(awk '/^SwapTotal/{printf "%.1f",$2/1048576}' "$R/proc/meminfo" 2>/dev/null); [ -n "$swap" ] && awk -v s="$swap" 'BEGIN{exit !(s<2)}' && fact note limit "Only $swap GB of swap: a program that needs more RAM than there is gets killed or freezes the computer, so keep some RAM free."
  if [ -n "$LX_VM" ]; then fact unknown "The real computer below this virtual machine: cards, slots, RAM sticks and drives" "Run this script on the real computer, or ask the user"; return 0; fi
  fact unknown "Which physical slot (top, middle, bottom) each card and drive sits in" "Look inside, or follow the monitor cable: the card it is plugged into is the one that runs the screen"
  fact unknown "Free slots and connectors that the BIOS does not report" "Look at the board or in its manual"
  fact unknown "Power supply, cooling and case" "Ask the user"
}
