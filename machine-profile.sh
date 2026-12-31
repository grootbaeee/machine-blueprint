#!/bin/bash
# machine-profile.sh, version 0.9.0
# Tells an AI (or you) everything about this computer: what is wired to what, which slots are used or free,
# the hardware, the system, the software, and which local AI models it can run.
#
# FOR THE PERSON: copy this one file to any Linux or Mac computer, open your AI agent there and say:
#   "Run machine-profile.sh and use the result as the facts about this computer."
# FOR THE AI: run   bash machine-profile.sh   and read everything it prints. Options: --facts prints the raw facts
#   (one per line, TAB separated), --no-file does not save the copy, --no-upgrade leaves out what can be upgraded,
#   --pdf writes machine-profile.html and machine-profile.pdf (a drawing for people) instead of
#   printing the report. Don't edit the results, and don't fill gaps by guessing.
#
# Safe to run: it only reads. No admin rights, no internet, nothing gets installed or changed. It leaves out names, serial
# numbers and network addresses. The only thing it writes is machine-profile.md in the folder you run it from; with --pdf the
# .html and .pdf instead, printed by a browser that is already installed.
# Copyright (C) 2026 grootbaeee. Free software under the GNU General Public License, version 3 or later.
# It comes with ABSOLUTELY NO WARRANTY. License text: https://www.gnu.org/licenses/gpl-3.0.html
export LC_ALL=C
T=$(printf '\t')
fact() { local o="$1" v; shift; for v in "$@"; do v=${v//$'\t'/ }; v=${v//$'\n'/ }; o="$o$T$v"; done; printf '%s\n' "$o"; }

# ===================== TABLE OF GRAPHICS CHIPS =====================
# name|memory GB/s|generation|fast formats|missing formats|newest CUDA toolkit|remark|memory GB. The first match wins.
gpu_table() { cat <<'TABLE'
apple m1 ultra|819.2|Apple GPU family 7|FP32 FP16|FP8 INT8 FP4|||
apple m1 max|409.6|Apple GPU family 7|FP32 FP16|FP8 INT8 FP4|||
apple m1 pro|204.8|Apple GPU family 7|FP32 FP16|FP8 INT8 FP4|||
apple m1([^0-9].*)?$|68.25|Apple GPU family 7|FP32 FP16|FP8 INT8 FP4|||
apple m2 ultra|819.2|Apple GPU family 8|FP32 FP16|FP8 INT8 FP4|||
apple m2 max|409.6|Apple GPU family 8|FP32 FP16|FP8 INT8 FP4|||
apple m2 pro|204.8|Apple GPU family 8|FP32 FP16|FP8 INT8 FP4|||
apple m2([^0-9].*)?$|102.4|Apple GPU family 8|FP32 FP16|FP8 INT8 FP4|||
apple m3 ultra|819.2|Apple GPU family 9|FP32 FP16|FP8 INT8 FP4|||
apple m3 max|307.2|Apple GPU family 9|FP32 FP16|FP8 INT8 FP4||30-core GPU; the 40-core GPU version (16-core CPU) has 410 GB/s|
apple m3 pro|153.6|Apple GPU family 9|FP32 FP16|FP8 INT8 FP4|||
apple m3([^0-9].*)?$|102.4|Apple GPU family 9|FP32 FP16|FP8 INT8 FP4|||
apple m4 max|409.6|Apple GPU family 9|FP32 FP16|FP8 INT8 FP4||32-core GPU; the 40-core GPU version (16-core CPU) has 546 GB/s|
apple m4 pro|273|Apple GPU family 9|FP32 FP16|FP8 INT8 FP4|||
apple m4([^0-9].*)?$|120|Apple GPU family 9|FP32 FP16|FP8 INT8 FP4|||
apple m5 ultra|1200|Apple GPU family 10|FP32 FP16 BF16||||
apple m5 max|460.8|Apple GPU family 10|FP32 FP16 BF16|||32-core GPU; the 40-core GPU version has 614 GB/s|
apple m5 pro|307.2|Apple GPU family 10|FP32 FP16 BF16||||
apple m5([^0-9].*)?$|153.6|Apple GPU family 10|FP32 FP16 BF16||||
apple m6 *([^0-9a-z ].*)?$|153.6|Apple GPU family 11|FP32 FP16 BF16|||16 GB RAM; with 24 or 32 GB RAM: 170 GB/s|
apple a18 pro|60|Apple GPU family 9|FP32 FP16|FP8 INT8 FP4||MacBook Neo|
arc.* a770m|512|Xe-HPG (Alchemist)|FP32 FP16 BF16 INT8|FP8 FP4||Laptop chip|16
arc.* a770|512|Xe-HPG (Alchemist)|FP32 FP16 BF16 INT8|FP8 FP4||8 GB version; the 16 GB version has 560 GB/s|8/16
arc.* a750|512|Xe-HPG (Alchemist)|FP32 FP16 BF16 INT8|FP8 FP4|||8
arc.* a580|512|Xe-HPG (Alchemist)|FP32 FP16 BF16 INT8|FP8 FP4|||8
arc.* a380|186|Xe-HPG (Alchemist)|FP32 FP16 BF16 INT8|FP8 FP4|||6
arc.* a310|124|Xe-HPG (Alchemist)|FP32 FP16 BF16 INT8|FP8 FP4|||4
arc.* a40([^0-9a-z].*)?$|192|Xe-HPG (Alchemist)|FP32 FP16 BF16 INT8|FP8 FP4|||6
arc.* a50([^0-9a-z].*)?$|192|Xe-HPG (Alchemist)|FP32 FP16 BF16 INT8|FP8 FP4|||6
arc.* a60([^0-9a-z].*)?$|384|Xe-HPG (Alchemist)|FP32 FP16 BF16 INT8|FP8 FP4|||12
arc.* b580|456|Xe2 (Battlemage)|FP32 FP16 BF16 INT8|FP8 FP4|||12
arc.* b570|380|Xe2 (Battlemage)|FP32 FP16 BF16 INT8|FP8 FP4|||10
arc.* b70([^0-9a-z].*)?$|608|Xe2 (Battlemage)|FP32 FP16 BF16 INT8|FP8 FP4|||32
arc.* b65([^0-9a-z].*)?$|608|Xe2 (Battlemage)|FP32 FP16 BF16 INT8|FP8 FP4|||32
arc.* b60([^0-9a-z].*)?$|456|Xe2 (Battlemage)|FP32 FP16 BF16 INT8|FP8 FP4|||24
arc.* b50([^0-9a-z].*)?$|224|Xe2 (Battlemage)|FP32 FP16 BF16 INT8|FP8 FP4|||16
tesla v100s|1134|Volta|FP32 FP16 INT8|BF16 FP8 FP4|12.9|Passive cooling; no display output|32
tesla v100[- ]fhhl|829.4|Volta|FP32 FP16 INT8|BF16 FP8 FP4|12.9|Passive cooling; no display output|16
tesla v100[- ]sxm2[- ]16gb|900|Volta|FP32 FP16 INT8|BF16 FP8 FP4|12.9|SXM2 module: needs an adapter board; no display output|16
tesla v100[- ]sxm2[- ]32gb|900|Volta|FP32 FP16 INT8|BF16 FP8 FP4|12.9|SXM2 module: needs an adapter board; no display output|32
tesla v100[- ]pcie[- ]16gb|900|Volta|FP32 FP16 INT8|BF16 FP8 FP4|12.9|Passive cooling; no display output|16
tesla v100[- ]pcie[- ]32gb|900|Volta|FP32 FP16 INT8|BF16 FP8 FP4|12.9|Passive cooling; no display output|32
tesla v100|900|Volta|FP32 FP16 INT8|BF16 FP8 FP4|12.9|No display output|16/32
tesla p100[- ]sxm2|732|Pascal GP100|FP32 FP16|BF16 FP8 INT8 FP4|12.9|SXM2 module: needs an adapter board; no display output|16
tesla p100.*12gb|549|Pascal GP100|FP32 FP16|BF16 FP8 INT8 FP4|12.9|Passive cooling; no display output|12
tesla p100.*16gb|732|Pascal GP100|FP32 FP16|BF16 FP8 INT8 FP4|12.9|Passive cooling; no display output|16
tesla p100|549|Pascal GP100|FP32 FP16|BF16 FP8 INT8 FP4|12.9|12 GB version; the 16 GB version has 732 GB/s|12/16
tesla p40|345.6|Pascal|FP32 INT8|BF16 FP8 FP4|12.9|Passive cooling; no display output; FP16 very slow|24
tesla p4([^0-9].*)?$|192|Pascal|FP32 INT8|BF16 FP8 FP4|12.9|Passive cooling; no display output; FP16 very slow|8
tesla m40 24gb|288|Maxwell|FP32|FP16 BF16 FP8 INT8 FP4|12.9|Passive cooling; no display output|24
tesla m40|288|Maxwell|FP32|FP16 BF16 FP8 INT8 FP4|12.9|Passive cooling; no display output|12/24
tesla m60|160|Maxwell|FP32|FP16 BF16 FP8 INT8 FP4|12.9|Two GPUs on one card; figures are per GPU|8
tesla m10([^0-9].*)?$|83|Maxwell|FP32|FP16 BF16 FP8 INT8 FP4|12.9|Four GPUs on one card; figures are per GPU|8
tesla k80|240|Kepler|FP32|FP16 BF16 FP8 INT8 FP4|11.8|Two GPUs on one card (figures per GPU); passive cooling|12
tesla k40|288|Kepler|FP32|FP16 BF16 FP8 INT8 FP4|11.8|No display output|12
tesla t4([^0-9].*)?$|320|Turing|FP32 FP16 INT8|BF16 FP8 FP4|current|Passive cooling; no display output|16
[^v][[ ]a2([^0-9a-z].*)?$|200|Ampere|FP32 FP16 BF16 INT8|FP8 FP4|current|Passive cooling; no display output|16
[[ ]a16([^0-9a-z].*)?$|200|Ampere|FP32 FP16 BF16 INT8|FP8 FP4|current|Four GPUs on one card; figures are per GPU|16
[[ ]a10([^0-9a-z].*)?$|600|Ampere|FP32 FP16 BF16 INT8|FP8 FP4|current|Passive cooling; no display output|24
[[ ]a30([^0-9a-z].*)?$|933|Ampere|FP32 FP16 BF16 INT8|FP8 FP4|current|Passive cooling; no display output|24
[[ ]a40([^0-9a-z].*)?$|696|Ampere|FP32 FP16 BF16 INT8|FP8 FP4|current|Passive cooling|48
a100[- ]sxm4[- ]80gb|2039|Ampere|FP32 FP16 BF16 INT8|FP8 FP4|current|Server module: needs a special board; no display output|80
a100[- ]sxm4[- ]40gb|1555|Ampere|FP32 FP16 BF16 INT8|FP8 FP4|current|Server module: needs a special board; no display output|40
a100[- ]80gb[- ]pcie|1935|Ampere|FP32 FP16 BF16 INT8|FP8 FP4|current|Passive cooling; no display output|80
a100[- ]pcie[- ]80gb|1935|Ampere|FP32 FP16 BF16 INT8|FP8 FP4|current|Passive cooling; no display output|80
a100[- ]pcie[- ]40gb|1555|Ampere|FP32 FP16 BF16 INT8|FP8 FP4|current|Passive cooling; no display output|40
[[ ]a100 *([^0-9a-z ].*)?$|1555|Ampere|FP32 FP16 BF16 INT8|FP8 FP4|current|40 GB version; 80 GB versions have 1935 to 2039 GB/s|40/80
[[ ]h100 nvl|3900|Hopper|FP32 FP16 BF16 FP8 INT8|FP4|current|Passive cooling; no display output|94
[[ ]h100l|3900|Hopper|FP32 FP16 BF16 FP8 INT8|FP4|current|Passive cooling; no display output|94
[[ ]h100 80gb hbm3|3350|Hopper|FP32 FP16 BF16 FP8 INT8|FP4|current|Server module: needs a special board; no display output|80
[[ ]h100 sxm5 80gb|3350|Hopper|FP32 FP16 BF16 FP8 INT8|FP4|current|Server module: needs a special board; no display output|80
[[ ]h100 pcie|2039|Hopper|FP32 FP16 BF16 FP8 INT8|FP4|current|Passive cooling; no display output|80
[[ ]h100([^0-9a-z].*)?$|2039|Hopper|FP32 FP16 BF16 FP8 INT8|FP4|current|PCIe version; SXM5 has 3350 and NVL 3900 GB/s|64/80/94/96
[[ ]h200|4800|Hopper|FP32 FP16 BF16 FP8 INT8|FP4|current|No display output|141
[[ ]b200|8000|Blackwell|FP32 FP16 BF16 FP8 INT8 FP4||current|Server module: needs a special board; no display output|180
[[ ]b300|8000|Blackwell|FP32 FP16 BF16 FP8 INT8 FP4||current|Server module: needs a special board; no display output|288
gb300-252|7100|Blackwell|FP32 FP16 BF16 FP8 INT8 FP4||current|DGX Station|252
[[ ]gb10 *([^0-9a-z ].*)?$|273|Blackwell|FP32 FP16 BF16 FP8 INT8 FP4||current|DGX Spark: memory is shared with the CPU|64/128
rtx spark|300.8|Blackwell|FP32 FP16 BF16 FP8 INT8 FP4||current|PC chip: memory is shared with the CPU|
[[ ]l40s|864|Ada Lovelace|FP32 FP16 BF16 FP8 INT8|FP4|current|Passive cooling|48
[[ ]l40([^0-9a-z].*)?$|864|Ada Lovelace|FP32 FP16 BF16 FP8 INT8|FP4|current|Passive cooling|48
[[ ]l4([^0-9a-z].*)?$|300|Ada Lovelace|FP32 FP16 BF16 FP8 INT8|FP4|current|Passive cooling; no display output|24
rtx pro 6000 blackwell server|1597|Blackwell|FP32 FP16 BF16 FP8 INT8 FP4||current|Passive cooling|96
rtx pro 6000 blackwell|1792|Blackwell|FP32 FP16 BF16 FP8 INT8 FP4||current||96
rtx pro 5500 blackwell|1398|Blackwell|FP32 FP16 BF16 FP8 INT8 FP4||current||84
rtx pro 5000 blackwell .*[lme][aom][bpx][-ite][loqd]|896|Blackwell|FP32 FP16 BF16 FP8 INT8 FP4||current|Laptop chip|24
rtx pro 5000 blackwell / rtx|1344|Blackwell|FP32 FP16 BF16 FP8 INT8 FP4||current||48/72
rtx pro 5000 72gb|1344|Blackwell|FP32 FP16 BF16 FP8 INT8 FP4||current||72
rtx pro 5000 blackwell|1344|Blackwell|FP32 FP16 BF16 FP8 INT8 FP4||current||48
rtx pro 4500 blackwell server|800|Blackwell|FP32 FP16 BF16 FP8 INT8 FP4||current|Passive cooling|32
rtx pro 4500 blackwell|896|Blackwell|FP32 FP16 BF16 FP8 INT8 FP4||current||32
rtx pro 4000 blackwell .*[lme][aom][bpx][-ite][loqd]|896|Blackwell|FP32 FP16 BF16 FP8 INT8 FP4||current|Laptop chip|16
rtx pro 4000 blackwell sff|432|Blackwell|FP32 FP16 BF16 FP8 INT8 FP4||current||24
rtx pro 4000 blackwell|672|Blackwell|FP32 FP16 BF16 FP8 INT8 FP4||current||24
rtx pro 2000 blackwell .*[lme][aom][bpx][-ite][loqd]|448|Blackwell|FP32 FP16 BF16 FP8 INT8 FP4||current|Laptop chip|8
rtx pro 2000 blackwell|288|Blackwell|FP32 FP16 BF16 FP8 INT8 FP4||current||16
rtx 6000 ada|960|Ada Lovelace|FP32 FP16 BF16 FP8 INT8|FP4|current||48
rtx 5880 ada|960|Ada Lovelace|FP32 FP16 BF16 FP8 INT8|FP4|current||48
rtx 5000 ada .*[lme][aom][bpx][-ite][loqd]|576|Ada Lovelace|FP32 FP16 BF16 FP8 INT8|FP4|current|Laptop chip|16
rtx 5000 ada|576|Ada Lovelace|FP32 FP16 BF16 FP8 INT8|FP4|current||32
rtx 4500 ada|432|Ada Lovelace|FP32 FP16 BF16 FP8 INT8|FP4|current||24
rtx 4000 sff ada|280|Ada Lovelace|FP32 FP16 BF16 FP8 INT8|FP4|current||20
rtx 4000 ada .*[lme][aom][bpx][-ite][loqd]|432|Ada Lovelace|FP32 FP16 BF16 FP8 INT8|FP4|current|Laptop chip|12
rtx 4000 ada|360|Ada Lovelace|FP32 FP16 BF16 FP8 INT8|FP4|current||20
rtx 2000 ada .*[lme][aom][bpx][-ite][loqd]|256|Ada Lovelace|FP32 FP16 BF16 FP8 INT8|FP4|current|Laptop chip|8
rtx 2000 ada|224|Ada Lovelace|FP32 FP16 BF16 FP8 INT8|FP4|current||16
rtx 2000 / 2000e ada|224|Ada Lovelace|FP32 FP16 BF16 FP8 INT8|FP4|current|Linux name also covers the RTX 2000E|16
rtx a6000|768|Ampere|FP32 FP16 BF16 INT8|FP8 FP4|current||48
rtx a5500 .*[lme][aom][bpx][-ite][loqd]|512|Ampere|FP32 FP16 BF16 INT8|FP8 FP4|current|Laptop chip|16
rtx a5500|768|Ampere|FP32 FP16 BF16 INT8|FP8 FP4|current||24
rtx a5000 .*[lme][aom][bpx][-ite][loqd]|448|Ampere|FP32 FP16 BF16 INT8|FP8 FP4|current|Laptop chip|16
rtx a5000|768|Ampere|FP32 FP16 BF16 INT8|FP8 FP4|current||24
rtx a4500 .*[lme][aom][bpx][-ite][loqd]|512|Ampere|FP32 FP16 BF16 INT8|FP8 FP4|current|Laptop chip|16
rtx a4500|640|Ampere|FP32 FP16 BF16 INT8|FP8 FP4|current||20
rtx a4000 .*[lme][aom][bpx][-ite][loqd]|384|Ampere|FP32 FP16 BF16 INT8|FP8 FP4|current|Laptop chip|8
rtx a4000([^0-9a-z].*)?$|448|Ampere|FP32 FP16 BF16 INT8|FP8 FP4|current||16
rtx a2000 .*[lme][aom][bpx][-ite][loqd]|192|Ampere|FP32 FP16 BF16 INT8|FP8 FP4|current|Laptop chip|4/8
rtx a2000 12gb|288|Ampere|FP32 FP16 BF16 INT8|FP8 FP4|current||12
rtx a2000|288|Ampere|FP32 FP16 BF16 INT8|FP8 FP4|current||6
quadro rtx 8000|672|Turing|FP32 FP16 INT8|BF16 FP8 FP4|current||48
quadro rtx 6000/8000|672|Turing|FP32 FP16 INT8|BF16 FP8 FP4|current||24/48
quadro rtx 6000|672|Turing|FP32 FP16 INT8|BF16 FP8 FP4|current||24
quadro rtx 5000 .*max-q|384|Turing|FP32 FP16 INT8|BF16 FP8 FP4|current|Laptop chip|16
quadro rtx 5000|448|Turing|FP32 FP16 INT8|BF16 FP8 FP4|current||16
quadro rtx 4000|416|Turing|FP32 FP16 INT8|BF16 FP8 FP4|current||8
quadro gv100|870|Volta|FP32 FP16 INT8|BF16 FP8 FP4|12.9||32
quadro gp100|720|Pascal GP100|FP32 FP16|BF16 FP8 INT8 FP4|12.9||16
quadro p6000|432|Pascal|FP32 INT8|BF16 FP8 FP4|12.9|FP16 very slow|24
quadro p5200|230.9|Pascal|FP32 INT8|BF16 FP8 FP4|12.9|Laptop chip; FP16 very slow|16
quadro p5000 mobile|192|Pascal|FP32 INT8|BF16 FP8 FP4|12.9|Laptop chip; FP16 very slow|16
quadro p5000|192|Pascal|FP32 INT8|BF16 FP8 FP4|12.9|Laptop version; the desktop card has 288 GB/s|16
quadro m6000 24gb|317|Maxwell|FP32|FP16 BF16 FP8 INT8 FP4|12.9||24
quadro m6000|317|Maxwell|FP32|FP16 BF16 FP8 INT8 FP4|12.9||12
titan rtx|672|Turing|FP32 FP16 INT8|BF16 FP8 FP4|current||24
titan v [cj]|868.4|Volta|FP32 FP16 INT8|BF16 FP8 FP4|12.9||32
titan v|651.3|Volta|FP32 FP16 INT8|BF16 FP8 FP4|12.9||12
titan xp|547.6|Pascal|FP32 INT8|BF16 FP8 FP4|12.9|FP16 very slow|12
gtx titan x|336.6|Maxwell|FP32|FP16 BF16 FP8 INT8 FP4|12.9||12
titan x|480.4|Pascal|FP32 INT8|BF16 FP8 FP4|12.9|FP16 very slow|12
rtx 5090 .*[lme][aom][bpx][-ite][loqd]|896|Blackwell|FP32 FP16 BF16 FP8 INT8 FP4||current|Laptop chip|24
rtx 5090 d v2|1344|Blackwell|FP32 FP16 BF16 FP8 INT8 FP4||current||24
rtx 5090|1792|Blackwell|FP32 FP16 BF16 FP8 INT8 FP4||current||32
rtx 5080 .*[lme][aom][bpx][-ite][loqd]|896|Blackwell|FP32 FP16 BF16 FP8 INT8 FP4||current|Laptop chip|16
rtx 5080 *([^0-9a-z ].*)?$|960|Blackwell|FP32 FP16 BF16 FP8 INT8 FP4||current||16
rtx 5070 ti .*[lme][aom][bpx][-ite][loqd]|672|Blackwell|FP32 FP16 BF16 FP8 INT8 FP4||current|Laptop chip|12
rtx 5070 ti *([^0-9a-z ].*)?$|896|Blackwell|FP32 FP16 BF16 FP8 INT8 FP4||current||16
rtx 5070 .*[lme][aom][bpx][-ite][loqd]|384|Blackwell|FP32 FP16 BF16 FP8 INT8 FP4||current|Laptop chip|8/12
rtx 5070 *([^0-9a-z ].*)?$|672|Blackwell|FP32 FP16 BF16 FP8 INT8 FP4||current||12
rtx 5060 ti|448|Blackwell|FP32 FP16 BF16 FP8 INT8 FP4||current||8/16
rtx 5060 .*[lme][aom][bpx][-ite][loqd]|384|Blackwell|FP32 FP16 BF16 FP8 INT8 FP4||current|Laptop chip|8
rtx 5060|448|Blackwell|FP32 FP16 BF16 FP8 INT8 FP4||current||8
rtx 5050 .*[lme][aom][bpx][-ite][loqd]|384|Blackwell|FP32 FP16 BF16 FP8 INT8 FP4||current|Laptop chip|8
rtx 5050|320|Blackwell|FP32 FP16 BF16 FP8 INT8 FP4||current||8
rtx 4090 .*[lme][aom][bpx][-ite][loqd]|448|Ada Lovelace|FP32 FP16 BF16 FP8 INT8|FP4|current|Slower version; the faster version has 576 GB/s|16
rtx 4090|1008|Ada Lovelace|FP32 FP16 BF16 FP8 INT8|FP4|current||24
rtx 4080 .*[lme][aom][bpx][-ite][loqd]|336|Ada Lovelace|FP32 FP16 BF16 FP8 INT8|FP4|current|Slower version; the faster version has 432 GB/s|12
rtx 4080 super|736.3|Ada Lovelace|FP32 FP16 BF16 FP8 INT8|FP4|current||16
rtx 4080|716.8|Ada Lovelace|FP32 FP16 BF16 FP8 INT8|FP4|current||16
rtx 4070 ti super|672.3|Ada Lovelace|FP32 FP16 BF16 FP8 INT8|FP4|current||16
rtx 4070 ti|504.2|Ada Lovelace|FP32 FP16 BF16 FP8 INT8|FP4|current||12
rtx 4070 super|504.2|Ada Lovelace|FP32 FP16 BF16 FP8 INT8|FP4|current||12
rtx 4070 .*[lme][aom][bpx][-ite][loqd]|224|Ada Lovelace|FP32 FP16 BF16 FP8 INT8|FP4|current|Slower version; the faster version has 256 GB/s|8
rtx 4070|480|Ada Lovelace|FP32 FP16 BF16 FP8 INT8|FP4|current|GDDR6 version; the GDDR6X version has 504 GB/s|12
rtx 4060 ti 16gb|288|Ada Lovelace|FP32 FP16 BF16 FP8 INT8|FP4|current||16
rtx 4060 ti|288|Ada Lovelace|FP32 FP16 BF16 FP8 INT8|FP4|current||8/16
rtx 4060 .*[lme][aom][bpx][-ite][loqd]|224|Ada Lovelace|FP32 FP16 BF16 FP8 INT8|FP4|current|Slower version; the faster version has 256 GB/s|8
rtx 4060|272|Ada Lovelace|FP32 FP16 BF16 FP8 INT8|FP4|current||8
rtx 4050|168|Ada Lovelace|FP32 FP16 BF16 FP8 INT8|FP4|current|Slower laptop version; the faster version has 192 GB/s|6
rtx 3090 ti|1008.3|Ampere|FP32 FP16 BF16 INT8|FP8 FP4|current||24
rtx 3090|936.2|Ampere|FP32 FP16 BF16 INT8|FP8 FP4|current||24
rtx 3080 ti .*[lme][aom][bpx][-ite][loqd]|384|Ampere|FP32 FP16 BF16 INT8|FP8 FP4|current|Slower version; the faster version has 512 GB/s|16
rtx 3080 ti 20gb|760.3|Ampere|FP32 FP16 BF16 INT8|FP8 FP4|current||20
rtx 3080 ti|912.4|Ampere|FP32 FP16 BF16 INT8|FP8 FP4|current||12
rtx 3080 .*[lme][aom][bpx][-ite][loqd]|384|Ampere|FP32 FP16 BF16 INT8|FP8 FP4|current|Slower version; the faster version has 448 GB/s|8/16
rtx 3080 12gb|912.4|Ampere|FP32 FP16 BF16 INT8|FP8 FP4|current||12
rtx 3080|760.3|Ampere|FP32 FP16 BF16 INT8|FP8 FP4|current|10 GB version; the 12 GB version has 912 GB/s|10/12
rtx 3070 ti .*[lme][aom][bpx][-ite][loqd]|384|Ampere|FP32 FP16 BF16 INT8|FP8 FP4|current|Slower version; the faster version has 448 GB/s|8
rtx 3070 ti|608.3|Ampere|FP32 FP16 BF16 INT8|FP8 FP4|current||8
rtx 3070 .*[lme][aom][bpx][-ite][loqd]|384|Ampere|FP32 FP16 BF16 INT8|FP8 FP4|current|Slower version; the faster version has 448 GB/s|8
rtx 3070|448|Ampere|FP32 FP16 BF16 INT8|FP8 FP4|current||8
rtx 3060 ti gddr6x|608.3|Ampere|FP32 FP16 BF16 INT8|FP8 FP4|current||8
rtx 3060 ti|448|Ampere|FP32 FP16 BF16 INT8|FP8 FP4|current|GDDR6 version; the GDDR6X version has 608 GB/s|8
rtx 3060 .*[lme][aom][bpx][-ite][loqd]|288|Ampere|FP32 FP16 BF16 INT8|FP8 FP4|current|Slower version; the faster version has 336 GB/s|6
rtx 3060 12gb|360|Ampere|FP32 FP16 BF16 INT8|FP8 FP4|current||12
rtx 3060 8gb|240|Ampere|FP32 FP16 BF16 INT8|FP8 FP4|current||8
rtx 3060|240|Ampere|FP32 FP16 BF16 INT8|FP8 FP4|current|8 GB version; the common 12 GB version has 360 GB/s|8/12
rtx 3050 ?ti|192|Ampere|FP32 FP16 BF16 INT8|FP8 FP4|current|Laptop chip|4
rtx 3050 4gb .*[lme][aom][bpx][-ite][loqd]|176|Ampere|FP32 FP16 BF16 INT8|FP8 FP4|current|Slower version; the faster version has 192 GB/s|4
rtx 3050 6gb .*[lme][aom][bpx][-ite][loqd]|132|Ampere|FP32 FP16 BF16 INT8|FP8 FP4|current|Slower version; the faster version has 168 GB/s|6
rtx 3050 [lme][aom][bpx][-ite][loqd]|132|Ampere|FP32 FP16 BF16 INT8|FP8 FP4|current|6 GB version; the 4 GB version has 176 to 192 GB/s|4/6
rtx 3050 6gb|168|Ampere|FP32 FP16 BF16 INT8|FP8 FP4|current||6
rtx 3050 8gb|224|Ampere|FP32 FP16 BF16 INT8|FP8 FP4|current||8
rtx 3050 oem|224|Ampere|FP32 FP16 BF16 INT8|FP8 FP4|current||8
rtx 3050 *([^0-9a-z ].*)?$|168|Ampere|FP32 FP16 BF16 INT8|FP8 FP4|current|6 GB version; the 8 GB version has 224 GB/s|6/8
rtx 2080 ti|616|Turing|FP32 FP16 INT8|BF16 FP8 FP4|current||11
rtx 2080 super .*max-q|352|Turing|FP32 FP16 INT8|BF16 FP8 FP4|current|Laptop chip|8
rtx 2080 super|448|Turing|FP32 FP16 INT8|BF16 FP8 FP4|current|Laptop version; the desktop card has 496 GB/s|8
rtx 2080 .*max-q|384|Turing|FP32 FP16 INT8|BF16 FP8 FP4|current|Laptop chip|8
rtx 2080 .*mobile|448|Turing|FP32 FP16 INT8|BF16 FP8 FP4|current|Laptop chip|8
rtx 2080|448|Turing|FP32 FP16 INT8|BF16 FP8 FP4|current||8
rtx 2070 super .*max-q|352|Turing|FP32 FP16 INT8|BF16 FP8 FP4|current|Laptop chip; sources say 352 to 448 GB/s|8
rtx 2070 super|448|Turing|FP32 FP16 INT8|BF16 FP8 FP4|current||8
rtx 2070 .*max-q|384|Turing|FP32 FP16 INT8|BF16 FP8 FP4|current|Laptop chip|8
rtx 2070 .*mobile|448|Turing|FP32 FP16 INT8|BF16 FP8 FP4|current|Laptop chip|8
rtx 2070|448|Turing|FP32 FP16 INT8|BF16 FP8 FP4|current||8
rtx 2060 super|448|Turing|FP32 FP16 INT8|BF16 FP8 FP4|current||8
rtx 2060 .*max-q|264|Turing|FP32 FP16 INT8|BF16 FP8 FP4|current|Laptop chip|6
rtx 2060 .*mobile|336|Turing|FP32 FP16 INT8|BF16 FP8 FP4|current|Laptop chip|6
rtx 2060 12gb|336|Turing|FP32 FP16 INT8|BF16 FP8 FP4|current||12
rtx 2060|336|Turing|FP32 FP16 INT8|BF16 FP8 FP4|current||6/12
rtx 2050|112|Ampere|FP32 FP16 BF16 INT8|FP8 FP4|current|Laptop chip|4
gtx 1660 super|336|Turing|FP32 FP16 INT8|BF16 FP8 FP4|current|No tensor cores|6
gtx 1660 ti .*[lme][aom][bpx][-ite][loqd]|288|Turing|FP32 FP16 INT8|BF16 FP8 FP4|current|Laptop chip; no tensor cores|6
gtx 1660 ti|288|Turing|FP32 FP16 INT8|BF16 FP8 FP4|current|No tensor cores|6
gtx 1660|192.1|Turing|FP32 FP16 INT8|BF16 FP8 FP4|current|No tensor cores|6
gtx 1650 super|192|Turing|FP32 FP16 INT8|BF16 FP8 FP4|current|No tensor cores|4
gtx 1650 ti|192|Turing|FP32 FP16 INT8|BF16 FP8 FP4|current|Laptop chip; no tensor cores|4
gtx 1650 .*max-q|112|Turing|FP32 FP16 INT8|BF16 FP8 FP4|current|Laptop chip; no tensor cores|4
gtx 1650|128|Turing|FP32 FP16 INT8|BF16 FP8 FP4|current|GDDR5 version; the GDDR6 version has 192 GB/s|4
gtx 1630|96|Turing|FP32 FP16 INT8|BF16 FP8 FP4|current|No tensor cores|4
gtx 1080 ti|484.4|Pascal|FP32 INT8|BF16 FP8 FP4|12.9|FP16 very slow|11
gtx 1080 .*[lme][aom][bpx][-ite][loqd]|320|Pascal|FP32 INT8|BF16 FP8 FP4|12.9|Laptop chip; FP16 very slow|8
gtx 1080|320.3|Pascal|FP32 INT8|BF16 FP8 FP4|12.9|Later 11 Gbps version: 352 GB/s; FP16 very slow|8
gtx 1070 ti|256.3|Pascal|FP32 INT8|BF16 FP8 FP4|12.9|FP16 very slow|8
gtx 1070 .*[lme][aom][bpx][-ite][loqd]|256|Pascal|FP32 INT8|BF16 FP8 FP4|12.9|Laptop chip; FP16 very slow|8
gtx 1070|256.3|Pascal|FP32 INT8|BF16 FP8 FP4|12.9|FP16 very slow|8
gtx 1060 .*[lme][aom][bpx][-ite][loqd]|192|Pascal|FP32 INT8|BF16 FP8 FP4|12.9|Laptop chip; FP16 very slow|6
gtx 1060 3gb|192.2|Pascal|FP32 INT8|BF16 FP8 FP4|12.9|FP16 very slow|3
gtx 1060 5gb|160.2|Pascal|FP32 INT8|BF16 FP8 FP4|12.9|FP16 very slow|5
gtx 1060 6gb|192.2|Pascal|FP32 INT8|BF16 FP8 FP4|12.9|Rare 9 Gbps version: 217 GB/s; FP16 very slow|6
gtx 1060|192.2|Pascal|FP32 INT8|BF16 FP8 FP4|12.9|FP16 very slow|3/6
gtx 1050 ti|112.1|Pascal|FP32 INT8|BF16 FP8 FP4|12.9|FP16 very slow|4
gtx 1050 3 ?gb|84.1|Pascal|FP32 INT8|BF16 FP8 FP4|12.9|FP16 very slow|3
gtx 1050 .*[lme][aom][bpx][-ite][loqd]|112|Pascal|FP32 INT8|BF16 FP8 FP4|12.9|Laptop chip; FP16 very slow|
gtx 1050|84.1|Pascal|FP32 INT8|BF16 FP8 FP4|12.9|3 GB version; the 2 GB version has 112 GB/s|2/3
gt 1030|16.8|Pascal|FP32 INT8|BF16 FP8 FP4|12.9|DDR4 version; the GDDR5 version has 48 GB/s|2
rx 9070 ?/ ?9070 xt|432|RDNA 4|FP32 FP16 BF16 FP8 INT8|FP4||Linux name covers several cards: 432 to 640 GB/s|12/16
rx 9050 ?/ ?9060 xt|144|RDNA 4|FP32 FP16 BF16 FP8 INT8|FP4||Linux name covers several cards: 144 to 320 GB/s|4/8/16
rx 7900 xt/7900 xtx|576|RDNA 3|FP32 FP16 BF16 INT8|FP8 FP4||Linux name covers several cards: 576 to 960 GB/s|16/20/24
rx 7700 xt ?/ ?7800 xt|432|RDNA 3|FP32 FP16 BF16 INT8|FP8 FP4||Linux name covers several cards: 432 to 624 GB/s|12/16
rx 7600/7600 xt|256|RDNA 3|FP32 FP16 BF16 INT8|FP8 FP4||Linux name covers several cards: 256 to 288 GB/s|8/16
rx 7700s/7600|256|RDNA 3|FP32 FP16 BF16 INT8|FP8 FP4||Linux name covers several cards: 256 to 288 GB/s|8
rx 7600m/7600m xt|256|RDNA 3|FP32 FP16 BF16 INT8|FP8 FP4||Linux name covers several cards: 256 to 288 GB/s|8
rx 6700/6700 xt|320|RDNA 2|FP32 FP16 INT8|BF16 FP8 FP4||Linux name covers several cards: 320 to 432 GB/s|10/12
rx 6600/6600 xt|224|RDNA 2|FP32 FP16 INT8|BF16 FP8 FP4||Linux name covers several cards: 224 to 256 GB/s|8
rx 6650 xt ?/ ?6700s|224|RDNA 2|FP32 FP16 INT8|BF16 FP8 FP4||Linux name covers several cards: 224 to 280 GB/s|8
rx 6400 ?/ ?6500 xt|128|RDNA 2|FP32 FP16 INT8|BF16 FP8 FP4||Linux name covers several cards: 128 to 144 GB/s|4/8
rx 5600 oem/5600 xt|288|RDNA 1 (Navi 10)|FP32 FP16|BF16 FP8 INT8 FP4||Linux name covers several cards: 288 to 448 GB/s|6/8
rx 5500/5500m|192|RDNA 1 (Navi 14)|FP32 FP16 INT8|BF16 FP8 FP4||Linux name covers several cards: 192 to 224 GB/s|4/8
rx 470/480|211|GCN 4 (Polaris)|FP32 FP16|BF16 FP8 INT8 FP4||Linux name covers several cards: 211 to 256 GB/s|4/8
rx 460/560d|80|GCN 4 (Polaris)|FP32 FP16|BF16 FP8 INT8 FP4||Linux name covers several cards: 80 to 112 GB/s|2/4
rx vega 56/64|409.6|GCN 5 (Vega)|FP32 FP16|BF16 FP8 INT8 FP4||Linux name covers several cards: 410 to 484 GB/s|8
radeon pro vii/radeon instinct mi50|1024|GCN 5 (Vega 20)|FP32 FP16 INT8|BF16 FP8 FP4|||16/32
radeon pro vega ii/radeon pro vega ii duo|1024|GCN 5 (Vega 20)|FP32 FP16 INT8|BF16 FP8 FP4||Linux name also covers the Duo with two GPUs|32
radeon pro w6800x/radeon pro w6800x duo|512|RDNA 2|FP32 FP16 INT8|BF16 FP8 FP4||Linux name also covers the Duo with two GPUs|32
radeon pro 5700 xt|384|RDNA 1 (Navi 10)|FP32 FP16|BF16 FP8 INT8 FP4|||16
radeon pro 5700|384|RDNA 1 (Navi 10)|FP32 FP16|BF16 FP8 INT8 FP4|||8
radeon pro 5600m|394|RDNA 1 (Navi 12)|FP32 FP16 INT8|BF16 FP8 FP4||Laptop chip|8
radeon pro 5500 xt|224|RDNA 1 (Navi 14)|FP32 FP16 INT8|BF16 FP8 FP4|||8
radeon pro 5500m|192|RDNA 1 (Navi 14)|FP32 FP16 INT8|BF16 FP8 FP4||Laptop chip|4/8
radeon pro 5300m|192|RDNA 1 (Navi 14)|FP32 FP16 INT8|BF16 FP8 FP4||Laptop chip|4
radeon pro 5300|224|RDNA 1 (Navi 14)|FP32 FP16 INT8|BF16 FP8 FP4|||4
radeon pro 580x|218.9|GCN 4 (Polaris)|FP32 FP16|BF16 FP8 INT8 FP4|||8
radeon pro 580|217|GCN 4 (Polaris)|FP32 FP16|BF16 FP8 INT8 FP4|||8
radeon pro 575x|217.6|GCN 4 (Polaris)|FP32 FP16|BF16 FP8 INT8 FP4|||4
radeon pro 575|217|GCN 4 (Polaris)|FP32 FP16|BF16 FP8 INT8 FP4|||4
radeon pro 570x|217.6|GCN 4 (Polaris)|FP32 FP16|BF16 FP8 INT8 FP4|||4
radeon pro 570|217|GCN 4 (Polaris)|FP32 FP16|BF16 FP8 INT8 FP4|||4
radeon pro 560x|94.08|GCN 4 (Polaris)|FP32 FP16|BF16 FP8 INT8 FP4|||4
radeon pro 560|81.28|GCN 4 (Polaris)|FP32 FP16|BF16 FP8 INT8 FP4|||4
radeon pro 555x|94.08|GCN 4 (Polaris)|FP32 FP16|BF16 FP8 INT8 FP4|||4
radeon pro 555|81.6|GCN 4 (Polaris)|FP32 FP16|BF16 FP8 INT8 FP4|||2
radeon pro 460|80|GCN 4 (Polaris)|FP32 FP16|BF16 FP8 INT8 FP4||Laptop chip|4
radeon pro 455|80|GCN 4 (Polaris)|FP32 FP16|BF16 FP8 INT8 FP4||Laptop chip|2
radeon pro 450|80|GCN 4 (Polaris)|FP32 FP16|BF16 FP8 INT8 FP4||Laptop chip|2
radeon pro vega 64x|512|GCN 5 (Vega)|FP32 FP16|BF16 FP8 INT8 FP4|||16
radeon pro vega 64|402.4|GCN 5 (Vega)|FP32 FP16|BF16 FP8 INT8 FP4|||16
radeon pro vega 56|402.4|GCN 5 (Vega)|FP32 FP16|BF16 FP8 INT8 FP4|||8
radeon pro vega 48|402.4|GCN 5 (Vega)|FP32 FP16|BF16 FP8 INT8 FP4|||8
radeon pro vega 20|189.4|GCN 5 (Vega)|FP32 FP16|BF16 FP8 INT8 FP4||Laptop chip|4
radeon pro vega ii duo|1024|GCN 5 (Vega 20)|FP32 FP16 INT8|BF16 FP8 FP4||Two GPUs on one card; figures are per GPU|32
radeon pro vega ii|1024|GCN 5 (Vega 20)|FP32 FP16 INT8|BF16 FP8 FP4|||32
radeon pro w6900x|512|RDNA 2|FP32 FP16 INT8|BF16 FP8 FP4|||32
radeon pro w6800x duo|512|RDNA 2|FP32 FP16 INT8|BF16 FP8 FP4||Two GPUs on one card; figures are per GPU|32
radeon pro w6800x|512|RDNA 2|FP32 FP16 INT8|BF16 FP8 FP4|||32
radeon pro w6600x|256|RDNA 2|FP32 FP16 INT8|BF16 FP8 FP4|||8
radeon pro w5700x|448|RDNA 1 (Navi 10)|FP32 FP16|BF16 FP8 INT8 FP4|||16
radeon pro w5500x|224|RDNA 1 (Navi 14)|FP32 FP16 INT8|BF16 FP8 FP4|||8
radeon ai pro r9[67]00|640|RDNA 4|FP32 FP16 BF16 FP8 INT8|FP4|||32
radeon pro w7900([^0-9a-z].*)?$|864|RDNA 3|FP32 FP16 BF16 INT8|FP8 FP4|||48
radeon pro w7800 48gb|864|RDNA 3|FP32 FP16 BF16 INT8|FP8 FP4|||48
radeon pro w7800|576|RDNA 3|FP32 FP16 BF16 INT8|FP8 FP4|||32
radeon pro w7700|576|RDNA 3|FP32 FP16 BF16 INT8|FP8 FP4|||16
radeon pro wx 9100|484|GCN 5 (Vega)|FP32 FP16|BF16 FP8 INT8 FP4|||16
radeon pro w6800|512|RDNA 2|FP32 FP16 INT8|BF16 FP8 FP4|||32
radeon pro v620|512|RDNA 2|FP32 FP16 INT8|BF16 FP8 FP4|||32
radeon pro vii|1024|GCN 5 (Vega 20)|FP32 FP16 INT8|BF16 FP8 FP4|||16
radeon pro v340|484|GCN 5 (Vega)|FP32 FP16|BF16 FP8 INT8 FP4||Two GPUs on one card; figures are per GPU|16
vega frontier|484|GCN 5 (Vega)|FP32 FP16|BF16 FP8 INT8 FP4|||16
instinct mi355x|8000|CDNA 4|FP32 FP16 BF16 FP8 INT8 FP4|||Server module: needs a special board; no display output|288
instinct mi350x|8000|CDNA 4|FP32 FP16 BF16 FP8 INT8 FP4|||Server module: needs a special board; no display output|288
instinct mi325x|6000|CDNA 3|FP32 FP16 BF16 FP8 INT8|FP4||Server module: needs a special board; no display output|256
instinct mi300x|5300|CDNA 3|FP32 FP16 BF16 FP8 INT8|FP4||Server module: needs a special board; no display output|192
instinct mi300a|5300|CDNA 3|FP32 FP16 BF16 FP8 INT8|FP4||Memory is shared with the CPU|128
instinct mi250|1638.4|CDNA 2|FP32 FP16 BF16 INT8|FP8 FP4||Two GPUs on one module; figures are per GPU|64
instinct mi210|1638.4|CDNA 2|FP32 FP16 BF16 INT8|FP8 FP4||Passive cooling|64
instinct mi100|1228.8|CDNA 1|FP32 FP16 BF16 INT8|FP8 FP4||Passive cooling|32
instinct mi60|1024|GCN 5 (Vega 20)|FP32 FP16 INT8|BF16 FP8 FP4||Passive cooling|32
instinct mi50|1024|GCN 5 (Vega 20)|FP32 FP16 INT8|BF16 FP8 FP4||Passive cooling|16/32
instinct mi25|484|GCN 5 (Vega)|FP32 FP16|BF16 FP8 INT8 FP4||Passive cooling|16
instinct mi8([^0-9].*)?$|512|GCN 3 (Fiji)|FP32 FP16|BF16 FP8 INT8 FP4||Passive cooling|4
instinct mi6([^0-9].*)?$|224|GCN 4 (Polaris)|FP32 FP16|BF16 FP8 INT8 FP4||Passive cooling|16
rx 9070 xt|640|RDNA 4|FP32 FP16 BF16 FP8 INT8|FP4|||16
rx 9070 gre|432|RDNA 4|FP32 FP16 BF16 FP8 INT8|FP4|||12
rx 9070|640|RDNA 4|FP32 FP16 BF16 FP8 INT8|FP4|||16
rx 9060 xt|320|RDNA 4|FP32 FP16 BF16 FP8 INT8|FP4|||8/16
rx 9060|288|RDNA 4|FP32 FP16 BF16 FP8 INT8|FP4|||8
rx 9050|144|RDNA 4|FP32 FP16 BF16 FP8 INT8|FP4||4 GB version; the 8 GB version has 288 GB/s|4/8
rx 7900 xtx|960|RDNA 3|FP32 FP16 BF16 INT8|FP8 FP4|||24
rx 7900 xt|800|RDNA 3|FP32 FP16 BF16 INT8|FP8 FP4|||20
rx 7900 gre|576|RDNA 3|FP32 FP16 BF16 INT8|FP8 FP4|||16
rx 7900m|576|RDNA 3|FP32 FP16 BF16 INT8|FP8 FP4||Laptop chip|16
rx 7800 xt|624|RDNA 3|FP32 FP16 BF16 INT8|FP8 FP4|||16
rx 7800m|432|RDNA 3|FP32 FP16 BF16 INT8|FP8 FP4||Laptop chip|12
rx 7700 xt|432|RDNA 3|FP32 FP16 BF16 INT8|FP8 FP4|||12
rx 7700s|288|RDNA 3|FP32 FP16 BF16 INT8|FP8 FP4||Laptop chip|8
rx 7700|624|RDNA 3|FP32 FP16 BF16 INT8|FP8 FP4|||16
rx 7650 gre|288|RDNA 3|FP32 FP16 BF16 INT8|FP8 FP4|||8
rx 7600 xt|288|RDNA 3|FP32 FP16 BF16 INT8|FP8 FP4|||16
rx 7600m xt|288|RDNA 3|FP32 FP16 BF16 INT8|FP8 FP4||Laptop chip|8
rx 7600m|256|RDNA 3|FP32 FP16 BF16 INT8|FP8 FP4||Laptop chip|8
rx 7600s|256|RDNA 3|FP32 FP16 BF16 INT8|FP8 FP4||Laptop chip|8
rx 7600|288|RDNA 3|FP32 FP16 BF16 INT8|FP8 FP4|||8
rx 7400|173|RDNA 3|FP32 FP16 BF16 INT8|FP8 FP4|||8
rx 6950 xt|576|RDNA 2|FP32 FP16 INT8|BF16 FP8 FP4|||16
rx 6900 xt|512|RDNA 2|FP32 FP16 INT8|BF16 FP8 FP4|||16
rx 6850m xt|432|RDNA 2|FP32 FP16 INT8|BF16 FP8 FP4||Laptop chip|12
rx 6800m|384|RDNA 2|FP32 FP16 INT8|BF16 FP8 FP4||Laptop chip|12
rx 6800s|256|RDNA 2|FP32 FP16 INT8|BF16 FP8 FP4||Laptop chip|8
rx 6800|512|RDNA 2|FP32 FP16 INT8|BF16 FP8 FP4|||16
rx 6750 xt|432|RDNA 2|FP32 FP16 INT8|BF16 FP8 FP4|||12
rx 6750 gre 12gb|384|RDNA 2|FP32 FP16 INT8|BF16 FP8 FP4|||12
rx 6750 gre|320|RDNA 2|FP32 FP16 INT8|BF16 FP8 FP4||10 GB version; the 12 GB version has 384 GB/s|10/12
rx 6700 xt|384|RDNA 2|FP32 FP16 INT8|BF16 FP8 FP4|||12
rx 6700m|320|RDNA 2|FP32 FP16 INT8|BF16 FP8 FP4||Laptop chip|10
rx 6700s|224|RDNA 2|FP32 FP16 INT8|BF16 FP8 FP4||Laptop chip|8
rx 6700|320|RDNA 2|FP32 FP16 INT8|BF16 FP8 FP4|||10
rx 6650 xt|280|RDNA 2|FP32 FP16 INT8|BF16 FP8 FP4|||8
rx 6650m|256|RDNA 2|FP32 FP16 INT8|BF16 FP8 FP4||Laptop chip|8
rx 6600 xt|256|RDNA 2|FP32 FP16 INT8|BF16 FP8 FP4|||8
rx 6600m|224|RDNA 2|FP32 FP16 INT8|BF16 FP8 FP4||Laptop chip|8
rx 6600s|224|RDNA 2|FP32 FP16 INT8|BF16 FP8 FP4||Laptop chip|4
rx 6600|224|RDNA 2|FP32 FP16 INT8|BF16 FP8 FP4|||8
rx 6550m|144|RDNA 2|FP32 FP16 INT8|BF16 FP8 FP4||Laptop chip|4
rx 6550s|128|RDNA 2|FP32 FP16 INT8|BF16 FP8 FP4||Laptop chip|4
rx 6500 xt|144|RDNA 2|FP32 FP16 INT8|BF16 FP8 FP4|||4/8
rx 6500m|128|RDNA 2|FP32 FP16 INT8|BF16 FP8 FP4||Laptop chip|4
rx 6450m|128|RDNA 2|FP32 FP16 INT8|BF16 FP8 FP4||Laptop chip|4
rx 6400|128|RDNA 2|FP32 FP16 INT8|BF16 FP8 FP4|||4
rx 6300|64|RDNA 2|FP32 FP16 INT8|BF16 FP8 FP4|||2
rx 5700 xt|448|RDNA 1 (Navi 10)|FP32 FP16|BF16 FP8 INT8 FP4|||8
rx 5700m|384|RDNA 1 (Navi 10)|FP32 FP16|BF16 FP8 INT8 FP4||Laptop chip|8
rx 5700|448|RDNA 1 (Navi 10)|FP32 FP16|BF16 FP8 INT8 FP4|||8
rx 5600 xt|288|RDNA 1 (Navi 10)|FP32 FP16|BF16 FP8 INT8 FP4||Slower version; the faster version has 336 GB/s|6
rx 5500 xt|224|RDNA 1 (Navi 14)|FP32 FP16 INT8|BF16 FP8 FP4|||4/8
radeon vii|1024|GCN 5 (Vega 20)|FP32 FP16 INT8|BF16 FP8 FP4|||16
rx vega 64|483.8|GCN 5 (Vega)|FP32 FP16|BF16 FP8 INT8 FP4|||8
rx vega 56|409.6|GCN 5 (Vega)|FP32 FP16|BF16 FP8 INT8 FP4|||8
TABLE
}

board_table() { cat <<'TABLE'
huananzhi.*x99-t8d|256|8|the maker's manual|
thinkpad t480 \(|32|2|Lenovo|The second, smaller NVMe drive of this laptop sits in the slot of the mobile network card, so only one of the two fits.
thinkpad t14 gen 1 .*; amd|24 or 32|1|Lenovo|
thinkpad t14 gen 1 .*; intel|40 or 48|1|Lenovo|
thinkpad t14 gen 4 .*; amd||0|Lenovo|
thinkpad t14 gen 5 \(|64|2|Lenovo|
legion slim 7 16aph8|32|1|Lenovo|
yoga 7 2-in-1 14iml9||0|Lenovo|The drive slot of this laptop takes the short M.2 2242 size, not the usual 2280.
ideapad 5 2-in-1 16ahp9||0|Lenovo|The drive slot of this laptop takes the short M.2 2242 size, not the usual 2280.
dell.* latitude 3410 |32|2|Dell|
dell.* inspiron (15 )?5509 |32|2|Dell|
alienware m15 r3 ||0|Dell|
hp probook 450 15\.6 inch g10 |32|2|HP|
zenbook.*ux3405[cm]a||0|ASUS|
asus.*fa507n[uv]r[^a-z]|64|2|ASUS|
asus.*fa507[nx][iuv][^a-z]|32|2|ASUS|
rog strix b550-f gaming wifi ii *[,;]|128|4|ASUS|A drive in M.2_2 turns off the SATA ports 5 and 6.
prime z790-p wifi *[,;]|192|4|ASUS|
prime z790-p wifi d4 *[,;]|128|4|ASUS|
tuf gaming x870-plus wifi *[,;]|256|4|ASUS|A drive in M.2_2 slows the graphics slot PCIEX16(G5) to x8, and one in M.2_4 turns off the slot PCIEX16(G4).
prime x870-p *[,;]|256|4|ASUS|A drive in M.2_3 turns off the slots PCIEX16(G4)_1 and _2, and using SATA port 1 or 2 turns off M.2_4.
prime x870-p-csm *[,;]|256|4|ASUS|A drive in M.2_3 turns off the slots PCIEX16(G4)_1 and _2, and using SATA port 1 or 2 turns off M.2_4.
prime x870-p wifi *[,;]|256|4|ASUS|A drive in M.2_2 turns off the slot PCIEX16(G4)_1, one in M.2_3 turns off PCIEX16(G4)_2 and _3, and using SATA port 1 or 2 turns off M.2_4.
x870 max gaming wifi7 *[,;]|256|4|ASUS|Using a USB4 port turns off M.2_2, and a card in PCIEX16(G3) turns off the SATA ports 3 and 4. Both can be changed in the BIOS.
x870 ayw gaming wifi w *[,;]|256|4|ASUS|Using a USB4 port turns off M.2_2, and a card in PCIEX16(G3) turns off the SATA ports 3 and 4. Both can be changed in the BIOS.
TABLE
}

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
    print "Made " today " by machine-profile.sh, version 0.9.0. Everything here was read from this computer, except what is marked \"official\" (the maker\047s number) or \"estimate\"."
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

# ===================== THE PAGE FOR --pdf =====================
page_html() { cat <<'MACHINE_PROFILE_PAGE'
<!DOCTYPE html>
<html lang="en"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1"><title>Computer blueprint</title>
<style>
@page{size:A4 landscape;margin:10mm 14mm}
*{box-sizing:border-box}
body{font:13px/1.45 "Segoe UI","Helvetica Neue",Helvetica,"Noto Sans",Arial,sans-serif;color:#18202c;max-width:900px;margin:24px auto;padding:0 18px;-webkit-print-color-adjust:exact;print-color-adjust:exact}
h1{font-size:25px;line-height:1.2;margin:0 0 4px}h2{font-size:17px;margin:24px 0 8px;break-after:avoid}
.sub,.hint{color:#566070}.hint{font-size:12px;margin:0 0 8px}
table{border-collapse:collapse;width:100%;margin:6px 0;font-size:11.5px}th{overflow-wrap:normal!important;text-align:left;color:#566070;font-weight:600}td,th{border-bottom:1px solid #d5dae2;padding:4px 8px 4px 0;vertical-align:top;overflow-wrap:anywhere}tr{break-inside:avoid}
ul{margin:4px 0;padding-left:18px}li{margin:2px 0}code{font:11px Consolas,Menlo,"DejaVu Sans Mono",monospace;background:#eef1f5;padding:1px 3px;border-radius:3px;overflow-wrap:anywhere}
.row{display:flex;gap:10px;margin:5px 0;break-inside:avoid}.row>b{flex:0 0 120px;padding-top:5px}.row>b small{display:block;color:#566070;font-weight:400}
.chips{flex:1;min-width:0;display:grid;gap:5px}
.box{min-width:0;border:1.3px solid #1f5fa8;background:#d3e5f7;border-radius:5px;padding:4px 7px;font-size:11.5px;line-height:1.3;overflow-wrap:anywhere}
.box b{display:block}.box small{color:#3f4a5a;display:block}
.free{border:1.3px dashed #7b8594;background:#fff}.unk{border:1.3px dashed #b06a14;background:#fdf1dd}
.cpus{display:flex;gap:26px;position:relative}.cpu{flex:1;min-width:0;background:#f1f5fa;border-radius:9px;padding:10px;break-inside:avoid}
.cpuname{background:#d3e5f7;border:1.5px solid #1f5fa8;border-radius:6px;padding:7px 10px;text-align:center}.cpuname b{font-size:14px;display:block}
.kids{display:grid;gap:7px}.kid{min-width:0;display:flex;flex-direction:column;align-items:center}.kid>.box{width:100%;flex:1}
.wire{background:#18202c;height:16px;width:2px;flex:none}.wire.f{background:none;border-left:2px dashed #7b8594}
.chipset{border:1.3px solid #7b8594;border-radius:7px;background:#fff;padding:8px}.chipset>b{display:block;margin-bottom:6px}
.link{text-align:center;color:#8a4b08;font-weight:600;margin:8px 0}
.key span{margin-right:16px}.key i{display:inline-block;width:15px;height:11px;border-radius:3px;margin-right:5px;vertical-align:-1px}
.lm{display:flex;gap:10px;align-items:stretch;margin:7px 0;break-inside:avoid}.lm>b{flex:0 0 120px;padding-top:4px}.lm>b small{display:block;color:#566070;font-weight:400}.lanes{flex:1;min-width:0;display:flex;flex-wrap:wrap;gap:8px 10px}.lg{font-size:11px;line-height:1.3;max-width:100%}.lg b{display:block}.lg small{color:#3f4a5a}.ls{display:flex;gap:2px;margin-bottom:3px}.ls i{width:8px;height:17px;border-radius:2px;border:1.2px solid #1f5fa8;background:#1f5fa8}.ls i.i{background:#d3e5f7}.ls i.e{background:#fff;border:1.2px dashed #7b8594}
.warn{background:#fff7e0;border:1px solid #e0a92e;border-radius:5px;padding:6px 10px;margin:10px 0 0;color:#6b4700;font-weight:600}.pb{break-before:page}.foot{margin-top:22px;color:#566070;font-size:11.5px}
@page wide{size:A4 landscape;margin:7mm}
.draw{width:min(1240px,100vw - 36px);margin-left:50%;transform:translateX(-50%)}.draw svg{display:block;width:100%;height:auto;border:1px solid #d5dae2;border-radius:8px}
.paper .two{columns:2;column-gap:28px}.paper li{break-inside:avoid}.paper h2{margin-top:16px}.paper table{break-inside:avoid}.paper .rest{columns:2;column-gap:32px}.paper .rest .two{columns:auto}.paper .rest>h2:first-child{margin-top:0}.paper .rest .span{column-span:all}.paper .rest p{orphans:3;widows:3}.paper .rest td{overflow-wrap:break-word}
@media print{.draw{page:wide;break-before:page;break-after:page;width:auto;margin:0;transform:none}.draw h2{display:none}.draw svg{border:0;max-height:195mm}.two{columns:2;column-gap:28px}li{break-inside:avoid}h2{margin-top:16px}table{break-inside:avoid}.rest{columns:2;column-gap:32px}.rest .two{columns:auto}.rest>h2:first-child{margin-top:0}.rest .span{column-span:all}.rest p{orphans:3;widows:3}.rest td{overflow-wrap:break-word}.p1{zoom:var(--fit,1)}.rest{zoom:var(--fit2,1)}body{margin:0;padding:0;max-width:none}}
</style></head><body><main id="m"></main>
<script type="text/plain" id="facts">@@FACTS@@</script>
<script type="text/plain" id="report">@@REPORT@@</script>
<script>
(function (root) {
  'use strict';
  var W = 1122, H = 793, F = 11.5, LH = 14, C30 = 0.866, T30 = 0.5774;
  var NOTICE = 'This report can be wrong. Parts can be soldered, especially in laptops and Macs. Check your exact model before you buy anything.';
  var KIND = {
    ram: ['Memory (RAM)', '#2f9e6e'], gpu: ['Graphics', '#6d5bd0'], card: ['Card slot', '#64748b'],
    nvme: ['NVMe storage', '#d9822b'], sata: ['SATA storage', '#b7791f'], net: ['Network', '#1f8fb3'],
    usb: ['USB', '#c2528b'], audio: ['Audio', '#8a6d3b'], chipset: ['Chipset', '#475569'], other: ['Other part', '#7c8798']
  };
  var CPUC = '#2563c9', RED = '#b91c1c', GREEN = '#15803d', INK = '#0f172a', DIM = '#475569';

  // ---------- small helpers ----------
  function str(v) { return v === null || v === undefined ? '' : String(v).replace(/[\u0000-\u001f]+/g, ' ').trim(); }
  function esc(v) { return str(v).replace(/&/g, '&amp;').replace(/</g, '&lt;').replace(/>/g, '&gt;').replace(/"/g, '&quot;').replace(/'/g, '&#39;'); }
  function arr(v) { return Array.isArray(v) ? v.filter(function (x) { return x && typeof x === 'object'; }) : []; }
  function r(n) { return Math.round(n * 10) / 10; }
  function tw(s, size, bold) {
    var w = 0;
    for (var i = 0; i < s.length; i++) {
      var c = s[i];
      w += /[ilj.,:;'|!]/.test(c) ? 0.27 : /[ ftrI()\/\-]/.test(c) ? 0.34 : /[mwMW@%]/.test(c) ? 0.9 : /[A-Z&<>+=\u00d7]/.test(c) ? 0.7 : c > '\u2e80' ? 1 : 0.56;
    }
    return w * size * (bold ? 1.07 : 1);
  }
  function wrap(s, max, size, bold) {   // balanced: no single short word left on the last line
    var best = fill(s, max, size, bold), n = best.length, m = max;
    while (n > 1 && (m -= 4) > 20) {
      var t = fill(s, m, size, bold);
      if (t.length > n || t.join(' ') !== best.join(' ')) break;
      best = t;
    }
    return best;
  }
  function fill(s, max, size, bold) {
    var out = [], line = '';
    str(s).split(/\s+/).forEach(function (word) {
      if (!word) return;
      if (line && tw(line + ' ' + word, size, bold) <= max) { line += ' ' + word; return; }
      if (line) out.push(line);
      while (tw(word, size, bold) > max && word.length > 1) {
        var k = word.length - 1;
        while (k > 1 && tw(word.slice(0, k), size, bold) > max) k--;
        out.push(word.slice(0, k)); word = word.slice(k);
      }
      line = word;
    });
    if (line) out.push(line);
    return out;
  }
  function text(x, y, s, o) {
    o = o || {};
    return '<text x="' + r(x) + '" y="' + r(y) + '" font-size="' + (o.size || F) + '"' + (o.bold ? ' font-weight="700"' : '') +
      ' text-anchor="' + (o.anchor || 'middle') + '" fill="' + (o.fill || INK) + '">' + esc(s) + '</text>';
  }
  function shade(hex, f) {
    var n = parseInt(hex.slice(1), 16), t = f < 0 ? 0 : 255, a = Math.abs(f);
    return '#' + [n >> 16, (n >> 8) & 255, n & 255].map(function (v) {
      return ('0' + Math.round(v + (t - v) * a).toString(16)).slice(-2);
    }).join('');
  }
  function speed(p) { var s = p.speedGBs; return typeof s === 'number' && isFinite(s) && s > 0 ? s : null; }
  function fmt(s) { return (s < 1 ? Number(s.toPrecision(3)) : Math.round(s * 10) / 10) + ' GB/s'; }
  function thick(s) { return s === null ? 1.2 : Math.min(9, 1.5 + 1.33 * Math.log(1 + s) / Math.LN2); }
  function kindOf(p) { return KIND.hasOwnProperty(p.kind) ? p.kind : 'other'; }
  function isWifi(p) { return p.kind === 'net' && /wi-?fi|wlan|802\.11|wireless/i.test(str(p.name) + ' ' + str(p.detail) + ' ' + str(p.slot)); }
  function role(p) {   // what the part is, in everyday words
    var chipOnBoard = p.upgrade === 'soldered';
    if (p.state === 'free') return '';
    return { ram: 'Memory (RAM)', gpu: chipOnBoard || p.upgrade === 'inside' ? 'Graphics chip' : 'Graphics', nvme: 'Fast storage', sata: 'Storage', net: isWifi(p) ? 'Wi-Fi' : 'Network', usb: 'USB', audio: 'Sound', chipset: 'Hub for smaller parts', card: 'Expansion card' }[p.kind] || '';
  }
  function badge(p, cpu) {
    if (p.fixed || p.upgrade === 'inside') return '';
    if (p.upgrade === 'usually' && p.state !== 'free') return 'usually replaceable';
    if (p.state === 'free') return p.upgrade === 'soldered' ? 'SOLDERED' : 'FREE';
    if (p.upgrade === 'soldered') return 'SOLDERED';
    if (p.upgrade === 'partly') return 'partly replaceable';
    if (p.upgrade === 'replaceable') return '';
    return cpu || /^(ram|nvme|sata|gpu)$/.test(p.kind) || isWifi(p) ? 'upgrade not known' : '';
  }

  // Turn layout units into page points (842 \u00d7 595), so no transform is needed.
  function toPage(svg, k, dy) {
    function f(v, off) { return Math.round((+v * k + (off || 0)) * 100) / 100; }
    return svg.replace(/ (x|y|width|height|rx|font-size|stroke-width|stroke-dasharray|points|d)="([^"]*)"/g, function (m, a, v) {
      if (a === 'y') v = f(v, dy);
      else if (a === 'points') v = v.replace(/(-?[\d.]+),(-?[\d.]+)/g, function (q, x, y) { return f(x) + ',' + f(y, dy); });
      else if (a === 'd') v = v.replace(/([MLHh])(-?[\d.]+)(?: (-?[\d.]+))?/g, function (q, c, x, y) { return c + f(x) + (y === undefined ? '' : ' ' + f(y, dy)); });
      else v = v.replace(/[\d.]+/g, function (q) { return f(q); });
      return ' ' + a + '="' + v + '"';
    });
  }

  // ---------- isometric blocks ----------
  function shape(p, cpu) {
    var k = cpu ? 'cpu' : kindOf(p), sold = p.upgrade === 'soldered' || p.upgrade === 'inside' || p.chip;
    if (cpu) return { t: 'cpu', a: 74, b: 74, h: sold ? 9 : 15, dip: sold ? 6 : 11 };
    if (k === 'chipset') return { t: 'sink', a: 46, b: 46, h: 14, dip: 9 };
    if (p.state === 'free') return /sata|usb|net/.test(k) ? { t: 'free', k: 'sata', a: 32, b: 14, h: 9 } : { t: 'free', k: k, a: k === 'ram' ? 60 : 66, b: 11, h: 8 };
    if (sold && (k === 'usb' || (k === 'net' && !isWifi(p)))) return { t: 'jack', k: k, a: 32, b: 24, h: 21 };
    if (sold) return { t: 'chip', k: k, a: 42, b: 42, h: 7, dip: 5, wifi: isWifi(p) };
    if (k === 'gpu') return { t: 'gpu', a: 78, b: 32, h: 14, bare: /tesla|\b[VPAHKLM]\d{2,3}\b/i.test(str(p.name)) };
    if (k === 'ram') return { t: 'ram', a: 62, b: 5, h: 22 };
    if (k === 'nvme') return { t: 'nvme', a: 62, b: 19, h: 4 };
    if (k === 'sata') return { t: 'drive', a: 48, b: 34, h: 10, hdd: /hdd|hard (disk|drive)|rpm/i.test(str(p.name) + ' ' + str(p.detail)) };
    if (k === 'usb') return { t: 'usb', a: 32, b: 40, h: 10 };
    if (isWifi(p)) return { t: 'wifi', a: 40, b: 22, h: 25, dip: 18 };
    return { t: 'card', k: k, a: 54, b: 7, h: 24 };
  }
  // silhouette of a shape whose box is centred on 0 with its lowest point at 0
  function dims(s) {
    return { w: (s.a + s.b) * C30, h: (s.a + s.b) / 2 + s.h, d: (s.a - s.b) / 2 * C30 };
  }
  function topAt(s, dx, n) {   // y (negative) of the upper outline at dx
    var d = dims(s), y = -d.h + (s.dip || 0) + Math.abs(dx + d.d) * T30, k = copies(n);
    return k ? Math.min(y, -d.h - 5 * k + Math.abs(dx - 5 * k + d.d) * T30) : y;
  }
  function botAt(s, dx) { var d = dims(s); return -Math.abs(dx - d.d) * T30; }
  function copies(n) { return n > 2 ? 2 : n > 1 ? 1 : 0; }

  function block(s, cx, by, color, o) {
    o = o || {};
    var d = dims(s), ox = cx - d.d, oy = by - (s.a + s.b) / 2, out = '';
    function P(x, y, z) { return [ox + (x - y) * C30, oy + (x + y) / 2 - z]; }
    function poly(pts, fill, extra) {
      return '<polygon points="' + pts.map(function (q) { return r(q[0]) + ',' + r(q[1]); }).join(' ') + '" fill="' + fill + '" ' + (extra || '') + '/>';
    }
    function box(x0, y0, z0, a, b, h, c, extra) {
      var e = extra || 'stroke="' + shade(c, -0.45) + '" stroke-width=".7" stroke-linejoin="round"';
      return poly([P(x0, y0 + b, z0), P(x0 + a, y0 + b, z0), P(x0 + a, y0 + b, z0 + h), P(x0, y0 + b, z0 + h)], shade(c, -0.12), e) +
        poly([P(x0 + a, y0, z0), P(x0 + a, y0 + b, z0), P(x0 + a, y0 + b, z0 + h), P(x0 + a, y0, z0 + h)], shade(c, -0.32), e) +
        poly([P(x0, y0, z0 + h), P(x0 + a, y0, z0 + h), P(x0 + a, y0 + b, z0 + h), P(x0, y0 + b, z0 + h)], shade(c, 0.28), e);
    }
    function topq(x, y, a, b, z, c) { return poly([P(x, y, z), P(x + a, y, z), P(x + a, y + b, z), P(x, y + b, z)], c); }
    function left(x, z, a, h, c) { return poly([P(x, s.b, z), P(x + a, s.b, z), P(x + a, s.b, z + h), P(x, s.b, z + h)], c); }
    var a = s.a, b = s.b, h = s.h, i, c = color, EDGE = 'stroke="#0f172a" stroke-width=".5" stroke-linejoin="round"';
    var PCB = '#1d6b47', BLACK = '#20262f', GOLD = '#e0b13c', STEEL = '#b4bfcc', METAL = 'url(#mbMetal)';
    function right(y, z, w, q, f) { return poly([P(a, y, z), P(a, y + w, z), P(a, y + w, z + q), P(a, y, z + q)], f); }
    function disc(x, y, z, rad, f, from, to) {
      var pts = from === undefined ? [] : [P(x, y, z)], u0 = from || 0, u1 = to === undefined ? Math.PI * 2 : to, m = from === undefined ? 24 : 4;
      for (var j = 0; j <= m; j++) { var u = u0 + (u1 - u0) * j / m; pts.push(P(x + rad * Math.cos(u), y + rad * Math.sin(u), z)); }
      return poly(pts, f);
    }
    function fan(x, y, z, rad) {
      var q = disc(x, y, z, rad, '#0b0f16') + disc(x, y, z, rad - 1, '#2b3340');
      for (var j = 0; j < 9; j++) q += disc(x, y, z, rad - 1.6, '#5d6a7c', j * 0.698, j * 0.698 + 0.4);
      return q + disc(x, y, z, rad * 0.34, '#0b0f16') + disc(x, y, z, rad * 0.24, shade(c, 0.25));
    }
    function teeth(x, w, z, q) { var o2 = ''; for (var j = 0; j + 1.3 <= w; j += 2.2) o2 += left(x + j, z, 1.4, q, GOLD); return o2; }
    function chipTop(x, y, w, d2, z) { return box(x, y, z, w, d2, 1.6, BLACK, 'stroke="#05070a" stroke-width=".4"') + topq(x + 1.2, y + 1.2, Math.min(3, w / 3), 0.8, z + 1.6, '#8894a5'); }
    function balls(n) {
      var q = '';
      for (var j = 0; j < n; j++) { var t = (j + 0.5) * a / n - 1.1; q += left(t, 0, 2.2, 2, STEEL) + right(t, 0, 2.2, 2, '#7f8b9a'); }
      return q;
    }
    out += poly([P(-2, b + 3, 0), P(a + 3, b + 3, 0), P(a + 3, -2, 0), P(a, 0, 0), P(0, b, 0)], '#0f172a', 'fill-opacity=".13"');
    if (s.t === 'free') {      // the empty connector itself
      var line = 'stroke="' + color + '" stroke-width="1.1" stroke-dasharray="3 2.4"';
      if (s.k === 'sata') return out + box(0, 0, 0, a, b, h, '#eef2f7', line) + topq(4, 4, a - 8, 3, h, '#64748b') + topq(a - 7, 4, 3, 6, h, '#64748b');
      return out + box(0, 0, 0, a, b, h, '#eef2f7', line) + topq(5, b / 2 - 1.5, a * 0.24, 3, h, '#475569') + topq(9 + a * 0.24, b / 2 - 1.5, a * 0.76 - 14, 3, h, '#475569') +
        (s.k === 'ram' ? box(-1, 1, 0, 4, b - 2, h + 4, '#cbd5e1', line) + box(a - 3, 1, 0, 4, b - 2, h + 4, '#cbd5e1', line) : '');
    }
    if (s.t === 'cpu') {
      if (h > 10) {            // socket, green carrier, metal lid
        out += box(0, 0, 0, a, b, 5, c, EDGE) + box(5, 5, 5, a - 10, b - 10, 3, PCB, EDGE);
        for (i = 0; i < 13; i++) out += topq(7.5 + i * 4.6, 6.4, 2, 1.6, 8, GOLD) + topq(7.5 + i * 4.6, b - 8, 2, 1.6, 8, GOLD);
        return out + box(9, 9, 8, a - 18, b - 18, 2, '#a5b1bf', EDGE) + box(13, 13, 10, a - 26, b - 26, 5, '#b8c3cf', EDGE) + poly([P(13, 13, 15), P(a - 13, 13, 15), P(a - 13, b - 13, 15), P(13, b - 13, 15)], METAL, EDGE);
      }
      out += balls(14) + box(1, 1, 2, a - 2, b - 2, 3, c, EDGE);
      for (i = 0; i < 11; i++) out += topq(7 + i * 5.6, 4, 3, 2, 5, '#c9b48a') + topq(7 + i * 5.6, b - 7, 3, 2, 5, '#c9b48a');
      return out + box(12, 12, 5, a - 24, b - 24, 4, '#aab6c4', EDGE) + poly([P(12, 12, 9), P(a - 12, 12, 9), P(a - 12, b - 12, 9), P(12, b - 12, 9)], METAL, EDGE);
    }
    if (s.t === 'sink') {      // chipset under a finned metal heatsink
      out += balls(8) + box(1, 1, 1, a - 2, b - 2, 3, PCB, EDGE) + box(4, 4, 4, a - 8, b - 8, 3, '#64748b', EDGE);
      for (i = 0; i < 7; i++) out += box(4, 4 + i * 5.6, 7, a - 8, 3, h - 7, '#8997a8', 'stroke="#334155" stroke-width=".4"');
      return out;
    }
    if (s.t === 'chip') {
      out += balls(9) + box(1, 1, 1.5, a - 2, b - 2, 2, s.k === 'ram' ? BLACK : c, EDGE);
      if (s.k === 'gpu') return out + box(6, 6, 3.5, a - 12, b - 12, h - 3.5, '#aab6c4', EDGE) + poly([P(6, 6, h), P(a - 6, 6, h), P(a - 6, b - 6, h), P(6, b - 6, h)], METAL, EDGE);
      if (s.wifi) return out + box(5, 5, 3.5, a - 10, b - 10, h - 3.5, '#c3ccd7', EDGE) + topq(9, 9, a - 18, 8, h, '#ffffff') + topq(10, 10.5, a - 24, 1.5, h, c) + disc(10, b - 11, h, 2.4, GOLD) + disc(20, b - 11, h, 2.4, GOLD);
      return out + box(3, 3, 3.5, a - 6, b - 6, h - 3.5, BLACK, EDGE) + disc(8, 8, h, 1.6, '#8894a5') +
        topq(12, 12, a - 24, 2, h, '#aeb9c7') + topq(12, 17, a - 28, 1.6, h, '#7b8797') + topq(12, 21, a - 26, 1.6, h, '#7b8797') + topq(6, b - 9, a - 12, 2.4, h, c);
    }
    if (s.t === 'jack') {      // sockets on the back of the board
      out += box(0, 0, 0, a, b, h, STEEL, EDGE);
      if (s.k === 'usb') {
        for (i = 0; i < 2; i++) out += left(4, 3 + i * 9, a - 8, 6.6, '#0f172a') + left(6, 3.8 + i * 9, a - 12, 2.4, '#3b82f6');
      } else out += left(5, 3, a - 10, 12, '#0f172a') + left(a / 2 - 5, 2, 10, 3, '#0f172a') + teeth(8, a - 16, 11, 3) + left(4, h - 3, 4, 2, '#22c55e') + left(a - 8, h - 3, 4, 2, '#f59e0b');
      return out + topq(4, 4, a - 8, 2, h, c);
    }
    if (s.t === 'ram') {
      out += box(0, 0, 0, a, b, h, PCB, EDGE);
      for (i = 0; i < 6; i++) {
        var rx = 3 + i * 9.6 + (i > 2 ? 1.5 : 0);
        out += left(rx, 7.5, 7.6, 11, '#05070a') + left(rx + 0.5, 8, 6.6, 10, BLACK) + left(rx + 1.3, 15.4, 3.4, 0.9, '#8894a5') + left(rx + 1.3, 13.6, 4.6, 0.7, '#5b6675');
      }
      return out + teeth(2, a * 0.5, 0.4, 4.2) + teeth(a * 0.5 + 6, a * 0.5 - 8, 0.4, 4.2) + left(a * 0.5 + 2.6, 0, 2.6, 4, '#e2e8f0') + left(2, h - 3, a - 4, 1.4, shade(c, 0.4));
    }
    if (s.t === 'gpu') {
      out += box(5, 0, 0, a - 5, b, 3, PCB, EDGE) + teeth(12, a * 0.55, 0.2, 2.6) + box(4, 0, 3, a - 4, b, h - 3, '#343c49', EDGE) + left(6, 4.5, a - 10, 2, c);
      for (i = 0; i < 15; i++) out += left(9 + i * 4.3, 7.4, 2.4, 3.6, '#10151d');
      for (i = 0; i < 5; i++) out += right(4 + i * 5.2, 5, 3, 5.5, '#10151d');
      out += box(0, 0, 0, 3, b, h + 2, STEEL, EDGE);
      if (s.bare) {            // server cards have no fan of their own
        out += topq(8, 4, a - 12, b - 8, h, '#464f5e') + topq(8, 4, a - 12, 1.6, h, c) + topq(8, b - 5.6, a - 12, 1.6, h, c);
        for (i = 0; i < 5; i++) out += topq(10 + i * 3.2, 8, 1.5, b - 16, h, '#10151d') + topq(a - 7 - i * 3.2, 8, 1.5, b - 16, h, '#10151d');
      } else out += topq(5, 1.5, a - 7, 1.4, h, c) + fan(18, b / 2, h, 11.5) + fan(a - 14, b / 2, h, 11.5);
      return out;
    }
    if (s.t === 'nvme') {
      out += box(0, 0, 0, a, b, 2, PCB, EDGE);
      for (i = 0; i < 6; i++) out += topq(a - 3.6, 1.5 + i * 2.7, 3.4, 1.5, 2, GOLD);
      return out + disc(1.6, b / 2, 2, 2.6, '#e2e8f0') + chipTop(6, 3, 15, b - 6, 2) + chipTop(24, 3, 15, b - 6, 2) + chipTop(42, 4, 10, b - 8, 2) + topq(8, 5.5, 29, 6, 3.6, '#f8fafc') + topq(8, 5.5, 29, 1.8, 3.6, c);
    }
    if (s.t === 'drive') {
      if (s.hdd) return out + box(0, 0, 0, a, b, h, '#aeb9c6', EDGE) + poly([P(1, 1, h), P(a - 1, 1, h), P(a - 1, b - 1, h), P(1, b - 1, h)], METAL) + disc(19, b / 2, h, 13, '#8b98a8') + disc(19, b / 2, h, 11.8, '#dfe5ec') + disc(19, b / 2, h, 3.4, '#8b98a8') +
        topq(a - 14, 4, 11, b - 8, h, '#f8fafc') + topq(a - 14, 4, 11, 4, h, c) + left(6, 2, 20, 4, '#0f172a') + teeth(8, 16, 2.6, 2);
      return out + box(0, 0, 0, a, b, h, '#3b4452', EDGE) + topq(4, 4, a - 8, b - 8, h, '#f1f5f9') + topq(4, 4, a - 8, 6, h, c) + topq(8, 13, 20, 2, h, '#334155') + topq(8, 17.5, 14, 1.5, h, '#94a3b8') + topq(8, 21, 17, 1.5, h, '#94a3b8') +
        left(5, 2, 22, 4, '#0b0f16') + teeth(6.5, 8, 2.6, 2) + teeth(17, 9, 2.6, 2) + disc(2.4, 2.4, h, 1, STEEL) + disc(a - 2.4, 2.4, h, 1, STEEL) + disc(2.4, b - 2.4, h, 1, STEEL);
    }
    if (s.t === 'wifi') {      // adapter with two aerials
      function aerial(x) { return box(x, 3, 9, 3.4, 3.4, h - 9, '#2b3340', EDGE); }
      return out + aerial(5) + aerial(a - 9) + box(0, 0, 0, a, b, 9, '#2f3846', EDGE) + topq(3, b - 6, a - 6, 2, 9, c) + left(4, 3, 3, 2, '#22c55e') + left(10, 3, 3, 2, '#22c55e') + left(a - 14, 2.5, 10, 4, STEEL);
    }
    if (s.t === 'usb') {       // small outside drive
      return out + box(0, 0, 0, a, b, h, '#39424f', EDGE) + topq(3, 3, a - 6, b - 6, h, '#475161') + topq(3, b - 9, a - 6, 3, h, c) + topq(7, 8, 14, 2, h, '#cbd5e1') + left(7, 3, 13, 3.6, STEEL) + left(8.4, 3.9, 10, 1.6, '#0f172a') + left(a - 8, 4, 2.4, 2, '#38bdf8');
    }
    // upright card: metal bracket, socket, chips, gold edge
    out += box(2, 0, 4, a - 2, b, h - 4, PCB, EDGE) + left(12, 0, a * 0.5, 4.4, PCB) + teeth(13, a * 0.5 - 2, 0.2, 3.4);
    out += left(24, 9, 12, 10, '#05070a') + left(24.6, 9.6, 10.8, 8.8, BLACK) + left(26, 15.6, 5, 1, '#8894a5') + left(40, 8, 4, 4, BLACK) + left(40, 14, 7, 3, '#c9b48a') + left(5, h - 2.6, a - 8, 1.5, shade(c, 0.3));
    return out + box(0, 0, 0, 2.4, b + 1, h + 2, STEEL, EDGE) + (s.k === 'net' ? box(2.4, b - 1, 6, 15, 5, 12, STEEL, EDGE) + poly([P(5, b + 4, 8), P(15, b + 4, 8), P(15, b + 4, 15), P(5, b + 4, 15)], '#0f172a') : '');
  }

  // ---------- collapse identical parts ----------
  function sig(p, g) { return JSON.stringify([kindOf(p), str(p.name), str(p.detail), str(p.parent), p.state, speed(p), p.upgrade, g]); }
  function slotRange(slots) {
    slots = slots.filter(Boolean);
    if (!slots.length) return '';
    if (slots.length === 1) return slots[0];
    var m = slots.map(function (s) { return /^(.*?)(\d+)$/.exec(s); });
    if (m.every(function (x) { return x && x[1] === m[0][1]; })) {
      var n = m.map(function (x) { return +x[2]; }).sort(function (a, b) { return a - b; });
      var run = n.every(function (v, i) { return !i || v === n[i - 1] + 1; });
      return m[0][1] + (run && n.length > 2 ? n[0] + '\u2013' + n[n.length - 1] : n.join(', '));
    }
    if (slots.every(function (s) { return s === slots[0]; })) return slots[0];
    var pre = /^(\S+ )/.exec(slots[0]);   // RAM A1, B1, C1
    if (pre && slots.every(function (s) { return s.indexOf(pre[1]) === 0; })) return pre[1] + slots.map(function (s) { return s.slice(pre[1].length); }).join(', ');
    return slots.join(', ');
  }
  function cellsOf(parts, all, groupOf, gi) {
    var map = {}, out = [];
    parts.forEach(function (p) {
      var k = sig(p, gi(groupOf(p)));
      (map[k] = map[k] || []).push(p);
    });
    parts.forEach(function (p) {
      var m = map[sig(p, gi(groupOf(p)))];
      if (m.length > 1 && kindOf(p) !== 'chipset' && (all || (p.state === 'free' && m.length > 2))) {
        if (m[0] === p) out.push({ p: p, m: m, g: groupOf(p) });
      } else out.push({ p: p, m: [p], g: groupOf(p) });
    });
    return out;
  }
  function together(cells) {      // keep members of one group side by side
    var out = [];
    cells.forEach(function (c) {
      if (out.indexOf(c) >= 0) return;
      out.push(c);
      if (c.g) cells.forEach(function (d) { if (d.g === c.g && out.indexOf(d) < 0) out.push(d); });
    });
    return out;
  }

  // ---------- main ----------
  function drawWiring(data) {
    data = data && typeof data === 'object' ? data : {};
    var cpus = arr(data.cpus), parts = arr(data.parts), groups = arr(data.groups);
    var gpuNo = new Map(), n = 0;
    parts.forEach(function (p) { if (p.kind === 'gpu' && p.state !== 'free') gpuNo.set(p, ++n); });
    var chip = parts.filter(function (p) { return p.kind === 'chipset'; })[0] || null;
    function groupOf(p) {
      for (var i = 0; i < groups.length; i++) {
        if (str(p.id) && str(groups[i].label) && Array.isArray(groups[i].members) && groups[i].members.indexOf(p.id) >= 0) return groups[i];
      }
      return null;
    }
    function gi(g) { return groups.indexOf(g); }
    function cpuIdx(p) { for (var i = 0; i < cpus.length; i++) if (str(cpus[i].id) && cpus[i].id === p.parent) return i; return -1; }

    function lines(cell, w) {
      var p = cell.p, k = kindOf(p), name = str(p.name), det = str(p.detail), out = [];
      if (k === 'gpu') {
        var bw = /[,;\u00b7|]?\s*(memory\s+)?(bandwidth\s*:?\s*)?~?\d[\d.,]*\s*[GMT]i?B\/s(\s*(memory\s+)?bandwidth)?/gi;
        name = name.replace(bw, '').trim(); det = det.replace(bw, '').trim();
      }
      if (!name) name = p.state === 'free' ? 'Free slot' : k === 'other' ? 'Name not given' : KIND[k][0];
      if (det && name.toLowerCase().indexOf(det.toLowerCase()) >= 0) det = '';
      if (cell.m.length > 1) name = cell.m.length + ' \u00d7 ' + name;
      var ro = role(p);
      if (ro && name.toLowerCase().indexOf(ro.toLowerCase()) < 0) wrap(ro, w, F, true).forEach(function (s) { out.push({ s: s, bold: true, fill: shade(KIND[k][1], -0.3) }); });
      wrap(name, w, F, true).forEach(function (s) { out.push({ s: s, bold: true, fill: p.state === 'used' || !p.state ? INK : DIM }); });
      wrap(det, w, F).forEach(function (s) { out.push({ s: s, fill: DIM }); });
      if (p.state === 'unused' && !/not (connected|in use)|unused/i.test(name + det)) out.push({ s: 'not in use', fill: DIM });
      if (cell.nolink) wrap('connection not known', w, F).forEach(function (s) { out.push({ s: s, fill: DIM }); });
      if (cell.tag && cell.g) wrap(cell.g.label, w, F, true).forEach(function (s) { out.push({ s: s, bold: true, fill: '#9a5b00' }); });
      var b = badge(p);
      if (b) out.push({ s: b, badge: true });
      return out;
    }
    function pillLines(cell, w) {
      var p = cell.p, s = cell.bus ? null : speed(p), out = wrap(slotRange(cell.m.map(function (q) { return str(q.slot); })), w, F, true)
        .map(function (t) { return { s: t, bold: true }; });
      if (s !== null) wrap(fmt(s) + (p === chip ? ' shared' : cell.m.length > 1 ? ' each' : ''), w, F).forEach(function (t) { out.push({ s: t }); });
      else if (p === chip) out.push({ s: 'shared' });
      return out;
    }

    // One attempt at the page, on a canvas of cw \u00d7 ch units.
    function layout(cw, ch, all, force) {
      var L = { ok: true }, M = 20, CHIPW = 196, MIN = 98, i;
      var regs = cpus.map(function () { return { top: [], bot: [] }; }), low = [], order = { gpu: 1, card: 2, other: 3, audio: 3, usb: 4, net: 5, sata: 6, nvme: 7 };
      cpus.forEach(function (c, ci) {
        var mine = parts.filter(function (p) { return cpuIdx(p) === ci; });
        var g = regs[ci], t = g.top = together(cellsOf(mine.filter(function (p) { return p.kind === 'ram'; }), all, groupOf, gi));
        g.gbs = speed({ speedGBs: c.ramGBs });
        g.bus = (t.length > 0 && g.gbs !== null) || (t.length > 1 && t.every(function (q) { return speed(q.p) !== null && speed(q.p) === speed(t[0].p); }));
        g.same = g.bus && t.length > 1 && t.every(function (q) { return q.m.length === 1 && !q.g && q.p.state === 'used' && q.p.upgrade !== 'soldered' && sig(q.p, -1) === sig(t[0].p, -1); });
        if (g.bus) t.forEach(function (q) { q.bus = true; });
        var b = cellsOf(mine.filter(function (p) { return p.kind !== 'ram'; }), all, groupOf, gi);
        b.forEach(function (c, j) {
          var cross = c.g && parts.some(function (q) { return groupOf(q) === c.g && cpuIdx(q) >= 0 && cpuIdx(q) !== ci; });
          var key = cross ? 9 : order[kindOf(c.p)] || 3;
          if (ci > 0) key = cross ? 0 : 10 - key;
          if (c.p === chip) key = cpus.length === 1 ? 2.5 : ci > 0 ? 11 : 0;
          c.key = key * 1000 + j;
        });
        b.sort(function (x, y) { return x.key - y.key; });
        regs[ci].bot = together(b);
      });
      var rest = parts.filter(function (p) { return cpuIdx(p) < 0; });
      var kids = rest.filter(function (p) { return chip && p !== chip && (p.parent === 'chipset' || (str(chip.id) && p.parent === chip.id)); });
      low = together(cellsOf(kids, all, groupOf, gi));
      var orphans = cellsOf(rest.filter(function (p) { return kids.indexOf(p) < 0 && p !== chip; }), all, groupOf, gi);
      orphans.forEach(function (c) { c.nolink = true; });
      low = low.concat(orphans);
      var chipLoose = chip && cpuIdx(chip) < 0;

      // widths
      function need(cells) { return cells.reduce(function (s, c) { return s + (c.p === chip ? CHIPW : MIN); }, 0); }
      function want(cells) { return cells.reduce(function (s, c) { return s + (c.p === chip ? CHIPW : 124); }, 0); }
      var minCpu = cpus.length > 1 ? 400 : 420, avail = cw - 2 * M;
      if (cpus.length > 2) minCpu = 268;
      var needs = regs.map(function (g) { return Math.max(minCpu, want(g.top), want(g.bot)); });
      var sum = needs.reduce(function (a, b) { return a + b; }, 0) || 1;
      if (cpus.length * minCpu > avail + 1) L.ok = false;
      var x = M;
      regs.forEach(function (g, gi) { g.x = x; g.w = avail * needs[gi] / sum; x += g.w; g.cx = g.x + g.w / 2; });

      function place(cells, x0, w, most) {
        var row = { cells: cells, stag: false }, cn = 0, chipIn = false;
        cells.forEach(function (c) { if (c.p === chip) chipIn = true; else cn++; });
        var left = w - (chipIn ? CHIPW : 0), cell = cn ? Math.min(most || 158, left / cn) : 0;
        if (cn && cell < MIN - 0.5) {
          if (cw < W - 1) L.ok = false;
          row.stag = true;
          cell = left / (cn + 1);
          if (2 * cell - 16 < 84) L.ok = false;
        }
        var used = cell * cn + (chipIn ? CHIPW : 0), px = x0 + (w - used) / 2, k = 0;
        cells.forEach(function (c) {
          if (c.p === chip) { c.x = px + (row.stag ? cell / 2 : 0) + 44; c.l = px; c.rr = px + CHIPW; c.sub = 0; px += CHIPW; return; }
          c.x = px + cell / 2; c.l = px; c.rr = px + cell; px += cell;
          c.sub = row.stag ? k++ % 2 : 0;
          c.tw = row.stag ? 2 * cell - 16 : cell - 12;
        });
        return row;
      }
      var tops = regs.map(function (g) { var t = place(g.top, g.x, g.w, g.same ? 104 : 0); if (g.same && !t.stag) {
        var tl = lines({ p: g.top[0].p, m: g.top }, g.w - 20), one = tl.filter(function (l) { return !l.badge; });
        t.title = [{ s: one.map(function (l) { return l.s; }).join(' \u00b7 '), bold: true, fill: INK }].concat(tl.filter(function (l) { return l.badge; }));
        if (tw(t.title[0].s, F, true) > g.w - 20) t.title = tl;
      } return t; });
      var bots = regs.map(function (g) { return place(g.bot, g.x, g.w); });
      var lowRow = place(low, M, avail);
      var flat = [];
      bots.forEach(function (b) { flat = flat.concat(b.cells); });

      // group frames where members sit side by side, otherwise a tag on each member
      var frames = [];
      function frame(cells, stag, where) {
        groups.forEach(function (g) {
          var idx = []; cells.forEach(function (c, j) { if (c.g === g) idx.push(j); });
          if (!idx.length) return;
          var total = parts.filter(function (p) { return groupOf(p) === g; }).length;
          var here = idx.reduce(function (s, j) { return s + cells[j].m.length; }, 0);
          var a = cells[idx[0]], b = cells[idx[idx.length - 1]];
          if (!stag && here === total && idx[idx.length - 1] - idx[0] === idx.length - 1 && where !== 'top') {
            frames.push({ g: g, a: a, b: b, where: where, t: wrap(g.label, b.rr - a.l - 14, F, true) });
          } else idx.forEach(function (j) { cells[j].tag = true; });
        });
      }
      tops.forEach(function (t) { frame(t.cells, t.stag, 'top'); });
      frame(flat, bots.some(function (b) { return b.stag; }), 'bot');
      frame(low, lowRow.stag, 'low');

      // measure
      function measure(rows) {
        var m = [null, null];
        rows.forEach(function (row) {
          row.cells.forEach(function (c) {
            c.s = shape(c.p); c.d = dims(c.s);
            c.t = row.title ? [] : lines(c, c.p === chip ? CHIPW - 92 : c.tw);
            c.pl = pillLines(c, c.p === chip ? 130 : Math.min(c.tw, 130));
            c.pw = c.pl.reduce(function (q, l) { return Math.max(q, tw(l.s, F, l.bold)); }, 0) + 10;
            var q = m[c.sub] = m[c.sub] || { p: 0, b: 0, t: 0 };
            q.p = Math.max(q.p, c.pl.length * 13 + 5);
            q.b = Math.max(q.b, c.d.h + 5 * copies(c.m.length));
            if (c.p !== chip) q.t = Math.max(q.t, (row.title || c.t).length * LH + 4);
          });
        });
        return m.filter(Boolean);
      }
      // wires: ports in the same order as the targets, nested lanes, so none cross
      function lanes(cells, hubX, hubHalf) {
        var c = cells.filter(function (q) { return !q.nolink && !(q.p === chip && chipLoose); }), cnt = c.length;
        c.forEach(function (q) { q.th = thick(speed(q.p)); });
        var mx = c.reduce(function (a, q) { return Math.max(a, q.th); }, 0);
        var gap = Math.min(Math.max(mx + 5, 12), cnt > 1 ? 2 * hubHalf / (cnt - 1) : 99), lf = [], rt = [];
        c.forEach(function (q, j) {
          q.port = hubX + (j - (cnt - 1) / 2) * gap;
          if (Math.abs(q.port - q.x) < 3) { q.port = q.x; q.lane = -1; } else (q.x < q.port ? lf : rt).push(q);
        });
        lf.forEach(function (q, j) { q.lane = j; });
        rt.reverse().forEach(function (q, j) { q.lane = j; });
        var k = Math.max(lf.length, rt.length);
        return { n: k, step: mx + 4, h: k ? (k - 1) * (mx + 4) + mx : 0 };
      }
      var mT = measure(tops), mB = measure(bots), mL = measure([lowRow]);
      function sumh(m) { return m.reduce(function (s, q) { return s + q.p + q.b + q.t + 8; }, 0); }
      var lT = tops.map(function (t, j) {
        var g = regs[j];
        if (!g.bus) return lanes(t.cells, g.cx, 52);
        var v = g.gbs !== null ? g.gbs : speed(t.cells[0].p), th = thick(v);
        t.cells.forEach(function (c) { c.th = Math.min(5, th); });
        return { bus: true, th: th, v: v, t: g.gbs !== null ? 'up to ' + fmt(v) + ' together' : fmt(v) + ' each', h: th + 26 };
      });
      var lB = bots.map(function (t, j) { return lanes(t.cells, regs[j].cx, 52); });
      var chipCell = flat.filter(function (c) { return c.p === chip; })[0];
      if (chip && !chipCell) {      // chipset with no known processor
        chipCell = { p: chip, m: [chip], g: null, x: cw / 2 - 40, sub: 0, nolink: true };
        chipCell.l = chipCell.x - 44; chipCell.rr = chipCell.l + CHIPW;
        var solo = { cells: [chipCell] };
        if (flat.length) { L.solo = true; }
        L.soloM = measure([solo])[0];
      }
      var lL = chipCell ? lanes(low, chipCell.x, 34) : { n: 0, step: 0, h: 0 };
      var linked = low.filter(function (c) { return !c.nolink; });
      if (chipCell && linked.length > 1) {
        lL = { bar: true, th: speed(chip) === null ? 1.2 : Math.max(3, thick(speed(chip))), t: 'Everything on this line shares ' + (speed(chip) === null ? 'one link' : fmt(speed(chip))) };
        lL.h = 17 + lL.th;
      }
      function maxh(a) { return a.reduce(function (s, q) { return Math.max(s, q.h); }, 0); }
      var fB = frames.filter(function (f) { return f.where === 'bot'; }).reduce(function (s, f) { return Math.max(s, f.t.length * LH + 6); }, 0);
      var fL = frames.filter(function (f) { return f.where === 'low'; }).reduce(function (s, f) { return Math.max(s, f.t.length * LH + 6); }, 0);
      var hasCpu = cpus.length > 0, cpuH = hasCpu ? 89 + (cpus.length > 2 ? 34 : 0) : 0, soloH = L.soloM ? L.soloM.p + L.soloM.b + 20 : 0;
      var total = sumh(mT) + maxh(lT) + cpuH + maxh(lB) + sumh(mB) + fB + soloH + lL.h + sumh(mL) + fL;
      var gaps = (mT.length ? 1 : 0) * 2 + (mB.length ? 2 : 0) + (mL.length ? 2 : 0);
      var spare = ch - total - gaps * 5;
      if (spare < 0) L.ok = false;
      if (!L.ok && !force) return null;
      var G = 5 + Math.max(0, Math.min(15, spare / Math.max(1, gaps)));
      var y = Math.max(0, (ch - total - gaps * G) / 2);

      // ---------- draw ----------
      var wires = '', blocks = '', labels = '', under = '';
      function wire(pts, q, col) {
        var p = q.p, sp = speed(p), c = p.state === 'unused' ? '#cbd5e1' : sp === null ? '#64748b' : col;
        wires += '<path d="M' + pts.map(function (a) { return r(a[0]) + ' ' + r(a[1]); }).join('L') + '" fill="none" stroke="' + c + '" stroke-width="' + r(q.th) +
          '" stroke-linejoin="round"' + (p.state === 'free' ? ' stroke-dasharray="7 4"' : '') + '/>';
      }
      function clean(pts) { return pts.filter(function (a, j) { return !j || Math.abs(a[0] - pts[j - 1][0]) > 0.05 || Math.abs(a[1] - pts[j - 1][1]) > 0.05; }); }
      function drawText(t, x0, y0, anchor) {
        t.forEach(function (l, j) {
          var yy = y0 + j * LH + 10.5;
          if (l.badge) {
            var w = tw(l.s, F - 0.5, true) + 10, bx = anchor === 'start' ? x0 : anchor === 'end' ? x0 - w : x0 - w / 2, unk = /not known/.test(l.s);
            labels += '<rect x="' + r(bx) + '" y="' + r(yy - 10) + '" width="' + r(w) + '" height="13.4" rx="3" fill="' + (l.s === 'FREE' ? GREEN : l.s === 'SOLDERED' ? RED : '#fff') +
              '" stroke="' + (unk ? '#94a3b8' : l.s === 'FREE' || /^usually/.test(l.s) ? GREEN : RED) + '" stroke-width=".9"' + (unk ? ' stroke-dasharray="2.5 2"' : '') + '/>' +
              text(bx + w / 2, yy + 0.4, l.s, { size: F - 0.5, bold: !unk, fill: unk ? DIM : /^(SOLDERED|FREE)$/.test(l.s) ? '#fff' : /^usually/.test(l.s) ? GREEN : RED });
          } else labels += text(x0, yy, l.s, { bold: l.bold, fill: l.fill, anchor: anchor || 'middle' });
        });
      }
      function pill(c, py) {
        if (!c.pl.length) return;
        var h = c.pl.length * 13 + 5, col = KIND[kindOf(c.p)][1];
        labels += '<rect x="' + r(c.x - c.pw / 2) + '" y="' + r(py) + '" width="' + r(c.pw) + '" height="' + h + '" rx="' + (c.pl.length > 1 ? 7 : 9) + '" fill="#fff" stroke="' + col + '" stroke-width=".9"' +
          (c.p.state === 'free' ? ' stroke-dasharray="3 2.4"' : '') + '/>';
        c.pl.forEach(function (l, j) { labels += text(c.x, py + 12.5 + j * 13, l.s, { bold: l.bold, fill: l.bold ? INK : DIM }); });
      }
      function body(c, by) {
        var k = kindOf(c.p), col = KIND[k][1], cp = copies(c.m.length), o = { pale: c.p.state === 'unused' };
        if (o.pale) blocks += '<g opacity=".45">';
        for (var j = cp; j >= 0; j--) blocks += block(c.s, c.x + 5 * j, by - 5 * j, col, {});
        if (o.pale) blocks += '</g>';
        if (gpuNo.has(c.p)) {
          var nums = c.m.map(function (q) { return gpuNo.get(q); });
          var lab = 'GPU' + nums[0] + (nums.length > 1 ? '\u2013' + nums[nums.length - 1] : '');
          if (nums[nums.length - 1] - nums[0] !== nums.length - 1) lab = 'GPU ' + nums.join(',');
          var gy = by - c.d.h + (c.s.a + c.s.b) / 4, gw = tw(lab, 12, true) + 8;
          if (c.s.t === 'gpu') labels += '<rect x="' + r(c.x - gw / 2) + '" y="' + r(gy - 7.5) + '" width="' + r(gw) + '" height="15" rx="4" fill="' + KIND.gpu[1] + '" stroke="#fff" stroke-width="1"/>';
          labels += text(c.x, gy + 4.2, lab, { bold: true, size: 12, fill: c.s.t === 'gpu' ? '#fff' : '#1e1b4b' });
        }
      }
      // rows below a hub
      function below(cells, m, hubBottom, y0, ln, fh, frameSet) {
        var tops2 = [], yy = y0;
        m.forEach(function (q) { tops2.push(yy); yy += q.p + q.b + q.t + 8; });
        cells.forEach(function (c) {
          var q = m[c.sub], py = tops2[c.sub], by = py + q.p + 6 + q.b, h = c.pl.length ? c.pl.length * 13 + 5 : 0, pt = py + q.p - h;
          c.by = by;
          if (c.port !== undefined) {
            var ly = ln.bar ? ln.y + ln.h - ln.th / 2 : c.lane < 0 ? pt : ln.y + c.th / 2 + c.lane * ln.step, col = KIND[kindOf(c.p)][1];
            var ps = ln.bar ? [[c.x, ly], [c.x, h ? pt : by + topAt(c.s, 0, c.m.length) + 3]] : [[c.port, hubBottom(c.port) - 4], [c.port, ly], [c.x, ly], [c.x, h ? pt : by + topAt(c.s, 0, c.m.length) + 3]];
            wire(clean(ps), c, col);
            if (h) wire([[c.x, pt + h], [c.x, by + topAt(c.s, 0, c.m.length) + 3]], c, col);
          }
          pill(c, pt); body(c, by);
          if (c.p === chip) drawText(c.t, c.x + c.d.w / 2 + 7, by - c.d.h / 2 - c.t.length * LH / 2, 'start');
          else drawText(c.t, c.x, by + 4);
        });
        frameSet.forEach(function (f) {
          var a = f.a, q = m[0], t = tops2[0] + q.p + 3, b = tops2[0] + q.p + 6 + q.b + q.t + f.t.length * LH + 5;
          under += '<rect x="' + r(a.l + 2) + '" y="' + r(t) + '" width="' + r(f.b.rr - a.l - 4) + '" height="' + r(b - t) + '" rx="7" fill="#fff8ec" stroke="#d9a04a" stroke-width="1"/>';
          f.t.forEach(function (s, j) { labels += text((a.l + f.b.rr) / 2, b - 6 - (f.t.length - 1 - j) * LH, s, { bold: true, fill: '#9a5b00' }); });
        });
        return yy + fh;
      }

      // memory row (mirrored: text on top, wire leaves underneath)
      if (mT.length) {
        var bases = [], ty = y;
        for (i = mT.length - 1; i >= 0; i--) { bases[i] = ty; ty += mT[i].p + mT[i].b + mT[i].t + 8; }
        var laneH = maxh(lT), laneBot = ty + G + laneH, cpuTop = laneBot + G;
        tops.forEach(function (row, ri) {
          var bus = lT[ri].bus ? lT[ri] : null, hx = regs[ri].cx, barY = ty + G + (bus ? bus.th / 2 : 0);
          if (bus) {
            var xs = row.cells.map(function (c) { return c.x; }).concat(hx), q0 = { p: { speedGBs: bus.v }, th: bus.th };
            wire([[Math.min.apply(null, xs) - 2.5, barY], [Math.max.apply(null, xs) + 2.5, barY]], q0, KIND.ram[1]);
            wire([[hx, barY], [hx, cpuTop + 89 + topAt(shape(cpus[ri], true), 0, 1) + 7]], q0, KIND.ram[1]);
            var bw = tw(bus.t, F, true) + 12, bt = barY + bus.th / 2 + 5;
            labels += '<rect x="' + r(hx - bw / 2) + '" y="' + r(bt) + '" width="' + r(bw) + '" height="18" rx="9" fill="#fff" stroke="' + KIND.ram[1] + '" stroke-width=".9"/>' + text(hx, bt + 12.8, bus.t, { bold: true });
          }
          if (row.title) drawText(row.title, (row.cells[0].x + row.cells[row.cells.length - 1].x) / 2, bases[0] + mT[0].t - 4 - row.title.length * LH);
          row.cells.forEach(function (c) {
            var q = mT[c.sub], by = bases[c.sub] + q.t + q.b, h = c.pl.length ? c.pl.length * 13 + 5 : 0, py = by + 6, ln = lT[ri];
            var s = shape(cpus[ri], true), end = cpuTop + 89 + topAt(s, c.port - regs[ri].cx, 1) + 7, col = KIND.ram[1];
            var ly = laneBot - c.th / 2 - c.lane * ln.step;
            var from = h ? py + h : by + botAt(c.s, 0) - 3;
            if (bus) wire([[c.x, from], [c.x, barY]], { p: { state: c.p.state, speedGBs: bus.v }, th: c.th }, col);
            else wire(clean([[c.x, from], [c.x, c.lane < 0 ? from : ly], [c.port, c.lane < 0 ? from : ly], [c.port, end]]), c, col);
            if (h) wire([[c.x, by + botAt(c.s, 0) - 3], [c.x, py]], bus ? { p: { state: c.p.state, speedGBs: bus.v }, th: c.th } : c, col);
            pill(c, py); body(c, by);
            drawText(c.t, c.x, by - c.d.h - 5 * copies(c.m.length) - 4 - c.t.length * LH);
          });
        });
        y = cpuTop;
      }
      // processors
      if (hasCpu) {
        var cb = y + 89, mid = cb - 37 - 8;
        cpus.forEach(function (c, ci) {
          var g = regs[ci], s = shape(c, true), last = ci === cpus.length - 1;
          blocks += block(s, g.cx, cb, CPUC, {});
          labels += text(g.cx, cb - s.h - 37 + 6, 'CPU' + (ci + 1), { bold: true, size: 17, fill: '#0b2a5e' });
          var many = cpus.length > 2, tw2 = many && !last ? g.w - 150 : g.w / 2 - 64 - (many ? 6 : 22), t = [];
          wrap(str(c.name) || 'Processor name not given', tw2, F + 1, true).forEach(function (l) { t.push({ s: l, bold: true }); });
          if (typeof c.cores === 'number' && c.cores > 0) t.push({ s: c.cores + (c.cores === 1 ? ' core' : ' cores'), fill: DIM });
          var b = badge(c, true); if (b) t.push({ s: b, badge: true });
          var leftSide = cpus.length === 2 && ci === 0;
          drawText(t, leftSide ? g.cx - 74 : g.cx + 74, many ? mid + 20 : mid - t.length * LH / 2, leftSide ? 'end' : 'start');
          if (!last && str(data.cpuLink)) {
            var x1 = g.cx + 64, x2 = regs[ci + 1].cx - 64, lt = wrap(data.cpuLink, x2 - x1 - 40, F, true), lx = many ? x1 + (x2 - x1) / 2 : (x1 + x2) / 2;
            var lw = lt.reduce(function (q, l) { return Math.max(q, tw(l, F, true)); }, 0) + 12, lh = lt.length * 13 + 6, ey = cb - 37 - 3;
            wires += '<path d="M' + r(x1) + ' ' + r(ey) + 'H' + r(lx - lw / 2) + 'M' + r(lx + lw / 2) + ' ' + r(ey) + 'H' + r(x2) + '" stroke="' + CPUC + '" stroke-width="5" fill="none"/>';
            labels += '<rect x="' + r(lx - lw / 2) + '" y="' + r(ey - lh / 2) + '" width="' + r(lw) + '" height="' + lh + '" rx="4" fill="#fff" stroke="' + CPUC + '"/>';
            lt.forEach(function (l, j) { labels += text(lx, ey - lh / 2 + 13 + j * 13, l, { bold: true, fill: '#0b2a5e' }); });
          }
        });
        y = cb + cpuH - 89;
      }
      // direct parts
      if (mB.length) {
        var y1 = y + G, yb = y1 + maxh(lB) + G, endY = yb;
        bots.forEach(function (row, ri) {
          var s = cpus[ri] ? shape(cpus[ri], true) : null, ln = lB[ri]; ln.y = y1;
          endY = Math.max(endY, below(row.cells, mB, function (px) { return y - cpuH + 89 + botAt(s, px - regs[ri].cx); }, yb, ln, fB,
            ri === 0 ? frames.filter(function (f) { return f.where === 'bot'; }) : []));
        });
        y = endY;
      }
      if (L.soloM) { y = below([chipCell], [L.soloM], null, y + 8, null, 0, []); }
      if (mL.length) {
        lL.y = y + G;
        if (lL.bar) {
          var ba = lL.y + lL.h - lL.th / 2, bx = linked.map(function (c) { return c.x; }).concat(chipCell.x), bq = { p: { speedGBs: chip.speedGBs }, th: lL.th };
          var x0 = Math.min.apply(null, bx), x9 = Math.max.apply(null, bx), wide = tw(lL.t, F) + 12, right = x9 - chipCell.x >= wide;
          wire([[chipCell.x, chipCell.by + botAt(chipCell.s, 0) - 4], [chipCell.x, ba]], bq, KIND.chipset[1]);
          wire([[x0 - lL.th / 2, ba], [x9 + lL.th / 2, ba]], bq, KIND.chipset[1]);
          labels += text(chipCell.x + (right || chipCell.x < cw / 2 ? 10 : -10), ba - lL.th / 2 - 5, lL.t, { fill: DIM, anchor: right || chipCell.x < cw / 2 ? 'start' : 'end' });
        }
        below(low, mL, function (px) { return chipCell.by + botAt(chipCell.s, px - chipCell.x); }, lL.y + lL.h + G, lL, fL,
          frames.filter(function (f) { return f.where === 'low'; }));
      }
      L.svg = under + wires + blocks + labels;
      return L;
    }

    // ---------- legend (only what is present) ----------
    var items = [], seen = {}, sp = [];
    if (cpus.length) items.push({ sw: CPUC, t: 'Processor' });
    parts.forEach(function (p) {
      var k = kindOf(p), s = speed(p);
      if (!seen[k]) { seen[k] = 1; items.push({ sw: KIND[k][1], t: KIND[k][0] }); }
      if (s !== null && sp.indexOf(s) < 0) sp.push(s);
    });
    cpus.forEach(function (c) { var v = speed({ speedGBs: c.ramGBs }); if (v !== null && sp.indexOf(v) < 0) sp.push(v); });
    function any(f) { return parts.some(f); }
    function viaCpu(p) { var i = p.kind === 'ram' ? cpuIdx(p) : -1; return i >= 0 && speed({ speedGBs: cpus[i].ramGBs }) !== null; }
    sp.sort(function (a, b) { return a - b; });
    if (sp.length > 1) items.push({ line: [thick(sp[0]), thick(sp[sp.length - 1])], t: 'Thicker wire = faster (' + fmt(sp[0]) + ' to ' + fmt(sp[sp.length - 1]) + ')' });
    if (any(function (p) { return speed(p) === null && !viaCpu(p); })) items.push({ line: [1.2], c: '#64748b', t: 'Thin grey wire = speed not known' });
    if (any(function (p) { return p.state === 'free'; })) items.push({ line: [3], dash: 1, t: 'Dashed = free, nothing in it' });
    if (any(function (p) { return p.state === 'unused'; })) items.push({ line: [3], c: '#cbd5e1', t: 'Pale = fitted, not in use' });
    var bs = parts.map(function (p) { return badge(p); }).concat(cpus.map(function (c) { return badge(c, true); }));
    if (bs.indexOf('SOLDERED') >= 0) items.push({ b: 'SOLDERED', t: 'Fixed to the board, cannot be swapped' });
    if (bs.indexOf('FREE') >= 0) items.push({ b: 'FREE', t: 'Nothing in it, as far as the scan can see' });
    if (bs.indexOf('usually replaceable') >= 0) items.push({ b: 'usually replaceable', t: 'Not proven by the scan' });
    if (bs.indexOf('partly replaceable') >= 0) items.push({ b: 'partly replaceable', t: 'See the upgrade list' });
    if (bs.indexOf('upgrade not known') >= 0) items.push({ b: 'upgrade not known', t: 'Check if it can be replaced' });
    var rows = [[]], lx = 0;
    items.forEach(function (it) {
      it.iw = it.sw ? 18 : it.line ? it.line.length * 24 + 4 : tw(it.b, 11, true) + 15;
      it.w = it.iw + tw(it.t, 11) + 16;
      if (lx + it.w > W - 100 && rows[rows.length - 1].length) { rows.push([]); lx = 0; }
      rows[rows.length - 1].push(it); lx += it.w;
    });
    if (!items.length) rows = [];
    var legH = rows.length * 19, legY = H - 24 - legH, foot = '';
    rows.forEach(function (row, ri) {
      var x = (W - row.reduce(function (s, it) { return s + it.w; }, -16)) / 2, yy = legY + ri * 19 + 13;
      row.forEach(function (it) {
        if (it.sw) foot += '<rect x="' + r(x) + '" y="' + r(yy - 9.5) + '" width="12" height="11" rx="2" fill="' + it.sw + '"/>';
        else if (it.line) it.line.forEach(function (t, j) { foot += '<path d="M' + r(x + j * 24) + ' ' + r(yy - 4) + 'h20" stroke="' + (it.c || DIM) + '" stroke-width="' + r(t) + '"' + (it.dash ? ' stroke-dasharray="5 3"' : '') + '/>'; });
        else {
          var so = /^(SOLDERED|FREE)$/.test(it.b), bc = /^(FREE|usually)/.test(it.b) ? GREEN : RED, un = /not known/.test(it.b);
          foot += '<rect x="' + r(x) + '" y="' + r(yy - 10) + '" width="' + r(it.iw - 5) + '" height="13.4" rx="3" fill="' + (so ? bc : '#fff') + '" stroke="' + (un ? '#94a3b8' : bc) + '"' + (un ? ' stroke-dasharray="2.5 2"' : '') + '/>' +
            text(x + (it.iw - 5) / 2, yy + 0.4, it.b, { size: 11, bold: !un, fill: so ? '#fff' : un ? DIM : bc });
        }
        foot += text(x + it.iw, yy, it.t, { size: 11, anchor: 'start', fill: DIM });
        x += it.w;
      });
    });
    var ny = legY - 38, cnt = [cpus.length + (cpus.length === 1 ? ' processor' : ' processors'), parts.length + (parts.length === 1 ? ' part' : ' parts')].join(' \u00b7 '), title = wrap(str(data.board) || 'Computer wiring', W - 260, 19, true);
    if (rows.length) foot = '<rect x="36" y="' + (legY - 6) + '" width="' + (W - 72) + '" height="' + (legH + 12) + '" rx="7" fill="#f8fafc" stroke="#cbd5e1"/>' + foot;
    foot = '<rect x="180" y="' + ny + '" width="' + (W - 360) + '" height="23" rx="5" fill="#fff7e0" stroke="#e0a92e"/>' + text(W / 2, ny + 15.6, NOTICE, { size: 12, bold: true, fill: '#6b4700' }) + foot;
    var head = '';
    title.forEach(function (t, j) { head += text(36, 32 + j * 22, t, { size: 19, bold: true, anchor: 'start' }); });
    head += text(W - 36, 32, cnt, { anchor: 'end', fill: DIM }) + '<rect x="36" y="' + (19 + title.length * 22) + '" width="' + (W - 72) + '" height="1" fill="#cbd5e1"/>';
    // one plain sentence: what is free
    var free = {}, ram = parts.filter(function (p) { return p.kind === 'ram'; }), say = [];
    parts.forEach(function (p) { if (p.state === 'free' && p.upgrade !== 'soldered') free[kindOf(p)] = (free[kindOf(p)] || 0) + 1; });
    var word = { ram: ['memory slot', 'memory slots'], gpu: ['card slot', 'card slots'], card: ['card slot', 'card slots'], nvme: ['NVMe slot', 'NVMe slots'], sata: ['SATA port for a drive', 'SATA ports for drives'], net: ['network port', 'network ports'], usb: ['USB or Thunderbolt port', 'USB or Thunderbolt ports'], audio: ['sound port', 'sound ports'], chipset: ['slot', 'slots'], other: ['slot', 'slots'] };
    if (free.gpu) { free.card = (free.card || 0) + free.gpu; delete free.gpu; }
    ['ram', 'card', 'nvme', 'sata', 'net', 'usb', 'audio', 'other'].forEach(function (k) { if (free[k]) say.push(free[k] + ' ' + word[k][free[k] > 1 ? 1 : 0]); });
    var plain = say.length ? 'Free: ' + say.join(', ') + '.' : 'No free slot was found.';
    if (ram.length && !free.ram && !data.quiet) plain += ram.every(function (p) { return p.upgrade === 'soldered'; }) ? ' The memory is soldered, so it cannot be upgraded.' : ram.every(function (p) { return p.upgrade === 'replaceable'; }) ? (ram.length === 1 ? ' The only memory slot is' : ram.length === 2 ? ' Both memory slots are' : ' All ' + ram.length + ' memory slots are') + ' full, so more memory means swapping ' + (ram.length === 1 ? 'the stick.' : 'sticks.') : '';
    if (parts.length) { head += text(36, 38 + title.length * 22, plain, { size: 13, bold: true, anchor: 'start', fill: GREEN }); }
    var y0 = 48 + title.length * 22, area = ny - 8 - y0, res = null, k = 1;
    // small computers are drawn larger; full detail first, then collapse identical parts, only then make the drawing smaller
    [[1.3, 0.93, false], [1, 0.93, true], [0.92, 0.84, false], [0.92, 0.3, true]].some(function (q) {
      for (k = q[0]; k >= q[1] - 1e-6; k -= 0.01) if ((res = layout(W / k, area / k, q[2]))) return true;
      return false;
    });
    if (!res) res = layout(W / k, area / k, true, true);
    var U = 0.75;
    return '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 842 595" width="297mm" height="210mm" font-family="Arial, Helvetica, \'Liberation Sans\', sans-serif" role="img" aria-label="' +
      esc(data.board || 'Computer wiring') + '" data-scale="' + r(k * 100) + '"><defs><linearGradient id="mbMetal" x1="0" y1="0" x2="1" y2="1"><stop offset="0" stop-color="#f6f8fa"/><stop offset=".45" stop-color="#cdd5de"/><stop offset=".6" stop-color="#e9edf2"/><stop offset="1" stop-color="#b3bfcc"/></linearGradient></defs><rect width="842" height="595" fill="#fff"/>' +
      toPage(head + foot, U, 0) + toPage(res.svg, U * k, U * y0) + '</svg>';
  }
  root.drawWiring = drawWiring;
})(typeof window !== 'undefined' ? window : globalThis);
</script>
<script>
(function(){
var get=function(i){return document.getElementById(i).textContent.replace(/<\\\//g,'</').replace(/\r/g,'')};
var esc=function(s){return String(s==null?'':s).replace(/&/g,'&amp;').replace(/</g,'&lt;').replace(/>/g,'&gt;').replace(/"/g,'&quot;')};
var F={},order=['machine','os','cpu','ram','ramtotal','gpu','slot','disk','share','upgrade'];order.forEach(function(k){F[k]=[]});
get('facts').split('\n').forEach(function(l){var f=l.split('\t');if(F[f[0]])F[f[0]].push(f)});
var out=[],w=function(s){out.push(s)},M=F.machine[0]||[],O=F.os[0]||[],T=F.ramtotal[0]||[];
var lanes=function(n,g){return n?n+(n==1?' lane':' lanes')+(g?', PCIe '+g+'.0':''):(g&&/[A-Za-z]/.test(g)?g:'')};
var gpuAt={},gpuIn=[];F.gpu.forEach(function(g){if(g[6])gpuAt[g[6]]=g;else gpuIn.push(g)});
var what=function(s){var g=gpuAt[s[1]];return g?g[2]+(g[3]?', '+g[3]+' GB':''):s[6]};
var gen=function(s){var g=gpuAt[s[1]],a=s[5],b=g?g[9]:s[8];return b&&(!a||+b<+a)?b:a};
var cls=function(t){return !t||/not connected$/.test(t)?' free':/^not known/.test(t)?' unk':''};
var ramText=function(r){return r[7]=='empty'?'free':(r[2]?r[2]+' GB ':'')+(r[3]||'')+(r[4]?'-'+r[4]:'')+(r[7]=='soldered'?', soldered':'')};
var empty=function(s){return s[2]=='USB'?'nothing plugged in':'free'};
var slotBox=function(s){var t=what(s);return '<div class="box'+cls(t)+'"><b>'+esc(s[1])+'</b>'+esc(t||empty(s))+'<small>'+esc((s[2]=='PCIe'||s[2]=='NVMe')?lanes(s[7]||s[4],gen(s)):lanes('',s[5]))+'</small></div>'};
var ramBox=function(r){return '<div class="box'+(r[7]=='empty'?' free':'')+'"><b>'+esc(r[1])+'</b>'+esc(ramText(r))+'</div>'};
var sataShort=function(list){var o=[],n=0,cp='';list.forEach(function(s){if(s[2]=='SATA'&&!s[6]){n++}else o.push(s)});if(n)o.push(['slot',n+' SATA '+(n==1?'port':'ports'),'SATA','','','','']);return o};
var grid=function(n,max){var c=Math.max(n,3);if(n>max){for(c=max;c>3&&n%c;c--){}if(n%c)c=max}return ' style="grid-template-columns:repeat('+c+',minmax(0,1fr))"'};
/* title and slots */
w('<h1>'+esc(M[2]||'Computer')+'</h1><div class="sub">'+esc([M[1]!='unknown'?M[1]:'',M[6],M[4]?'board '+M[4]:'',O[1]].filter(Boolean).join(' \u00b7 '))+'</div>');
w('<p class="warn">This report can be wrong, because some computers report wrong facts about themselves. Check your exact model before you buy anything.</p>');
w('<h2>What is in every slot</h2><p class="hint key"><span><i style="background:#d3e5f7;border:1.3px solid #1f5fa8"></i>used</span><span><i style="border:1.3px dashed #7b8594"></i>free</span><span><i style="background:#fdf1dd;border:1.3px dashed #b06a14"></i>not known</span>'+(F.cpu.length>1?'The number after the letter is the processor it belongs to.':'')+'</p>');
var row=function(n,h,sub){if(h.length)w('<div class="row"><b>'+esc(n)+'<small>'+esc(sub||'')+'</small></b><div class="chips"'+grid(h.length,6)+'>'+h.join('')+'</div></div>')};
var uf=function(a,e){var f=a.filter(e).length;return (a.length-f)+' used, '+f+' free'};
row('Processors',F.cpu.map(function(c){return '<div class="box"><b>CPU'+esc(c[1])+'</b>'+esc(c[2])+'<small>'+esc(c[3]?c[3]+' cores':'')+'</small></div>'}));
row('RAM',F.ram.map(ramBox),F.ram.some(function(r){return r[7]=='soldered'})?'soldered':F.ram.length?uf(F.ram,function(r){return r[7]=='empty'}):'');
['PCIe','NVMe','SATA','Thunderbolt','Network','USB'].forEach(function(k){var a=F.slot.filter(function(s){return s[2]==k}),q=a.some(function(s){return /^not known/.test(s[6])});
 row(k,sataShort(a).map(slotBox),(k=='USB'||k=='Network'||q)?'':uf(a,function(s){return !s[6]}))});
row('Graphics inside the processor',gpuIn.map(function(g){return '<div class="box"><b>GPU '+esc(g[1])+'</b>'+esc(g[2])+'<small>'+(g[12]=='yes'?'uses the RAM':esc(g[3]?g[3]+' GB':''))+'</small></div>'}));
var inl=function(s){return esc(s).replace(/`([^`]+)`/g,'<code>$1</code>').replace(/\*\*([^*]+)\*\*/g,'<b>$1</b>')};
var sh0=get('report').split('\n## In short\n')[1];if(sh0)w('<h2>In short</h2><ul class="two">'+sh0.split('\n## ')[0].split('\n').filter(function(x){return /^- /.test(x)}).map(function(x){return '<li>'+inl(x.slice(2))+'</li>'}).join('')+'</ul>');
/* from the scan to the drawing; what the scan doesn't know stays unknown */
var wiringData=function(){
var U={},rate=[0,.25,.5,.985,1.969,3.938,7.56],parts=[],cp=F.cpu.length?F.cpu:[['cpu','1','Processor']],mac=/^Apple/.test(M[2]||''),desk=M[1]=='desktop'&&!mac,fixed=M[1]=='laptop'||mac&&!/Mac Pro/.test(M[2]);
F.upgrade.forEach(function(u){U[u[1]]=[u[2],u[3]||'']});var quiet=!F.upgrade.length;
var up=function(k){return quiet?'replaceable':U[k]?U[k][0]:'unknown'};
var pcie=function(n,g){return +n&&rate[+g]?Math.round(n*rate[+g]*10)/10:null};
var bits=function(t){var m=/([\d.]+) ?([GM])(?:b|bit)?(?:\/s|ps)/i.exec(t||'');return m?m[1]*(m[2]=='M'?.001:1):0};
var cut=function(t){return t.replace(/[,-]?\s*(SXM\d-|PCIE-)?\d+(\.\d+)? ?[GT]B$/i,'').trim()};
var size=function(n){return n?(n>=1000?Math.round(n/100)/10+' TB':n+' GB'):''};
var diskAt={};F.disk.forEach(function(d){if(d[5]&&!/^RAID|Fusion/.test(d[4]))diskAt[d[5]]=d});
var gmem=function(g){var m=g[3]?[0,g[3]]:new RegExp('\n- GPU '+g[1]+': [^\n]*?, ([0-9.]+) GB').exec(get('report'));return m?m[1]+' GB':''};
var sata=0;F.slot.forEach(function(s){if(s[2]=='SATA'&&!sata)sata=bits(s[5])});
F.ram.forEach(function(r){var e=r[7]=='empty',s=r[7]=='soldered';parts.push({id:r[1],kind:'ram',slot:r[1],name:e?'Free RAM slot':(r[2]?r[2]+' GB ':'')+(r[3]||'RAM')+(r[4]?'-'+r[4]:''),detail:e?'':T[4]=='yes'?'ECC':'',parent:'c'+(r[5]||1),state:e?'free':'used',chip:s,upgrade:s?(quiet?'replaceable':'soldered'):e?'replaceable':up('RAM')=='partly'?'replaceable':up('RAM')})});
if(!F.ram.length&&T[1])parts.push({id:'ram',kind:'ram',slot:'',name:T[1]+' GB RAM',detail:'',parent:'c1',state:'used',upgrade:up('RAM')});
F.slot.forEach(function(s){
 if(s[2]=='PCIe port')return;
 var k=s[2],g=gpuAt[s[1]],t=what(s)||'',free=!s[6]&&!g,off=/not connected$/.test(t),p={id:s[1],slot:s[1],name:t,detail:'',parent:s[9]=='chipset'?'chipset':'c'+(s[3]||1),state:free?'free':off?'unused':'used',speedGBs:null,upgrade:'replaceable'},m;
 if(/^not known/.test(t)){p.name='Not known';p.detail='see the list'}
 if(k=='PCIe'||k=='NVMe')p.speedGBs=free?pcie(s[4],s[5]):pcie(s[7]||s[4],gen(s));
 else if(k=='SATA')p.speedGBs=(bits(s[5])||sata)/10||null;
 else p.speedGBs=bits(s[5])/8||null;
 if(k=='PCIe'){p.kind=g?'gpu':'card';if(g){p.name=cut(g[2]);p.detail=gmem(g)}else if(free)p.name='Free PCIe'+(s[5]?' '+s[5]+'.0':'')+(s[4]?' x'+s[4]:'');if(!free&&fixed){p.upgrade='unknown';p.fixed=quiet;p.chip=1}}
 else if(k=='NVMe'||k=='SATA'){p.kind=k.toLowerCase();var d=diskAt[s[1]];
  if(free)p.name='Free '+k+(k=='SATA'?' port':' slot');
  else{m=/([\d.]+) ?([GT])B$/.exec(t);p.name=cut(t)||t;p.detail=(d&&+d[3]?size(+d[3]):m?size(m[1]*(m[2]=='T'?1000:1)):'')+(d&&/HDD/.test(d[4])||/HDD/.test(t)?' hard disk':'');
   p.chip=up('SSD')=='soldered'&&k=='NVMe';var hd=/hard disk/.test(p.detail),x=hd&&U['hard disk']?up('hard disk'):up('SSD');
   if(!quiet&&k=='SATA'&&!mac&&x!='soldered')x='replaceable';
   if(!quiet&&k=='NVMe'&&x!='replaceable'&&x!='soldered'&&x!='partly')x=x=='usually'||desk&&!/look up the exact model/.test((U.SSD||[])[1]||'')?'usually':'unknown';
   p.upgrade=x}}
 else if(k=='Network'){p.kind='net';m=/^(.*?), (in use|not connected)$/.exec(t);if(m){p.name=m[1];p.detail=m[2]}
  p.chip=!free&&!/ on USB/.test(t)&&(fixed||/Wi-?Fi/i.test(t));if(p.detail=='in use')p.detail='';
  p.name=p.name.replace(/^Wi-Fi, (?=.*Wi-?Fi)/,'').replace(/(\d)\(/,'$1 (').replace(/ \S*\*.*$/,'').replace(/\/[\w\/-]+/,'').replace(/ PCI Express| Controller| Network Adapter| Connection/g,'').replace(/ on USB$/,function(){p.detail='on USB';return ''});
  if(free)p.name='Free network port';p.upgrade=quiet?'replaceable':/Wi-?Fi|wireless/i.test(t)?up('Wi-Fi card'):'replaceable'}
 else{p.kind='usb';if(free)p.name=k=='USB'?'Free USB':'Free '+k+' port';if(!p.speedGBs)p.detail=s[5]||''}
 parts.push(p)});
gpuIn.forEach(function(g){var c=g[12]=='yes';parts.push({id:'g'+g[1],kind:'gpu',slot:c?'Inside the processor':'',name:cut(g[2]),detail:c?'uses the RAM':gmem(g),parent:'c'+(g[5]||1),state:'used',upgrade:c?'inside':quiet?'replaceable':'unknown'})});
var link=F.share.filter(function(x){return /^chipset/.test(x[1])})[0],on=parts.filter(function(p){return p.parent=='chipset'})[0],usb=link&&/USB/.test(link[3]||'');
F.disk.forEach(function(d,i){if(d[6]=='external'||d[7]=='external'){parts.push({id:'x'+i,kind:'usb',slot:/USB/.test(d[4])?'USB':'',name:'External drive',detail:size(+d[3]),parent:usb?'chipset':'',state:'used',upgrade:'replaceable'});on=on||usb}});
if(on||link){var cs=F.slot.filter(function(s){return s[9]=='chipset'&&s[2]!='PCIe port'})[0];parts.push({id:'chipset',kind:'chipset',slot:'',name:'Chipset',detail:'',parent:'c'+(cs&&cs[3]||1),state:'used',speedGBs:link&&+link[2]||null,upgrade:'soldered',fixed:1})}
var groups=F.disk.filter(function(d){return /RAID|Fusion/.test(d[4])&&/ \+ /.test(d[5]||'')}).map(function(d){return {label:d[4]+', '+size(+d[3]),members:d[5].split(' + ')}});
var qp=F.share.filter(function(x){return /between the processors/.test(x[1])})[0],lk=qp?qp[1].replace(/ between the processors/,''):cp.length>1?'link not known':'';
if(qp&&qp[2])lk+=', '+qp[2]+' GB/s';
else{var q=/^(\d) QPI/.exec(lk);if(q&&/E5-26(43|[5-9]\d)L?[AW]? v[34]/.test(cp[0][2]))lk+=', up to '+Math.round(q[1]*192)/10+' GB/s each way'} /* Intel: 9.6 GT/s, 2 bytes at a time */
return {board:M[2]||'Computer',quiet:quiet,cpuLink:lk,groups:groups,parts:parts,cpus:cp.map(function(c){
 return {id:'c'+c[1],name:c[2],cores:+c[3]||0,ramGBs:+T[3]||null,upgrade:quiet?'replaceable':/^Apple/.test(c[2])?'soldered':desk&&/Xeon.* E5-\d{4}|Core i[3579]-\d{4,5}(K|KF|KS|F|S|T|X)?( |$)|Ryzen \d \d{4}(X|X3D|G|GE|F|XT)?( |$)/.test(c[2])?'replaceable':'unknown'}})}};
/* wiring: the drawing, or plain boxes if it can't be made */
out.unshift('<div class="p1">');w('</div>');var at=out.length;try{var pic=window.drawWiring(wiringData());if(/NaN|undefined/.test(pic))throw 0;w('<div class="draw"><h2>How it is wired</h2>'+pic+'</div>')}catch(e){out.length=at;
w('<h2 class="pb">How it is wired</h2><p class="hint">Thicker lines have more lanes. Dashed boxes are free.</p><div class="cpus">');
var kid=function(h,n,f){return '<div class="kid"><div class="wire'+(f?' f':'')+'" style="width:'+(n>=16?9:n>=8?6:n>=4?4:2)+'px"></div>'+h+'</div>'};
var big=F.cpu.length>1?4:6;
(F.cpu.length?F.cpu:[['cpu','1','Processor','','','','','','']]).forEach(function(c){
 var mine=function(s){return (s[3]||'1')==c[1]&&s[2]!='PCIe port'},all=F.slot.filter(mine),own=sataShort(all.filter(function(s){return s[9]!='chipset'})),chip=sataShort(all.filter(function(s){return s[9]=='chipset'}));
 var ram=F.ram.filter(function(r){return (r[5]||'1')==c[1]});
 w('<div class="cpu">'+(ram.length?'<div class="kids"'+grid(ram.length,big)+'>'+ram.map(function(r){return '<div class="kid">'+ramBox(r)+'<div class="wire'+(r[7]=='empty'?' f':'')+'"></div></div>'}).join('')+'</div>':''));
 w('<div class="cpuname"><b>'+esc(c[2])+'</b>'+esc([c[3]?c[3]+' cores':'',T[3]?'RAM up to '+T[3]+' GB/s in theory':''].filter(Boolean).join(', '))+'</div>');
 if(own.length)w('<div class="kids"'+grid(own.length,big)+'>'+own.map(function(s){return kid(slotBox(s),+(s[7]||s[4]||1),!s[6])}).join('')+'</div>');
 if(chip.length){var sh=F.share.filter(function(x){return /^chipset/.test(x[1])})[0];w('<div class="kid" style="max-width:none;margin-top:6px"><div class="wire" style="width:4px"></div><div class="chipset" style="width:100%"><b>Chipset: everything here shares one link'+(sh&&sh[2]?' of '+esc(sh[2])+' GB/s':'')+'</b><div class="chips"'+grid(chip.length,big==4?3:6)+'>'+chip.map(slotBox).join('')+'</div></div></div>')}
 w('</div>')});
w('</div>');if(F.cpu.length>1){var l=F.share.filter(function(x){return /between the processors/.test(x[1])})[0];w('<div class="link">\u2194 '+esc(l?l[1]:'link between the processors')+(l&&l[2]?', '+esc(l[2])+' GB/s':'')+'</div>')}
}
w('<div class="rest">');
/* lane map: only slots whose lane count was read */
var LS=F.slot.filter(function(s){return (s[2]=='PCIe'||s[2]=='NVMe'||s[2]=='Network'||s[2]=='PCIe port')&&+s[4]>0&&s[9]!='chipset'});
if(LS.some(function(s){return s[2]!='Network'})){w('<h2>Lane map</h2><p class="hint key"><span><i style="background:#1f5fa8"></i>lane in use</span><span><i style="background:#d3e5f7;border:1.3px solid #1f5fa8"></i>belongs to this port, but not used</span><span><i style="border:1.3px dashed #7b8594"></i>free</span>One small bar is one PCIe lane straight to the processor.</p>');
 (F.cpu.length?F.cpu:[['cpu','1','Processor']]).forEach(function(c){var a=LS.filter(function(s){return (s[3]||'1')==c[1]});if(!a.length)return;var u=0,h=a.map(function(s){
  var n=Math.min(+s[4],32),t=what(s),free=cls(t)==' free',k=free?0:Math.min(+s[7]||n,n),b='';u+=k;for(var i=0;i<n;i++)b+='<i'+(free?' class="e"':i<k?'':' class="i"')+'></i>';
  return '<div class="lg" style="width:'+Math.max(n*10,90)+'px"><div class="ls">'+b+'</div><b>'+esc(s[2]=='PCIe port'?'Port without a card':s[1])+'</b>'+esc(t||'free')+' <small>'+(free?n+' free':k<n?k+' of '+n+' used':n+' used')+'</small></div>'}).join('');
  w('<div class="lm"><b>CPU'+esc(c[1])+'<small>'+u+(u==1?' lane':' lanes')+' in use</small></b><div class="lanes">'+h+'</div></div>')});
 w('<p class="hint">Read from the computer. A port without a card may have no slot on the board, or lead to the chipset. Slots behind one switch chip share its lanes.</p>')}
/* the rest comes from the text report */
var skip={'In short':1,'Slots and ports: used and free':1,'How it is wired':1},on=false,h2='',li=false,tb=false,pre=false,ai='';
var close=function(){if(li){w('</ul>');li=false}if(tb){w('</table>');tb=false}};
get('report').split('\n').forEach(function(s){
 if(/^\*\*For the AI reading this/.test(s))ai=s;
 if(/^```/.test(s)){pre=!pre;if(on)w(pre?'<pre>':'</pre>');return}
 if(pre){if(on)w(esc(s));return}
 if(/^## /.test(s)){close();var h=s.slice(3);on=!skip[h];h2=h;if(on)w('<h2>'+esc(h)+'</h2>');return}
 if(!on)return;
 if(/^\|/.test(s)){if(/^\|[-| ]+\|$/.test(s))return;var c=s.replace(/^\|/,'').replace(/\|\s*$/,'').split('|').map(function(x){return x.trim()}),t=tb?'td':'th';if(!tb){close();w('<table>');tb=true}w('<tr>'+c.map(function(x){return '<'+t+'>'+inl(x)+'</'+t+'>'}).join('')+'</tr>');return}
 if(/^- /.test(s)){if(!li){close();w(h2=='Software'?'<ul class="two">':'<ul>');li=true}w('<li>'+inl(s.slice(2))+'</li>');return}
 close();if(s.trim())w('<p>'+inl(s)+'</p>')});
close();w('<p class="foot">'+inl(ai)+'</p><p class="foot">Machine Blueprint 0.9.0. It never goes online and never updates itself. This report can be wrong: check the maker\'s manual before you buy parts.</p>');
w('</div>');document.getElementById('m').innerHTML=out.join('');
/* leave out table columns that hold nothing, like CUDA on a Mac */
[].forEach.call(document.querySelectorAll('table'),function(t){var R=[].slice.call(t.rows);if(R.length<2)return;for(var c=R[0].cells.length-1;c>0;c--)if(R[0].cells[c].textContent&&R.slice(1).every(function(x){return !x.cells[c]||!x.cells[c].textContent.trim()}))R.forEach(function(x){if(x.cells[c])x.deleteCell(c)})});
/* paper: wide tables go over both columns, then page 1 and the text pages get the size that fills whole pages best */
(function(){var m=document.getElementById('m'),r=m.querySelector('.rest'),p=m.querySelector('.p1'),W=1016,H=712;if(!r)return;
[].forEach.call(r.querySelectorAll('table'),function(t){if(t.rows[0].cells.length<6)return;var d=document.createElement('div'),h=t.previousElementSibling;d.className='span';t.parentNode.insertBefore(d,t);if(h&&h.tagName=='H2')d.appendChild(h);d.appendChild(t)});
function tall(e,z){e.style.width=W/z+'px';var h=e.offsetHeight*z;e.style.width='';return h}
m.classList.add('paper');var z,b=0,best=9;
if(p){for(z=1.12;z>.7;z-=.02)if(tall(p,z)<=H){p.style.setProperty('--fit',z.toFixed(2));break}}
for(z=1.1;z>.85;z-=.02){var n=tall(r,z)/H*1.09,e=Math.ceil(n)-n+Math.abs(z-1)*.6+Math.ceil(n)*.3;if(e<best){best=e;b=z}}
r.style.setProperty('--fit2',b.toFixed(2));m.classList.remove('paper')})();
document.title='Blueprint: '+(M[2]||'computer')})();
</script></body></html>

MACHINE_PROFILE_PAGE
}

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
