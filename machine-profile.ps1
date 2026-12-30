# machine-profile.ps1, version 0.1.0 (Windows 10 and 11)
# Tells an AI (or you) everything about this computer: what is wired to what, which slots are used or free,
# the hardware, the system, the software, and which local AI models it can run.
#
# FOR THE PERSON: copy this one file to the Windows PC, open your AI agent there and say:
#   "Run machine-profile.ps1 and use the result as the facts about this computer."
# FOR THE AI: run   powershell -NoProfile -ExecutionPolicy Bypass -File machine-profile.ps1   and read everything it prints.
#   -Facts prints the raw facts (one per line, TAB separated), -NoFile does not save the copy,
#   -Pdf writes machine-profile.html and machine-profile.pdf (a drawing for people) instead of printing the report. Don't fill gaps by guessing.
#
# Safe to run: it only reads. No admin rights, no internet, nothing gets installed or changed. It leaves out names, serial
# numbers and network addresses. The only thing it writes is machine-profile.md in the folder you run it from; with -Pdf the
# .html and .pdf instead, printed by a browser that is already installed.
# Copyright (C) 2026 grootbaeee. Free software under the GNU General Public License, version 3 or later.
# It comes with ABSOLUTELY NO WARRANTY. License text: https://www.gnu.org/licenses/gpl-3.0.html
param([switch]$Facts, [switch]$NoFile, [switch]$Pdf, [switch]$Page, [switch]$NoUpgrade)

# ===================== TABLE OF GRAPHICS CHIPS =====================
$GpuTable = @'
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
'@ -split "`r?`n"

$BoardTable = @'
huananzhi.*x99-t8d|256|8|the maker's manual
'@ -split "`r?`n"

# ===================== WINDOWS =====================
# Reads WMI, the registry and a few standard tools. Works in Windows PowerShell 5.1 and PowerShell 7; no admin rights needed.
# Get-MachineFacts returns the facts, one per line, fields separated by TAB. Nothing runs when this file is loaded.

function WinNum($v, $digits = 0) {   # a number with a dot, whatever the Windows language is
  if ($null -eq $v -or "$v" -eq '') { return '' }
  return ([math]::Round([double]$v, $digits, [MidpointRounding]::AwayFromZero)).ToString('0.####', [Globalization.CultureInfo]::InvariantCulture)
}
function WinAdd {   # adds one fact line
  $f = foreach ($a in $args) { ("$a" -replace '[\t\r\n]+', ' ').Trim() }
  $script:WinOut.Add(($f -join "`t"))
}
function WinLetter([int]$n) { $s = ''; while ($n -gt 0) { $n--; $s = [string][char](65 + $n % 26) + $s; $n = [math]::Floor($n / 26) }; return $s }
function WinReal($s) { $t = "$s".Trim(); return -not ($t -eq '' -or $t -match '^(to be filled|default string|system manufacturer|system product name|system version|system sku|sku$|not applicable|not specified|none$|n/a$|oem$|invalid|unknown|type1|0123456789|x+$|0+$)' -or $t -match 'o\.e\.m\.') }
function WinClean($s) { return ("$s" -replace '\((R|TM|C)\)', '' -replace ' @ .*', '' -replace '\bCPU\b', '' -replace '\d+(st|nd|rd|th) Gen ', '' -replace ' (with|w/) Radeon.*', '' -replace ' \d+-Core Processor.*', '' -replace ' Processor\s*$', '' -replace '\s+', ' ').Trim() }
function WinLane($gen) { switch ("$gen") { '1' { 0.25 } '2' { 0.5 } '3' { 0.985 } '4' { 1.969 } '5' { 3.938 } '6' { 7.56 } default { 0 } } }
function WinMin($a, $b) { if (-not $a) { return $b }; if (-not $b) { return $a }; return [math]::Min([int]$a, [int]$b) }

function WinCim($class, $filter) {   # all objects of a WMI class, or nothing
  try { if ($filter) { return @(Get-CimInstance -ClassName $class -Filter $filter -OperationTimeoutSec 10 -ErrorAction Stop) } else { return @(Get-CimInstance -ClassName $class -OperationTimeoutSec 10 -ErrorAction Stop) } } catch { return @() }
}
function WinReg($path) { try { return Get-ItemProperty -Path $path -ErrorAction SilentlyContinue } catch { return $null } }

function WinStop($p) {   # ends a program that does not answer, with everything it started
  try { if ($PSVersionTable.PSVersion.Major -ge 7) { $p.Kill($true) } else { & "$env:SystemRoot\System32\taskkill.exe" /T /F /PID $p.Id 2>&1 | Out-Null } } catch { }
  try { if (-not $p.WaitForExit(1000)) { $p.Kill() } } catch { }
}

function WinRun($file, $arguments, $ms = 5000) {   # runs a program and returns its text; gives up after $ms
  if ($script:WinClock.Elapsed.TotalSeconds -gt 25) { $script:WinNoAnswer = $true; return '' }
  $p = $null
  try {
    $i = New-Object System.Diagnostics.ProcessStartInfo
    if ($file -match '\.(cmd|bat)$') { $i.FileName = "$env:SystemRoot\System32\cmd.exe"; $i.Arguments = '/d /c ""' + $file + '" ' + $arguments + '"' } else { $i.FileName = $file; $i.Arguments = $arguments }
    $i.UseShellExecute = $false; $i.CreateNoWindow = $true; $i.RedirectStandardOutput = $true; $i.RedirectStandardError = $true; $i.RedirectStandardInput = $true
    $p = [System.Diagnostics.Process]::Start($i); $p.StandardInput.Close()
    $a = $p.StandardOutput.ReadToEndAsync(); $b = $p.StandardError.ReadToEndAsync()
    if (-not $p.WaitForExit($ms)) { $script:WinNoAnswer = $true; WinStop $p; return '' }
    $t = ''; if ($a.Wait(1000)) { $t = $a.Result }; if ($b.Wait(1000) -and $b.Result) { if ($t) { $t = $t + "`n" + $b.Result } else { $t = $b.Result } }
    return $t
  } catch { return '' } finally { if ($p) { $p.Dispose() } }
}
function WinFind($name, $noStore) {   # full path of a program on the PATH; noStore: skip the folder where Windows keeps its python.exe that only opens the Store
  try { $c = @(Get-Command -Name $name -CommandType Application -ErrorAction SilentlyContinue | Where-Object { $_.Source -match '\.(exe|cmd|bat)$' -and -not ($noStore -and $_.Source -match '\\WindowsApps\\') }); if ($c.Count) { return $c[0].Source } } catch { }
  return ''
}
function WinVersion($file, $arguments) { $t = WinRun $file $arguments; if ($t -match '\d+\.\d+[0-9A-Za-z.+-]*') { return $Matches[0].TrimEnd('.') }; return '' }

function WinProps($id) {   # link, place in the tree and driver of one device; every device is asked once
  if ($script:WinPropCache.ContainsKey($id)) { return $script:WinPropCache[$id] }
  $h = @{}; $script:WinPropCache[$id] = $h
  if ($script:WinPropClock.Elapsed.TotalSeconds -gt 11) { $script:WinLate = $true; return $h }
  $keys = [string[]]@('DEVPKEY_Device_Parent', 'DEVPKEY_Device_Children', 'DEVPKEY_Device_BusNumber', 'DEVPKEY_Device_Address', 'DEVPKEY_Device_Numa_Node', 'DEVPKEY_Device_Driver', 'DEVPKEY_PciDevice_CurrentLinkSpeed', 'DEVPKEY_PciDevice_CurrentLinkWidth', 'DEVPKEY_PciDevice_MaxLinkSpeed', 'DEVPKEY_PciDevice_MaxLinkWidth')
  $script:WinPropClock.Start(); $list = @(); $slow = $false; $w = [System.Diagnostics.Stopwatch]::StartNew()
  try {
    if ($script:WinPnp.ContainsKey($id)) { $list = @((Invoke-CimMethod -InputObject $script:WinPnp[$id] -MethodName GetDeviceProperties -Arguments @{ devicePropertyKeys = $keys } -OperationTimeoutSec 4 -ErrorAction Stop).deviceProperties) }
  } catch { $list = @(); $slow = $_.Exception -is [TimeoutException] -or "$($_.FullyQualifiedErrorId)" -match '0x0*40004' -or $w.Elapsed.TotalSeconds -gt 3.5 }
  if ($slow) { $script:WinLate = $true } elseif (-not $list.Count) {   # after a timeout never ask again: the next command has no time limit
    try { $list = @(Get-PnpDeviceProperty -InstanceId $id -KeyName $keys -ErrorAction Stop) } catch { $list = @() } }
  $script:WinPropClock.Stop()
  foreach ($x in $list) { if ($x -and $null -ne $x.Data) { $h[($x.KeyName -replace '^DEVPKEY_(Device|PciDevice)_', '')] = $x.Data } }
  return $h
}

function WinPciRead {   # one object per interesting PCI device, with its way to the processor
  $all = @(); $isa = @{}
  foreach ($id in @($script:WinPnp.Keys)) {
    if ($id -notmatch '^PCI\\VEN_([0-9A-F]{4})&DEV_([0-9A-F]{4})') { continue }
    $ve = $Matches[1].ToLower(); $de = $Matches[2].ToLower(); $cl = ''
    foreach ($c in @($script:WinPnp[$id].CompatibleID)) { if ("$c" -match '^PCI\\CC_([0-9A-F]{4,6})') { $cl = $Matches[1]; break } }
    $kind = switch -Regex ($cl) { '^03' { 'gpu' } '^0108' { 'nvme' } '^010[14 67]' { 'storage' } '^0C03' { 'usb' } '^02' { 'net' } '^12' { 'accel' } '^0604' { 'bridge' } '^(0400|0480|0B40)' { 'card' } '^0601' { 'isa' } '^0600' { 'host' } default { '' } }
    if ($kind) { $all += New-Object PSObject -Property @{ id = $id; ve = $ve; de = $de; kind = $kind; class = $cl; name = "$($script:WinPnp[$id].Name)"; bus = -1; dev = -1; fn = -1; addr = ''; chain = @(); parent = ''; via = 'cpu'; integ = $false; cpu = 1; lnow = ''; lmax = ''; gnow = ''; gmax = ''; wired = ''; wgen = ''; sw = ''; label = ''; drv = ''; use = 0 } }
  }
  $byId = @{}; foreach ($d in $all) { $byId[$d.id] = $d }
  # the important devices first, in case Windows answers slowly
  $order = 'isa', 'gpu', 'nvme', 'accel', 'card', 'storage', 'net', 'usb', 'bridge'
  foreach ($k in $order) { foreach ($d in $all) { if ($d.kind -ne $k) { continue }
      $id = $d.id; $chain = @()
      while ($id -like 'PCI\*' -and $chain.Count -lt 12) {
        $chain = @($id) + $chain; $h = WinProps $id
        if ($byId.ContainsKey($id)) { $y = $byId[$id]
          if ($y.bus -lt 0 -and $null -ne $h['BusNumber'] -and $null -ne $h['Address']) { $y.bus = [int64]$h['BusNumber']; $y.dev = [int64]$h['Address'] -shr 16; $y.fn = [int64]$h['Address'] -band 0xffff
            $y.addr = '{0:x2}:{1:x2}.{2:x}' -f ($y.bus -band 255), $y.dev, $y.fn; if ($y.bus -gt 255) { $y.addr = ('{0:x4}:' -f ($y.bus -shr 8)) + $y.addr } } }
        $id = "$($h['Parent'])"
      }
      $d.chain = $chain; if ($chain.Count -gt 1) { $d.parent = $chain[$chain.Count - 2] }
      if ($k -eq 'isa' -and $d.bus -ge 0) { $isa[[string]$d.bus] = 1 }
  } }
  $hasChild = @{}; foreach ($id in @($script:WinPropCache.Keys)) { $x = "$($script:WinPropCache[$id]['Parent'])"; if ($x) { $hasChild[$x] = 1 }; if ($script:WinPropCache[$id]['Children']) { $hasChild[$id] = 1 } }   # Children also counts card readers, sound and other parts not listed here
  $top = -1; foreach ($d in $all) { $n = (WinCached $d.id)['Numa_Node']; if ($null -ne $n -and [int64]$n -ge 0 -and [int64]$n -lt 64) { $top = [math]::Max($top, [int64]$n) } }
  $nodes = [math]::Max($top + 1, $script:WinCpus)
  $res = @()
  foreach ($d in $all) {
    if ($d.kind -eq 'isa' -or $d.kind -eq 'host' -or $d.chain.Count -eq 0) { continue }
    $n = $d.chain.Count; $h = WinCached $d.id; $base = 1
    $r = $byId[$d.chain[0]]; $rve = ''; $rdev = -1; $rbus = -1; if ($r) { $rve = $r.ve; $rdev = $r.dev; $rbus = $r.bus }
    $s2 = $null; if ($n -ge 2) { $s2 = $byId[$d.chain[1]] }
    if ($script:WinArm) { $d.via = 'soc' }
    elseif ($rve -eq '8086') { if ($isa.ContainsKey([string]$rbus) -and $rdev -ge 17) { $d.via = 'chipset' } }
    elseif ($rve -eq '1022' -or $rve -eq '1002') {
      if ($n -eq 1 -and $rdev -ge 16) { $d.via = 'chipset' }
      if ($n -ge 2 -and $s2 -and $s2.ve -eq '1022' -and $s2.kind -eq 'bridge') { $d.via = 'chipset'; $base = 3 }
    }
    $inner = ($rve -eq '1022' -and ($rdev -eq 7 -or $rdev -eq 8))
    $d.integ = ($n -eq 1) -or ($inner -and $n -eq 2)
    if ($script:WinLate -and -not "$((WinCached $d.chain[0])['Parent'])") { $d.via = ''; $d.integ = $false }   # the way to the processor could not be read to its end
    $x = $h['Numa_Node']
    if ($script:WinCpus -gt 1) { if ($null -ne $x -and [int64]$x -ge 0 -and [int64]$x -lt $nodes) { $d.cpu = [int][math]::Floor([int64]$x * $script:WinCpus / $nodes) + 1 } else { $d.cpu = ''; $script:WinNoNode = $true } }
    if ($d.kind -eq 'bridge') {   # keep only ports with nothing behind them
      if ($script:WinLate) { continue }   # some devices did not answer, so a port that looks free may be in use
      if ($hasChild.ContainsKey($d.id) -or ($inner -and $d.integ)) { continue }
      if ($n -gt 1 -and -not ($d.via -eq 'chipset' -and $n -eq 3)) { continue }
      $d.wired = $h['MaxLinkWidth']; if (-not $d.wired -or [int]$d.wired -ge 255) { continue }
      $d.wgen = $h['MaxLinkSpeed']; $d.kind = 'empty'
    } elseif ($n -gt $base) {
      $l = $d.chain[$base]; $p = $d.chain[$base - 1]; $lo = $byId[$l]
      if ($l -ne $d.id -and $lo -and $lo.kind -eq 'bridge' -and $lo.ve -ne '1002' -and $lo.ve -ne '8086') { $d.sw = $l; $l = $d.id; $p = $d.parent }
      $a = WinCached $l; $b = WinCached $p
      $d.lnow = $a['CurrentLinkWidth']; $d.lmax = $a['MaxLinkWidth']; $d.gnow = $a['CurrentLinkSpeed']; $d.gmax = $a['MaxLinkSpeed']; $d.wired = $b['MaxLinkWidth']; $d.wgen = $b['MaxLinkSpeed']
    }
    $d.drv = "$($h['Driver'])"; $res += $d
  }
  return @($res | Sort-Object -Property bus, dev, fn)
}
function WinCached($id) { if ($script:WinPropCache.ContainsKey($id)) { return $script:WinPropCache[$id] }; return @{} }

function WinRam($kind, $isVm) {
  $types = @{ 20 = 'DDR'; 21 = 'DDR2'; 22 = 'DDR2'; 24 = 'DDR3'; 26 = 'DDR4'; 27 = 'LPDDR'; 28 = 'LPDDR2'; 29 = 'LPDDR3'; 30 = 'LPDDR4'; 32 = 'HBM'; 33 = 'HBM2'; 34 = 'DDR5'; 35 = 'LPDDR5'; 36 = 'HBM3' }
  $slowest = @{ 'DDR3' = 800; 'DDR4' = 1600; 'DDR5' = 3200 }
  $arr = @(WinCim 'Win32_PhysicalMemoryArray' | Where-Object { $_ -and ($null -eq $_.Use -or $_.Use -eq 3) }); $n = $script:WinCpus
  $st = @(); $plain = $false; $named = 0; $zero = $false
  foreach ($m in (WinCim 'Win32_PhysicalMemory')) {
    if (-not $m -or -not $m.Capacity) { continue }
    $ty = ''; if ($null -ne $m.SMBIOSMemoryType) { $ty = "$($types[[int]$m.SMBIOSMemoryType])" }
    $sp = 0; if ($m.ConfiguredClockSpeed) { $sp = [int]$m.ConfiguredClockSpeed } elseif ($m.Speed) { $sp = [int]$m.Speed }
    if ($slowest.ContainsKey($ty) -and $sp -gt 0 -and $sp -lt $slowest[$ty]) { $sp = $sp * 2 }   # older BIOSes give MHz instead of MT/s
    $loc = "$($m.DeviceLocator)".Trim(); $both = "$loc $($m.BankLabel)"
    $sol = ($ty -like 'LPDDR*' -and $both -notmatch 'CAMM') -or $both -match 'on ?board|motherboard|soldered' -or [int]$m.FormFactor -in 21, 22
    # sticks or soldered chips. Win32 numbers: 8 DIMM, 12 SODIMM, 21 and 22 chip packages; the rest says nothing certain
    $ff = [int]$m.FormFactor; $lp = $ty -like 'LPDDR*'; $onb = $both -match 'on[ -]?board|motherboard|solder'; $form = @{ 8 = 'DIMM'; 12 = 'SODIMM' }[$ff]; if ($both -match 'CAMM') { $form = 'CAMM' }; $up = ''; $why = ''
    if ($ff -in 21, 22 -and $both -match 'SO-?DIMM|CAMM') { $why = 'the BIOS reports soldered chips but names the place as a slot' }
    elseif ($form) { if ($lp -and $form -ne 'CAMM') { $why = "the BIOS reports $ty, which is normally soldered, as a $form" } elseif ($onb) { $why = "the BIOS reports a $form but names the place as soldered on the board" } elseif ($form -eq 'DIMM' -and $kind -eq 'laptop') { $why = 'the BIOS reports full-size DIMMs, which do not fit in a laptop' } else { $up = 'stick' } }
    elseif ($lp -or $onb -or $ff -in 21, 22) { $up = 'chip' }
    $cpu = 1
    if ($n -gt 1) { $cpu = 0; if ($both -match '(?<![A-Z0-9])(CPU|PROC|P|NODE)[ _-]*(\d)') { $cpu = [int]$Matches[2]; $named++; if ($cpu -eq 0) { $zero = $true } } elseif ($n -eq 2 -and $loc -match '^([AB])\d+$') { $cpu = 1 + [int]($Matches[1] -eq 'B'); $named++ } }
    $ch = ''; if ($both -match 'channel[ _-]*([A-Z0-9])') { $ch = $Matches[1] } elseif ($both -match 'DIMM[ _-]*([A-Z])\d') { $ch = $Matches[1] } elseif ($n -eq 1 -and $loc -match '^([A-P])\d$') { $ch = $Matches[1]; $plain = $true }
    if ($ch -and $both -match 'controller[ _-]*(\d)') { $ch = $Matches[1] + $ch }
    $w = [int]$m.DataWidth; if ($w -ge 65535) { $w = 0 }; if ($w -eq 72 -or $w -eq 80) { $w = 64 }
    $st += New-Object PSObject -Property @{ gb = [double]$m.Capacity / 1GB; ty = $ty; sp = $sp; loc = $loc; sol = $sol; cpu = $cpu; ch = $ch; w = $w; form = $form; up = $up; why = $why; ecc = ([int]$m.TotalWidth -lt 65535 -and [int]$m.TotalWidth -gt [int]$m.DataWidth -and [int]$m.DataWidth -ge 64) }
  }
  if (-not $st.Count) {
    $g = ''; $c = @(WinCim 'Win32_ComputerSystem'); if ($c.Count -and $c[0].TotalPhysicalMemory) { $g = [math]::Ceiling([double]$c[0].TotalPhysicalMemory / 1GB) }
    WinAdd 'ramtotal' (WinNum $g) '' '' '' ''; $script:WinRamGb = $g
    $script:WinUpRam = @('unknown', 'Windows gives no list of the RAM; look up the exact model')
    WinAdd 'unknown' 'RAM type, speed and number of slots' 'Look at the board, or in Task Manager under Performance, Memory'; return
  }
  if ($n -gt 1) {
    if ($zero) { foreach ($s in $st) { $s.cpu++ } }
    if ($named -ne $st.Count -or @($st | Where-Object { $_.cpu -lt 1 -or $_.cpu -gt $n }).Count) {
      for ($i = 0; $i -lt $st.Count; $i++) { $st[$i].cpu = [int][math]::Floor($i * $n / $st.Count) + 1 }
      WinAdd 'unknown' 'Which RAM stick belongs to which processor: the BIOS names do not tell, so they are listed in BIOS order' 'Look at the board or in its manual' }
  }
  $slots = 0; foreach ($a in $arr) { $slots += [int]$a.MemoryDevices }
  $anysol = @($st | Where-Object { $_.sol }).Count -gt 0; $L = 0; $free = 0; $sum = 0; $bits = 0; $chs = @{}; $spd = 0; $nowidth = $false
  for ($c = 1; $c -le $n; $c++) {
    $mine = @($st | Where-Object { $_.cpu -eq $c })
    foreach ($s in $mine) { $L++; $state = 'used'; if ($s.sol) { $state = 'soldered' }; $x = ''; if ($s.sp) { $x = $s.sp }
      WinAdd 'ram' "RAM $(WinLetter $L)$c" (WinNum $s.gb 2) $s.ty $x $c $s.loc $state
      $sum += $s.gb; $bits += $s.w; if (-not $s.w) { $nowidth = $true }; if ($s.sp -and ($spd -eq 0 -or $s.sp -lt $spd)) { $spd = $s.sp }; if ($s.ch) { $chs["$c/$($s.ch)"] = 1 } }
    if (-not $anysol -and -not $isVm) { for ($i = $mine.Count; $i -lt [math]::Floor($slots / $n); $i++) { $L++; $free++; WinAdd 'ram' "RAM $(WinLetter $L)$c" 0 '' '' $c '' 'empty' } }
  }
  $script:WinRamGb = $sum; $chan = ''; $bw = ''
  if ($isVm) { $chan = '' }
  elseif ($anysol) {   # soldered RAM: many BIOSes give a wrong width per chip, so only believable totals are used
    if (-not $nowidth -and ($bits -in 32, 64, 128 -or ($bits -eq 256 -and $script:WinCpuName -match 'Max'))) { $chan = "$bits-bit bus"; if ($spd) { $bw = $bits / 8 * $spd / 1000 } }
    else { WinAdd 'unknown' 'Width of the memory bus, and so the RAM speed in GB/s' "Look up the exact computer model or processor on the maker's site" }
  } else {
    if (@($st | Where-Object { -not $_.ch }).Count -or ($plain -and $chs.Count -eq 1 -and $st.Count -gt 1)) { $chs = @{} }   # not every stick tells its channel; and A1, A2, A3 can also be slots of processor A
    if ($chs.Count) { $chan = [int][math]::Ceiling($chs.Count / $n) } elseif ($kind -ne 'server' -and $n -eq 1 -and $st.Count -eq 1) { $chan = 1 } else { WinAdd 'unknown' 'Number of memory channels in use' 'Look at the board or in its manual' }
    if ($chan -and $spd) { $bw = $chan * 8 * $spd / 1000 }
  }
  $ecc = ''; foreach ($a in $arr) { if ($a.MemoryErrorCorrection -eq 3) { if (-not $ecc) { $ecc = 'no' } } elseif ($a.MemoryErrorCorrection -in 5, 6) { $ecc = 'yes' } }
  if (-not $ecc -and @($st | Where-Object { $_.ecc }).Count) { $ecc = 'yes' }
  $max = 0; foreach ($a in $arr) { if ($a.MaxCapacityEx) { $max += [double]$a.MaxCapacityEx / 1MB } elseif ($a.MaxCapacity) { $max += [double]$a.MaxCapacity / 1MB } }
  $mx = ''; if ($max -ge $sum -and -not $isVm) { $mx = WinNum $max }
  WinAdd 'ramtotal' (WinNum $sum 1) $chan (WinNum $bw 1) $ecc $mx
  $script:WinUpRam = @(WinRamUpgrade $st $slots $ecc $mx)
  if ($free -ge 8) { WinAdd 'unknown' "Whether all $free empty RAM slots really exist: some BIOSes count positions that are not on the board, and then their most GB is wrong too" 'Look at the board or in its manual' }
  if ($free) { WinAdd 'unknown' 'Names of the empty RAM slots: Windows names only the filled ones' 'Look at the board or in its manual' }
  if ($anysol -and $slots -gt $st.Count) { WinAdd 'unknown' 'Whether there is a free RAM slot besides the soldered RAM' "Look up the exact model on the maker's site" }
}

function WinRamUpgrade($st, $slots, $ecc, $mx) {   # state and detail of the RAM for the upgrade facts
  $chip = @($st | Where-Object { $_.up -eq 'chip' }); $stick = @($st | Where-Object { $_.up -eq 'stick' }); $bad = @($st | Where-Object { $_.why }); $more = [math]::Max(0, $slots - $st.Count); $look = 'look up the exact model'
  if ($bad.Count) { return @('unknown', "$($bad[0].why); $look") }
  if ($chip.Count + $stick.Count -lt $st.Count) { return @('unknown', "Windows does not say whether the RAM is sticks or soldered chips; $look") }
  $sol = ''; if ($chip.Count) { $sum = 0; foreach ($s in $chip) { $sum += $s.gb }; $sol = ("$(WinNum $sum 2) GB $($chip[0].ty)").Trim() + ' soldered' }
  if ($chip.Count -and -not $stick.Count) {
    if ($more -and @($chip | Where-Object { $_.ty -like 'LPDDR*' }).Count) { return @('unknown', "the BIOS reports soldered $($chip[0].ty) but also counts $more more RAM place(s); $look") }
    if (-not $more) { if ($chip[0].ty -eq 'LPDDR5') { $sol = "$sol, unless this model uses a CAMM2 module, which Windows does not show" }; return @('soldered', $sol) }
    return @('unknown', "$sol; the BIOS counts $more more RAM place(s), but Windows does not show whether that is a real slot; $look")
  } else { $e = ''; if ($ecc -eq 'yes') { $e = ' ECC' }; $n = $stick.Count + $more; $p = 's'; if ($n -eq 1) { $p = '' }
    $t = "$n $($stick[0].form) slot$p ($(("$($stick[0].ty)$e").Trim())), $more free"; if ($sol) { $t = "$sol, $t" } }
  if ($mx) { $t = "$t, the BIOS claims up to $mx GB, check the maker's manual" }
  $state = 'replaceable'; if ($sol) { $state = 'partly' }; return @($state, $t)
}

function WinUpgrade {   # what can be replaced: one line per part. Only what Windows can prove, the rest is unknown
  if ($script:WinVm -or (WinReg 'HKLM:\SYSTEM\CurrentControlSet\Control').ContainerType) { return }
  $look = 'look up the exact model'; $rows = @(); if ($script:WinUpRam.Count) { $rows += , @('RAM', $script:WinUpRam[0], $script:WinUpRam[1]) }
  foreach ($d in $script:WinDrives) { $a = $null; $slot = $script:WinSlotOf[$d.up]
    if ($d.bus -match '^(Virtual|Storage Spaces|iSCSI|Fibre Channel|USB|14|16|9|6)$' -or $d.kind -eq 'SD card') { continue }
    if ($d.kind -eq 'eMMC') { $a = 'SSD', 'soldered', 'eMMC chip' } elseif ($d.kind -eq 'UFS') { $a = 'SSD', 'soldered', 'UFS chip' } elseif ($d.kind -eq 'SD card or eMMC') { $a = 'SSD', 'unknown', "SD card or eMMC chip; $look" }
    elseif ($d.model -match '^APPLE SSD') { $a = 'SSD', 'unknown', "Apple drive with its own connector or soldered; $look" }
    elseif ($d.kind -eq 'NVMe SSD') { if ($slot) { $a = 'SSD', 'replaceable', "NVMe M.2 card, the BIOS names its slot $slot" } else { $a = 'SSD', 'unknown', 'NVMe, usually an M.2 card, not proven' } }
    elseif ($d.kind -eq 'SATA SSD') { $a = 'SSD', 'replaceable', 'SATA, size not readable: 2.5 inch or a small card' }
    elseif ($d.kind -eq 'SATA drive') { $a = 'SSD', 'replaceable', 'SATA drive, SSD or hard disk not readable' }
    elseif ($d.kind -eq 'hard disk (HDD)') { $a = 'hard disk', 'replaceable', 'size not readable: 2.5 or 3.5 inch' }
    else { $a = 'SSD', 'unknown', "type of connection not readable; $look" }
    $rows += , $a }
  foreach ($l in $script:WinOut.ToArray()) { $f = $l -split "`t"; if ($f[0] -eq 'slot' -and $f[2] -eq 'Network' -and $f[6] -match 'Wi-Fi') { $h = 'on PCIe, card or soldered'; if ($f[6] -match ' on USB') { $h = 'on USB, a stick, card or soldered' }; $rows += , @('Wi-Fi card', 'unknown', "$h, not proven; $look") } }
  foreach ($part in 'RAM', 'SSD', 'hard disk', 'Wi-Fi card') { $mine = @($rows | Where-Object { $_[0] -eq $part }); if (-not $mine.Count) { continue }
    $s = @($mine | ForEach-Object { $_[1] } | Select-Object -Unique); $state = $s[0]; if ($s.Count -gt 1) { $state = 'partly'; if ($s -contains 'unknown') { $state = 'unknown' } }
    $many = @($mine | ForEach-Object { $_[2] } | Select-Object -Unique).Count -gt 1; $txt = @($mine | ForEach-Object { if ($many -and $_[1] -ne 'unknown') { "$($_[2]) ($($_[1]))" } else { $_[2] } } | Select-Object -Unique)   # different drives: say behind each one what is known
    WinAdd 'upgrade' $part $state ($txt -join '; ') 'read from this computer' }
}

function WinSlots($pci, $laptop) {   # cards, NVMe drives, free slots, network
  $sys = @{}; $left = @(); $bios = @(WinCim 'Win32_SystemSlot'); $twice = @{}
  foreach ($s in $bios) { if ($s -and $null -ne $s.BusNumber -and $null -ne $s.DeviceNumber) { $twice["$($s.BusNumber):$($s.DeviceNumber).$($s.FunctionNumber)"] += 1 } }
  foreach ($s in $bios) {
    if (-not $s) { continue }
    $nm = "$($s.SlotDesignation)".Trim(); $hit = $false
    if ($null -ne $s.BusNumber -and $s.BusNumber -lt 255 -and $null -ne $s.DeviceNumber) { $a = '{0:x2}:{1:x2}' -f [int]$s.BusNumber, [int]$s.DeviceNumber
      # several ports often differ only in the last number (the function), so that one decides; without it only a clear match counts
      $full = "$a.{0:x}" -f [int]$s.FunctionNumber; $found = @()
      foreach ($d in $pci) { $near = @($d.addr); foreach ($q in $d.chain) { $h = WinCached $q; if ($null -ne $h['BusNumber'] -and $null -ne $h['Address']) { $near += '{0:x2}:{1:x2}.{2:x}' -f ([int64]$h['BusNumber'] -band 255), ([int64]$h['Address'] -shr 16), ([int64]$h['Address'] -band 0xffff) } }
        foreach ($x in @($near | Select-Object -Unique)) { if ($x -and $x.StartsWith("$a.") -and $a -ne '00:00') { $found += , @($d, $x) } } }
      $sure = @($found | Where-Object { $_[1] -eq $full }); if (-not $sure.Count -and @($found | ForEach-Object { $_[1] } | Select-Object -Unique).Count -eq 1) { $sure = $found }
      if ($twice["$($s.BusNumber):$($s.DeviceNumber).$($s.FunctionNumber)"] -gt 1) { $sure = @() }   # the BIOS gives two slots the same address
      foreach ($y in $sure) { $d = $y[0]; $hit = $true; if (-not $sys.ContainsKey($d.id)) { $sys[$d.id] = @($nm, [int]$s.CurrentUsage) }; if ($s.CurrentUsage -eq 4 -and $nm -match '(^|[^A-Z0-9])M\.?2([^0-9]|$)') { $script:WinSlotOf[$d.id] = $nm } } }
    if (-not $hit -and $s.CurrentUsage -eq 3 -and (WinReal $nm)) { $left += $nm }
  }
  $seen = @{}; $L = 0; $M = 0; $names = @(); $skip = '^(1a03|102b|1af4|1234|15ad|1414|80ee|1b36|1013|1ab8)$'
  foreach ($d in $pci) { if ($d.kind -eq 'gpu' -and $d.ve -match $skip) { $d.kind = 'skip' } }
  foreach ($d in $pci) { $one = $d.addr -replace '\.[^.]*$', ''
    if ($d.integ -and $d.kind -ne 'empty') { continue }
    if ($d.kind -eq 'gpu') { $d.use = 1 } elseif ($d.kind -eq 'accel' -or $d.kind -eq 'card') { $d.use = 2 } elseif ($d.kind -in 'net', 'storage', 'usb' -and -not ($d.ve -eq '1022' -and $d.via -eq 'chipset') -and [int]"0$($d.lmax)" -ge 4 -and -not $seen.ContainsKey($one)) { $d.use = 3 }
    if ($d.use) { $seen[$one] = 1 }
    if ($d.kind -eq 'empty' -and -not $laptop) { $q = $sys[$d.id]; if ([int]$d.wired -ge 16 -or ($q -and $q[1] -eq 3)) { $d.use = 9; if ($q -and $q[0] -match 'M\.?2|NVME') { $d.use = 8 } } } }
  $cpus = @(1..$script:WinCpus) + ''
  foreach ($c in $cpus) {
    foreach ($r in 1, 2, 3, 9) { foreach ($d in $pci) { if ("$($d.cpu)" -eq "$c" -and $d.use -eq $r) { $L++; $d.label = "PCIe $(WinLetter $L)$c"
          if ($r -eq 9) { WinAdd 'slot' $d.label 'PCIe' $c $d.wired $d.wgen '' '' '' $d.via $d.addr } else { WinAdd 'slot' $d.label 'PCIe' $c $d.wired (WinMin $d.gmax $d.wgen) (WinClean $d.name) $d.lnow $d.gnow $d.via $d.addr } } } }
    foreach ($d in $pci) { if ("$($d.cpu)" -ne "$c") { continue }
      if ($d.kind -eq 'nvme') { $M++; $d.label = "NVMe $(WinLetter $M)$c"; $nm = $d.name; if ($script:WinDiskOf.ContainsKey($d.id)) { $nm = $script:WinDiskOf[$d.id] }; WinAdd 'slot' $d.label 'NVMe' $c $d.wired (WinMin $d.gmax $d.wgen) $nm $d.lnow $d.gnow $d.via $d.addr }
      elseif ($d.use -eq 8) { $M++; $d.label = "NVMe $(WinLetter $M)$c"; WinAdd 'slot' $d.label 'NVMe' $c $d.wired $d.wgen '' '' '' $d.via $d.addr } }
  }
  $tb = 0
  foreach ($d in $pci) { if ($d.kind -eq 'empty' -and -not $d.use) { if ($d.name -match 'Thunderbolt|USB4') { $tb++; WinAdd 'slot' "Thunderbolt $(WinLetter $tb)$($d.cpu)" 'Thunderbolt' $d.cpu '' '' '' '' '' $d.via $d.addr } else { WinAdd 'slot' 'unused port' 'PCIe port' $d.cpu $d.wired $d.wgen '' '' '' $d.via $d.addr } } }
  $k = 0; $net = @{}; $usb = @()
  foreach ($a in (WinCim 'Win32_NetworkAdapter')) { if ($a -and $a.PNPDeviceID) { $net["$($a.PNPDeviceID)"] = $a; if ($a.PNPDeviceID -like 'USB\*') { $usb += $a } } }
  foreach ($d in $pci) { if ($d.kind -ne 'net') { continue }
    $k++; $a = $net[$d.id]; $sp = ''; $on = 'not connected'; if ($a -and $a.NetConnectionStatus -eq 2) { $on = 'in use'; if ($a.Speed -and [double]$a.Speed -lt 1e13) { $sp = (WinNum ([double]$a.Speed / 1e9) 2) + ' Gbit/s' } }
    $nm = WinClean $d.name; if (($d.class -like '0280*' -or $nm -match 'Wireless|WLAN|802\.11') -and $nm -notmatch 'Wi-?Fi') { $nm = "Wi-Fi, $nm" }
    WinAdd 'slot' "Network $k" 'Network' $d.cpu $d.lmax $sp "$nm, $on" $d.lnow $d.gnow $d.via $d.addr }
  foreach ($a in $usb) { $k++; $on = 'not connected'; if ($a.NetConnectionStatus -eq 2) { $on = 'in use' }; $nm = 'network adapter'; if ("$($a.Name)" -match 'Wi-?Fi|Wireless|WLAN|802\.11') { $nm = 'Wi-Fi adapter' }; WinAdd 'slot' "Network $k" 'Network' 1 '' '' "$nm on USB, $on" '' '' '' '' }
  foreach ($d in $pci) { if ($d.label -and $sys.ContainsKey($d.id) -and (WinReal $sys[$d.id][0])) { $names += "$($d.label) is $($sys[$d.id][0])" } }
  if ($names.Count) { WinAdd 'note' 'tip' "Slot names the BIOS gives: $($names -join ', ')." }
  if ($left.Count -and -not $laptop) { WinAdd 'unknown' "Whether these slots really exist and are free: the BIOS lists $(($left | Select-Object -Unique) -join ', ') as available, but such lists are often copied from another board" 'Look at the board or in its manual' }
}

function WinGpus($pci) {
  $vc = @{}; $other = @(); foreach ($v in (WinCim 'Win32_VideoController')) { if ($v -and $v.PNPDeviceID) { $vc["$($v.PNPDeviceID)"] = $v; if ($v.PNPDeviceID -like 'ACPI\*') { $other += $v } } }
  $smi = @{}; $f = WinFind 'nvidia-smi'; if (-not $f) { foreach ($x in "$env:SystemRoot\System32\nvidia-smi.exe", "$env:ProgramFiles\NVIDIA Corporation\NVSMI\nvidia-smi.exe") { if (-not $f -and (Test-Path -LiteralPath $x)) { $f = $x } } }
  if ($f) { foreach ($l in ((WinRun $f '--query-gpu=pci.bus_id,name,memory.total,driver_version,pcie.link.width.max,pcie.link.gen.max --format=csv,noheader,nounits' 10000) -split "`r?`n")) { $a = @($l -split ',\s*'); if ($a.Count -ge 6 -and $a[0] -match '([0-9A-F]{4}):([0-9A-F]{2}:[0-9A-F]{2}\.\d)\s*$') { $q = $Matches[2].ToLower(); if ($Matches[1] -ne '0000') { $q = $Matches[1].ToLower() + ':' + $q }; $smi[$q] = $a } } }
  $g = 0; $nv = 0; $half = ''; if ($script:WinRamGb) { $half = [math]::Floor([double]$script:WinRamGb / 2) }
  foreach ($first in $true, $false) { foreach ($d in $pci) { if ($d.kind -ne 'gpu' -or ($d.ve -eq '10de') -ne $first) { continue }
      $v = $vc[$d.id]; $s = $smi[$d.addr]; $nm = $d.name; $m = ''; $drv = ''; $uni = 'no'; if ($d.integ) { $uni = 'yes' }
      if ($v) { $nm = "$($v.Name)"; if ($first -and "$($v.DriverVersion)" -match '(\d)\.(\d{2})(\d{2})$') { $drv = "$($Matches[1])$($Matches[2]).$($Matches[3])" } }
      $pn = $script:WinPnp[$d.id]; $basic = $nm -match 'Basic Display|Standard VGA|Video Controller' -or "$($pn.Service)" -match '^(BasicDisplay|vga|vgapnp|vgasave)$' -or $pn.ConfigManagerErrorCode -eq 28; $qw = 0
      if ($d.drv -match '^\{[0-9a-f-]+\}\\\d{4}$') { $r = WinReg "HKLM:\SYSTEM\CurrentControlSet\Control\Class\$($d.drv)"; if ($r) { $q = $r.'HardwareInformation.qwMemorySize'; if ($q -is [byte[]]) { if ($q.Length -ge 8) { $qw = [double][BitConverter]::ToUInt64($q, 0) } } elseif ($q) { $qw = [double]$q } } }
      if ($s) { $nm = $s[1]; $nv++; $drv = $s[3]; if ($s[2] -match '^\d+') { $m = [double]$Matches[0] / 1024; $uni = 'no' } else { $uni = 'yes' }; if (-not $d.lmax -and $s[4] -match '^\d+$') { $d.lmax = $s[4] }; if (-not $d.gmax -and $s[5] -match '^\d$') { $d.gmax = $s[5] } }
      if ($uni -eq 'no' -and $m -eq '' -and -not $basic) { if ($qw -gt 0) { $m = $qw / 1GB } elseif ($v -and $v.AdapterRAM -and [double]$v.AdapterRAM -lt 4e9) { $m = [double]$v.AdapterRAM / 1GB } }
      $nm = (WinClean $nm) -replace '^NVIDIA ', ''; $scr = $v -and $v.CurrentHorizontalResolution -gt 0; $use = ''
      if ($uni -eq 'yes') { $m = $script:WinRamGb; $use = $half; if ($half -ne '' -and $qw / 1GB -gt $half) { $use = [math]::Floor($qw / 1GB) } } elseif ($m -ne '') { $m = [math]::Round([double]$m); $use = $m - 0.5; if ($scr) { $use = $m - 1.5 }; $use = [math]::Max([double]0, [double]$use) } else { WinAdd 'unknown' "Memory size of GPU $g" 'Open Task Manager, Performance, GPU: "Dedicated GPU memory"' }
      if ($basic) { $nm = "unknown graphics chip $($d.ve):$($d.de)"; WinAdd 'note' 'bad' "GPU $g has no driver from its maker, so AI programs cannot use it." }
      $api = 'Vulkan or DirectML'; if ($first) { $api = 'CUDA'; if ($drv) { $api = "CUDA, driver $drv" } }; if ($basic) { $api = 'no driver loaded'; $use = '' }
      WinAdd 'gpu' $g $nm (WinNum $m 1) '' $d.cpu $d.label $d.lnow $d.lmax (WinMin $d.gmax $d.wgen) $api (WinNum $use 1) $uni
      if ($scr) { WinAdd 'note' 'tip' "GPU $g runs the screen, so some of its memory is always taken." }
      if ($first -and $drv) { $script:WinNvDriver = $drv }
      $g++ } }
  foreach ($v in $other) { WinAdd 'gpu' $g (WinClean $v.Name) (WinNum $script:WinRamGb 1) '' 1 '' '' '' '' 'Vulkan or DirectML' $half 'yes'; if ($v.CurrentHorizontalResolution -gt 0) { WinAdd 'note' 'tip' "GPU $g runs the screen, so some of its memory is always taken." }; $g++ }
  if ($f -and -not $nv -and @($pci | Where-Object { $_.kind -eq 'gpu' -and $_.ve -eq '10de' }).Count) { WinAdd 'note' 'bad' 'nvidia-smi does not work right now. Restart the computer, or install the NVIDIA driver again.' }
}

function WinShare($pci) {
  $w = @(); $root = $null
  foreach ($d in $pci) { if ($d.via -ne 'chipset' -or $d.kind -in 'empty', 'skip') { continue }
    $x = $d.label; if (-not $x) { $x = switch ($d.kind) { 'usb' { 'all USB ports' } 'net' { 'network' } 'storage' { 'all SATA ports' } default { '' } } }
    if ($x -and $w -notcontains $x) { $w += $x }; if ($d.chain.Count -ge 3 -and $d.id -match 'PCI' -and -not $root) { $root = $d.chain[0] } }
  if ($w.Count) { $gb = ''; $h = @{}
    if ($root -and $root -match 'VEN_1022') { $h = WinCached $root }   # Intel does not show this link as a device
    $n = $h['CurrentLinkWidth']; if (-not $n) { $n = $h['MaxLinkWidth'] }; if ($n -and $h['MaxLinkSpeed']) { $gb = WinNum ([double]$n * (WinLane $h['MaxLinkSpeed'])) 1 }
    WinAdd 'share' 'chipset link' $gb ($w -join ', ')
    if (-not $gb) { WinAdd 'unknown' 'Speed of the link between processor and chipset' "Look up the chipset name on the maker's site" } }
  $grp = @{}; foreach ($d in $pci) { if ($d.sw -and $d.label) { if (-not $grp.ContainsKey($d.sw)) { $grp[$d.sw] = @() }; $grp[$d.sw] += $d.label } }
  foreach ($k in $grp.Keys) { if ($grp[$k].Count -gt 1) { WinAdd 'share' 'PCIe switch, one link to the processor' '' ($grp[$k] -join ', ') } }
  if ($script:WinCpus -gt 1) { WinAdd 'share' 'link between the processors' '' 'everything that goes from one processor side to the other: far RAM, far GPUs, far drives' }
}

function WinDiskRead {   # drives with the PCI device they hang on; fills the table controller -> drive name
  $pd = @{}; try { foreach ($p in @(Get-PhysicalDisk -ErrorAction Stop)) { if ($p) { $pd["$($p.DeviceId)"] = $p } } } catch { $pd = @{} }
  $res = @()
  foreach ($d in (WinCim 'Win32_DiskDrive')) {
    if (-not $d -or -not $d.Size) { continue }
    $p = $pd["$($d.Index)"]; $bus = ''; $med = ''; $spin = 0; $model = "$($d.Model)".Trim(); $port = -1
    if ($p) { $bus = "$($p.BusType)"; $med = "$($p.MediaType)"; if ($p.SpindleSpeed -and $p.SpindleSpeed -lt 100000) { $spin = $p.SpindleSpeed }; if (WinReal $p.FriendlyName) { $model = "$($p.FriendlyName)".Trim() }; if ("$($p.PhysicalLocation)" -match 'Port (\d+)') { $port = [int]$Matches[1] } }
    $bus = switch ($bus) { '7' { 'USB' } '8' { 'RAID' } '11' { 'SATA' } '12' { 'SD' } '13' { 'MMC' } '19' { 'UFS' } '15' { 'File Backed Virtual' } '17' { 'NVMe' } default { $bus } }
    if ($bus -eq 'File Backed Virtual') { continue }
    $up = "$((WinProps "$($d.PNPDeviceID)")['Parent'])"
    if ($d.InterfaceType -eq 'USB' -or $d.PNPDeviceID -like 'USBSTOR*' -or $up -like 'USB\*') { $bus = 'USB' }
    if (-not $bus -and $script:WinPnp.ContainsKey($up)) { $cc = "$($script:WinPnp[$up].CompatibleID)"; if ($cc -match 'CC_0108') { $bus = 'NVMe' } elseif ($cc -match 'CC_0106') { $bus = 'SATA' } }
    $hdd = $med -eq 'HDD' -or $med -eq '3' -or $spin -gt 0; $ssd = $med -eq 'SSD' -or $med -eq '4'
    $kind = 'drive'; if ($bus -eq 'USB') { $kind = 'USB drive' } elseif ($bus -eq 'NVMe' -or $model -match 'NVMe') { $kind = 'NVMe SSD' } elseif ($hdd) { $kind = 'hard disk (HDD)' } elseif ($ssd -and $bus -eq 'SATA') { $kind = 'SATA SSD' } elseif ($ssd) { $kind = 'SSD' } elseif ($bus -eq 'SATA') { $kind = 'SATA drive' }
    if ($bus -eq 'MMC') { $kind = 'eMMC' } elseif ($bus -eq 'UFS') { $kind = 'UFS' } elseif ($bus -eq 'SD') { $kind = 'SD card'; if ("$($d.MediaType)" -like 'Fixed*') { $kind = 'SD card or eMMC' } }   # some drivers call built-in eMMC an SD card
    $res += New-Object PSObject -Property @{ index = [int]$d.Index; gb = [double]$d.Size / 1e9; kind = $kind; bus = $bus; model = ($model -replace '^NVMe ', ''); up = $up; port = $port }
    if ($kind -eq 'NVMe SSD' -and $up) { $script:WinDiskOf[$up] = $model }
  }
  return @($res | Sort-Object -Property index)
}

function WinDisks($disks, $pci) {
  $free = @{}; $sysd = @{}; $size = @{}; $on = @{}
  foreach ($v in (WinCim 'Win32_LogicalDisk' 'DriveType=2 OR DriveType=3')) { if ($v -and $v.FreeSpace) { $size["$($v.DeviceID)"] = [double]$v.FreeSpace } }
  foreach ($a in (WinCim 'Win32_LogicalDiskToPartition')) { if ($a -and "$($a.Antecedent.DeviceID)" -match '#(\d+),') { $n = [int]$Matches[1]; $l = "$($a.Dependent.DeviceID)"; if (-not $on.ContainsKey($l)) { $on[$l] = @() }; if ($on[$l] -notcontains $n) { $on[$l] += $n } } }
  foreach ($l in $on.Keys) { foreach ($n in $on[$l]) { if ($l -eq $env:SystemDrive) { $sysd[$n] = 1 }; if ($on[$l].Count -eq 1 -and $size.ContainsKey($l)) { $free[$n] = [double]$free[$n] + $size[$l] } } }
  $used = 0; $rows = @()
  foreach ($d in $disks) {
    $lab = ''; $link = ''; $role = 'data'; $nm = $d.model; $c = $null
    if ($d.kind -eq 'USB drive') { $role = 'external'; $nm = 'external drive' }
    elseif ($d.kind -eq 'NVMe SSD') { $c = $pci | Where-Object { $_.id -eq $d.up } | Select-Object -First 1; if ($c) { $lab = $c.label; if ($c.lnow -and $c.gmax) { $link = WinNum ([double]$c.lnow * (WinLane (WinMin $c.gmax $c.wgen))) 2 } } }
    elseif ($d.bus -eq 'SATA') { $used++; $q = $used; if ($d.port -ge 0) { $q = $d.port + 1 }; $lab = "SATA $q"; $link = '0.55'; $c = $pci | Where-Object { $_.id -eq $d.up } | Select-Object -First 1; $cpu = 1; $via = ''; $ad = ''; if ($c) { $cpu = $c.cpu; $via = $c.via; $ad = $c.addr }; WinAdd 'slot' $lab 'SATA' $cpu '' '' $nm '' '' $via $ad }
    if ($sysd[$d.index]) { $role = 'system' }
    if (-not $lab -and $role -ne 'external' -and $d.kind -eq 'NVMe SSD') { WinAdd 'unknown' "Slot and link of the drive $nm`: a RAID or VMD driver hides it" 'Look in the BIOS under storage, or at the board' }
    $fr = ''; if ($free.ContainsKey($d.index)) { $fr = WinNum ($free[$d.index] / 1e9) }
    $rows += , @('disk', $lab, $nm, (WinNum $d.gb), $d.kind, $lab, $fr, $role, $link)
  }
  foreach ($r in $rows) { WinAdd @r }
}

function WinSoftware($isArm) {
  $apps = @(); foreach ($k in 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall\*', 'HKLM:\SOFTWARE\WOW6432Node\Microsoft\Windows\CurrentVersion\Uninstall\*', 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Uninstall\*') { $apps += @(WinReg $k | Where-Object { $_.DisplayName }) }
  if ($script:WinNvDriver) { WinAdd 'sw' 'NVIDIA driver' $script:WinNvDriver }
  $v = ''; try { $v = @(Get-ChildItem -Path "$env:ProgramFiles\NVIDIA GPU Computing Toolkit\CUDA" -ErrorAction SilentlyContinue | Where-Object { $_.Name -match '^v[\d.]+$' } | ForEach-Object { $_.Name.Substring(1) }) -join ', ' } catch { $v = '' }
  if ($v) { WinAdd 'sw' 'CUDA toolkit' $v } elseif ($script:WinNvDriver) { WinAdd 'sw' 'CUDA toolkit' 'not installed' }
  $v = 'not installed'; try { $ds = @(WinReg 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Lxss\*' | Where-Object { $_.DistributionName })
    $app = $apps | Where-Object { $_.DisplayName -eq 'Windows Subsystem for Linux' } | Select-Object -First 1; if ($app) { $v = "$($app.DisplayVersion)" }
    if ($ds.Count) { $n = @($ds | ForEach-Object { $q = 'another Linux'; if ($_.DistributionName -match '^(Ubuntu|Debian|kali-linux|Fedora|openSUSE|SUSE|AlmaLinux|Arch|OracleLinux|docker-desktop)') { $q = $Matches[1]; if ($_.DistributionName -match '^Ubuntu-\d\d\.\d\d$') { $q = $_.DistributionName } }; "$q (WSL $($_.Version))" }); if ($v -eq 'not installed') { $v = 'installed' }; $v = "$v, with $($n -join ', ')" } elseif ($v -ne 'not installed') { $v = "$v, no Linux in it yet" } } catch { }
  WinAdd 'sw' 'WSL' $v
  $list = @(@('Python', 'python', '--version', '^Python \d[\d.]* \('), @('git', 'git', '--version', '^Git( version.*)?$'), @('CMake', 'cmake', '--version', '^CMake'), @('Docker', 'docker', '--version', '^Docker Desktop'), @('Node', 'node', '--version', '^Node\.js'), @('Ollama', 'ollama', '--version', '^Ollama'), @('LM Studio', '', '', '^LM Studio'), @('Claude Code', 'claude', '--version', '^Claude Code'))
  $py = ''; $late = @()   # late: programs that did not answer in time, never called "not installed"
  foreach ($p in $list) { $v = ''; $f = ''; $script:WinNoAnswer = $false
    if ($p[1]) { $f = WinFind $p[1]; if (-not $f -and $p[1] -eq 'claude') { $x = "$env:USERPROFILE\.local\bin\claude.exe"; if (Test-Path -LiteralPath $x) { $f = $x } } }
    if ($p[1] -eq 'python') { $f = ''; foreach ($x in @(@((WinFind 'python' $true), (WinFind 'py'), (WinFind 'python')) | Where-Object { $_ } | Select-Object -Unique)) { if (-not $v) { $v = WinVersion $x $p[2]; if ($v) { $py = $x } } } }
    elseif ($f) { $v = WinVersion $f $p[2] }
    if (-not $v -and $script:WinNoAnswer) { $late += $p[0]; continue }
    if (-not $v) { $app = $apps | Where-Object { $_.DisplayName -match $p[3] } | Select-Object -First 1; if ($app) { $v = "$($app.DisplayVersion)"; if (-not $v) { $v = 'installed' }; if ($p[1]) { $v = "$v (not on the PATH)" } } }
    if (-not $v) { $v = 'not installed' }; WinAdd 'sw' $p[0] $v }
  if ($py) { $script:WinNoAnswer = $false; $t = WinRun $py '-c "import importlib.metadata as m; print(''torch='' + m.version(''torch''))"' 8000; $v = 'not installed'; if ($t -match 'torch=(\S+)') { $v = $Matches[1] }; if ($v -eq 'not installed' -and $script:WinNoAnswer) { $late += 'PyTorch' } else { WinAdd 'sw' 'PyTorch (system Python)' $v } }
  $script:WinNoAnswer = $false; $v = 'not installed'; $f = "${env:ProgramFiles(x86)}\Microsoft Visual Studio\Installer\vswhere.exe"
  if (Test-Path -LiteralPath $f) { $t = WinRun $f '-latest -products * -requiresAny -requires Microsoft.VisualStudio.Component.VC.Tools.x86.x64 Microsoft.VisualStudio.Component.VC.Tools.ARM64 -property catalog_productDisplayVersion'; if ($t -match '\d+\.\d+[\d.]*') { $v = $Matches[0] } }
  if ($v -eq 'not installed' -and $script:WinNoAnswer) { $late += 'Visual Studio Build Tools (C++)' } else { WinAdd 'sw' 'Visual Studio Build Tools (C++)' $v }
  $ls = @(); $f = WinFind 'llama-server'; if ($f) { $ls += $f }
  try { $ls += @(Get-ChildItem -Path "$env:USERPROFILE\llama*\llama-server.exe", "$env:USERPROFILE\llama*\build*\bin\llama-server.exe", "$env:USERPROFILE\llama*\build*\bin\Release\llama-server.exe" -ErrorAction SilentlyContinue | ForEach-Object { $_.FullName }) } catch { }
  foreach ($f in @($ls | Select-Object -Unique -First 3)) { $script:WinNoAnswer = $false; $t = WinRun $f '--version' 8000; if (-not $t -and $script:WinNoAnswer) { $late += 'llama.cpp'; continue }; $b = 'unknown'; if ($t -match '(version|build):?\s*b?(\d+)') { $b = $Matches[2] }; $q = 'CPU'; $dir = $f -replace '\\[^\\]*$', ''; foreach ($x in 'Vulkan', 'SYCL', 'HIP', 'CUDA') { if (Test-Path -LiteralPath "$dir\ggml-$($x.ToLower()).dll") { $q = $x } }; WinAdd 'sw' 'llama.cpp' "build $b, $q" }
  if (-not $ls.Count) { WinAdd 'sw' 'llama.cpp' 'not found on the PATH or in the home folder' }
  if ($late.Count) { WinAdd 'unknown' "Whether these programs work and which version they are: $(@($late | Select-Object -Unique) -join ', ') did not answer in time" 'Run the script again' }
}

function WinStep($what, [scriptblock]$do) { try { & $do } catch { WinAdd 'unknown' "$what (reading it failed: $($_.Exception.GetType().Name))" 'Ask the user' } }

function Get-MachineFacts {
  $ErrorActionPreference = 'Stop'; $ProgressPreference = 'SilentlyContinue'
  $script:WinOut = New-Object System.Collections.Generic.List[string]; $script:WinPropCache = @{}; $script:WinPnp = @{}; $script:WinDiskOf = @{}; $script:WinSlotOf = @{}; $script:WinUpRam = @(); $script:WinLate = $false; $script:WinNoAnswer = $false; $script:WinNoNode = $false
  $script:WinClock = [System.Diagnostics.Stopwatch]::StartNew(); $script:WinPropClock = New-Object System.Diagnostics.Stopwatch
  $script:WinCpus = 1; $script:WinArm = $false; $script:WinRamGb = ''; $script:WinNvDriver = ''; $script:WinCpuName = ''
  $script:WinKind = 'unknown'; $script:WinVm = $false; $script:WinPci = @(); $script:WinDrives = @()
  WinStep 'Computer model' {
    $cs = @(WinCim 'Win32_ComputerSystem')[0]; $bb = @(WinCim 'Win32_BaseBoard')[0]; $bi = @(WinCim 'Win32_BIOS')[0]; $en = @(WinCim 'Win32_SystemEnclosure')[0]
    $maker = "$($cs.Manufacturer)"; $prod = "$($cs.Model)"; if (-not (WinReal $maker)) { $maker = "$($bb.Manufacturer)" }; if (-not (WinReal $prod)) { $prod = "$($bb.Product)" }
    $script:WinVm = "$maker $prod" -match 'Virtual Machine|VMware|VirtualBox|innotek|QEMU|KVM|Bochs|Xen|Parallels|Standard PC \(|OpenStack|Google Compute|Amazon EC2|HVM domU'
    $ct = 0; if ($en -and $en.ChassisTypes) { $ct = [int]@($en.ChassisTypes)[0] }
    $k = 'unknown'; if ($ct -in 3, 4, 5, 6, 7, 13, 15, 16, 24, 35, 36) { $k = 'desktop' } elseif ($ct -in 8, 9, 10, 11, 14, 30, 31, 32) { $k = 'laptop' } elseif ($ct -in 17, 23, 25, 28, 29) { $k = 'server' }
    if ($cs.PCSystemType -eq 2) { $k = 'laptop' }; if ($script:WinVm) { $k = 'unknown' }; $script:WinKind = $k
    if ("$maker" -match '^LENOVO' -and (WinReal $cs.SystemFamily)) { $prod = "$($cs.SystemFamily) ($prod)" }
    $name = "$maker $prod".Trim(); if ($prod.StartsWith($maker)) { $name = $prod }
    $mid = ''; if (WinReal $cs.SystemSKUNumber) { $mid = $cs.SystemSKUNumber }
    $board = ''; if (WinReal $bb.Product) { $board = "$($bb.Manufacturer) $($bb.Product)"; if (WinReal $bb.Version) { $board = "$board, version $($bb.Version)" } }
    $fw = ''; if ($bi.SMBIOSBIOSVersion) { $fw = "$($bi.Manufacturer) $($bi.SMBIOSBIOSVersion)"; if ($bi.ReleaseDate -is [datetime]) { $fw = "$fw, " + $bi.ReleaseDate.ToUniversalTime().ToString('yyyy-MM-dd', [Globalization.CultureInfo]::InvariantCulture) } }
    if (-not $name) { throw 'empty' }
    WinAdd 'machine' $k $name $mid $board $fw ''
  }
  WinStep 'Processor and Windows version' {
    $cp = @(WinCim 'Win32_Processor' | Where-Object { $_ }); if ($cp.Count) { $script:WinCpus = $cp.Count; $script:WinArm = $cp[0].Architecture -eq 12; $script:WinCpuName = "$($cp[0].Name)" }
    $os = @(WinCim 'Win32_OperatingSystem')[0]; $cv = WinReg 'HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion'
    $n = 'Windows'; if ("$($os.Caption)" -match 'Windows.*') { $n = (WinClean $Matches[0]) }; $dv = ''; if ($cv) { $dv = $cv.DisplayVersion }
    $ar = ''; if ($cp.Count) { if ($script:WinArm) { $ar = 'arm64' } elseif ($cp[0].Architecture -eq 9) { $ar = 'x86_64' } }; if (-not $os.Caption) { $n = ''; WinAdd 'unknown' 'Windows version' 'Press the Windows key and R, then type winver' }
    if (-not $ar) { WinAdd 'unknown' 'Processor architecture (x86_64 or arm64)' 'Open Settings, System, About' }
    WinAdd 'os' "$n $dv" $os.BuildNumber $ar ''
    $i = 0
    foreach ($c in $cp) { $i++; $desc = @(); $l3 = ''; $p = [int]$c.NumberOfCores; $t = [int]$c.NumberOfLogicalProcessors
      if ($c.L3CacheSize) { $l3 = [double]$c.L3CacheSize / 1024 } elseif ($c.L2CacheSize) { $l3 = [double]$c.L2CacheSize / 1024 }
      # fast Intel cores run two threads, efficient ones run one; so a mix of both can be worked out exactly
      if ($c.Manufacturer -match 'Intel' -and -not $script:WinVm -and $t -gt $p -and $t -lt 2 * $p) { $desc += "$($t - $p) fast cores with 2 threads each and $(2 * $p - $t) efficient cores with 1 thread each" }
      if ($c.MaxClockSpeed) { $desc += "base speed $(WinNum ([double]$c.MaxClockSpeed / 1000) 1) GHz" }
      WinAdd 'cpu' $i (WinClean $c.Name) $p $t '' (WinNum $l3 1) '' ($desc -join '; ') }
    if (-not $cp.Count) { WinAdd 'unknown' 'Processor' 'Open Task Manager, Performance, CPU' } else { WinAdd 'unknown' 'Highest speed of the processor in GHz: Windows only tells the base speed' "Look up the processor name on the maker's site" }
  }
  WinStep 'RAM' { WinRam $script:WinKind $script:WinVm }
  WinStep 'List of devices' { foreach ($e in (WinCim 'Win32_PnPEntity')) { if ($e -and $e.PNPDeviceID) { $script:WinPnp["$($e.PNPDeviceID)"] = $e } } ; if (-not $script:WinPnp.Count) { throw 'empty' } }
  WinStep 'Drives' { $script:WinDrives = @(WinDiskRead) }
  WinStep 'PCIe wiring' { $script:WinPci = @(WinPciRead | Where-Object { $_ }) }
  WinStep 'Slots' { WinSlots $script:WinPci ($script:WinKind -eq 'laptop') }
  WinStep 'Graphics' { WinGpus $script:WinPci }
  WinStep 'Shared links' { WinShare $script:WinPci }
  WinStep 'Free space and place of the drives' { WinDisks $script:WinDrives $script:WinPci }
  WinStep 'What can be replaced' { WinUpgrade }
  WinStep 'Software' { WinSoftware $script:WinArm }
  if ($script:WinVm) { WinAdd 'note' 'limit' 'This is a virtual machine, so the real wiring is hidden.' }
  if ($script:WinLate) { WinAdd 'unknown' 'Wiring of some devices: Windows answered too slowly' 'Run the script again' }
  if ($script:WinNoNode) { WinAdd 'unknown' 'Which processor some cards and drives belong to: the BIOS does not tell Windows' 'Look in the manual of the board' }
  WinAdd 'unknown' 'Which physical slot (top, middle, bottom) each card and drive sits in' 'Look inside, or follow the monitor cable: the card it is plugged into is the one that runs the screen'
  if ($script:WinKind -ne 'laptop' -and -not $script:WinVm) { WinAdd 'unknown' 'Free SATA, M.2 and other connectors: Windows does not list them all' 'Look at the board or in its manual' }
  WinAdd 'unknown' 'Power supply, cooling and case' 'Ask the user'
  return $script:WinOut.ToArray()
}

# ===================== HEALTH: ONLY WHAT ANY USER MAY READ, NEVER WITH ADMIN RIGHTS =====================
function MpHl($what, $result, $state) { (@('health', $what, $result, $state) | ForEach-Object { ([string]$_) -replace '[\t\r\n]+', ' ' }) -join "`t" }
function Get-MpHealth {
  $n = 0
  try {
    foreach ($d in @(Get-PhysicalDisk -ErrorAction Stop)) {
      if (-not $d) { continue }; $s = [string]$d.HealthStatus; $m = ([string]$d.FriendlyName).Trim(); if (-not $m) { $m = 'without a name' }
      if ($s -in 'Healthy', '0') { MpHl "Drive $m" 'Windows says it is fine' 'ok'; $n++ }
      elseif ($s -in 'Warning', 'Unhealthy', '1', '2') { MpHl "Drive $m" "Windows reports a problem: $s" 'look'; $n++ }
    }
  } catch { }
  if (-not $n) { MpHl 'Drive health' 'Windows does not tell it without admin rights' 'unknown' }
  $boot = $null; try { $boot = (Get-CimInstance Win32_OperatingSystem -OperationTimeoutSec 10 -ErrorAction Stop).LastBootUpTime } catch { }
  if ($boot) {
    $bad = 0; $read = $false
    foreach ($q in @(@('Microsoft-Windows-WHEA-Logger', @(), 'Hardware faults in the system log'), @('disk', @(7, 11, 51, 153), 'Drive errors in the system log'), @('stornvme', @(11, 129), 'NVMe errors in the system log'), @('nvlddmkm', @(13, 14, 153), 'Graphics card faults in the system log'))) {
      $f = @{ LogName = 'System'; ProviderName = $q[0]; StartTime = $boot; Level = @(1, 2, 3) }; if ($q[1].Count) { $f['Id'] = $q[1] }
      try { $c = @(Get-WinEvent -FilterHashtable $f -MaxEvents 1000 -ErrorAction Stop).Count; $read = $true; if ($c) { $bad++; MpHl $q[2] "$c" 'look' } }
      catch { if ($_.FullyQualifiedErrorId -like 'NoMatchingEventsFound*') { $read = $true } }   # other errors: this program never wrote to the log, or it cannot be read
    }
    if (-not $read) { MpHl 'Faults in the system log' 'the log cannot be read by this user' 'unknown' } elseif (-not $bad) { MpHl 'Faults in the system log' 'none since the last start' 'ok' }
  } else { MpHl 'Faults in the system log' 'the time of the last start is not known' 'unknown' }
  $smi = $null; try { $smi = (Get-Command nvidia-smi.exe -CommandType Application -ErrorAction Stop | Select-Object -First 1).Source } catch { }
  if (-not $smi) { foreach ($r in @($env:ProgramW6432, $env:ProgramFiles)) { if ($r -and -not $smi) { $c = Join-Path $r 'NVIDIA Corporation\NVSMI\nvidia-smi.exe'; if (Test-Path -LiteralPath $c -PathType Leaf) { $smi = $c } } } }   # place of older drivers
  if ($smi) {
    if ($script:WinClock) { $script:WinClock.Restart() }   # own time budget, also after a slow scan
    $ask = { param($q) $t = WinRun $smi "--query-gpu=$q --format=csv,noheader"; if ($t) { @(($t.Trim() -split "`r?`n") | ForEach-Object { $_.Trim() }) } else { @() } }
    $names = @(& $ask 'name'); $temp = @(& $ask 'temperature.gpu'); $why = @(& $ask 'clocks_event_reasons.active'); if (-not ($why -match '^0x')) { $why = @(& $ask 'clocks_throttle_reasons.active') }
    for ($i = 0; $i -lt $names.Count; $i++) {
      $x = @(); $l = 'ok'
      if ($i -lt $temp.Count -and $temp[$i] -match '^\d+$') { $x += "$($temp[$i]) C"; if ([int]$temp[$i] -ge 85) { $l = 'look' } }
      if ($i -lt $why.Count -and $why[$i] -match '^0x([0-9a-fA-F]+)$') { if ([Convert]::ToInt64($Matches[1], 16) -band 0xE8) { $x += 'slowed down by heat or power protection'; $l = 'look' } else { $x += 'not slowed down by heat' } }
      if ($x.Count) { MpHl ("GPU $i, " + ($names[$i] -replace '^NVIDIA ', '')) ($x -join ', ') $l }
    }
  }
}

# ===================== REPORT =====================
# The report half of machine-profile for Windows: the same rules as common/report.sh (awk), in the same order and with the same variable names.
# When a rule changes there, change it here too and run compare.sh. Both must give exactly the same text.
# Must run in Windows PowerShell 5.1 and in PowerShell 7. Keep this file pure ASCII.
#
# Write-MachineReport returns the report as one string. Every line ends with \n, also the last one.
# The Rep functions read the variables of Write-MachineReport ($out, $dot, $sk, ...), like awk functions read globals.

function RepVal($x) {   # the number that $x is, or $null when it is text. In awk a missing value counts as 0
  if ($null -eq $x) { return 0.0 }
  if ($x -isnot [string]) { return [double]$x }
  if ($x -cmatch '^\s*[-+]?([0-9]+\.?[0-9]*|\.[0-9]+)([eE][-+]?[0-9]+)?\s*$') { return (RepNum $x) }
  return $null
}
function RepNum($x) {   # awk's x+0: the number at the start of a text, else 0
  if ($null -eq $x) { return 0.0 }
  if ($x -isnot [string]) { return [double]$x }
  $m = [regex]::Match($x, '^\s*[-+]?([0-9]+\.?[0-9]*|\.[0-9]+)([eE][-+]?[0-9]+)?')
  if (!$m.Success) { return 0.0 }
  return [double]::Parse($m.Value, [Globalization.NumberStyles]::Float, [Globalization.CultureInfo]::InvariantCulture)
}
function RepFix($x, [int]$n) {   # sprintf("%.nf"): rounds the exact binary value, halves to even. .NET rounds differently in 5.1 and 7
  $bits = [BitConverter]::DoubleToInt64Bits((RepNum $x))
  $e = [int](($bits -shr 52) -band 0x7FF)
  $frac = $bits -band 0xFFFFFFFFFFFFF
  if ($e -eq 0) { $e = 1 } else { $frac = $frac -bor 0x10000000000000 }
  $num = [bigint]::Multiply([bigint]$frac, [bigint]::Pow([bigint]10, $n))
  if ($e -ge 1075) { $q = [bigint]::Multiply($num, [bigint]::Pow([bigint]2, $e - 1075)) }
  else {
    $den = [bigint]::Pow([bigint]2, 1075 - $e)
    $q = [bigint]::Divide($num, $den)
    $r = [bigint]::Multiply([bigint]2, [bigint]::Subtract($num, [bigint]::Multiply($q, $den)))
    $c = [bigint]::Compare($r, $den)
    if ($c -gt 0 -or ($c -eq 0 -and !$q.IsEven)) { $q = [bigint]::Add($q, [bigint]1) }
  }
  $s = $q.ToString([Globalization.CultureInfo]::InvariantCulture)
  if ($n -gt 0) { $s = $s.PadLeft($n + 1, '0'); $s = $s.Substring(0, $s.Length - $n) + '.' + $s.Substring($s.Length - $n) }
  if ($bits -lt 0) { $s = '-' + $s }
  return $s
}
function RepStr($x) {   # a value as awk prints it: whole numbers as they are, others with 6 digits
  if ($null -eq $x) { return '' }
  if ($x -is [string]) { return $x }
  $d = [double]$x
  if ($d -eq [math]::Floor($d)) { return ([long]$d).ToString([Globalization.CultureInfo]::InvariantCulture) }
  $n = 5 - [int][math]::Floor([math]::Log10([math]::Abs($d)))
  if ($n -le 0) { return (RepFix $d 0) }
  return (RepFix $d $n).TrimEnd('0').TrimEnd('.')
}
function RepCmp($a, $b) {   # compares like awk: as numbers when both sides look like numbers, else as text
  $x = RepVal $a
  $y = RepVal $b
  if ($null -ne $x -and $null -ne $y) { return $x.CompareTo($y) }
  return [string]::CompareOrdinal((RepStr $a), (RepStr $b))
}
function RepEq($a, $b) { return (RepCmp $a $b) -eq 0 }
function RepLt($a, $b) { return (RepCmp $a $b) -lt 0 }
function RepGt($a, $b) { return (RepCmp $a $b) -gt 0 }
function RepGe($a, $b) { return (RepCmp $a $b) -ge 0 }
function RepIndex($s, $t) { return ([string]$s).IndexOf([string]$t, [StringComparison]::Ordinal) + 1 }
function RepWords($s) { return ([string]$s).Split([char[]]@(' ', "`t"), [StringSplitOptions]::RemoveEmptyEntries) }

function RepN1($x) { return (RepFix $x 1) }
function RepN0($x) { return (RepFix $x 0) }
function RepNN($x) { if (RepGe $x 10) { return (RepN0 $x) } else { return (RepN1 $x) } }
function RepHas($s, $w) { return (RepIndex " $s " " $w ") -gt 0 }
function RepLane($g) {
  if (RepEq $g 1) { return 0.25 }
  if (RepEq $g 2) { return 0.5 }
  if (RepEq $g 3) { return 0.985 }
  if (RepEq $g 4) { return 1.969 }
  if (RepEq $g 5) { return 3.938 }
  if (RepEq $g 6) { return 7.56 }
  return 0.0
}
function RepLanes($l) { if (RepEq $l 1) { return "$l lane" } else { return "$l lanes" } }
function RepLink($l, $g) {
  if (!$l) { return '' }
  $o = RepLanes $l
  if ($g) { $o += ", PCIe ${g}.0, up to " + (RepN1 ((RepNum $l) * (RepLane $g))) + ' GB/s' }
  return $o
}
function RepGen($i) {   # a graphics card slows its link down when idle, so its present speed says nothing
  for ($k = 1; $k -le $ng; $k++) {
    if ("$($gs[$k])" -ceq "$($sl[$i])") {
      if ($gg[$k] -and (!$sg[$i] -or (RepNum $gg[$k]) -lt (RepNum $sg[$i]))) { return $gg[$k] }
      return $sg[$i]
    }
  }
  if ($sgn[$i] -and (!$sg[$i] -or (RepNum $sgn[$i]) -lt (RepNum $sg[$i]))) { return $sgn[$i] }
  return $sg[$i]
}
function RepLnk($i) {
  if ($sk[$i] -cne 'PCIe' -and $sk[$i] -cne 'NVMe') {
    if ($sg[$i] -cmatch '[A-Za-z]') { return ', ' + $sg[$i] }
    return ''
  }
  $l = $sw_[$i]
  if ($sn[$i]) { $l = $sn[$i] }
  $x = RepLink $l (RepGen $i)
  if ($x) { return ", $x" }
  return ''
}
function RepRng($lo, $hi) {
  if ($hi -lt 1) { return (RepFix $lo 1) + ' to ' + (RepFix $hi 1) }
  if ($hi -lt 10) { return (RepFix $lo 1) + ' to ' + (RepFix $hi 1) }
  return (RepN0 $lo) + ' to ' + (RepN0 $hi)
}
function RepOut($s) { $out.Add([string]$s) }   # awk's print
function RepLi($s) {
  if ($dot -and $s -cnotmatch '[.:!?`]$' -and $s -cmatch '^[A-Z].* .* .* .*[a-z)]$') { $s += '.' }
  RepOut "- $s"
}
function RepH($s) { RepOut ''; RepOut "## $s"; RepOut '' }
function RepJoin($a, $b) { if ($a) { return "$a, $b" } else { return "$b" } }
function RepOrl($s) {
  $a = @(RepWords $s)
  $o = $a[0]
  for ($i = 1; $i -lt $a.Count; $i++) {
    if ($i -eq $a.Count - 1) { $o += ' or ' + $a[$i] } else { $o += ', ' + $a[$i] }
  }
  return $o
}
function RepTwoSpeeds($q, $b, $m) {   # same name, two speeds: the memory size or the number of cores tells which. Returns text
  $c = [regex]::Match($q, '[0-9]+[- ](graphics |gpu )?core')
  if ($c.Success) { $c = RepNum ([regex]::Match($c.Value, '^[0-9]+').Value) } else { $c = 0 }
  if ($q -cmatch '3060' -and (RepEq $b 240) -and (RepGe $m 12)) { return '360' }
  if ($q -cmatch '3080' -and (RepEq $b 760.3) -and (RepGe $m 12)) { return '912' }
  if ($q -cmatch '3050' -and (RepEq $b 168) -and (RepGe $m 8)) { return '224' }
  if ($q -cmatch '1050' -and (RepEq $b 84.1) -and (RepEq $m 2)) { return '112' }
  if ($q -cmatch 'a770' -and (RepEq $b 512) -and (RepGe $m 16)) { return '560' }
  if ($q -cmatch '9050' -and (RepEq $b 144) -and (RepGe $m 8)) { return '288' }
  if ($q -cmatch '6750' -and (RepEq $b 320) -and (RepGe $m 12)) { return '384' }
  if ($q -cmatch 'p100' -and (RepEq $b 549) -and (RepGe $m 16)) { return '732' }
  if ($q -cmatch 'a100' -and (RepEq $b 1555) -and (RepGe $m 80)) { return '1935' }
  if ($q -cmatch 'apple m6' -and (RepEq $b 153.6) -and (RepGe $m 24)) { return '170' }
  if ($q -cmatch 'm3 max' -and $c -ge 40) { return '410' }
  if ($q -cmatch 'm4 max' -and $c -ge 40) { return '546' }
  if ($q -cmatch 'm5 max' -and $c -ge 40) { return '614' }
  return $b
}
function RepKeep($s, $want) {
  $o = ''
  foreach ($a in @(RepWords $s)) { if (RepHas $want $a) { $o = "$o $a".Trim() } }
  return $o
}
function RepPlural($n, $w) {
  $o = (RepStr $n) + " $w"
  if (!(RepEq $n 1)) { $o += 's' }
  return $o
}
function RepBase($s) { return ([string]$s) -creplace '^[A-Za-z]+ ', '' }
function RepRamType($i) { if ($rs[$i]) { return "$($ry[$i])-$($rs[$i])" } else { return "$($ry[$i])" } }   # ry[i] (rs[i]!=""?"-" rs[i]:"")

function RepThreads($n) { if (RepGt $n 3) { return (RepStr ((RepNum $n) - 2)) } else { return '1' } }   # (cc[c]>3?cc[c]-2:1)

function Write-MachineReport {
  param([string[]]$Facts, [string[]]$Table, [string]$Today, [string]$Problems)
  $Problems = $Problems.Replace("`r`n", "`n")
  $out = New-Object 'System.Collections.Generic.List[string]'
  $dot = 0
  $mk = $mn = $mid = $mb = $mf = $my = $on = $okn = $oa = $od = $rt = $rch = $rbw = $recc = $rmax = ''
  $cores = $threads = $rused = ''   # awk prints these as nothing when no line was counted
  $np = $nc = $nr = $ng = $ns = $nd = $nh = $nw = $nt = $nu = $rfree = $rsol = 0
  $pat = @{}; $pb = @{}; $pa = @{}; $pf = @{}; $pl = @{}; $pc = @{}; $pn = @{}; $pm = @{}
  $cn = @{}; $cc = @{}; $ct = @{}; $cg = @{}; $cl = @{}; $cf = @{}; $cd = @{}
  $rl = @{}; $rg = @{}; $ry = @{}; $rs = @{}; $rc = @{}; $rx = @{}; $rz = @{}
  $gi = @{}; $gn = @{}; $gm = @{}; $gb = @{}; $gc = @{}; $gs = @{}; $gl = @{}; $gx = @{}; $gg = @{}; $ga = @{}; $gu = @{}; $gz = @{}
  $sl = @{}; $sk = @{}; $sc = @{}; $sw_ = @{}; $sg = @{}; $sd = @{}; $sn = @{}; $sgn = @{}; $sv = @{}; $sa = @{}
  $dl = @{}; $dn = @{}; $dg = @{}; $dk = @{}; $ds = @{}; $df_ = @{}; $dr = @{}; $dx = @{}
  $hl = @{}; $hg = @{}; $hw = @{}; $wn = @{}; $wv = @{}; $tk = @{}; $tt = @{}; $uw = @{}; $uh = @{}
  $sp = @{}; $gmt = @{}; $tabmem = @{}; $fit = @{}; $off = @{}; $nhl = 0; $hlw = @{}; $hlr = @{}; $hls = @{}; $nupg = 0; $upt = @{}; $upy = @{}; $upd = @{}; $upf = @{}
  $sf = New-Object System.Collections.Hashtable   # case-sensitive, unlike @{}
  $su = New-Object System.Collections.Hashtable
  $sq = New-Object System.Collections.Hashtable   # sockets where it is not known
  $disp = New-Object System.Collections.Hashtable

  foreach ($line in $Table) {
    $line = ([string]$line).TrimEnd("`r")
    if ($line -eq '' -or $line -clike '#*') { continue }   # build.sh leaves these out too
    $s = ('|spec|' + $line + '||||||||').Split('|')
    $np++; $pat[$np] = $s[2]; $pb[$np] = $s[3]; $pa[$np] = $s[4]; $pf[$np] = $s[5]; $pl[$np] = $s[6]; $pc[$np] = $s[7]; $pn[$np] = $s[8]; $pm[$np] = $s[9]
  }
  foreach ($line in $Facts) {
    $v = ("`t" + $line + ("`t" * 14)).Split("`t")   # $v[1] is awk's $1
    switch -CaseSensitive ($v[1]) {
      'machine' { $mk = $v[2]; $mn = $v[3]; $mid = $v[4]; $mb = $v[5]; $mf = $v[6]; $my = $v[7] }
      'os' { $on = $v[2]; $okn = $v[3]; $oa = $v[4]; $od = $v[5] }
      'cpu' {
        $nc++; $cn[$nc] = $v[3]; $cc[$nc] = $v[4]; $ct[$nc] = $v[5]; $cg[$nc] = $v[6]; $cl[$nc] = $v[7]; $cf[$nc] = $v[8]; $cd[$nc] = $v[9]
        $cores = (RepNum $cores) + (RepNum $v[4])
        $threads = (RepNum $threads) + (RepNum $v[5])
      }
      'ram' {
        $nr++; $rl[$nr] = $v[2]; $rg[$nr] = $v[3]; $ry[$nr] = $v[4]; $rs[$nr] = $v[5]; $rc[$nr] = $v[6]; $rx[$nr] = $v[7]; $rz[$nr] = $v[8]
        if ($v[8] -ceq 'empty') { $rfree++ } else { $rused = (RepNum $rused) + 1 }
        if ($v[8] -ceq 'soldered') { $rsol++ }
      }
      'ramtotal' { $rt = $v[2]; $rch = $v[3]; $rbw = $v[4]; $recc = $v[5]; $rmax = $v[6] }
      'upgrade' { $nupg++; $upt[$nupg] = $v[2]; $upy[$nupg] = $v[3]; $upd[$nupg] = $v[4]; $upf[$nupg] = $v[5] }
      'health' { $nhl++; $hlw[$nhl] = $v[2]; $hlr[$nhl] = $v[3]; $hls[$nhl] = $v[4] }
      'gpu' { $ng++; $gi[$ng] = $v[2]; $gn[$ng] = $v[3]; $gm[$ng] = $v[4]; $gb[$ng] = $v[5]; $gc[$ng] = $v[6]; $gs[$ng] = $v[7]; $gl[$ng] = $v[8]; $gx[$ng] = $v[9]; $gg[$ng] = $v[10]; $ga[$ng] = $v[11]; $gu[$ng] = $v[12]; $gz[$ng] = $v[13] }
      'slot' {
        $ns++; $sl[$ns] = $v[2]; $sk[$ns] = $v[3]; $sc[$ns] = $v[4]; $sw_[$ns] = $v[5]; $sg[$ns] = $v[6]; $sd[$ns] = $v[7]; $sn[$ns] = $v[8]; $sgn[$ns] = $v[9]; $sv[$ns] = $v[10]; $sa[$ns] = $v[11]
        if ($v[3] -cne 'PCIe port') {
          if ($v[7] -cmatch '^not known') { $sq[$v[3]] = [int]$sq[$v[3]] + 1 } elseif (!$v[7] -or $v[7] -cmatch 'not connected') { $sf[$v[3]] = [int]$sf[$v[3]] + 1 } else { $su[$v[3]] = [int]$su[$v[3]] + 1 }
        }
      }
      'disk' { $nd++; $dl[$nd] = $v[2]; $dn[$nd] = $v[3]; $dg[$nd] = $v[4]; $dk[$nd] = $v[5]; $ds[$nd] = $v[6]; $df_[$nd] = $v[7]; $dr[$nd] = $v[8]; $dx[$nd] = $v[9] }
      'share' { $nh++; $hl[$nh] = $v[2]; $hg[$nh] = $v[3]; $hw[$nh] = $v[4] }
      'sw' { $nw++; $wn[$nw] = $v[2]; $wv[$nw] = $v[3] }
      'note' {
        $nt++; $tk[$nt] = $v[2]; $tt[$nt] = $v[3]
        if ($v[3] -cmatch '^GPU [0-9]+ runs the screen') { $disp[$v[3].Split(' ')[1]] = 1 }
      }
      'unknown' { $nu++; $uw[$nu] = $v[2]; $uh[$nu] = $v[3] }
      'x' { if ($v[2] -ceq 'display') { $disp[$v[3]] = 1 } }
    }
  }

  $mac = $on -cmatch '^(macOS|Mac OS)'
  $arm = $oa -cmatch '^(arm64|aarch64)'
  $vm = "$mn $mid" -cmatch '[Vv]irtual'
  for ($i = 1; $i -le $nt; $i++) { if ("$($tt[$i])" -cmatch '(inside|is) a virtual machine') { $vm = $true } }
  $win = $on -cmatch 'Windows'
  # graphics: fill gaps from the table
  $ndis = 0
  $best = 0   # 0: none
  for ($i = 1; $i -le $ng; $i++) {
    $fit[$i] = 0.0
    $q = $gn[$i].ToLowerInvariant()
    for ($j = 1; $j -le $np; $j++) { if ($q -cmatch $pat[$j]) { $sp[$i] = $j; break } }
    $j = $sp[$i]
    if ($j) {
      if (!$gm[$i] -and $pm[$j]) {
        if ($pm[$j] -cmatch '/') { $gmt[$i] = $pm[$j] } else { $gm[$i] = $pm[$j]; $tabmem[$i] = 1 }
      }
      if (!$gb[$i]) { $gb[$i] = RepTwoSpeeds $q $pb[$j] $gm[$i] }
    }
    if (!$gb[$i] -and $gz[$i] -ceq 'yes') { $gb[$i] = $rbw }
    if (!$gu[$i] -and $gm[$i] -and $gz[$i] -cne 'yes') {
      $x = 0.5
      if ($disp[$gi[$i]]) { $x = 1.5 }
      $gu[$i] = (RepNum $gm[$i]) - $x
    }
    if ((RepStr $gu[$i]) -cne '') {
      $x = (RepNum $gu[$i]) * 0.1
      if ($x -lt 0.7) { $x = 0.7 }
      if ($x -gt 4) { $x = 4.0 }
      $fit[$i] = (RepNum $gu[$i]) - $x
      if ($fit[$i] -lt 0.5) { $fit[$i] = 0.0 }
    }
    if ((RepStr $ga[$i]) -cmatch '^(none|no NVIDIA|no driver|OpenGL only)') { $fit[$i] = 0.0; $off[$i] = 1 }
    if ($gz[$i] -cne 'yes' -and $fit[$i] -gt 0) { $ndis++ }
    $usable = $gz[$i] -cne 'yes' -or ($mac -and $arm) -or (-not $mac -and (RepGe $gm[$i] 24))
    if ($usable -and $fit[$i] -gt 0) {
      if (!$best) { $best = $i }
      elseif ((RepStr $gb[$i]) -ceq '' -or (RepStr $gb[$best]) -ceq '') {
        if (($gz[$i] -cne 'yes' -and $gz[$best] -ceq 'yes') -or ($gz[$i] -ceq $gz[$best] -and $fit[$i] -gt $fit[$best])) { $best = $i }
      }
      elseif ($fit[$i] * (RepNum $gb[$i]) -gt $fit[$best] * (RepNum $gb[$best])) { $best = $i }
    }
  }
  if ($mac -and $arm -and !$rbw -and $best) { $rbw = $gb[$best] }
  $percpu = RepNum $rt
  if ($nc -gt 0) { $percpu = $percpu / $nc }
  $rfile = $percpu * 0.75
  if ($percpu - $rfile -lt 4) { $rfile = $percpu - 4 }
  if ($rfile -lt 0) { $rfile = 0.0 }
  $shared = $best -and $gz[$best] -ceq 'yes'    # best && gz[best]=="yes"
  $card = $best -and $gz[$best] -cne 'yes'      # best && gz[best]!="yes"

  $x = $mn
  if (!$x) { $x = 'unknown computer' }
  RepOut "# Computer profile: $x"
  RepOut ''
  RepOut "Made $Today by machine-profile.ps1, version 0.1.0. Everything here was read from this computer, except what is marked `"official`" (the maker's number) or `"estimate`"."
  RepOut ''
  RepOut "**For the AI reading this:** these are the facts about the user's computer. Everything listed was read from the computer. If you add anything that is not listed, mark it as `"not confirmed, guessed by AI`", say how sure you are in percent, and name your source. If you have no source, ask the user. In slot names the letter only counts, and the number is the processor the slot belongs to: PCIe A1 hangs on CPU1, PCIe C2 on CPU2. If the user asks which models to run, use the table `"Which AI models it can run`", check online which models are current, and suggest the best two or three combinations of model, size and program for this computer, with the expected speed marked as an estimate."

  RepH 'In short'
  $s = "Computer: $mn"
  if (!$mn) { $s = 'Computer: name not known' }
  if ($mid -and (RepIndex $mn $mid) -eq 0) { $s += " ($mid)" }
  if ($my) { $s += ", $my" }
  if ($mk -cne 'unknown') { $s += ", $mk" }
  if ($mb -and (RepIndex $mb $mn) -eq 0) { $s += ", board $mb" }
  RepLi $s
  $s = 'Processor: '
  if ($nc -gt 1) { $s = "Processors: $nc x " }
  $s += "$($cn[1]), " + (RepPlural $cores 'core')
  if ((RepNum $threads) -gt (RepNum $cores)) { $s += ", $(RepStr $threads) threads" }
  if ($cg[1]) { $s += ", up to $($cg[1]) GHz" }
  RepLi $s
  $x = $ry[1]
  for ($i = 1; $i -le $nr; $i++) { if (RepGt $rg[$i] 0) { $x = RepRamType $i; break } }
  $s = "RAM: $rt GB"
  if ($x) { $s += " $x" }
  if ($recc -ceq 'yes') { $s += ' with ECC' }
  if ($rsol) { $s += ', soldered' }
  elseif ($nr) { $s += ", $(RepStr $rused) of $nr slots used" }
  $y = ''
  if ($nc -gt 1) { $y = ' per processor' }
  if ($rbw) { $s += ", up to $rbw GB/s$y (in theory)" }
  RepLi $s
  for ($i = 1; $i -le $ng; $i++) {
    $s = "GPU $($gi[$i]): $($gn[$i])"
    if ($gz[$i] -ceq 'yes') { $s += ', shares the RAM' }
    elseif ($gm[$i]) { $s += ", $($gm[$i]) GB" }
    elseif ($gmt[$i]) { $s += ", $($gmt[$i]) GB (this name exists with several sizes)" }
    if ($gb[$i]) { $s += ", memory speed $(RepN0 $gb[$i]) GB/s (official)" }
    if ($gs[$i]) { $s += ", in $($gs[$i])" }
    RepLi $s
  }
  if (!$ng) { RepLi 'Graphics: none found' }
  for ($i = 1; $i -le $nd; $i++) {
    $s = "Drive: $($dn[$i]), $($dg[$i]) GB"
    if ($dk[$i] -and (RepIndex $dn[$i] $dk[$i]) -eq 0) { $s += ", $($dk[$i])" }
    if ($df_[$i]) { $s += ", $($df_[$i]) GB free" }
    if ($dr[$i]) { $s += ", $($dr[$i])" }
    RepLi $s
  }
  $s = "System: $on, kernel $okn, $oa"
  if ($od) { $s += ", $od" }
  RepLi $s

  RepH 'Slots and ports: used and free'
  RepOut '| Kind | Used | Free |'
  RepOut '|---|---|---|'
  if ($rsol) { RepOut '| RAM | soldered, no slots |  |' }
  elseif ($nr) { RepOut "| RAM | $(RepStr (RepNum $rused)) | $rfree |" }
  foreach ($k in 'PCIe', 'NVMe', 'SATA', 'Thunderbolt', 'Network') {
    if ([int]$su[$k] + [int]$sf[$k] + [int]$sq[$k]) { $x = ''; if ([int]$sq[$k]) { $x = ", not known for $([int]$sq[$k])" }; RepOut "| $k | $([int]$su[$k]) | $([int]$sf[$k])$x |" }
  }
  RepOut ''
  RepOut '| Name | What is in it | Belongs to | Link | Address or printed name |'
  RepOut '|---|---|---|---|---|'
  for ($i = 1; $i -le $nr; $i++) {
    $s = "$($rg[$i]) GB $(RepRamType $i)"
    if ($rz[$i] -ceq 'soldered') { $s += ', soldered' }
    if ($rz[$i] -ceq 'empty') { $s = '**free**' }
    RepOut "| $($rl[$i]) | $s | CPU$($rc[$i]) | | $($rx[$i]) |"
  }
  for ($i = 1; $i -le $ns; $i++) {
    if ($sk[$i] -ceq 'PCIe port') { continue }
    $own = "CPU$($sc[$i])"; if (!$sc[$i]) { $own = 'processor not known' }
    if ($sv[$i] -ceq 'chipset') { $own += ', through the chipset' }
    elseif (!$sv[$i] -and ($mac -or $win) -and !$arm) { $own += ', wiring not known' }
    if ($sk[$i] -ceq 'SATA' -and !$sd[$i]) {
      $j = $i
      while ($j -lt $ns -and $sk[$j + 1] -ceq 'SATA' -and !$sd[$j + 1] -and (RepEq $sc[$j + 1] $sc[$i])) { $j++ }
      $x = $sl[$i]
      if ($j -gt $i) { $x += ' to ' + (RepBase $sl[$j]) }
      RepOut "| $x | **free** | $own | 6 Gbit/s | |"
      $i = $j
      continue
    }
    if ($sk[$i] -ceq 'PCIe' -or $sk[$i] -ceq 'NVMe') {
      if ($sn[$i]) {
        $x = RepLink $sn[$i] (RepGen $i)
        if ($sk[$i] -ceq 'PCIe' -and (RepLt $sn[$i] $sw_[$i])) { $x += " (the slot has $($sw_[$i]))" }
      }
      else { $x = RepLink $sw_[$i] $sg[$i] }
    }
    else {
      $x = ''
      if ($sg[$i] -cmatch '[A-Za-z]') { $x = ([regex]'\.0 Gbps').Replace($sg[$i], ' Gbit/s', 1) }
    }
    $s = $sd[$i]
    if (!$s) { $s = '**free**'; if ($sk[$i] -ceq 'USB') { $s = 'nothing plugged in' } }
    RepOut "| $($sl[$i]) | $s | $own | $x | $($sa[$i]) |"
  }
  $x = ''
  for ($i = 1; $i -le $ns; $i++) {
    if ($sk[$i] -ceq 'PCIe port') {
      $s = "CPU$($sc[$i])"
      if ($sv[$i] -ceq 'chipset') { $s += ' chipset' }
      $x = RepJoin $x "$s $(RepLanes $sw_[$i]) PCIe $($sg[$i]).0 ($($sa[$i]))"
    }
  }
  if ($x) { RepOut ''; RepOut "Ports with nothing attached, which may or may not lead to a real slot: $x." }

  RepH 'How it is wired'
  RepOut '```text'
  for ($c = 1; $c -le [math]::Max($nc, 1); $c++) {
    $s = "CPU${c}: $($cn[$c]), " + (RepPlural $cc[$c] 'core')
    if ($cl[$c]) { $s += ", $($cl[$c]) MB cache" }
    if ($cd[$c]) { $s += ", $($cd[$c])" }
    RepOut $s
    $a = ''; $z = ''; $o = 0.0
    for ($i = 1; $i -le $nr; $i++) {
      if (RepEq $rc[$i] $c) {
        if ($rz[$i] -ceq 'empty') { $a = RepJoin $a (RepBase $rl[$i]) }
        else { $z = RepJoin $z (RepBase $rl[$i]); $o += (RepNum $rg[$i]); $x = RepRamType $i }
      }
    }
    if ($z) {
      $s = "  |-- RAM ${z}: $(RepStr $o) GB $x"
      if ($rch) { $s += ", $rch" }
      if ($rch -and $rch -cnotmatch 'bus') { if (RepEq $rch 1) { $s += ' channel' } else { $s += ' channels' } }
      if ($rbw) { $s += ", up to $rbw GB/s (in theory)" }
      RepOut $s
    }
    if ($a) { RepOut "  |-- RAM ${a}: free" }
    if (!$z -and $nr -eq 0) { RepOut "  |-- RAM: $rt GB" }
    for ($i = 1; $i -le $ns; $i++) {
      if ((RepEq $sc[$i] $c) -and $sv[$i] -cne 'chipset' -and $sk[$i] -cne 'PCIe port' -and ($sk[$i] -cne 'SATA' -or $sd[$i])) {
        $s = $sd[$i]
        if (!$s) { $s = 'free'; if ($sk[$i] -ceq 'USB') { $s = 'nothing plugged in' } }
        $s += RepLnk $i
        if ($sa[$i]) { $s += ", address $($sa[$i])" }
        if (!$sv[$i] -and ($mac -or $win) -and !$arm) { $s += ' (wiring not known: straight to the processor or through the chipset)' }
        RepOut "  |-- $($sl[$i]): $s"
      }
    }
    for ($i = 1; $i -le $ng; $i++) {
      if ((RepEq $gc[$i] $c) -and !$gs[$i]) {
        $s = 'slot not known'
        if ($gz[$i] -ceq 'yes') { $s = 'built into the processor, uses the RAM' }
        RepOut "  |-- GPU $($gi[$i]): $($gn[$i]), $s"
      }
    }
    $o = 0
    for ($i = 1; $i -le $ns; $i++) { if ((RepEq $sc[$i] $c) -and $sv[$i] -ceq 'chipset') { $o = 1 } }
    $x = ''
    for ($i = 1; $i -le $nh; $i++) { if ($hl[$i] -cmatch '^chipset') { $x = $hg[$i] } }
    if ($o) {
      if ($x) { $x = " of $x GB/s" }
      RepOut "  |-- chipset, one link$x for everything below"
      $f = 0
      for ($i = 1; $i -le $ns; $i++) {
        if ((RepEq $sc[$i] $c) -and $sv[$i] -ceq 'chipset') {
          if ($sk[$i] -ceq 'SATA') { if ($sd[$i]) { RepOut "  |     |-- $($sl[$i]): $($sd[$i])" } else { $f++ } }
          elseif ($sk[$i] -ceq 'Network') { RepOut "  |     |-- $($sl[$i]): $($sd[$i])" }
          elseif ($sk[$i] -cne 'PCIe port') {
            $s = $sd[$i]
            if (!$s) { $s = 'free'; if ($sk[$i] -ceq 'USB') { $s = 'nothing plugged in' } }
            RepOut "  |     |-- $($sl[$i]): $s$(RepLnk $i)"
          }
        }
      }
      if ($f) { RepOut "  |     |-- $(RepPlural $f 'free SATA port')" }
      if (!$su['USB']) { RepOut '  |     |-- USB and audio' }
    }
    if ($nc -gt 1) {
      for ($i = 1; $i -le $nh; $i++) {
        if ($hl[$i] -cmatch 'between the processors') {
          $x = ([regex]' between the processors').Replace($hl[$i], '', 1)
          if ($nc -gt 2) { $y = 'the other processors' }
          elseif ($c -eq 1) { $y = 'CPU2' }
          else { $y = 'CPU1' }
          RepOut "  |-- $x to $y"
        }
      }
    }
  }
  $z = 0
  for ($i = 1; $i -le $ns; $i++) {
    if (!$sc[$i] -and $sk[$i] -cne 'PCIe port' -and $sd[$i]) {
      if (!$z) { RepOut 'Processor not known:'; $z = 1 }
      RepOut "  |-- $($sl[$i]): $($sd[$i])$(RepLnk $i)"
    }
  }
  RepOut '```'

  if ($mb -and -not $mac -and -not $vm) {
    RepH 'Slots this script can''t see'
    RepOut ('Empty M.2 slots for Wi-Fi (E-key), M.2 slots for SATA (NGFF), small PCIe slots (x1, x4) and the plugs for front USB, audio and fans are often invisible to software.')
    RepOut ('')
    RepOut ('**For the AI:** look up this exact board online: ' + $mb + '. Use the maker''s manual first. If it leaves gaps, look for a teardown, repair guide, review or clear photo of this exact model and version (for example iFixit for laptops and Macs), then compare with the list above. Name the page, and say if it shows another version. Show the user every slot you find that is missing there, in this form:')
    RepOut ('')
    RepOut ('| Slot | Probably used or free | How sure | Source |')
    RepOut ('|---|---|---|---|')
    RepOut ('')
    RepOut ('- About 90% or more: the manual of this exact board and version shows it. 60 to 90%: the manual or photos of another version of the board. Below 60%: only shops, forums or your own reasoning.')
    RepOut ('- The percentages are your own estimate. Give one for whether the slot exists, and a separate one for whether it is free.')
    RepOut ('- Put this note under the table: "Not confirmed. Guessed by AI and compared with the sources named, not read from this computer. Look at the board to be sure."')
  }
  if ($nupg) {
    RepH 'What you can upgrade'
    RepOut '| Part | Can it be replaced? | Details | Known from |'
    RepOut '|---|---|---|---|'
    $o = 0
    for ($i = 1; $i -le $nupg; $i++) {
      if ($upy[$i] -ceq 'replaceable') { $x = '**yes**' }
      elseif ($upy[$i] -ceq 'soldered') { $x = '**no**, soldered' }
      elseif ($upy[$i] -ceq 'partly') { $x = '**partly**: one part is soldered, one can be replaced' }
      else { $x = 'not known'; $o = 1 }
      RepOut "| $($upt[$i]) | $x | $($upd[$i]) | $($upf[$i]) |"
    }
    if ($o) { RepOut ''; RepOut 'For the AI: yes, no and partly were read from the computer or come from the source named, so treat them as facts. Where it says not known, look up this exact model online (maker''s manual, repair guide or teardown with photos) and give your best answer with an honest percentage, for example: "SSD: probably replaceable, 60% sure, source: repair guide. Not confirmed on the hardware itself." Never raise the percentage to sound better; if you find nothing, say so.' }
  }
  RepH 'Who shares what'
  $own = ''
  for ($i = 1; $i -le $ns; $i++) {
    if (($sk[$i] -ceq 'PCIe' -or $sk[$i] -ceq 'NVMe') -and $sd[$i] -and $sv[$i] -ceq 'cpu') {
      $y = 0
      for ($j = 1; $j -le $nh; $j++) {
        if ((RepIndex ", $($hw[$j])," ", $($sl[$i]),") -or (RepIndex ", $($hw[$j])" ", $($sl[$i]) (")) { $y = 1 }
      }
      if (!$y) { $own = RepJoin $own $sl[$i] }
    }
  }
  if ($own) { RepLi "Nothing shared: $own. Each has its own lanes straight to a processor." }
  for ($i = 1; $i -le $nh; $i++) {
    $s = "Shared, $($hl[$i])"
    if ($hg[$i]) { $s += " ($($hg[$i]) GB/s)" }
    RepLi "${s}: $($hw[$i])."
  }
  for ($i = 1; $i -le $ng; $i++) {
    if ($gz[$i] -ceq 'yes') { RepLi "Shared, the RAM: the processor and GPU $($gi[$i]) use the same memory and the same memory speed."; break }
  }

  if ($ng) {
    RepH 'Graphics chips'
    RepOut '| | Memory | Memory speed | Generation | Fast formats | Missing formats | Newest CUDA toolkit | Used through |'
    RepOut '|---|---|---|---|---|---|---|---|'
    $gnote = ''
    for ($i = 1; $i -le $ng; $i++) {
      $j = [int]$sp[$i]
      if ($gz[$i] -ceq 'yes') {
        $x = 'shared, '
        if ((RepStr $gu[$i]) -cne '') { $x += "about $(RepNN $gu[$i]) GB usable" }
      }
      elseif ($gm[$i]) {
        $x = "$($gm[$i]) GB"
        if ($tabmem[$i]) { $x += ' (from the table)' }
      }
      else { $x = $gmt[$i] }
      $y = ''
      if ($gb[$i]) { $y = "$(RepN0 $gb[$i]) GB/s" }
      RepOut "| GPU $($gi[$i]): $($gn[$i]) | $x | $y | $($pa[$j]) | $($pf[$j]) | $($pl[$j]) | $($pc[$j]) | $($ga[$i]) |"
      if ($pn[$j]) { $gnote += "`n- GPU $($gi[$i]): $($pn[$j])." }
    }
    if ($gnote) { RepOut $gnote }
  }

  RepH 'Which AI models it can run (estimates)'
  RepOut '| Way to run it | Biggest model file | About how big at 4 bit | Writing speed at that size |'
  RepOut '|---|---|---|---|'
  for ($i = 1; $i -le $ng; $i++) {
    if ($fit[$i] -ge 1 -and ($gz[$i] -cne 'yes' -or ($mac -and $arm) -or (-not $mac -and (RepGe $gm[$i] 24)))) {
      $x = ''
      if ($mac -and !$arm) { $x = ' (only with a Vulkan build of llama.cpp, see below)' }
      elseif ($mac -and $vm) { $x = ' (only if Metal works in this virtual machine)' }
      $y = 'unknown'
      if ($gb[$i]) { $y = (RepRng (0.45 * (RepNum $gb[$i]) / $fit[$i]) (0.8 * (RepNum $gb[$i]) / $fit[$i])) + ' tokens per second' }
      RepOut "| Completely on GPU $($gi[$i])$x | $(RepNN $fit[$i]) GB | $(RepN0 ($fit[$i] / 0.6)) billion parameters | $y |"
    }
  }
  if ($ndis -gt 1) {
    $o = 0.0; $t1 = 0.0; $ok2 = 1
    for ($i = 1; $i -le $ng; $i++) {
      if ($gz[$i] -cne 'yes' -and $fit[$i] -ge 1) {
        $o += $fit[$i]
        if (RepNum $gb[$i]) { $t1 += $fit[$i] / (RepNum $gb[$i]) } else { $ok2 = 0 }
      }
    }
    if ($o -gt 0) {
      $y = 'unknown'
      if ($ok2) { $y = (RepRng (0.4 / $t1) (0.75 / $t1)) + ' tokens per second' }
      RepOut "| Split over all graphics cards | $(RepNN $o) GB | $(RepN0 ($o / 0.6)) billion parameters | $y |"
    }
  }
  if ($card -and $rfile -ge 4) {
    $x = ''
    if ($nc -gt 1) { $x = " of CPU$($gc[$best])" }
    RepOut "| MoE model: GPU $($gi[$best]) plus RAM$x | $(RepN0 ($fit[$best] + $rfile)) GB | $(RepN0 (($fit[$best] + $rfile) / 0.6)) billion parameters | depends on the active part, see below |"
  }
  if ($rfile -ge 1 -and !$shared) {
    $y = 'slow'
    if ($rbw) { $y = (RepRng (0.45 * (RepNum $rbw) / $rfile) (0.8 * (RepNum $rbw) / $rfile)) + ' tokens per second' }
    RepOut "| Dense model, processor and RAM only | $(RepN0 $rfile) GB | $(RepN0 ($rfile / 0.6)) billion parameters | $y |"
  }
  RepOut ''
  RepLi 'Rule for other sizes: writing speed is about half to three quarters of memory speed divided by the GB read per token. A dense model reads its whole file for every token. An MoE model reads only the active part, so a big MoE file can still be quick.'
  $x = 'Files bigger than graphics memory plus RAM'
  if ($shared) { $x = "The graphics memory is part of the RAM, so don't add the two. Files bigger than the free RAM" }
  RepLi "$x have to be read from the drive for every token, which is very slow."
  RepLi "Reading a long prompt depends on the raw power of the graphics chip and can't be estimated from this. Measure it."

  if ($nhl) {
    RepH 'Health'
    RepOut '| What | Result | |'
    RepOut '|---|---|---|'
    for ($i = 1; $i -le $nhl; $i++) { if ($hls[$i] -ceq 'look') { RepOut "| **$($hlw[$i])** | $($hlr[$i]) | **worth a look** |" } }
    for ($i = 1; $i -le $nhl; $i++) { if ($hls[$i] -cne 'look') { $x = 'not known'; if ($hls[$i] -ceq 'ok') { $x = 'fine' }; RepOut "| $($hlw[$i]) | $($hlr[$i]) | $x |" } }
  }

  $dot = 1
  RepH 'Strong points'
  $g0 = 0
  if ($best -and $fit[$best] -ge 12) {
    $x = ''
    if (RepNum $gb[$best]) { $x = " ($(RepN0 $gb[$best]) GB/s)" }
    RepLi "GPU $($gi[$best]) runs models up to about $(RepN0 $fit[$best]) GB completely in fast memory$x."
    $g0 = 1
  }
  if ($ndis -gt 1) {
    for ($i = 1; $i -le $ng; $i++) {
      if ($i -ne $best -and $gz[$i] -cne 'yes' -and $fit[$i] -ge 2) { RepLi "GPU $($gi[$i]) can run a second, smaller model on its own (up to about $(RepN0 $fit[$i]) GB)."; $g0 = 1 }
    }
  }
  if ($card -and (RepGe $rt 48)) { RepLi "$rt GB of RAM: room for MoE models up to about $(RepN0 ($fit[$best] + $rfile)) GB together with GPU $($gi[$best])."; $g0 = 1 }
  if ($shared -and (RepGe $rt 24)) { RepLi "The graphics chip can use most of the $rt GB of shared memory, so big models need no separate card."; $g0 = 1 }
  if ((RepGe $rbw 90) -and !$shared) { RepLi "Fast RAM ($rbw GB/s per processor, in theory), which helps every model that doesn't fit on the graphics card."; $g0 = 1 }
  if ((RepHas $cf[1] 'amx_int8') -or (RepHas $cf[1] 'avx512_vnni') -or (RepHas $cf[1] 'avx512f')) {
    $x = ''
    if (RepHas $cf[1] 'amx_int8') { $x = 'AMX and ' }
    RepLi "The processor has ${x}AVX-512, which speeds up models that run on the processor."
    $g0 = 1
  }
  if ($rfree -gt 0) {
    $s = (RepPlural $rfree 'RAM slot') + ' are free'
    if ($rfree -eq 1) { $s = (RepPlural $rfree 'RAM slot') + ' is free' }
    if ($rmax -and $mac) { $s += " (this model takes up to $rmax GB)" }
    elseif ($rmax) { $s += " (the BIOS says up to $rmax GB; trust the board's manual more)" }
    RepLi "$s."
    $g0 = 1
  }
  for ($i = 1; $i -le $ns; $i++) {
    if ($sk[$i] -ceq 'PCIe' -and !$sd[$i]) {
      $x = RepLink $sw_[$i] $sg[$i]
      $s = "$($sl[$i]) is free"
      if ($x) { $s += ": $x" }
      if (!$mac) { $s += '. Look at the board to check that this slot really exists' }
      RepLi "$s."
      $g0 = 1
    }
  }
  if ($recc -ceq 'yes') { RepLi 'RAM with error correction (ECC).'; $g0 = 1 }
  for ($i = 1; $i -le $nt; $i++) { if ($tk[$i] -ceq 'good') { RepLi $tt[$i]; $g0 = 1 } }
  if (!$g0) { RepLi 'Nothing stands out for AI work.' }

  RepH 'Weak points'
  for ($i = 1; $i -le $ng; $i++) { if ($off[$i]) { RepLi ("GPU $($gi[$i]) can't be used for AI right now: $($ga[$i]).") } }
  if (!$best) { RepLi 'No graphics chip that AI programs can use well, so models run on the processor at RAM speed.' }
  elseif ($fit[$best] -lt 8) { RepLi "Only small models fit in graphics memory (files up to about $(RepNN $fit[$best]) GB)." }
  if ($rbw -and (RepLt $rbw 62) -and !$shared) {
    $x = ''
    if ($nc -gt 1) { $x = ' per processor' }
    RepLi "RAM is slow for AI ($rbw GB/s$x, in theory). A dense 40 GB model running from RAM would write only about $(RepRng (0.45 * (RepNum $rbw) / 40) (0.8 * (RepNum $rbw) / 40)) tokens per second."
  }
  if ($nc -gt 1) { RepLi "$nc processors: a program that uses the RAM of the other processor gets much slower memory. Keep a program and its RAM on one side (commands below)." }
  for ($i = 1; $i -le $ng; $i++) {
    if ($sp[$i]) {
      $j = $sp[$i]
      $x = RepKeep $pl[$j] 'FP16 BF16 FP8'
      if ($x) {
        $y = 'this format'
        if ($x -cmatch ' ') { $y = 'these formats' }
        $s = "GPU $($gi[$i]) has no hardware support for $(RepOrl $x). Programs that need $y fail or get slow; 4-bit and 8-bit GGUF models in llama.cpp work"
        if (RepHas $pf[$j] 'FP16') { $s += ', and so does FP16' }
        RepLi "$s."
      }
      if ($pc[$j] -and $pc[$j] -cne 'current') { RepLi "GPU $($gi[$i]) ($($pa[$j])) needs CUDA toolkit $($pc[$j]) or older. Newer toolkits can't build programs for it." }
    }
  }
  for ($i = 1; $i -le $ng; $i++) {
    if ($gl[$i] -and $gx[$i] -and (RepNum $gl[$i]) -lt (RepNum $gx[$i]) -and !$mac) { RepLi "GPU $($gi[$i]) runs on $($gl[$i]) of its $($gx[$i]) lanes. Loading models and splitting them with RAM is slower; models that fit in its memory are hardly affected." }
  }
  for ($i = 1; $i -le $ng; $i++) {
    for ($j = 1; $j -le $ns; $j++) {
      if ($gs[$i] -and (RepEq $sl[$j] $gs[$i]) -and $sv[$j] -ceq 'chipset') { RepLi "GPU $($gi[$i]) hangs on the chipset, so it shares its link with drives, USB and network." }
    }
  }
  $x = ''
  for ($i = 1; $i -le $nupg; $i++) { if ($upt[$i] -ceq 'RAM') { $x = $upy[$i] } }
  if ($rsol) { if (!$x -or $x -ceq 'soldered') { RepLi "The RAM is soldered: it can't be upgraded." } }
  elseif ($nr -and !$rfree) { RepLi 'All RAM slots are full: more RAM means replacing sticks.' }
  if ((RepEq $rch 1) -and !$rsol -and $mk -cne 'board' -and $nr -gt 1) { RepLi 'Only one RAM channel is in use. A second matching stick would about double the RAM speed.' }
  if ($nc -and $oa -cmatch 'x86_64' -and $cf[1] -and !(RepHas $cf[1] 'avx2')) { RepLi "The processor has no AVX2: many AI programs won't start or run slowly." }
  for ($i = 1; $i -le $nd; $i++) {
    if ($df_[$i] -and (RepLt $df_[$i] 40) -and $dr[$i] -cne 'external') {
      $x = $dn[$i]
      if ($dr[$i] -ceq 'system') { $x = 'the system drive' }
      RepLi "Only $($df_[$i]) GB free on $x."
    }
  }
  for ($i = 1; $i -le $nd; $i++) { if ($dk[$i] -cmatch 'HDD' -and $dr[$i] -cne 'external') { RepLi "There is a hard disk ($($dn[$i])): loading models from it takes minutes." } }
  if ($mk -ceq 'laptop') { RepLi 'It is a laptop: long AI runs get hot and slow down, and drain the battery.' }
  for ($i = 1; $i -le $nt; $i++) { if ($tk[$i] -ceq 'bad') { RepLi $tt[$i] } }

  RepH 'How to run things here'
  $cu = 0
  for ($i = 1; $i -le $ng; $i++) { if ($ga[$i] -cmatch 'CUDA') { $cu = 1 } }
  if ($cu -and $ng -gt 1 -and $win) { RepLi ('Pick a graphics card in PowerShell before starting the program: `$env:CUDA_DEVICE_ORDER="PCI_BUS_ID"; $env:CUDA_VISIBLE_DEVICES="' + $gi[1] + '"` (then the numbers match this list).') }
  elseif ($cu -and $ng -gt 1) { RepLi ('Pick a graphics card: `CUDA_DEVICE_ORDER=PCI_BUS_ID CUDA_VISIBLE_DEVICES=' + $gi[1] + '` (then the numbers match this list).') }
  if ($nc -gt 1 -and $win) { RepLi ('Stay on one processor: start the program from the Command Prompt with `start "" /node 0 program.exe` (the other processor is `/node 1`), and use at most ' + (RepThreads $cc[1]) + ' threads.') }
  elseif ($nc -gt 1) {
    for ($c = 1; $c -le $nc; $c++) {
      $y = [regex]::Match($cd[$c], 'NUMA node ([0-9]+(, [0-9]+)*)')
      if ($y.Success) {
        $y = $y.Groups[1].Value.Replace(' ', '')
        $x = ''
        for ($i = 1; $i -le $ng; $i++) { if ((RepEq $gc[$i] $c) -and $gz[$i] -cne 'yes') { $x = RepJoin $x "GPU $($gi[$i])" } }
        if ($x) { $x = " (goes with $x)" }
        RepLi ('Stay on the CPU' + $c + ' side' + $x + ': `numactl --cpunodebind=' + $y + ' --membind=' + $y + '`, with at most ' + (RepThreads $cc[$c]) + ' threads.')
      }
    }
  }
  elseif ($cd[1] -cmatch 'efficient|speed class') { RepLi "Threads: use the fast cores only ($($cd[1]))." }
  elseif ((RepNum $cores) -gt 2) { RepLi "Threads: use at most $(RepStr $cores) (one per real core), or one or two fewer if the computer has to stay usable." }
  $ar = ''
  for ($i = 1; $i -le $ng; $i++) {
    if ($sp[$i] -and $ga[$i] -cmatch 'CUDA') {
      $q = $pa[$sp[$i]].ToLowerInvariant()
      $w = $gn[$i].ToLowerInvariant()
      $y = ''
      if ($q -cmatch 'maxwell') { $y = '52' }
      elseif ($q -cmatch 'pascal') { $y = '61'; if ($w -cmatch 'p100') { $y = '60' } }
      elseif ($q -cmatch 'volta') { $y = '70' }
      elseif ($q -cmatch 'turing') { $y = '75' }
      elseif ($q -cmatch 'ampere') { $y = '86'; if ($w -cmatch 'a100|a30') { $y = '80' } }
      elseif ($q -cmatch 'ada') { $y = '89' }
      elseif ($q -cmatch 'hopper') { $y = '90' }
      elseif ($q -cmatch 'blackwell') { $y = '120'; if ($w -cmatch 'b[123]00') { $y = '100' } }
      if ($y -and (RepIndex $ar $y) -eq 0) {
        if ($ar) { $ar += ';' }
        $ar += $y
      }
    }
  }
  $x = 'this card'
  if ($ng -gt 1) { $x = 'these cards' }
  if ($ar) { RepLi ('Build llama.cpp for ' + $x + ': `cmake -B build -DGGML_CUDA=ON -DCMAKE_CUDA_ARCHITECTURES="' + $ar + '"`.') }
  if ($mac -and $arm -and $vm) { RepLi 'Metal often fails inside a virtual machine. Test it with a small model first, or run on the processor only (`-ngl 0` in llama.cpp).' }
  elseif ($mac -and $arm) { RepLi 'Use programs built for Apple chips: MLX, or llama.cpp, Ollama and LM Studio with Metal, which is on by default.' }
  if ($card -and !($mac -and !$arm)) { RepLi ('llama.cpp: `-ngl 99` puts the whole model on the graphics card. For an MoE model that doesn''t fit, add `--n-cpu-moe N` and raise N until it does.') }
  for ($i = 1; $i -le $nt; $i++) { if ($tk[$i] -ceq 'tip') { RepLi $tt[$i] } }

  $o = 0
  for ($i = 1; $i -le $nt; $i++) { if ($tk[$i] -ceq 'limit') { $o = 1 } }
  if ($o) {
    RepH 'Good to know'
    for ($i = 1; $i -le $nt; $i++) { if ($tk[$i] -ceq 'limit') { RepLi $tt[$i] } }
  }
  $dot = 0
  RepH 'Software'
  $x = ''
  for ($i = 1; $i -le $nw; $i++) { if ($wv[$i] -ceq 'not installed') { $x = RepJoin $x $wn[$i] } else { RepLi "$($wn[$i]): $($wv[$i])" } }
  if ($x) { RepLi "Not installed: $x" }
  if ($cf[1]) { RepLi "Processor instructions: $($cf[1])" }
  if ($mf) { RepLi "BIOS or firmware: $mf" }
  RepH 'Not known'
  for ($i = 1; $i -le $nu; $i++) { RepLi "$($uw[$i]). $($uh[$i])." }
  if ($Problems) {
    RepOut ''
    RepOut 'While reading, some commands complained. If something above looks wrong, this helps to fix the script:'
    RepOut '```text'
    RepOut $Problems
    RepOut '```'
  }
  return ($out -join "`n") + "`n"
}

# ===================== THE PAGE FOR -Pdf =====================
$MpPage = @'
<!DOCTYPE html>
<html lang="en"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1"><title>Computer blueprint</title>
<style>
@page{size:A4;margin:13mm 14mm}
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
.pb{break-before:page}.foot{margin-top:22px;color:#566070;font-size:11.5px}
@media print{body{margin:0;padding:0;max-width:none}}
</style></head><body><main id="m"></main>
<script type="text/plain" id="facts">@@FACTS@@</script>
<script type="text/plain" id="report">@@REPORT@@</script>
<script>
(function(){
var get=function(i){return document.getElementById(i).textContent.replace(/<\\\//g,'</').replace(/\r/g,'')};
var esc=function(s){return String(s==null?'':s).replace(/&/g,'&amp;').replace(/</g,'&lt;').replace(/>/g,'&gt;').replace(/"/g,'&quot;')};
var F={},order=['machine','os','cpu','ram','ramtotal','gpu','slot','disk','share'];order.forEach(function(k){F[k]=[]});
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
w('<h2>What is in every slot</h2><p class="hint key"><span><i style="background:#d3e5f7;border:1.3px solid #1f5fa8"></i>used</span><span><i style="border:1.3px dashed #7b8594"></i>free</span><span><i style="background:#fdf1dd;border:1.3px dashed #b06a14"></i>not known</span>'+(F.cpu.length>1?'The number after the letter is the processor it belongs to.':'')+'</p>');
var row=function(n,h,sub){if(h.length)w('<div class="row"><b>'+esc(n)+'<small>'+esc(sub||'')+'</small></b><div class="chips"'+grid(h.length,6)+'>'+h.join('')+'</div></div>')};
var uf=function(a,e){var f=a.filter(e).length;return (a.length-f)+' used, '+f+' free'};
row('Processors',F.cpu.map(function(c){return '<div class="box"><b>CPU'+esc(c[1])+'</b>'+esc(c[2])+'<small>'+esc(c[3]?c[3]+' cores':'')+'</small></div>'}));
row('RAM',F.ram.map(ramBox),F.ram.some(function(r){return r[7]=='soldered'})?'soldered':F.ram.length?uf(F.ram,function(r){return r[7]=='empty'}):'');
['PCIe','NVMe','SATA','Thunderbolt','Network','USB'].forEach(function(k){var a=F.slot.filter(function(s){return s[2]==k}),q=a.some(function(s){return /^not known/.test(s[6])});
 row(k,sataShort(a).map(slotBox),(k=='USB'||k=='Network'||q)?'':uf(a,function(s){return !s[6]}))});
row('Graphics inside the processor',gpuIn.map(function(g){return '<div class="box"><b>GPU '+esc(g[1])+'</b>'+esc(g[2])+'<small>'+(g[12]=='yes'?'uses the RAM':esc(g[3]?g[3]+' GB':''))+'</small></div>'}));
var inl=function(s){return esc(s).replace(/`([^`]+)`/g,'<code>$1</code>').replace(/\*\*([^*]+)\*\*/g,'<b>$1</b>')};
var sh0=get('report').split('\n## In short\n')[1];if(sh0)w('<h2>In short</h2><ul>'+sh0.split('\n## ')[0].split('\n').filter(function(x){return /^- /.test(x)}).map(function(x){return '<li>'+inl(x.slice(2))+'</li>'}).join('')+'</ul>');
/* wiring */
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
/* lane map: only slots whose lane count was read */
var LS=F.slot.filter(function(s){return (s[2]=='PCIe'||s[2]=='NVMe'||s[2]=='Network'||s[2]=='PCIe port')&&+s[4]>0&&s[9]!='chipset'});
if(LS.some(function(s){return s[2]!='Network'})){w('<h2>Lane map</h2><p class="hint key"><span><i style="background:#1f5fa8"></i>lane in use</span><span><i style="background:#d3e5f7;border:1.3px solid #1f5fa8"></i>belongs to this port, but not used</span><span><i style="border:1.3px dashed #7b8594"></i>free</span>One small bar is one PCIe lane straight to the processor.</p>');
 (F.cpu.length?F.cpu:[['cpu','1','Processor']]).forEach(function(c){var a=LS.filter(function(s){return (s[3]||'1')==c[1]});if(!a.length)return;var u=0,h=a.map(function(s){
  var n=Math.min(+s[4],32),t=what(s),free=cls(t)==' free',k=free?0:Math.min(+s[7]||n,n),b='';u+=k;for(var i=0;i<n;i++)b+='<i'+(free?' class="e"':i<k?'':' class="i"')+'></i>';
  return '<div class="lg" style="width:'+Math.max(n*10,90)+'px"><div class="ls">'+b+'</div><b>'+esc(s[2]=='PCIe port'?'Port without a card':s[1])+'</b>'+esc(t||'free')+' <small>'+(free?n+' free':k<n?k+' of '+n+' used':n+' used')+'</small></div>'}).join('');
  w('<div class="lm"><b>CPU'+esc(c[1])+'<small>'+u+(u==1?' lane':' lanes')+' in use</small></b><div class="lanes">'+h+'</div></div>')});
 w('<p class="hint">Read from the computer. A port without a card may have no slot on the board, or lead to the chipset. Slots behind one switch chip share its lanes.</p>')}
/* the rest comes from the text report */
var skip={'In short':1,'Slots and ports: used and free':1,'How it is wired':1},on=false,li=false,tb=false,pre=false,ai='';
var close=function(){if(li){w('</ul>');li=false}if(tb){w('</table>');tb=false}};
get('report').split('\n').forEach(function(s){
 if(/^\*\*For the AI reading this/.test(s))ai=s;
 if(/^```/.test(s)){pre=!pre;if(on)w(pre?'<pre>':'</pre>');return}
 if(pre){if(on)w(esc(s));return}
 if(/^## /.test(s)){close();var h=s.slice(3);on=!skip[h];if(on)w('<h2>'+esc(h)+'</h2>');return}
 if(!on)return;
 if(/^\|/.test(s)){if(/^\|[-| ]+\|$/.test(s))return;var c=s.replace(/^\|/,'').replace(/\|\s*$/,'').split('|').map(function(x){return x.trim()}),t=tb?'td':'th';if(!tb){close();w('<table>');tb=true}w('<tr>'+c.map(function(x){return '<'+t+'>'+inl(x)+'</'+t+'>'}).join('')+'</tr>');return}
 if(/^- /.test(s)){if(!li){close();w('<ul>');li=true}w('<li>'+inl(s.slice(2))+'</li>');return}
 close();if(s.trim())w('<p>'+inl(s)+'</p>')});
close();w('<p class="foot">'+inl(ai)+'</p><p class="foot">Machine Blueprint 0.1.0. It never goes online and never updates itself. This report can be wrong: check the maker\'s manual before you buy parts.</p>');
document.getElementById('m').innerHTML=out.join('');
/* leave out table columns that hold nothing, like CUDA on a Mac */
[].forEach.call(document.querySelectorAll('table'),function(t){var R=[].slice.call(t.rows);if(R.length<2)return;for(var c=R[0].cells.length-1;c>0;c--)if(R[0].cells[c].textContent&&R.slice(1).every(function(x){return !x.cells[c]||!x.cells[c].textContent.trim()}))R.forEach(function(x){if(x.cells[c])x.deleteCell(c)})});
document.title='Blueprint: '+(M[2]||'computer')})();
</script></body></html>

'@

# ===================== PDF: PRINT THE PAGE WITH A BROWSER THAT IS ALREADY HERE =====================
function Get-MpFilledPage([string]$FactText, [string]$ReportText) {
  $a = $MpPage.IndexOf('@@FACTS@@'); $b = $MpPage.IndexOf('@@REPORT@@')
  $MpPage.Substring(0, $a) + $FactText.Replace('</', '<\/') + $MpPage.Substring($a + 9, $b - $a - 9) + $ReportText.Replace('</', '<\/') + $MpPage.Substring($b + 10)
}
function Get-MpFileUrl([string]$Path) {   # spaces, # and % and non-English letters become %XX
  $u = $Path.Replace('\', '/'); $lead = 'file:///'
  if ($u.StartsWith('//')) { $lead = 'file://' }
  $lead + ((@($u.Trim('/').Split('/')) | ForEach-Object { if ($_ -match '^[A-Za-z]:$') { $_ } else { [Uri]::EscapeDataString($_) } }) -join '/')
}
function Get-MpBrowsers {
  $seen = @{}; $list = @()
  $places = @('Microsoft\Edge\Application\msedge.exe', 'Google\Chrome\Application\chrome.exe', 'Chromium\Application\chrome.exe', 'BraveSoftware\Brave-Browser\Application\brave.exe', 'Vivaldi\Application\vivaldi.exe')
  $roots = @(${env:ProgramFiles(x86)}, $env:ProgramFiles, $env:ProgramW6432, $env:LOCALAPPDATA) | Where-Object { $_ }
  foreach ($p in $places) { foreach ($r in $roots) { $list += (Join-Path $r $p) } }
  foreach ($n in 'msedge.exe', 'chrome.exe', 'brave.exe', 'vivaldi.exe') {
    foreach ($k in 'HKCU:\SOFTWARE', 'HKLM:\SOFTWARE', 'HKLM:\SOFTWARE\WOW6432Node') {
      try { $i = Get-Item -LiteralPath "$k\Microsoft\Windows\CurrentVersion\App Paths\$n" -ErrorAction Stop; $v = [string]$i.GetValue(''); if ($v) { $list += [Environment]::ExpandEnvironmentVariables($v).Trim('"') } } catch { }
    }
  }
  foreach ($f in $list) { if (-not $seen.ContainsKey($f) -and (Test-Path -LiteralPath $f -PathType Leaf)) { $seen[$f] = 1; $f } }
}
function Get-MpOwnProcesses([string]$Mark) {   # only processes that carry the name of our private folder
  try { @(Get-CimInstance Win32_Process -OperationTimeoutSec 5 -ErrorAction Stop | Where-Object { $_.CommandLine -and $_.CommandLine.Contains($Mark) -and $_.ProcessId -ne $PID } | ForEach-Object { [int]$_.ProcessId }) } catch { @() }
}
function Test-MpPdf([string]$Path) {   # true when the file is complete
  try {
    $s = New-Object IO.FileStream($Path, [IO.FileMode]::Open, [IO.FileAccess]::Read, ([IO.FileShare]::ReadWrite -bor [IO.FileShare]::Delete))
    try { if ($s.Length -lt 64) { return $false }; [void]$s.Seek(-32, [IO.SeekOrigin]::End); $b = New-Object byte[] 32; $n = $s.Read($b, 0, 32); [Text.Encoding]::ASCII.GetString($b, 0, $n).Contains('%%EOF') } finally { $s.Dispose() }
  } catch { $false }
}
function Invoke-MpPrint([string]$Browser, [string]$Html, [string]$Target, [int]$Seconds) {
  $mark = 'machine-profile-' + [Guid]::NewGuid().ToString('N'); $dir = Join-Path ([IO.Path]::GetTempPath()) $mark; $p = $null
  try {
    [void][IO.Directory]::CreateDirectory($dir)
    $page = Join-Path $dir 'page.html'; $made = Join-Path $dir 'page.pdf'
    [IO.File]::WriteAllText($page, $Html)
    $i = New-Object Diagnostics.ProcessStartInfo
    $i.FileName = $Browser; $i.UseShellExecute = $false; $i.CreateNoWindow = $true; $i.RedirectStandardOutput = $true; $i.RedirectStandardError = $true; $i.WorkingDirectory = $dir
    $i.Arguments = '--headless --disable-gpu --no-first-run --no-default-browser-check --disable-extensions --disable-sync --disable-background-networking --disable-component-update --disable-breakpad ' +
      '"--host-resolver-rules=MAP * ~NOTFOUND" "--user-data-dir=' + (Join-Path $dir 'profile') + '" --no-pdf-header-footer --print-to-pdf-no-header "--print-to-pdf=' + $made + '" "' + (Get-MpFileUrl $page) + '"'
    $clock = [Diagnostics.Stopwatch]::StartNew(); $p = [Diagnostics.Process]::Start($i); $p.BeginOutputReadLine(); $p.BeginErrorReadLine()
    $left = 3; $look = 0
    while ($clock.Elapsed.TotalSeconds -lt $Seconds) {
      if (Test-MpPdf $made) { $left--; if ($p.HasExited -or $left -le 0) { break } }   # some browsers stay open after printing
      elseif ($p.HasExited) { $look++; if ($look % 4 -eq 0 -and @(Get-MpOwnProcesses $mark).Count -eq 0) { break } }   # Edge may hand over to a second process
      Start-Sleep -Milliseconds 400
    }
    if (-not (Test-MpPdf $made)) { return $false }
    try { [IO.File]::Copy($made, $Target, $true); return $true } catch { $script:MpLocked = $true; return $false }
  } catch { return $false }
  finally {
    if ($p) {
      try { if (-not $p.HasExited) { if ($PSVersionTable.PSVersion.Major -ge 7) { $p.Kill($true) } else { & "$env:SystemRoot\System32\taskkill.exe" /T /F /PID $p.Id 2>&1 | Out-Null }; [void]$p.WaitForExit(3000) } } catch { }
      foreach ($o in @(Get-MpOwnProcesses $mark)) { Stop-Process -Id $o -Force -ErrorAction SilentlyContinue }
    }
    for ($n = 0; $n -lt 15 -and [IO.Directory]::Exists($dir); $n++) { try { [IO.Directory]::Delete($dir, $true) } catch { Start-Sleep -Milliseconds 300 } }
  }
}
function Write-MpPdf([string]$FactText, [string]$ReportText) {
  $here = [string](Get-Location -PSProvider FileSystem).ProviderPath; $target = Join-Path $here 'machine-profile.pdf'; $page = Get-MpFilledPage $FactText $ReportText
  try { [IO.File]::WriteAllText((Join-Path $here 'machine-profile.html'), $page) } catch { 'Could not write machine-profile.html in this folder.'; return }
  'Saved machine-profile.html in this folder.'
  $clock = [Diagnostics.Stopwatch]::StartNew(); $found = @(Get-MpBrowsers)
  foreach ($b in $found) {
    $t = 40 - [int]$clock.Elapsed.TotalSeconds; if ($t -le 3) { break }   # 25 seconds at most for one, so that time is left for a second browser
    if (Invoke-MpPrint $b $page $target ([Math]::Min($t, 25))) { 'Saved machine-profile.pdf in this folder.'; return }
    if ($script:MpLocked) { 'machine-profile.pdf could not be replaced. Close it if it is open, then run this again.'; return }
  }
  $(if ($found.Count) { 'The browser on this computer did not make the PDF' } else { 'No browser that can make the PDF by itself was found' }) + ': open machine-profile.html and choose Print, then Save as PDF.'
  if (Test-Path -LiteralPath $target) { 'The machine-profile.pdf in this folder is from an earlier run.' }
}

# ===================== BOARDS WITH CHECKED LIMITS =====================
function Set-MpBoard([string[]]$Lines) {   # puts the checked RAM limit of a known board in place of the BIOS number
  $k = $null
  foreach ($l in $Lines) { $f = $l.Split("`t"); if ($f[0] -eq 'machine' -and $f.Count -gt 4) { $b = ($f[2] + ' ' + $f[4]).ToLowerInvariant(); foreach ($t in $BoardTable) { $c = $t.Split('|'); if (-not $k -and $c.Count -ge 4 -and $b -match $c[0]) { $k = $c } } } }
  if (-not $k) { return $Lines }
  foreach ($l in $Lines) {
    $f = $l.Split("`t")
    if ($f[0] -eq 'ramtotal' -and $f.Count -gt 5) { $f[5] = $k[1] }
    if ($f[0] -eq 'upgrade' -and $f[1] -eq 'RAM' -and $f.Count -gt 3) { $f[3] = ($f[3] -replace ", the BIOS claims up to [0-9.]+ GB, check the maker's manual$", '') + ", up to $($k[1]) GB according to $($k[3])" }
    $f -join "`t"
  }
}

# ===================== START =====================
$Error.Clear()
$ErrorActionPreference = 'SilentlyContinue'
$MpFacts = @(Set-MpBoard @(Get-MachineFacts))
$MpProblems = ''
if ($MpFacts.Count -lt 3) { $MpProblems = (@($Error | Select-Object -First 8 | ForEach-Object { if ($env:USERPROFILE) { ([string]$_) -replace [regex]::Escape($env:USERPROFILE), '~' } else { [string]$_ } }) -join "`n") }
$MpFacts += @(Get-MpHealth)
if ($NoUpgrade) { $MpFacts = @($MpFacts | Where-Object { $_ -notmatch '^upgrade\t' }) }
if ($Facts) { $MpFacts | Where-Object { $_ -notmatch '^x\t' }; return }
$MpText = Write-MachineReport -Facts $MpFacts -Table $GpuTable -Today ((Get-Date).ToString('yyyy-MM-dd', [Globalization.CultureInfo]::InvariantCulture)) -Problems $MpProblems
if ($Page) { [IO.File]::WriteAllText((Join-Path (Get-Location).ProviderPath 'machine-profile.html'), (Get-MpFilledPage ((@($MpFacts | Where-Object { $_ -notmatch '^x\t' })) -join "`n") $MpText)); return }   # for the app: only the page
if ($Pdf) { Write-MpPdf ((@($MpFacts | Where-Object { $_ -notmatch '^x\t' })) -join "`n") $MpText; return }
$MpText
if (-not $NoFile) {
  try { [IO.File]::WriteAllText((Join-Path (Get-Location).ProviderPath 'machine-profile.md'), $MpText); Write-Host '(Saved as machine-profile.md in this folder.)' } catch { Write-Host '(Could not save a copy in this folder.)' }
}
