# ===================== SCREEN, BATTERY, WIRELESS, SOUND, SECURITY AND MORE PROGRAMS =====================
# WinMore adds the same facts as common/more.sh. No serial numbers, addresses, network names or names of people.
function WinMoreProp {
    param($Obj, [string]$Name)
    if ($null -eq $Obj) { return $null }
    $p = $Obj.PSObject.Properties[$Name]
    if ($null -eq $p) { return $null }
    return $p.Value
}

function WinMoreDecodeU16 {
    param($Arr)
    if ($null -eq $Arr) { return '' }
    $sb = New-Object System.Text.StringBuilder
    foreach ($code in @($Arr)) {
        if ($null -eq $code) { continue }
        $v = [int]$code
        if ($v -eq 0) { break }
        if ($v -ge 32 -and $v -le 126) {
            [void]$sb.Append([char]$v)
        }
    }
    return $sb.ToString().Trim()
}

function WinMoreNormInterfaceId {
    param([string]$DeviceId)
    if ([string]::IsNullOrWhiteSpace($DeviceId)) { return '' }
    $s = $DeviceId.Trim()
    if ($s.StartsWith('\\?\')) { $s = $s.Substring(4) }
    $s = $s -replace '#\{[^}]+\}$', ''
    $s = $s.Replace('#', '\')
    return $s.ToUpperInvariant()
}

function WinMoreNormWmiInstance {
    param([string]$InstanceName)
    if ([string]::IsNullOrWhiteSpace($InstanceName)) { return '' }
    $s = $InstanceName.Trim() -replace '_\d+$', ''
    return $s.ToUpperInvariant()
}

function WinMoreSanitizeDevName {
    param([string]$Name)
    if ([string]::IsNullOrWhiteSpace($Name)) { return '' }
    $t = $Name.Trim()
    foreach ($b in $script:WinMorePaired) { if ($t.IndexOf($b, [System.StringComparison]::OrdinalIgnoreCase) -ge 0) { return 'a phone or wireless headset' } }
    $apos = [char]0x2019
    if ($t -match "(?i)(?:(?:'|$apos)s|s(?:'|$apos))(?:\W|$)" -or $t -match '(?i)(?:iPhone|iPad|AirPods|Galaxy|Pixel)') {
        return 'a phone or wireless headset'
    }
    return $t
}

$script:WinMoreNoNative = $false
function WinMoreEnsureNative {   # some virus scanners and company rules forbid this part; that is said once and the rest goes on
    if ('WinMoreNative' -as [type]) { return $true }
    if ($script:WinMoreNoNative) { return $false }
    $script:WinMoreNoNative = $true
    $cs = @'
using System;
using System.Collections.Generic;
using System.Runtime.InteropServices;

public class WinMoreScreenInfo
{
    public string GdiName;
    public string InterfaceName;
    public int Width;
    public int Height;
    public int RefreshHz;
    public int MaxRefreshHz;
    public string HdrStatus;
}

public static class WinMoreNative
{
    private const int EDD_GET_DEVICE_INTERFACE_NAME = 0x00000001;
    private const int DISPLAY_DEVICE_ACTIVE = 0x00000001;
    private const int DISPLAY_DEVICE_MIRRORING_DRIVER = 0x00000008;
    private const int ENUM_CURRENT_SETTINGS = -1;
    private const uint DM_DISPLAYFREQUENCY = 0x00400000;

    private const uint QDC_ONLY_ACTIVE_PATHS = 0x00000002;
    private const int ERROR_INSUFFICIENT_BUFFER = 122;
    private const int DISPLAYCONFIG_DEVICE_INFO_GET_SOURCE_NAME = 1;
    private const int DISPLAYCONFIG_DEVICE_INFO_GET_ADVANCED_COLOR_INFO = 9;

    [StructLayout(LayoutKind.Sequential, CharSet = CharSet.Unicode)]
    private struct DISPLAY_DEVICE
    {
        public int cb;
        [MarshalAs(UnmanagedType.ByValTStr, SizeConst = 32)]
        public string DeviceName;
        [MarshalAs(UnmanagedType.ByValTStr, SizeConst = 128)]
        public string DeviceString;
        public int StateFlags;
        [MarshalAs(UnmanagedType.ByValTStr, SizeConst = 128)]
        public string DeviceID;
        [MarshalAs(UnmanagedType.ByValTStr, SizeConst = 128)]
        public string DeviceKey;
    }

    [StructLayout(LayoutKind.Sequential, CharSet = CharSet.Unicode)]
    private struct DEVMODE
    {
        [MarshalAs(UnmanagedType.ByValTStr, SizeConst = 32)]
        public string dmDeviceName;
        public ushort dmSpecVersion;
        public ushort dmDriverVersion;
        public ushort dmSize;
        public ushort dmDriverExtra;
        public uint dmFields;
        public int dmPositionX;
        public int dmPositionY;
        public uint dmDisplayOrientation;
        public uint dmDisplayFixedOutput;
        public short dmColor;
        public short dmDuplex;
        public short dmYResolution;
        public short dmTTOption;
        public short dmCollate;
        [MarshalAs(UnmanagedType.ByValTStr, SizeConst = 32)]
        public string dmFormName;
        public ushort dmLogPixels;
        public uint dmBitsPerPel;
        public uint dmPelsWidth;
        public uint dmPelsHeight;
        public uint dmDisplayFlags;
        public uint dmDisplayFrequency;
        public uint dmICMMethod;
        public uint dmICMIntent;
        public uint dmMediaType;
        public uint dmDitherType;
        public uint dmReserved1;
        public uint dmReserved2;
        public uint dmPanningWidth;
        public uint dmPanningHeight;
    }

    [StructLayout(LayoutKind.Sequential)]
    private struct LUID
    {
        public uint LowPart;
        public int HighPart;
    }

    [StructLayout(LayoutKind.Sequential)]
    private struct DISPLAYCONFIG_RATIONAL
    {
        public uint Numerator;
        public uint Denominator;
    }

    [StructLayout(LayoutKind.Sequential)]
    private struct DISPLAYCONFIG_PATH_SOURCE_INFO
    {
        public LUID adapterId;
        public uint id;
        public uint modeInfoIdx;
        public uint statusFlags;
    }

    [StructLayout(LayoutKind.Sequential)]
    private struct DISPLAYCONFIG_PATH_TARGET_INFO
    {
        public LUID adapterId;
        public uint id;
        public uint modeInfoIdx;
        public uint outputTechnology;
        public uint rotation;
        public uint scaling;
        public DISPLAYCONFIG_RATIONAL refreshRate;
        public uint scanLineOrdering;
        public int targetAvailable;
        public uint statusFlags;
    }

    [StructLayout(LayoutKind.Sequential)]
    private struct DISPLAYCONFIG_PATH_INFO
    {
        public DISPLAYCONFIG_PATH_SOURCE_INFO sourceInfo;
        public DISPLAYCONFIG_PATH_TARGET_INFO targetInfo;
        public uint flags;
    }

    [StructLayout(LayoutKind.Sequential)]
    private struct DISPLAYCONFIG_MODE_INFO
    {
        public uint infoType;
        public uint id;
        public LUID adapterId;
        public ulong u0;
        public ulong u1;
        public ulong u2;
        public ulong u3;
        public ulong u4;
        public ulong u5;
    }

    [StructLayout(LayoutKind.Sequential)]
    private struct DISPLAYCONFIG_DEVICE_INFO_HEADER
    {
        public int type;
        public uint size;
        public LUID adapterId;
        public uint id;
    }

    [StructLayout(LayoutKind.Sequential, CharSet = CharSet.Unicode)]
    private struct DISPLAYCONFIG_SOURCE_DEVICE_NAME
    {
        public DISPLAYCONFIG_DEVICE_INFO_HEADER header;
        [MarshalAs(UnmanagedType.ByValTStr, SizeConst = 32)]
        public string viewGdiDeviceName;
    }

    [StructLayout(LayoutKind.Sequential)]
    private struct DISPLAYCONFIG_GET_ADVANCED_COLOR_INFO
    {
        public DISPLAYCONFIG_DEVICE_INFO_HEADER header;
        public uint value;
        public uint colorEncoding;
        public uint bitsPerColorChannel;
    }

    [StructLayout(LayoutKind.Sequential)]
    private struct DISPLAYCONFIG_GET_ADVANCED_COLOR_INFO_2
    {
        public DISPLAYCONFIG_DEVICE_INFO_HEADER header;
        public uint value;
        public uint colorEncoding;
        public uint bitsPerColorChannel;
        public uint activeColorMode;
    }

    [DllImport("user32.dll", CharSet = CharSet.Unicode)]
    private static extern bool EnumDisplayDevices(string lpDevice, uint iDevNum, ref DISPLAY_DEVICE lpDisplayDevice, uint dwFlags);

    [DllImport("user32.dll", CharSet = CharSet.Unicode)]
    private static extern bool EnumDisplaySettings(string lpszDeviceName, int iModeNum, ref DEVMODE lpDevMode);

    [DllImport("user32.dll")]
    private static extern int GetDisplayConfigBufferSizes(uint flags, out uint numPathArrayElements, out uint numModeInfoArrayElements);

    [DllImport("user32.dll")]
    private static extern int QueryDisplayConfig(
        uint flags,
        ref uint numPathArrayElements,
        [Out] DISPLAYCONFIG_PATH_INFO[] pathArray,
        ref uint numModeInfoArrayElements,
        [Out] DISPLAYCONFIG_MODE_INFO[] modeInfoArray,
        IntPtr currentTopologyId);

    [DllImport("user32.dll")]
    private static extern int DisplayConfigGetDeviceInfo(ref DISPLAYCONFIG_SOURCE_DEVICE_NAME requestPacket);

    [DllImport("user32.dll")]
    private static extern int DisplayConfigGetDeviceInfo(ref DISPLAYCONFIG_GET_ADVANCED_COLOR_INFO requestPacket);

    [DllImport("user32.dll")]
    private static extern int DisplayConfigGetDeviceInfo(ref DISPLAYCONFIG_GET_ADVANCED_COLOR_INFO_2 requestPacket);

    [DllImport("d3d12.dll", ExactSpelling = true)]
    private static extern int D3D12CreateDevice(IntPtr pAdapter, int minimumFeatureLevel, ref Guid riid, IntPtr ppDevice);

    private static Dictionary<string, string> GetHdrMap()
    {
        Dictionary<string, string> map = new Dictionary<string, string>(StringComparer.OrdinalIgnoreCase);
        try
        {
            DISPLAYCONFIG_PATH_INFO[] paths = null;
            DISPLAYCONFIG_MODE_INFO[] modes = null;
            uint pathCount = 0;
            uint modeCount = 0;
            int status = ERROR_INSUFFICIENT_BUFFER;

            for (int attempt = 0; attempt < 3; attempt++)
            {
                status = GetDisplayConfigBufferSizes(QDC_ONLY_ACTIVE_PATHS, out pathCount, out modeCount);
                if (status != 0 || pathCount == 0) return map;
                paths = new DISPLAYCONFIG_PATH_INFO[pathCount];
                modes = new DISPLAYCONFIG_MODE_INFO[modeCount > 0 ? modeCount : 1];
                status = QueryDisplayConfig(QDC_ONLY_ACTIVE_PATHS, ref pathCount, paths, ref modeCount, modes, IntPtr.Zero);
                if (status == 0) break;
                if (status != ERROR_INSUFFICIENT_BUFFER) return map;
            }

            if (status != 0 || paths == null) return map;

            for (uint i = 0; i < pathCount; i++)
            {
                DISPLAYCONFIG_SOURCE_DEVICE_NAME srcName = new DISPLAYCONFIG_SOURCE_DEVICE_NAME();
                srcName.header.type = DISPLAYCONFIG_DEVICE_INFO_GET_SOURCE_NAME;
                srcName.header.size = (uint)Marshal.SizeOf(typeof(DISPLAYCONFIG_SOURCE_DEVICE_NAME));
                srcName.header.adapterId = paths[i].sourceInfo.adapterId;
                srcName.header.id = paths[i].sourceInfo.id;

                if (DisplayConfigGetDeviceInfo(ref srcName) != 0) continue;
                if (string.IsNullOrEmpty(srcName.viewGdiDeviceName)) continue;

                string hdr;
                DISPLAYCONFIG_GET_ADVANCED_COLOR_INFO_2 adv2 = new DISPLAYCONFIG_GET_ADVANCED_COLOR_INFO_2();
                adv2.header.type = 15;   // Windows 11 24H2 and newer: HDR and colour management apart
                adv2.header.size = (uint)Marshal.SizeOf(typeof(DISPLAYCONFIG_GET_ADVANCED_COLOR_INFO_2));
                adv2.header.adapterId = paths[i].targetInfo.adapterId;
                adv2.header.id = paths[i].targetInfo.id;
                if (DisplayConfigGetDeviceInfo(ref adv2) == 0)
                {
                    hdr = (adv2.value & 0x10u) == 0 ? "no HDR" : (adv2.activeColorMode == 2u ? "HDR supported, on" : "HDR supported, off");
                }
                else
                {
                    DISPLAYCONFIG_GET_ADVANCED_COLOR_INFO adv = new DISPLAYCONFIG_GET_ADVANCED_COLOR_INFO();
                    adv.header.type = DISPLAYCONFIG_DEVICE_INFO_GET_ADVANCED_COLOR_INFO;
                    adv.header.size = (uint)Marshal.SizeOf(typeof(DISPLAYCONFIG_GET_ADVANCED_COLOR_INFO));
                    adv.header.adapterId = paths[i].targetInfo.adapterId;
                    adv.header.id = paths[i].targetInfo.id;
                    if (DisplayConfigGetDeviceInfo(ref adv) != 0) continue;
                    hdr = (adv.value & 1u) == 0 ? "no HDR" : ((adv.value & 2u) != 0 ? "HDR supported, on" : "HDR supported, off");
                }

                if (!map.ContainsKey(srcName.viewGdiDeviceName))
                {
                    map[srcName.viewGdiDeviceName] = hdr;
                }
            }
        }
        catch
        {
        }
        return map;
    }

    public static WinMoreScreenInfo[] GetScreens()
    {
        List<WinMoreScreenInfo> result = new List<WinMoreScreenInfo>();
        Dictionary<string, string> hdrMap = GetHdrMap();
        int ddSize = Marshal.SizeOf(typeof(DISPLAY_DEVICE));
        ushort dmSize = (ushort)Marshal.SizeOf(typeof(DEVMODE));

        for (uint i = 0; i < 64; i++)
        {
            DISPLAY_DEVICE dd = new DISPLAY_DEVICE();
            dd.cb = ddSize;
            if (!EnumDisplayDevices(null, i, ref dd, 0)) break;
            if ((dd.StateFlags & DISPLAY_DEVICE_ACTIVE) == 0) continue;
            if ((dd.StateFlags & DISPLAY_DEVICE_MIRRORING_DRIVER) != 0) continue;
            if (string.IsNullOrEmpty(dd.DeviceName)) continue;

            DEVMODE cur = new DEVMODE();
            cur.dmSize = dmSize;
            if (!EnumDisplaySettings(dd.DeviceName, ENUM_CURRENT_SETTINGS, ref cur)) continue;
            if (cur.dmPelsWidth == 0 || cur.dmPelsHeight == 0) continue;

            int curHz = 0;
            if ((cur.dmFields & DM_DISPLAYFREQUENCY) != 0 && cur.dmDisplayFrequency > 1)
            {
                curHz = (int)cur.dmDisplayFrequency;
            }

            int maxHz = curHz;
            for (int m = 0; m < 10000; m++)
            {
                DEVMODE mode = new DEVMODE();
                mode.dmSize = dmSize;
                if (!EnumDisplaySettings(dd.DeviceName, m, ref mode)) break;
                if (mode.dmPelsWidth != cur.dmPelsWidth || mode.dmPelsHeight != cur.dmPelsHeight) continue;
                if (cur.dmBitsPerPel > 0 && mode.dmBitsPerPel > 0 && mode.dmBitsPerPel != cur.dmBitsPerPel) continue;
                if ((mode.dmFields & DM_DISPLAYFREQUENCY) != 0 && mode.dmDisplayFrequency > 1)
                {
                    int hz = (int)mode.dmDisplayFrequency;
                    if (hz > maxHz) maxHz = hz;
                }
            }

            string ifaceId = null;
            for (uint j = 0; j < 16; j++)
            {
                DISPLAY_DEVICE mon = new DISPLAY_DEVICE();
                mon.cb = ddSize;
                if (!EnumDisplayDevices(dd.DeviceName, j, ref mon, EDD_GET_DEVICE_INTERFACE_NAME)) break;
                if ((mon.StateFlags & DISPLAY_DEVICE_ACTIVE) == 0) continue;
                if (!string.IsNullOrEmpty(mon.DeviceID))
                {
                    ifaceId = mon.DeviceID;
                    break;
                }
            }

            string hdrStatus = null;
            string foundHdr;
            if (hdrMap.TryGetValue(dd.DeviceName, out foundHdr))
            {
                hdrStatus = foundHdr;
            }

            WinMoreScreenInfo info = new WinMoreScreenInfo();
            info.GdiName = dd.DeviceName;
            info.InterfaceName = ifaceId;
            info.Width = (int)cur.dmPelsWidth;
            info.Height = (int)cur.dmPelsHeight;
            info.RefreshHz = curHz;
            info.MaxRefreshHz = maxHz;
            info.HdrStatus = hdrStatus;
            result.Add(info);
        }

        return result.ToArray();
    }

    public static string GetD3D12FeatureLevel()
    {
        Guid iid = new Guid("189819f1-1db6-4b57-be54-1821339b85f7");
        int[] levels = new int[] { 0xc200, 0xc100, 0xc000, 0xb100, 0xb000 };
        string[] names = new string[] { "12_2", "12_1", "12_0", "11_1", "11_0" };
        try
        {
            for (int i = 0; i < levels.Length; i++)
            {
                if (D3D12CreateDevice(IntPtr.Zero, levels[i], ref iid, IntPtr.Zero) >= 0) return names[i];
            }
            return "";
        }
        catch (DllNotFoundException) { return null; }
        catch (EntryPointNotFoundException) { return ""; }
    }
}
'@
    Add-Type -TypeDefinition $cs -Language CSharp -ErrorAction Stop
    return $true
}

function WinMoreScreens {
    if (-not (WinMoreEnsureNative)) { return }
    $screens = @([WinMoreNative]::GetScreens())
    if ($screens.Count -eq 0) { return }

    $modelById = @{}
    $sizeById = @{}

    try {
        $ids = @(Get-CimInstance -Namespace 'root\wmi' -ClassName 'WmiMonitorID' -OperationTimeoutSec 5 -ErrorAction Stop)
        foreach ($m in $ids) {
            $key = WinMoreNormWmiInstance ([string](WinMoreProp $m 'InstanceName'))
            if (-not $key) { continue }
            $name = WinMoreDecodeU16 (WinMoreProp $m 'UserFriendlyName')
            if ($name) { $modelById[$key] = $name }
        }
    } catch {}

    try {
        $params = @(Get-CimInstance -Namespace 'root\wmi' -ClassName 'WmiMonitorBasicDisplayParams' -OperationTimeoutSec 5 -ErrorAction Stop)
        foreach ($bp in $params) {
            $key = WinMoreNormWmiInstance ([string](WinMoreProp $bp 'InstanceName'))
            if (-not $key) { continue }
            $wCm = WinMoreProp $bp 'MaxHorizontalImageSize'
            $hCm = WinMoreProp $bp 'MaxVerticalImageSize'
            if ($null -ne $wCm -and $null -ne $hCm -and [double]$wCm -gt 0 -and [double]$hCm -gt 0) {
                $diag = [math]::Sqrt(([double]$wCm * [double]$wCm) + ([double]$hCm * [double]$hCm)) / 2.54
                if ($diag -gt 0) {
                    $inchText = WinNum $diag 0
                    if ($inchText.EndsWith('.0')) { $inchText = $inchText.Substring(0, $inchText.Length - 2) }
                    $sizeById[$key] = "$inchText inch"
                }
            }
        }
    } catch {}

    $num = 1
    foreach ($scr in $screens) {
        $parts = New-Object 'System.Collections.Generic.List[string]'
        $normId = WinMoreNormInterfaceId ([string]$scr.InterfaceName)
        if ($normId) {
            if ($modelById.ContainsKey($normId)) { [void]$parts.Add($modelById[$normId]) }
            if ($sizeById.ContainsKey($normId)) { [void]$parts.Add($sizeById[$normId]) }
        }
        [void]$parts.Add("$($scr.Width) x $($scr.Height)")
        if ($scr.RefreshHz -gt 0) {
            $hzText = "$($scr.RefreshHz) Hz"
            if ($scr.MaxRefreshHz -gt ($scr.RefreshHz + 1)) {
                $hzText += " (this screen can do $($scr.MaxRefreshHz) Hz at this resolution)"
            }
            [void]$parts.Add($hzText)
        }
        if (-not [string]::IsNullOrEmpty($scr.HdrStatus)) {
            [void]$parts.Add($scr.HdrStatus)
        }
        WinAdd 'more' 'dev' "Screen $num" ($parts -join ', ')
        $num++
    }
}

function WinMoreBattery {
    $static = @()
    try {
        $static = @(Get-CimInstance -Namespace 'root\wmi' -ClassName 'BatteryStaticData' -OperationTimeoutSec 5 -ErrorAction Stop)
    } catch {
        return
    }
    if ($static.Count -eq 0) { return }

    $fullMap = @{}
    try {
        $full = @(Get-CimInstance -Namespace 'root\wmi' -ClassName 'BatteryFullChargedCapacity' -OperationTimeoutSec 5 -ErrorAction Stop)
        foreach ($f in $full) {
            $inst = [string](WinMoreProp $f 'InstanceName')
            $cap = WinMoreProp $f 'FullChargedCapacity'
            if ($inst -and $null -ne $cap -and [double]$cap -gt 0) {
                $fullMap[$inst] = [double]$cap
            }
        }
    } catch {
        return
    }

    $cycleMap = @{}
    try {
        $cycles = @(Get-CimInstance -Namespace 'root\wmi' -ClassName 'BatteryCycleCount' -OperationTimeoutSec 5 -ErrorAction Stop)
        foreach ($c in $cycles) {
            $inst = [string](WinMoreProp $c 'InstanceName')
            $cnt = WinMoreProp $c 'CycleCount'
            if ($inst -and $null -ne $cnt -and [int]$cnt -gt 0) {
                $cycleMap[$inst] = [int]$cnt
            }
        }
    } catch {}

    $entries = New-Object 'System.Collections.Generic.List[string]'
    foreach ($s in $static) {
        $inst = [string](WinMoreProp $s 'InstanceName')
        $designed = WinMoreProp $s 'DesignedCapacity'
        if (-not $inst -or $null -eq $designed -or [double]$designed -le 0) { continue }
        if (-not $fullMap.ContainsKey($inst)) { continue }
        $pct = [math]::Min(100, [int][math]::Round(($fullMap[$inst] * 100.0) / [double]$designed))
        $text = "$pct% of its original capacity"
        if ($cycleMap.ContainsKey($inst)) {
            $text += ", $($cycleMap[$inst]) charge cycles"
        }
        [void]$entries.Add($text)
    }

    if ($entries.Count -eq 1) {
        WinAdd 'more' 'dev' 'Battery' $entries[0]
    } elseif ($entries.Count -gt 1) {
        for ($i = 0; $i -lt $entries.Count; $i++) {
            WinAdd 'more' 'dev' "Battery $($i + 1)" $entries[$i]
        }
    }
}

function WinMoreWifi {
    $netsh = WinFind 'netsh'
    if (-not $netsh) { return }
    $out = [string](WinRun $netsh 'wlan show drivers' 5000)
    if ([string]::IsNullOrWhiteSpace($out)) { return }

    if ($out -match '(?i)\b802\.11be\b') {
        WinAdd 'more' 'dev' 'Wi-Fi' 'Wi-Fi 7 (802.11be)'
    } elseif ($out -match '(?i)\b802\.11ax\b') {
        if ($out -match '(?i)(?<![\d.,])6\s*(?:GHz|\u0413\u0413\u0446)|Wi-?Fi\s*6E\b') {
            WinAdd 'more' 'dev' 'Wi-Fi' 'Wi-Fi 6E (802.11ax)'
        } else {
            WinAdd 'more' 'dev' 'Wi-Fi' 'Wi-Fi 6 (802.11ax)'
        }
    } elseif ($out -match '(?i)\b802\.11ac\b') {
        WinAdd 'more' 'dev' 'Wi-Fi' 'Wi-Fi 5 (802.11ac)'
    } elseif ($out -match '(?i)\b802\.11n\b') {
        WinAdd 'more' 'dev' 'Wi-Fi' 'Wi-Fi 4 (802.11n)'
    }
}

function WinMoreBluetooth {
    $btDevs = @(WinCim 'Win32_PnPEntity' "PNPClass='Bluetooth' AND Status='OK'")
    if ($btDevs.Count -eq 0) { return }

    $ids = New-Object 'System.Collections.Generic.List[string]'
    $hasRadio = $false
    foreach ($d in $btDevs) {
        $id = [string](WinMoreProp $d 'DeviceID')
        if (-not $id) { continue }
        if ($id -notmatch '^(?i)(BTH|SWD|ROOT)') {   # the radio itself, not the devices paired with it
            [void]$ids.Add($id); $hasRadio = $true
        }
    }
    if (-not $hasRadio -or $ids.Count -eq 0) { return }

    $lmpMap = @{
        6  = '4.0'
        7  = '4.1'
        8  = '4.2'
        9  = '5.0'
        10 = '5.1'
        11 = '5.2'
        12 = '5.3'
        13 = '5.4'
        14 = '6.0'
    }

    $bestLmp = -1
    if ($null -ne (Get-Command 'Get-PnpDeviceProperty' -ErrorAction SilentlyContinue)) {
        try {
            $props = @(Get-PnpDeviceProperty -InstanceId $ids.ToArray() -KeyName '{A92F26CA-EDA7-4B1D-9DB2-27B68AA5A2EB} 4' -ErrorAction SilentlyContinue)
            foreach ($p in $props) {
                $data = WinMoreProp $p 'Data'
                if ($null -eq $data) { continue }
                $num = 0
                if ([int]::TryParse([string]$data, [ref]$num) -and $num -gt $bestLmp) {
                    $bestLmp = $num
                }
            }
        } catch {}
    }

    if ($lmpMap.ContainsKey($bestLmp)) {
        WinAdd 'more' 'dev' 'Bluetooth' $lmpMap[$bestLmp]
    } else {
        WinAdd 'more' 'dev' 'Bluetooth' 'yes, version not known'
    }
}

$script:WinMorePaired = @()
function WinMoreMediaDevices {
    # names of paired Bluetooth devices are chosen by people, so a sound device with such a name is not named
    $script:WinMorePaired = @(WinCim 'Win32_PnPEntity' "DeviceID LIKE 'BTH%'" | ForEach-Object { "$(WinMoreProp $_ 'Name')".Trim() } | Where-Object { $_.Length -ge 3 } | Select-Object -Unique)
    $devs = @(WinCim 'Win32_PnPEntity' "Status='OK' AND (PNPClass='Camera' OR PNPClass='Image' OR PNPClass='AudioEndpoint')")
    if ($devs.Count -eq 0) { return }

    $cameras = New-Object 'System.Collections.Generic.List[string]'
    $camSeen = New-Object 'System.Collections.Generic.HashSet[string]' ([System.StringComparer]::OrdinalIgnoreCase)
    $outputs = New-Object 'System.Collections.Generic.List[string]'
    $outSeen = New-Object 'System.Collections.Generic.HashSet[string]' ([System.StringComparer]::OrdinalIgnoreCase)
    $mics = New-Object 'System.Collections.Generic.List[string]'
    $micSeen = New-Object 'System.Collections.Generic.HashSet[string]' ([System.StringComparer]::OrdinalIgnoreCase)

    foreach ($d in $devs) {
        $present = WinMoreProp $d 'Present'
        if ($null -ne $present -and -not [bool]$present) { continue }
        $cls = [string](WinMoreProp $d 'PNPClass')
        $rawName = [string](WinMoreProp $d 'Name')
        $id = [string](WinMoreProp $d 'DeviceID')
        if ([string]::IsNullOrWhiteSpace($rawName)) { continue }

        if ($cls -eq 'Camera' -or ($cls -eq 'Image' -and $rawName -match '(?i)(cam.ra|webcam|kamera|\u043a\u0430\u043c\u0435\u0440\u0430|\u30ab\u30e1\u30e9|\u6444\u50cf|\u651d\u5f71\u6a5f|\u76f8\u6a5f|\uce74\uba54\ub77c)')) {
            $name = WinMoreSanitizeDevName $rawName
            if ($name -and $camSeen.Add($name)) { [void]$cameras.Add($name) }
        } elseif ($cls -eq 'AudioEndpoint') {
            if ($id.StartsWith('SWD\MMDEVAPI\{0.0.0.', [System.StringComparison]::OrdinalIgnoreCase)) {
                $name = WinMoreSanitizeDevName $rawName
                if ($name -and $outSeen.Add($name)) { [void]$outputs.Add($name) }
            } elseif ($id.StartsWith('SWD\MMDEVAPI\{0.0.1.', [System.StringComparison]::OrdinalIgnoreCase)) {
                $name = WinMoreSanitizeDevName $rawName
                if ($name -and $micSeen.Add($name)) { [void]$mics.Add($name) }
            }
        }
    }

    if ($cameras.Count -gt 0) { WinAdd 'more' 'dev' 'Camera' ($cameras -join ', ') }
    if ($outputs.Count -gt 0) { WinAdd 'more' 'dev' 'Sound output' ($outputs -join ', ') }
    if ($mics.Count -gt 0) { WinAdd 'more' 'dev' 'Microphone input' ($mics -join ', ') }
}

function WinMoreLastRestart {
    $os = @(WinCim 'Win32_OperatingSystem')
    if ($os.Count -eq 0) { return }
    $boot = WinMoreProp $os[0] 'LastBootUpTime'
    if ($null -eq $boot) { return }
    if ($boot -isnot [datetime]) {
        $boot = [System.Management.ManagementDateTimeConverter]::ToDateTime([string]$boot)
    }
    $span = (Get-Date) - $boot
    if ($span.TotalSeconds -lt 0) { return }

    if ($span.TotalHours -lt 24) {
        $text = 'today'
    } else {
        $days = [int][math]::Floor($span.TotalDays)
        if ($days -eq 1) {
            $text = '1 day ago'
        } else {
            $text = "$days days ago"
        }
        $pwr = WinReg 'HKLM:\SYSTEM\CurrentControlSet\Control\Session Manager\Power'
        $hib = WinMoreProp $pwr 'HiberbootEnabled'
        if ($null -ne $hib -and [int]$hib -eq 1) {
            $text += ' (shutting down does not count with fast startup, only Restart does)'
        }
    }
    WinAdd 'more' 'sys' 'Last restart' $text
}

function WinMoreSecureBoot {
    $reg = WinReg 'HKLM:\SYSTEM\CurrentControlSet\Control\SecureBoot\State'
    $val = WinMoreProp $reg 'UEFISecureBootEnabled'
    if ($null -eq $val) { return }
    $n = [int]$val
    if ($n -eq 1) {
        WinAdd 'more' 'sys' 'Secure Boot' 'on'
    } elseif ($n -eq 0) {
        WinAdd 'more' 'sys' 'Secure Boot' 'off'
    }
}

function WinMoreTpm {
    $devs = @(WinCim 'Win32_PnPEntity' "PNPClass='SecurityDevices' AND Status='OK'")
    $found = ''
    foreach ($d in $devs) {
        $hids = @(WinMoreProp $d 'HardwareID') + @(WinMoreProp $d 'CompatibleID')
        $did = [string](WinMoreProp $d 'DeviceID')
        $all = @($hids) + @($did)
        foreach ($h in $all) {
            if ([string]$h -match '(?i)MSFT0101') {
                $found = '2.0'
                break
            }
            if ([string]$h -match '(?i)PNP0C31' -and -not $found) {
                $found = '1.2'
            }
        }
        if ($found -eq '2.0') { break }
    }

    if (-not $found) {
        $fallback = @(WinCim 'Win32_PnPEntity' "Status='OK' AND (DeviceID LIKE '%MSFT0101%' OR DeviceID LIKE '%PNP0C31%')")
        foreach ($d in $fallback) {
            $did = [string](WinMoreProp $d 'DeviceID')
            if ($did -match '(?i)MSFT0101') {
                $found = '2.0'
                break
            }
            if ($did -match '(?i)PNP0C31' -and -not $found) {
                $found = '1.2'
            }
        }
    }

    if ($found) {
        WinAdd 'more' 'sys' 'TPM' $found
    } else {
        WinAdd 'more' 'sys' 'TPM' 'not found or switched off'
    }
}

function WinMoreDirectX {
    if (-not (WinMoreEnsureNative)) { return }
    $lvl = [WinMoreNative]::GetD3D12FeatureLevel()
    if ([string]::IsNullOrEmpty($lvl)) { return }   # d3d12.dll is on every Windows 10 and 11, so the file alone proves nothing
    WinAdd 'more' 'gfx' 'DirectX' "12, feature level $lvl"
}

function WinMoreVulkan {   # version the graphics driver offers, read from its description file; no driver is started
    $files = @()
    foreach ($g in @(WinReg 'HKLM:\SYSTEM\CurrentControlSet\Control\Class\{4d36e968-e325-11ce-bfc1-08002be10318}\0*')) { $files += @(WinMoreProp $g 'VulkanDriverName') }
    $k = WinReg 'HKLM:\SOFTWARE\Khronos\Vulkan\Drivers'
    if ($null -ne $k) { foreach ($p in $k.PSObject.Properties) { if ($p.Name -match '\.json$' -and "$($p.Value)" -eq '0') { $files += $p.Name } } }
    $best = $null
    foreach ($f in $files) {
        if ([string]::IsNullOrWhiteSpace("$f") -or -not [System.IO.File]::Exists("$f")) { continue }
        try { if ([System.IO.File]::ReadAllText("$f") -match '"api_version"\s*:\s*"(\d+\.\d+(?:\.\d+)?)') { $v = [version]$Matches[1]; if ($null -eq $best -or $v -gt $best) { $best = $v } } } catch {}
    }
    if ($null -ne $best) { WinAdd 'more' 'gfx' 'Vulkan' "$best" } else { WinAdd 'more' 'gfx' 'Vulkan' 'no graphics driver with Vulkan found' }
}

function WinMoreBrowsers {
    $defs = @(
        @{ Name = 'Chrome';  Exe = 'chrome.exe'  },
        @{ Name = 'Edge';    Exe = 'msedge.exe'  },
        @{ Name = 'Firefox'; Exe = 'firefox.exe' },
        @{ Name = 'Brave';   Exe = 'brave.exe'   },
        @{ Name = 'Opera';   Exe = 'opera.exe'   },
        @{ Name = 'Vivaldi'; Exe = 'vivaldi.exe' }
    )
    $roots = @(
        'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\App Paths',
        'HKLM:\SOFTWARE\WOW6432Node\Microsoft\Windows\CurrentVersion\App Paths',
        'HKCU:\SOFTWARE\Microsoft\Windows\CurrentVersion\App Paths'
    )

    $found = New-Object 'System.Collections.Generic.List[string]'
    foreach ($def in $defs) {
        foreach ($root in $roots) {
            $reg = WinReg "$root\$($def.Exe)"
            $rawPath = [string](WinMoreProp $reg '(default)')
            if ([string]::IsNullOrWhiteSpace($rawPath)) { continue }
            $exePath = $rawPath.Trim().Trim('"')
            if (-not $exePath -or -not [System.IO.File]::Exists($exePath)) { continue }

            $verText = ''
            try {
                $vi = [System.Diagnostics.FileVersionInfo]::GetVersionInfo($exePath)
                $pv = [string](WinMoreProp $vi 'ProductVersion')
                $fv = [string](WinMoreProp $vi 'FileVersion')
                if ($pv -match '(\d+\.\d+)') {
                    $verText = $matches[1]
                } elseif ($fv -match '(\d+\.\d+)') {
                    $verText = $matches[1]
                } elseif ($null -ne (WinMoreProp $vi 'FileMajorPart') -and [int]$vi.FileMajorPart -gt 0) {
                    $verText = "$($vi.FileMajorPart).$($vi.FileMinorPart)"
                }
            } catch {}

            if ($verText) {
                [void]$found.Add("$($def.Name) $verText")
            } else {
                [void]$found.Add($def.Name)
            }
            break
        }
    }

    if ($found.Count -gt 0) {
        WinAdd 'sw' 'Browsers' ($found -join ', ')
    } else {
        WinAdd 'sw' 'Browsers' 'not installed'
    }
}

function WinMoreEditors {
    $defs = @(
        @{ Name = 'VS Code';       Pattern = '(?i)^Microsoft Visual Studio Code(?:\s|$)' },
        @{ Name = 'Cursor';        Pattern = '(?i)^Cursor(?:\s+\(User\)|\s+\d|\s*$)' },
        @{ Name = 'Windsurf';      Pattern = '(?i)^Windsurf(?:\s|$)' },
        @{ Name = 'Zed';           Pattern = '(?i)^Zed(?:\s+\(User\)|\s+Editor|\s+\d|\s*$)' },
        @{ Name = 'Visual Studio'; Pattern = '(?i)^(?:Microsoft\s+)?Visual Studio (?:Community|Professional|Enterprise|Preview)(?:\s|$)' },
        @{ Name = 'IntelliJ IDEA'; Pattern = '(?i)^(?:JetBrains\s+)?IntelliJ IDEA\b' },
        @{ Name = 'PyCharm';       Pattern = '(?i)^(?:JetBrains\s+)?PyCharm\b' },
        @{ Name = 'CLion';         Pattern = '(?i)^(?:JetBrains\s+)?CLion\b' },
        @{ Name = 'WebStorm';      Pattern = '(?i)^(?:JetBrains\s+)?WebStorm\b' },
        @{ Name = 'Rider';         Pattern = '(?i)^(?:JetBrains\s+)?Rider\b' },
        @{ Name = 'Neovim';        Pattern = '(?i)^Neovim\b' },
        @{ Name = 'Notepad++';   Pattern = '(?i)^Notepad\+\+' }
    )
    $keys = @(
        'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall\*',
        'HKLM:\SOFTWARE\WOW6432Node\Microsoft\Windows\CurrentVersion\Uninstall\*',
        'HKCU:\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall\*'
    )

    $seen = [ordered]@{}
    foreach ($def in $defs) {
        $lbl = $def.Name
        $seen[$lbl] = $null
    }

    foreach ($k in $keys) {
        $entries = @(WinReg $k)
        foreach ($e in $entries) {
            if ($null -eq $e) { continue }
            $dn = [string](WinMoreProp $e 'DisplayName')
            if ([string]::IsNullOrWhiteSpace($dn)) { continue }
            $dv = ([string](WinMoreProp $e 'DisplayVersion')).Trim()

            foreach ($def in $defs) {
                if ($dn -match $def.Pattern) {
                    $lbl = $def.Name
                    $existing = $seen[$lbl]
                    if ($null -eq $existing -or ($existing -eq '' -and $dv -ne '')) {
                        $seen[$lbl] = $dv
                    }
                    break
                }
            }
        }
    }

    $out = New-Object 'System.Collections.Generic.List[string]'
    foreach ($key in $seen.Keys) {
        $ver = $seen[$key]
        if ($null -eq $ver) { continue }
        if ($ver -ne '') {
            [void]$out.Add("$key $ver")
        } else {
            [void]$out.Add($key)
        }
    }

    if ($out.Count -gt 0) {
        WinAdd 'sw' 'Code editors' ($out -join ', ')
    } else {
        WinAdd 'sw' 'Code editors' 'not installed'
    }
}

function WinMoreAiTools {
    $defs = @(
        @{ Name = 'Codex CLI';   Cmd = 'codex';    Args = '--version' },
        @{ Name = 'Gemini CLI';  Cmd = 'gemini';   Args = '--version' },
        @{ Name = 'OpenCode';    Cmd = 'opencode'; Args = '--version' },
        @{ Name = 'Aider';       Cmd = 'aider';    Args = '--version' },
        @{ Name = 'Copilot CLI'; Cmd = 'copilot';  Args = '--version' }
    )

    $found = New-Object 'System.Collections.Generic.List[string]'
    foreach ($def in $defs) {
        $path = WinFind $def.Cmd
        if (-not $path) { continue }
        $ver = [string](WinVersion $path $def.Args)
        if ($ver) {
            [void]$found.Add("$($def.Name) $ver")
        } else {
            [void]$found.Add($def.Name)
        }
    }

    if ($found.Count -gt 0) {
        WinAdd 'sw' 'AI coding tools' ($found -join ', ')
    } else {
        WinAdd 'sw' 'AI coding tools' 'not installed'
    }
}

function WinMoreDevTools {
    $defs = @(
        @{ Name = 'Java';       Cmd = 'java';   Args = '-version'  },
        @{ Name = '.NET SDK';   Cmd = 'dotnet'; Args = '--list-sdks' },
        @{ Name = 'FFmpeg';     Cmd = 'ffmpeg'; Args = '-version'  },
        @{ Name = 'Rust';       Cmd = 'rustc';  Args = '--version' },
        @{ Name = 'Go';         Cmd = 'go';     Args = 'version'   },
        @{ Name = 'uv';         Cmd = 'uv';     Args = '--version' },
        @{ Name = 'Conda';      Cmd = 'conda';  Args = '--version' },
        @{ Name = 'GitHub CLI'; Cmd = 'gh';     Args = '--version' },
        @{ Name = 'pnpm';       Cmd = 'pnpm';   Args = '--version' },
        @{ Name = 'Bun';        Cmd = 'bun';    Args = '--version' }
    )

    $found = New-Object 'System.Collections.Generic.List[string]'
    foreach ($def in $defs) {
        $path = WinFind $def.Cmd
        if (-not $path -and $def.Cmd -eq 'conda') {   # its installer does not put it on the PATH
            foreach ($b in $env:USERPROFILE, $env:LOCALAPPDATA, $env:ProgramData) { foreach ($c in 'miniconda3', 'anaconda3', 'miniforge3') { if (-not $path -and $b -and [System.IO.File]::Exists("$b\$c\condabin\conda.bat")) { $path = "$b\$c\condabin\conda.bat" } } }
        }
        if (-not $path) { continue }
        if ($def.Cmd -eq 'dotnet') {
            $sdkOut = [string](WinRun $path '--list-sdks' 5000)
            $sdkVer = ''
            foreach ($line in ($sdkOut -split '\r?\n')) {
                if ($line -match '^\s*(\d+\.\d+\.\d+[^\s\[]*)') {
                    $sdkVer = $matches[1]
                }
            }
            if ($sdkVer) {
                [void]$found.Add("$($def.Name) $sdkVer")
            }
            continue
        }
        $ver = [string](WinVersion $path $def.Args)
        if ($ver) {
            [void]$found.Add("$($def.Name) $ver")
        } else {
            [void]$found.Add($def.Name)
        }
    }

    if ($found.Count -gt 0) {
        WinAdd 'sw' 'More developer tools' ($found -join ', ')
    } else {
        WinAdd 'sw' 'More developer tools' 'not installed'
    }
}

function WinMore {
    $isVm = [bool]$script:WinVm
    WinStep 'Screens'              { WinMoreScreens }
    if (-not $isVm) {
        WinStep 'Battery'          { WinMoreBattery }
    }
    WinStep 'Wi-Fi'                { WinMoreWifi }
    WinStep 'Bluetooth'            { WinMoreBluetooth }
    if (-not $isVm) {
        WinStep 'Media devices'    { WinMoreMediaDevices }
    }
    WinStep 'Last restart'         { WinMoreLastRestart }
    WinStep 'Secure Boot'          { WinMoreSecureBoot }
    if (-not $isVm) {
        WinStep 'TPM'              { WinMoreTpm }
    }
    WinStep 'DirectX'              { WinMoreDirectX }
    WinStep 'Vulkan'               { WinMoreVulkan }
    WinStep 'Browsers'             { WinMoreBrowsers }
    WinStep 'Code editors'         { WinMoreEditors }
    WinStep 'AI coding tools'      { WinMoreAiTools }
    WinStep 'More developer tools' { WinMoreDevTools }
}
