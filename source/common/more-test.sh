#!/bin/bash
# Tests common/more.sh with made-up computers: laptop on GNOME, wlroots, X11, a Mac laptop. No real hardware is asked.
cd "$(dirname "$0")/.." || exit 1; T=$(mktemp -d); trap 'rm -rf "$T"' EXIT; bad=0
B32=${OLD_BASH:-$(command -v bash)}   # set OLD_BASH to a bash 3.2 to check that Macs can read it
mkdir "$T/base"; for x in awk sed grep sort head tail tr cut cat readlink od timeout sh ls date uname sleep wc; do p=$(command -v $x) && ln -s "$(readlink -f "$p")" "$T/base/$x"; done
fake() { mkdir -p "$T/$1/bin"; { echo '#!/bin/sh'; echo "cat <<'X'"; cat; echo X; } >"$T/$1/bin/$2"; chmod +x "$T/$1/bin/$2"; }
put() { mkdir -p "$(dirname "$T/$1")"; printf '%s\n' "$2" >"$T/$1"; }
edid() { python3 -I - "$T/$1" "$2" "$3" "$4" "$5" <<'P'
import sys,os
f,n,w,h,hdr=sys.argv[1:]; b=bytearray(256); b[21]=int(w); b[22]=int(h); b[54]=4; b[55]=116; mm=int(w)*10; b[66]=mm&255; b[68]=(mm>>8)<<4
b[72:77]=bytes([0,0,0,255,0]); b[77:90]=b'SERIAL123456\n'
b[90:95]=bytes([0,0,0,252,0]); b[95:108]=(n+'\n').ljust(13).encode()[:13]
b[128]=2; b[130]=11; b[132:139]=bytes([0xe6,6,5 if hdr=='1' else 1,1,0,0,0]); os.makedirs(os.path.dirname(f),exist_ok=True); open(f,'wb').write(b)
P
}
run() { env -i PATH="$T/$1/bin:$T/base" HOME=/nonexistent LC_ALL=C PROFILE_ROOT="$T/$1/root" MAC_ROOT="$T/$1/root" $3 "$B32" -c '. common/head.sh; . linux/collect_linux.sh; [ -s mac/collect_mac.sh ] && . mac/collect_mac.sh; . common/health.sh; . common/more.sh; '"$2" 2>&1 | tr '\t' '|'; }
has() { printf '%s\n' "$O" | grep -qxF -- "$1" || { echo "MISSING ($N): $1"; bad=1; }; }
not() { printf '%s\n' "$O" | grep -qi -- "$1" && { echo "MUST NOT BE THERE ($N): $1"; bad=1; }; }
# laptop with GNOME and a second screen
N=gnome; r=$N/root; put $r/proc/cpuinfo "flags : fpu"; put $r/proc/version Linux; put $r/proc/uptime "90000.1 5"; mkdir -p "$T/$r/sys/class/dmi/id" "$T/$r/sys/firmware/efi/efivars"
printf '\6\0\0\0\1' >"$T/$r/sys/firmware/efi/efivars/SecureBoot-8be4df61-93ca-11d2-aa0d-00e098032b8c"; put $r/sys/class/tpm/tpm0/tpm_version_major 2
for c in eDP-1 DP-3 HDMI-A-1; do put $r/sys/class/drm/card1-$c/status connected; put $r/sys/class/drm/card1-$c/modes 2560x1440; done; put $r/sys/class/drm/card1-HDMI-A-1/status disconnected
edid $r/sys/class/drm/card1-eDP-1/edid "" 34 19 0; edid $r/sys/class/drm/card1-DP-3/edid "DELL U2723QE" 60 34 1
put $r/sys/class/power_supply/BAT0/type Battery; put $r/sys/class/power_supply/BAT0/energy_full 41000; put $r/sys/class/power_supply/BAT0/energy_full_design 50000; put $r/sys/class/power_supply/BAT0/cycle_count 310
put $r/sys/class/power_supply/mouse/type Battery; put $r/sys/class/power_supply/mouse/scope Device; put $r/sys/class/power_supply/mouse/charge_full 5
put $r/sys/class/video4linux/video0/name "Integrated Camera: Integrated C"; put $r/sys/class/video4linux/video1/name "Integrated Camera: Integrated C"; put $r/sys/class/ieee80211/phy0/x 1; put $r/sys/class/bluetooth/hci0/x 1
put $r/proc/asound/cards " 1 [Yeti           ]: USB-Audio - Alex's Yeti"; put $r/proc/asound/pcm "00-00: ALC287 Analog : ALC287 Analog : playback 1 : capture 1
00-06: DMIC (*) :  : capture 1
01-00: USB Audio : USB Audio : playback 1 : capture 1"
fake $N gdbus <<'X'
(uint32 7, [(('eDP-1', 'BOE', '0x0a1b', '0x00000000'), [('2560x1440@165.003', 2560, 1440, 165.00312805175781, 1.25, [1.0, 1.25], @a{sv} {}), ('2560x1440@60.001', 2560, 1440, 60.000999450683594, 1.25, [1.0, 1.25], {'is-current': <true>})], {'is-builtin': <true>, 'display-name': <'Built-in display'>}), (('DP-3', 'DEL', 'DELL U2723QE', 'SERIAL99'), [('3840x2160@59.997', 3840, 2160, 59.996623992919922, 1.5, [1.0, 1.5], {'is-current': <true>, 'is-preferred': <true>})], {'is-builtin': <false>})], [(0, 0, 1.25, uint32 0, true, [('eDP-1', 'BOE', '0x0a1b', '0x0')], @a{sv} {})], {})
X
fake $N iw <<'X'
	Band 1:
		HT20/HT40
	Band 2:
		VHT Capabilities (0x339071b2):
		HE Iftypes: managed
	Band 4:
X
fake $N bluetoothctl <<'X'
Controller AA:BB:CC:DD:EE:FF (public)
	Name: alexs-laptop
	Version: 0x0b (11)
X
fake $N code <<<"1.107.0"; fake $N java <<<'openjdk version "21.0.5" 2024-10-15'; fake $N google-chrome <<<"Google Chrome 143.0.7499.40"
printf '#!/bin/sh\necho "needs version 8.0" >&2; exit 1\n' >"$T/$N/bin/bun"; chmod +x "$T/$N/bin/bun"   # a broken program: its version must not be made up
O=$(run $N more_linux)
has "more|dev|Screen 2|built-in screen, 15 inch, 2560 x 1440, 60 Hz (this screen can do 165 Hz at this resolution), no HDR"
has "more|dev|Screen 1|DELL U2723QE, 27 inch, 3840 x 2160, 60 Hz, HDR supported"
has "more|dev|Battery|82% of its original capacity, 310 charge cycles"; has "more|dev|Wi-Fi|Wi-Fi 6E (802.11ax)"; has "more|dev|Bluetooth|5.2"; has "more|dev|Camera|Integrated Camera"
has "more|dev|Sound output|ALC287, a phone or wireless headset"; has "more|dev|Microphone input|ALC287, built-in microphone, a phone or wireless headset"
has "more|sys|Last restart|1 day ago"; has "more|sys|Secure Boot|on"; has "more|sys|TPM|2.0"; has "more|gfx|Vulkan|not installed"; has "sw|Browsers|Chrome 143.0.7499.40"; has "sw|Code editors|VS Code 1.107.0"; has "sw|More developer tools|Java 21.0.5, Bun"
not serial; not alex; not AA:BB
# wlroots and X11: the same computer with other desktops; then no desktop at all
rm "$T/gnome/bin/gdbus"; fake $N wlr-randr <<'X'
DP-3 "Dell Inc. DELL U2723QE SERIAL99 (DP-3)"
  Enabled: yes
  Modes:
    3840x2160 px, 59.997002 Hz (preferred)
    2560x1440 px, 59.951000 Hz (current)
    2560x1440 px, 143.900000 Hz
X
O=$(run $N more_linux); has "more|dev|Screen 1|DELL U2723QE, 27 inch, 2560 x 1440, 60 Hz (this screen can do 144 Hz at this resolution), HDR supported"
rm "$T/gnome/bin/wlr-randr"; fake $N xrandr <<'X'
Screen 0: minimum 320 x 200, current 2560 x 1440, maximum 16384 x 16384
DP-3 connected primary 2560x1440+0+0 (normal left inverted right x axis y axis) 597mm x 336mm
   2560x1440     59.95*+ 143.91
   1920x1080     60.00
HDMI-A-1 disconnected (normal left inverted right x axis y axis)
X
O=$(run $N more_linux DISPLAY=:0); has "more|dev|Screen 1|DELL U2723QE, 27 inch, 2560 x 1440, 60 Hz (this screen can do 144 Hz at this resolution), HDR supported"
mv "$T/$r/sys/class/drm/card1-DP-3" "$T/$r/sys/class/drm/card1-HDMI-A-3"; sed -i 's/^DP-3/HDMI-3/' "$T/$N/bin/xrandr"   # X11 calls HDMI-A-3 HDMI-3
O=$(run $N more_linux DISPLAY=:0); has "more|dev|Screen 1|DELL U2723QE, 27 inch, 2560 x 1440, 60 Hz (this screen can do 144 Hz at this resolution), HDR supported"
printf '#!/bin/sh\nexit 0\n' >"$T/$N/bin/vulkaninfo"; mkdir -p "$T/$r/usr/lib64"; : >"$T/$r/usr/lib64/libvulkan.so.1.4.341"
fake $N vulkaninfo <<'X'
	apiVersion         = 4206830 (1.3.238)
	deviceName         = Intel(R) UHD Graphics 620
	apiVersion         = 1.4.354
	deviceName         = llvmpipe (LLVM 22.1.2, 256 bits)
X
O=$(run $N more_linux); has "more|gfx|Vulkan|1.3.238"; has "more|dev|Screen 1|DELL U2723QE, 27 inch, best size 2560 x 1440, the current one is not known, HDR supported"
# nothing readable: no crash, no guesses
N=empty; mkdir -p "$T/empty/bin" "$T/empty/root"; O=$(run $N more_linux); not "error\|not found:\|Screen\|Battery"; has "sw|Browsers|not installed"
# Mac laptop
N=mac; mkdir -p "$T/mac/root/Applications/Safari.app/Contents" "$T/mac/root/Applications/Visual Studio Code.app"
fake $N system_profiler <<'X'
Graphics/Displays:

    Apple M1:

      Chipset Model: Apple M1
      Type: GPU
      Bus: Built-In
      Displays:
        Color LCD:
          Display Type: Built-In Retina LCD
          Resolution: 2560 x 1600 Retina
          Main Display: Yes
        LG HDR 4K:
          Resolution: 3840 x 2160 (2160p/4K UHD 1 - Ultra High Definition)
          UI Looks like: 1920 x 1080 @ 60.00Hz
          Mirror: Off

Power:

    Battery Information:

      Health Information:
          Cycle Count: 214
          Condition: Normal
          Maximum Capacity: 88%

Bluetooth:

      Bluetooth Controller:
          Address: AA:BB:CC:DD:EE:FF
          State: On
          Chipset: BCM_4378
          LMP Version: 0x8 (0x8)
      Connected:
          Alex’s AirPods:
              Address: 11:22:33:44:55:66

Wi-Fi:

      Interfaces:
        en0:
          Supported PHY Modes: 802.11 a/b/g/n/ac/ax
          Current Network Information:
            SecretNet:
              PHY Mode: 802.11ax

Camera:

    FaceTime HD Camera:

      Model ID: FaceTime HD Camera
    Alex’s iPhone Camera:

      Model ID: iPhone14,2

Audio:

    Devices:

        MacBook Air Microphone:

          Default Input Device: Yes
          Input Channels: 1
        MacBook Air Speakers:

          Output Channels: 2
        Alex’s AirPods:

          Output Channels: 2
        Berta WH-1000XM5:

          Output Channels: 2
          Transport: Bluetooth
        Null Audio Device:

          Output Channels: 2

Controller:

      Model Name: Apple silicon
      Secure Boot: Full Security
X
fake $N osascript <<'X'
Built-in Retina Display|120|2
LG HDR 4K|144|1
X
fake $N sysctl <<<"{ sec = $(( $(date +%s) - 700000 )), usec = 1 } Mon"; fake $N defaults <<<"26.2"; printf '#!/bin/sh\necho arm64\n' >"$T/mac/bin/uname"; chmod +x "$T/mac/bin/uname"
J="$T/mac/root/Library/Java/JavaVirtualMachines/temurin-21.jdk/Contents/Home/bin"; mkdir -p "$J" "$T/mac/root/Applications/PyCharm CE.app"; printf '#!/bin/sh\necho openjdk version \\"21.0.9\\" >&2\n' >"$J/java"; chmod +x "$J/java"
O=$(run $N more_mac)
has "more|dev|Screen 1|built-in screen, 2560 x 1600, up to 120 Hz, HDR supported"; has "more|dev|Screen 2|LG HDR 4K, 3840 x 2160, 60 Hz (this screen can do 144 Hz)"
has "more|dev|Battery|88% of its original capacity, 214 charge cycles, macOS says: Normal"; has "more|dev|Wi-Fi|Wi-Fi 6 (802.11ax)"; has "more|dev|Bluetooth|4.2"
has "more|dev|Camera|FaceTime HD Camera, a phone or wireless headset"; has "more|dev|Sound output|MacBook Air Speakers, a phone or wireless headset"; has "more|dev|Microphone input|MacBook Air Microphone"
has "more|sys|Last restart|8 days ago"; has "more|sys|Secure Boot|Full Security"; has "sw|Browsers|Safari 26.2"; has "sw|Code editors|PyCharm CE 26.2, VS Code 26.2"; has "sw|More developer tools|Java 21.0.9"; not "alex\|berta\|null audio\|secretnet\|AA:BB\|11:22"
[ $bad = 0 ] && echo "PASS: screens, battery, wireless and programs" || { echo "--- last output"; printf '%s\n' "$O"; }; exit $bad
