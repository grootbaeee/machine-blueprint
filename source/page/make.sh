#!/bin/bash
# Test helper: make.sh FACTS REPORT OUT.html
python3 -I - "$1" "$2" "$3" "$(cd "$(dirname "$0")" && pwd)/page.html" <<'P'
import sys
f,r,o,t=sys.argv[1:]; rd=lambda x:open(x,encoding='utf-8').read().replace('</','<\\/')
s=open(t,encoding='utf-8').read(); a,b=s.split('@@FACTS@@'); b,c=b.split('@@REPORT@@'); open(o,'w',encoding='utf-8').write(a+rd(f)+b+rd(r)+c)
P
