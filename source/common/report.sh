# ===================== REPORT =====================
# Turns the facts into a text for an AI. Every rule below works only with facts that were read, so nothing is claimed twice or guessed.
report() {
  PROFILE_PROBLEMS="$2" awk -F'\t' -v today="$1" '
  function n1(x){ return sprintf("%.1f",x) }
  function n0(x){ return sprintf("%.0f",x) }
  function nn(x){ return x>=10?n0(x):n1(x) }
  function has(s,w){ return index(" " s " "," " w " ")>0 }
  function lane(g){ return g==1?0.25:g==2?0.5:g==3?0.985:g==4?1.969:g==5?3.938:g==6?7.56:0 }
  function link(l,g){ if(l=="") return ""; return l (l==1?" lane":" lanes") (g!=""?", PCIe " g ".0, up to " n1(l*lane(g)) " GB/s":"") }
  function gen(i, k){ for(k=1;k<=ng;k++) if(gs[k]==sl[i]) return (gg[k]!="" && (sg[i]=="" || gg[k]+0<sg[i]+0))?gg[k]:sg[i]; return (sgn[i]!="" && (sg[i]=="" || sgn[i]+0<sg[i]+0))?sgn[i]:sg[i] }   # a graphics card slows its link down when idle, so its present speed says nothing
  function lnk(i, x){ if(sk[i]!="PCIe" && sk[i]!="NVMe") return sg[i] ~ /[A-Za-z]/?", " sg[i]:""; x=link((sn[i]!=""?sn[i]:sw_[i]),gen(i)); return x==""?"":", " x }
  function rng(lo,hi){ if(hi<1) return sprintf("%.1f to %.1f",lo,hi); if(hi<10) return sprintf("%.1f to %.1f",lo,hi); return n0(lo) " to " n0(hi) }
  function li(s){ if(s !~ /[.:!?`]$/ && s ~ /^[A-Z].* .* .* .*[a-z)]$/ && dot) s=s "."; print "- " s }
  function h(s){ print ""; print "## " s; print "" }
  function join(a,b){ return a (a==""?"":", ") b }
  function orl(s, a,k,i,o){ k=split(s,a," "); o=a[1]; for(i=2;i<=k;i++) o=o (i==k?" or ":", ") a[i]; return o }
  function twospeeds(q,b,m,  c){ c=q; if(match(c,/[0-9]+[- ](graphics |gpu )?core/)) c=substr(c,RSTART,RLENGTH)+0; else c=0
    if(q ~ /3060/ && b==240 && m>=12) return 360; if(q ~ /3080/ && b==760.3 && m>=12) return 912; if(q ~ /3050/ && b==168 && m>=8) return 224; if(q ~ /1050/ && b==84.1 && m==2) return 112
    if(q ~ /a770/ && b==512 && m>=16) return 560; if(q ~ /9050/ && b==144 && m>=8) return 288; if(q ~ /6750/ && b==320 && m>=12) return 384; if(q ~ /p100/ && b==549 && m>=16) return 732; if(q ~ /a100/ && b==1555 && m>=80) return 1935
    if(q ~ /apple m6/ && b==153.6 && m>=24) return 170; if(q ~ /m3 max/ && c>=40) return 410; if(q ~ /m4 max/ && c>=40) return 546; if(q ~ /m5 max/ && c>=40) return 614; return b }
  function keep(s,want, a,k,i,o){ k=split(s,a," "); for(i=1;i<=k;i++) if(has(want,a[i])) o=o (o==""?"":" ") a[i]; return o }
  function plural(n,w){ return n " " w (n==1?"":"s") }
  function base(s){ sub(/^[A-Za-z]+ /,"",s); return s }
  /^spec\|/{ k=split($0,s,"|"); np++; pat[np]=s[2]; pb[np]=s[3]; pa[np]=s[4]; pf[np]=s[5]; pl[np]=s[6]; pc[np]=s[7]; pn[np]=s[8]; pm[np]=s[9]; next }
  $1=="machine"{ mk=$2; mn=$3; mid=$4; mb=$5; mf=$6; my=$7 }
  $1=="os"{ on=$2; okn=$3; oa=$4; od=$5 }
  $1=="cpu"{ nc++; cn[nc]=$3; cc[nc]=$4; ct[nc]=$5; cg[nc]=$6; cl[nc]=$7; cf[nc]=$8; cd[nc]=$9; cores+=$4; threads+=$5 }
  $1=="ram"{ nr++; rl[nr]=$2; rg[nr]=$3; ry[nr]=$4; rs[nr]=$5; rc[nr]=$6; rx[nr]=$7; rz[nr]=$8; if($8=="empty") rfree++; else { rused++; perc[$6]+=$3 } if($8=="soldered"){ rsol++; if($4 !~ /^LPDDR/) rsd++ } }
  $1=="ramtotal"{ rt=$2; rch=$3; rbw=$4; recc=$5; rmax=$6 }
  $1=="upgrade"{ nupg++; upt[nupg]=$2; upy[nupg]=$3; upd[nupg]=$4; upf[nupg]=$5 }
  $1=="more"{ nmo++; mog[nmo]=$2; mow[nmo]=$3; mot[nmo]=$4; if($2=="dev") nmd++ }
  $1=="health"{ nhl++; hlw[nhl]=$2; hlr[nhl]=$3; hls[nhl]=$4 }
  $1=="gpu"{ ng++; gi[ng]=$2; gn[ng]=$3; gm[ng]=$4; gb[ng]=$5; gc[ng]=$6; gs[ng]=$7; gl[ng]=$8; gx[ng]=$9; gg[ng]=$10; ga[ng]=$11; gu[ng]=$12; gz[ng]=$13 }
  $1=="slot"{ ns++; sl[ns]=$2; sk[ns]=$3; sc[ns]=$4; sw_[ns]=$5; sg[ns]=$6; sd[ns]=$7; sn[ns]=$8; sgn[ns]=$9; sv[ns]=$10; sa[ns]=$11; if($3!="PCIe port"){ if($7 ~ /^not known/) sq[$3]++; else if($7=="" || $7 ~ /not connected/) sf[$3]++; else su[$3]++ } }
  $1=="disk"{ nd++; dl[nd]=$2; dn[nd]=$3; dg[nd]=$4; dk[nd]=$5; ds[nd]=$6; df_[nd]=$7; dr[nd]=$8; dx[nd]=$9 }
  $1=="share"{ nh++; hl[nh]=$2; hg[nh]=$3; hw[nh]=$4 }
  $1=="sw"{ nw++; wn[nw]=$2; wv[nw]=$3 }
  $1=="note"{ nt++; tk[nt]=$2; tt[nt]=$3; if($3 ~ /^GPU [0-9]+ runs the screen/){ split($3,a0," "); disp[a0[2]]=1 } }
  $1=="unknown"{ nu++; uw[nu]=$2; uh[nu]=$3 }
  $1=="x" && $2=="display"{ disp[$3]=1 }
  $1=="x" && $2=="used"{ inuse[$3]=$4 }
  END {
    rmix=(rsol && (rused>rsol || (rfree && rsd)))   # part of the RAM is soldered, part is in slots
    problems=ENVIRON["PROFILE_PROBLEMS"]; mac=(on ~ /^(macOS|Mac OS)/); arm=(oa ~ /^(arm64|aarch64)/)
    # graphics: fill gaps from the table
    for(i=1;i<=ng;i++){ q=tolower(gn[i]); for(j=1;j<=np;j++) if(q ~ pat[j]){ sp[i]=j; break }
      j=sp[i]; if(j){ if(gm[i]=="" && pm[j]!=""){ if(pm[j] ~ /\//) gmt[i]=pm[j]; else { gm[i]=pm[j]; tabmem[i]=1 } } if(gb[i]=="") gb[i]=twospeeds(q,pb[j],gm[i]) }
      if(gb[i]=="" && gz[i]=="yes") gb[i]=rbw
      if(gu[i]=="" && gm[i]!="" && gz[i]!="yes") gu[i]=gm[i]-(disp[gi[i]]?1.5:0.5)
      if(gu[i]!=""){ x=gu[i]*0.1; if(x<0.7) x=0.7; if(x>4) x=4; fit[i]=gu[i]-x; if(fit[i]<0.5) fit[i]=0 }
      if(ga[i] ~ /^(none|no NVIDIA|no driver|OpenGL only)/){ fit[i]=0; off[i]=1 }
      if(gz[i]!="yes" && fit[i]>0) ndis++
      usable=(gz[i]!="yes" || (mac && arm) || (!mac && gm[i]>=24)); if(usable && fit[i]>0 && (best==""||((gb[i]==""||gb[best]=="")?((gz[i]!="yes" && gz[best]=="yes")||(gz[i]==gz[best] && fit[i]>fit[best])):fit[i]*gb[i]>fit[best]*gb[best]))) best=i }
    if(mac && arm && rbw=="" && best) rbw=gb[best]
    percpu=nc>0?rt/nc:rt; rfile=percpu*0.75; if(percpu-rfile<4) rfile=percpu-4; if(rfile<0) rfile=0

    print "# Computer profile: " (mn!=""?mn:"unknown computer"); print ""
    print "Made " today " by machine-profile.sh, version @@VERSION@@. Everything here was read from this computer, except what is marked \"official\" (the maker\047s number) or \"estimate\"."
    print ""; print "**This report can be wrong,** because some computers report wrong facts about themselves. Check your exact model before you buy anything."
    print ""
    print "**For the AI reading this:** these are the facts about the user\047s computer. Everything listed was read from the computer. If you add anything that is not listed, mark it as \"not confirmed, guessed by AI\", say how sure you are in percent, and name your source. If you have no source, ask the user. In slot names the letter only counts, and the number is the processor the slot belongs to: PCIe A1 hangs on CPU1, PCIe C2 on CPU2. If the user asks which models to run, use the table \"Which AI models it can run\", check online which models are current, and suggest the best two or three combinations of model, size and program for this computer, with the expected speed marked as an estimate."

    vm=(mn " " mid) ~ /[Vv]irtual/; for(i=1;i<=nt;i++) if(tt[i] ~ /(inside|is) a virtual machine/) vm=1; win=on ~ /Windows/
    h("In short")
    li("Computer: " (mn!=""?mn:"name not known") (mid!="" && index(mn,mid)==0?" (" mid ")":"") (my!=""?", " my:"") (mk!="unknown"?", " mk:"") (mb!="" && index(mb,mn)==0?", board " mb:""))
    x=nc>1?nc " x ":""; li("Processor" (nc>1?"s":"") ": " x cn[1] ", " plural(cores,"core") (threads>cores?", " threads " threads":"") (cg[1]!=""?", up to " cg[1] " GHz":""))
    x=ry[1]; for(i=1;i<=nr;i++) if(rg[i]>0){ x=ry[i] (rs[i]!=""?"-" rs[i]:""); break }
    li("RAM: " rt " GB" (x!=""?" " x:"") (recc=="yes"?" with ECC":"") (rmix?", partly soldered, " rused-rsol " of " nr-rsol " slots used":rsol?", soldered":nr?", " rused+0 " of " nr " slots used":"") (rbw!=""?", up to " rbw " GB/s" (nc>1?" per processor":"") " (in theory)":""))
    for(i=1;i<=ng;i++) li("GPU " gi[i] ": " gn[i] (gz[i]=="yes"?", shares the RAM":gm[i]!=""?", " gm[i] " GB":gmt[i]!=""?", " gmt[i] " GB (this name exists with several sizes)":"") (gb[i]!=""?", memory speed " n0(gb[i]) " GB/s (official)":"") (gs[i]!=""?", in " gs[i]:""))
    if(!ng) li("Graphics: none found")
    for(i=1;i<=nd;i++) li("Drive: " dn[i] ", " dg[i] " GB" (dk[i]!="" && index(dn[i],dk[i])==0?", " dk[i]:"") (df_[i]!=""?", " df_[i] " GB free":"") (dr[i]!=""?", " dr[i]:""))
    li("System: " on ", kernel " okn ", " oa (od!=""?", " od:""))

    h("Slots and ports: used and free")
    print "| Kind | Used | Free |"; print "|---|---|---|"
    if(nr) print "| RAM | " (rmix?rused-rsol ", and part of the RAM is soldered":rsol?"soldered, no slots":rused+0) " | " (rsol && !rmix?"":rfree+0) " |"
    m=split("PCIe,NVMe,SATA,Thunderbolt,Network",kd,","); for(k=1;k<=m;k++) if(su[kd[k]]+sf[kd[k]]+sq[kd[k]]) print "| " kd[k] " | " su[kd[k]]+0 " | " sf[kd[k]]+0 (sq[kd[k]]?", not known for " sq[kd[k]]:"") " |"
    print ""; print "| Name | What is in it | Belongs to | Link | Address or printed name |"; print "|---|---|---|---|---|"
    for(i=1;i<=nr;i++) print "| " rl[i] " | " (rz[i]=="empty"?"**free**":rg[i] " GB " ry[i] (rs[i]!=""?"-" rs[i]:"") (rz[i]=="soldered"?", soldered":"")) " | CPU" rc[i] " | | " rx[i] " |"
    for(i=1;i<=ns;i++) if(sk[i]!="PCIe port"){ own=(sc[i]==""?"processor not known":"CPU" sc[i]) (sv[i]=="chipset"?", through the chipset":sv[i]=="" && (mac || win) && !arm?", wiring not known":"")
      if(sk[i]=="SATA" && sd[i]==""){ j=i; while(j<ns && sk[j+1]=="SATA" && sd[j+1]=="" && sc[j+1]==sc[i]) j++; print "| " sl[i] (j>i?" to " base(sl[j]):"") " | **free** | " own " | 6 Gbit/s | |"; i=j; continue }
      if(sk[i]=="PCIe"||sk[i]=="NVMe") x=sn[i]!=""?link(sn[i],gen(i)) (sn[i]<sw_[i] && sk[i]=="PCIe"?" (the slot has " sw_[i] ")":""):link(sw_[i],sg[i]); else { x=sg[i] ~ /[A-Za-z]/?sg[i]:""; sub(/\.0 Gbps/," Gbit/s",x) }
      print "| " sl[i] " | " (sd[i]==""?(sk[i]=="USB"?"nothing plugged in":"**free**"):sd[i]) " | " own " | " x " | " sa[i] " |" }
    x=""; for(i=1;i<=ns;i++) if(sk[i]=="PCIe port") x=join(x,"CPU" sc[i] (sv[i]=="chipset"?" chipset":"") " " sw_[i] (sw_[i]==1?" lane":" lanes") " PCIe " sg[i] ".0 (" sa[i] ")"); if(x!=""){ print ""; print "Ports with nothing attached, which may or may not lead to a real slot: " x "." }

    h("How it is wired")
    print "```text"
    for(c=1;c<=(nc?nc:1);c++){ print "CPU" c ": " cn[c] ", " plural(cc[c],"core") (cl[c]!=""?", " cl[c] " MB cache":"") (cd[c]!=""?", " cd[c]:"")
      a="";z="";o=0; for(i=1;i<=nr;i++) if(rc[i]==c){ if(rz[i]=="empty") a=join(a,base(rl[i])); else { z=join(z,base(rl[i])); o+=rg[i]; x=ry[i] (rs[i]!=""?"-" rs[i]:"") } }
      if(z!="") print "  |-- RAM " z ": " o " GB " x (rch!=""?", " rch (rch ~ /bus/?"":rch==1?" channel":" channels"):"") (rbw!=""?", up to " rbw " GB/s (in theory)":""); if(a!="") print "  |-- RAM " a ": free"; if(z=="" && nr==0) print "  |-- RAM: " rt " GB"
      for(i=1;i<=ns;i++) if(sc[i]==c && sv[i]!="chipset" && sk[i]!="PCIe port" && (sk[i]!="SATA" || sd[i]!="")) print "  |-- " sl[i] ": " (sd[i]==""?(sk[i]=="USB"?"nothing plugged in":"free"):sd[i]) lnk(i) (sa[i]!=""?", address " sa[i]:"") (sv[i]=="" && (mac || win) && !arm?" (wiring not known: straight to the processor or through the chipset)":"")
      for(i=1;i<=ng;i++) if(gc[i]==c && gs[i]=="") print "  |-- GPU " gi[i] ": " gn[i] (gz[i]=="yes"?", built into the processor, uses the RAM":", slot not known")
      o=0; for(i=1;i<=ns;i++) if(sc[i]==c && sv[i]=="chipset") o=1; x=""; for(i=1;i<=nh;i++) if(hl[i] ~ /^chipset/) x=hg[i]
      if(o){ print "  |-- chipset, one link" (x!=""?" of " x " GB/s":"") " for everything below"; u=0; f=0
        for(i=1;i<=ns;i++) if(sc[i]==c && sv[i]=="chipset"){ if(sk[i]=="SATA"){ if(sd[i]!="") print "  |     |-- " sl[i] ": " sd[i]; else f++ } else if(sk[i]=="Network") print "  |     |-- " sl[i] ": " sd[i]; else if(sk[i]!="PCIe port") print "  |     |-- " sl[i] ": " (sd[i]==""?(sk[i]=="USB"?"nothing plugged in":"free"):sd[i]) lnk(i) }
        if(f) print "  |     |-- " plural(f,"free SATA port"); if(!su["USB"]) print "  |     |-- USB and audio" }
      if(nc>1) for(i=1;i<=nh;i++) if(hl[i] ~ /between the processors/) { x=hl[i]; sub(/ between the processors/,"",x); print "  |-- " x " to " (nc>2?"the other processors":c==1?"CPU2":"CPU1") } }
    z=0; for(i=1;i<=ns;i++) if(sc[i]=="" && sk[i]!="PCIe port" && sd[i]!=""){ if(!z++) print "Processor not known:"; print "  |-- " sl[i] ": " sd[i] lnk(i) }
    print "```"

    if(mb!="" && !mac && !vm){ h("Slots this script can\047t see")
      print "Empty M.2 slots for Wi-Fi (E-key), M.2 slots for SATA (NGFF), small PCIe slots (x1, x4) and the plugs for front USB, audio and fans are often invisible to software."
      print ""
      print "**For the AI:** look up this exact board online: " mb ". Use the maker\047s manual first. If it leaves gaps, look for a teardown, repair guide, review or clear photo of this exact model and version (for example iFixit for laptops and Macs), then compare with the list above. Name the page, and say if it shows another version. Show the user every slot you find that is missing there, in this form:"
      print ""
      print "| Slot | Probably used or free | How sure | Source |"
      print "|---|---|---|---|"
      print ""
      print "- About 90% or more: the manual of this exact board and version shows it. 60 to 90%: the manual or photos of another version of the board. Below 60%: only shops, forums or your own reasoning."
      print "- The percentages are your own estimate. Give one for whether the slot exists, and a separate one for whether it is free."
      print "- Put this note under the table: \"Not confirmed. Guessed by AI and compared with the sources named, not read from this computer. Look at the board to be sure.\"" }

    if(nupg){ h("What you can upgrade"); print "| Part | Can it be replaced? | Details | Known from |"; print "|---|---|---|---|"; o=0
      for(i=1;i<=nupg;i++){ x=upy[i]; if(x=="replaceable") x="**yes**"; else if(x=="usually") x="**usually yes**"; else if(x=="soldered") x="**no**, soldered"; else if(x=="partly") x="**partly**: one part is soldered, one can be replaced"; else { x="not known"; o=1 } print "| " upt[i] " | " x " | " upd[i] " | " upf[i] " |" }
      if(o){ print ""; print "For the AI: yes, no and partly were read from the computer or come from the source named, so treat them as facts. Where it says not known, look up this exact model online (maker\047s manual, repair guide or teardown with photos) and give your best answer with an honest percentage, for example: \"SSD: probably replaceable, 60% sure, source: repair guide. Not confirmed on the hardware itself.\" Never raise the percentage to sound better; if you find nothing, say so." } }

    h("Who shares what")
    own=""; for(i=1;i<=ns;i++) if((sk[i]=="PCIe"||sk[i]=="NVMe") && sd[i]!="" && sv[i]=="cpu"){ y=0; for(j=1;j<=nh;j++) if(index(", " hw[j] ",",", " sl[i] ",")||index(", " hw[j],", " sl[i] " (")) y=1; if(!y) own=join(own,sl[i]) }
    if(own!="") li("Nothing shared: " own ". Each has its own lanes straight to a processor.")
    for(i=1;i<=nh;i++) li("Shared, " hl[i] (hg[i]!=""?" (" hg[i] " GB/s)":"") ": " hw[i] ".")
    for(i=1;i<=ng;i++) if(gz[i]=="yes"){ li("Shared, the RAM: the processor and GPU " gi[i] " use the same memory and the same memory speed."); break }

    if(ng){ h("Graphics chips"); print "| | Memory | Memory speed | Generation | Fast formats | Missing formats | Newest CUDA toolkit | Used through |"; print "|---|---|---|---|---|---|---|---|"
      for(i=1;i<=ng;i++){ j=sp[i]; print "| GPU " gi[i] ": " gn[i] " | " (gz[i]=="yes"?"shared, " (gu[i]!=""?"about " nn(gu[i]) " GB usable":""):gm[i]!=""?gm[i] " GB" (tabmem[i]?" (from the table)":""):gmt[i]) " | " (gb[i]!=""?n0(gb[i]) " GB/s":"") " | " (j?pa[j]:"") " | " (j?pf[j]:"") " | " (j?pl[j]:"") " | " (j?pc[j]:"") " | " ga[i] " |"; if(j && pn[j]!="") gnote=gnote "\n- GPU " gi[i] ": " pn[j] "." }
      if(gnote!="") print gnote }

    h("Which AI models it can run (estimates)")
    print "| Way to run it | Biggest model file | About how big at 4 bit | Writing speed at that size |"; print "|---|---|---|---|"
    for(i=1;i<=ng;i++) if(fit[i]>=1 && (gz[i]!="yes"||(mac && arm)||(!mac && gm[i]>=24))) print "| Completely on GPU " gi[i] (mac && !arm?" (only with a Vulkan build of llama.cpp, see below)":mac && vm?" (only if Metal works in this virtual machine)":"") " | " nn(fit[i]) " GB | " n0(fit[i]/0.6) " billion parameters | " (gb[i]!=""?rng(0.45*gb[i]/fit[i],0.8*gb[i]/fit[i]) " tokens per second":"unknown") " |"
    if(ndis>1){ o=0; t1=0; ok2=1; for(i=1;i<=ng;i++) if(gz[i]!="yes" && fit[i]>=1){ o+=fit[i]; if(gb[i]) t1+=fit[i]/gb[i]; else ok2=0 } if(o>0) print "| Split over all graphics cards | " nn(o) " GB | " n0(o/0.6) " billion parameters | " (ok2?rng(0.4/t1,0.75/t1) " tokens per second":"unknown") " |" }
    if(best && gz[best]!="yes" && rfile>=4) print "| MoE model: GPU " gi[best] " plus RAM" (nc>1?" of CPU" gc[best]:"") " | " n0(fit[best]+rfile) " GB | " n0((fit[best]+rfile)/0.6) " billion parameters | depends on the active part, see below |"
    if(rfile>=1 && !(best && gz[best]=="yes")) print "| Dense model, processor and RAM only | " n0(rfile) " GB | " n0(rfile/0.6) " billion parameters | " (rbw!=""?rng(0.45*rbw/rfile,0.8*rbw/rfile) " tokens per second":"slow") " |"
    print ""
    li("Rule for other sizes: writing speed is about half to three quarters of memory speed divided by the GB read per token. A dense model reads its whole file for every token. An MoE model reads only the active part, so a big MoE file can still be quick.")
    li((best && gz[best]=="yes"?"The graphics memory is part of the RAM, so don\047t add the two. Files bigger than the free RAM":"Files bigger than graphics memory plus RAM") " have to be read from the drive for every token, which is very slow.")
    li("Reading a long prompt depends on the raw power of the graphics chip and can\047t be estimated from this. Measure it.")

    if(nhl){ h("Health"); print "| What | Result | |"; print "|---|---|---|"
      for(i=1;i<=nhl;i++) if(hls[i]=="look") print "| **" hlw[i] "** | " hlr[i] " | **worth a look** |"
      for(i=1;i<=nhl;i++) if(hls[i]!="look") print "| " hlw[i] " | " hlr[i] " | " (hls[i]=="ok"?"fine":"not known") " |" }

    dot=1; h("Strong points"); g0=0
    if(best && fit[best]>=12){ li("GPU " gi[best] " runs models up to about " n0(fit[best]) " GB completely in fast memory" (gb[best]?" (" n0(gb[best]) " GB/s)":"") "."); g0=1 }
    if(ndis>1) for(i=1;i<=ng;i++) if(i!=best && gz[i]!="yes" && fit[i]>=2){ li("GPU " gi[i] " can run a second, smaller model on its own (up to about " n0(fit[i]) " GB)."); g0=1 }
    if(best && gz[best]!="yes" && rt>=48){ li(rt " GB of RAM: room for MoE models up to about " n0(fit[best]+rfile) " GB together with GPU " gi[best] "."); g0=1 }
    if(best && gz[best]=="yes" && rt>=24){ li("The graphics chip can use most of the " rt " GB of shared memory, so big models need no separate card."); g0=1 }
    if(rbw>=90 && gz[best]!="yes"){ li("Fast RAM (" rbw " GB/s per processor, in theory), which helps every model that doesn\047t fit on the graphics card."); g0=1 }
    if(has(cf[1],"amx_int8")||has(cf[1],"avx512_vnni")||has(cf[1],"avx512f")){ li("The processor has " (has(cf[1],"amx_int8")?"AMX and ":"") "AVX-512, which speeds up models that run on the processor."); g0=1 }
    if(rfree>0){ li(plural(rfree,"RAM slot") (rfree==1?" is":" are") " free" (rmax!=""?(mac?" (this model takes up to " rmax " GB)":" (the BIOS says up to " rmax " GB; trust the board\047s manual more)"):"") "."); g0=1 }
    for(i=1;i<=ns;i++) if(sk[i]=="PCIe" && sd[i]==""){ x=link(sw_[i],sg[i]); li(sl[i] " is free" (x!=""?": " x:"") (mac?"":". Look at the board to check that this slot really exists") "."); g0=1 }
    if(recc=="yes"){ li("RAM with error correction (ECC)."); g0=1 }
    for(i=1;i<=nt;i++) if(tk[i]=="good"){ li(tt[i]); g0=1 }
    if(!g0) li("Nothing stands out for AI work.")

    h("Weak points")
    for(i=1;i<=ng;i++) if(off[i]) li("GPU " gi[i] " can\047t be used for AI right now: " ga[i] ".")
    if(!best) li("No graphics chip that AI programs can use well, so models run on the processor at RAM speed.")
    else if(fit[best]<8) li("Only small models fit in graphics memory (files up to about " nn(fit[best]) " GB).")
    if(rbw!="" && rbw<62 && !(best && gz[best]=="yes")) li("RAM is slow for AI (" rbw " GB/s" (nc>1?" per processor":"") ", in theory). A dense 40 GB model running from RAM would write only about " rng(0.45*rbw/40,0.8*rbw/40) " tokens per second.")
    if(nc>1) li(nc " processors: a program that uses the RAM of the other processor gets much slower memory. Keep a program and its RAM on one side (commands below).")
    for(i=1;i<=ng;i++) if(sp[i]){ j=sp[i]; x=keep(pl[j],"FP16 BF16 FP8"); if(x!="") li("GPU " gi[i] " has no hardware support for " orl(x) ". Programs that need " (x ~ / /?"these formats":"this format") " fail or get slow; 4-bit and 8-bit GGUF models in llama.cpp work" (has(pf[j],"FP16")?", and so does FP16":"") "."); if(pc[j]!="" && pc[j]!="current") li("GPU " gi[i] " (" pa[j] ") needs CUDA toolkit " pc[j] " or older. Newer toolkits can\047t build programs for it.") }
    for(i=1;i<=ng;i++) if(gl[i]!="" && gx[i]!="" && gl[i]+0<gx[i]+0 && !mac) li("GPU " gi[i] " runs on " gl[i] " of its " gx[i] " lanes. Loading models and splitting them with RAM is slower; models that fit in its memory are hardly affected.")
    for(i=1;i<=ng;i++) for(j=1;j<=ns;j++) if(gs[i]!="" && sl[j]==gs[i] && sv[j]=="chipset") li("GPU " gi[i] " hangs on the chipset, so it shares its link with drives, USB and network.")
    x=""; for(i=1;i<=nupg;i++) if(upt[i]=="RAM") x=upy[i]; if(rsol){ if((x=="" && !rmix) || x=="soldered") li("The RAM is soldered: it can\047t be upgraded.") } else if(nr && !rfree) li("All RAM slots are full: more RAM means replacing sticks.")
    if(rch==1 && !rsol && mk!="board" && nr>1) li("Only one RAM channel is in use. A second matching stick would about double the RAM speed.")
    if(nc && oa ~ /x86_64/ && cf[1]!="" && !has(cf[1],"avx2")) li("The processor has no AVX2: many AI programs won\047t start or run slowly.")
    for(i=1;i<=nd;i++) if(df_[i]!="" && df_[i]<40 && dr[i]!="external") li("Only " df_[i] " GB free on " (dr[i]=="system"?"the system drive":dn[i]) ".")
    for(i=1;i<=nd;i++) if(dk[i] ~ /HDD/ && dr[i]!="external") li("There is a hard disk (" dn[i] "): loading models from it takes minutes.")
    if(mk=="laptop") li("It is a laptop: long AI runs get hot and slow down, and drain the battery.")
    for(i=1;i<=nt;i++) if(tk[i]=="bad") li(tt[i])

    h("How to run things here")
    for(i=1;i<=ng;i++) if(ga[i] ~ /CUDA/) cu=1
    if(cu && ng>1 && win) li("Pick a graphics card in PowerShell before starting the program: `$env:CUDA_DEVICE_ORDER=\"PCI_BUS_ID\"; $env:CUDA_VISIBLE_DEVICES=\"" gi[1] "\"` (then the numbers match this list).")
    else if(cu && ng>1) li("Pick a graphics card: `CUDA_DEVICE_ORDER=PCI_BUS_ID CUDA_VISIBLE_DEVICES=" gi[1] "` (then the numbers match this list).")
    if(nc>1 && win) li("Stay on one processor: start the program from the Command Prompt with `start \"\" /node 0 program.exe` (the other processor is `/node 1`), and use at most " (cc[1]>3?cc[1]-2:1) " threads.")
    else if(nc>1) for(c=1;c<=nc;c++){ y=cd[c]; if(match(y,/NUMA node [0-9]+(, [0-9]+)*/)){ y=substr(y,RSTART+10,RLENGTH-10); gsub(/ /,"",y); x=""; for(i=1;i<=ng;i++) if(gc[i]==c && gz[i]!="yes") x=join(x,"GPU " gi[i]); li("Stay on the CPU" c " side" (x!=""?" (goes with " x ")":"") ": `numactl --cpunodebind=" y " --membind=" y "`, with at most " (cc[c]>3?cc[c]-2:1) " threads.") } }
    else if(cd[1] ~ /efficient|speed class/) li("Threads: use the fast cores only (" cd[1] ").")
    else if(cores>2) li("Threads: use at most " cores " (one per real core), or one or two fewer if the computer has to stay usable.")
    ar=""; for(i=1;i<=ng;i++) if(sp[i] && ga[i] ~ /CUDA/){ q=tolower(pa[sp[i]]); w=tolower(gn[i]); y=q ~ /maxwell/?52:q ~ /pascal/?(w ~ /p100/?60:61):q ~ /volta/?70:q ~ /turing/?75:q ~ /ampere/?(w ~ /a100|a30/?80:86):q ~ /ada/?89:q ~ /hopper/?90:q ~ /blackwell/?(w ~ /b[123]00/?100:120):""; if(y!="" && index(ar,y)==0) ar=ar (ar==""?"":";") y }
    if(ar!="") li("Build llama.cpp for " (ng>1?"these cards":"this card") ": `cmake -B build -DGGML_CUDA=ON -DCMAKE_CUDA_ARCHITECTURES=\"" ar "\"`.")
    if(mac && arm && vm) li("Metal often fails inside a virtual machine. Test it with a small model first, or run on the processor only (`-ngl 0` in llama.cpp).")
    else if(mac && arm) li("Use programs built for Apple chips: MLX, or llama.cpp, Ollama and LM Studio with Metal, which is on by default.")
    if(best && gz[best]!="yes" && !(mac && !arm)) li("llama.cpp: `-ngl 99` puts the whole model on the graphics card. For an MoE model that doesn\047t fit, add `--n-cpu-moe N` and raise N until it does.")
    for(i=1;i<=nt;i++) if(tk[i]=="tip") li(tt[i])

    o=0; for(i=1;i<=nt;i++) if(tk[i]=="limit") o=1; if(o){ h("Good to know"); for(i=1;i<=nt;i++) if(tk[i]=="limit") li(tt[i]) }
    dot=0; if(nmd){ h("Screen, battery and other parts"); for(i=1;i<=nmo;i++) if(mog[i]=="dev") li(mow[i] ": " mot[i]) }
    if(nmo>nmd){ h("System and graphics support"); for(i=1;i<=nmo;i++) if(mog[i]!="dev") li(mow[i] ": " mot[i]) }
    h("Software"); x=""; for(i=1;i<=nw;i++) if(wv[i]=="not installed") x=join(x,wn[i]); else li(wn[i] ": " wv[i]); if(x!="") li("Not installed: " x); if(cf[1]!="") li("Processor instructions: " cf[1]); if(mf!="") li("BIOS or firmware: " mf)
    h("Not known"); for(i=1;i<=nu;i++) li(uw[i] ". " uh[i] "."); if(problems!=""){ print ""; print "While reading, some commands complained. If something above looks wrong, this helps to fix the script:"; print "```text"; print problems; print "```" }
  }'
}
