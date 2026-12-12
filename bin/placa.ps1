# ETAPA 81: descobre a placa de video. NVIDIA -> VODKA, AMD -> Larp. Usado pelo launcher.ps1 e pelo launch.ps1.
# Vale o codigo do fabricante gravado no hardware (PCI VEN_10DE = NVIDIA, VEN_1002 = AMD, VEN_8086 = Intel), nao o nome.

function Get-GpuList {
    # so as placas presentes e ativas; 22 = desativada no Gerenciador de Dispositivos
    $list = @()
    try {
        $list = @(Get-CimInstance Win32_VideoController -ErrorAction Stop |
            Where-Object { $_.PNPDeviceID -like 'PCI\VEN_*' -and $_.ConfigManagerErrorCode -ne 22 } |
            ForEach-Object { [pscustomobject]@{ Name = [string]$_.Name; Id = [string]$_.PNPDeviceID } })
    } catch { }
    if ($list.Count) { return $list }
    # reserva: o WMI do Windows pode estar quebrado; pergunta direto ao user32
    try {
        if (-not ('StivenPlaca' -as [type])) {
            Add-Type -TypeDefinition @'
using System;
using System.Collections.Generic;
using System.Runtime.InteropServices;
public static class StivenPlaca {
    [StructLayout(LayoutKind.Sequential, CharSet = CharSet.Unicode)] struct DD {
        public int cb;
        [MarshalAs(UnmanagedType.ByValTStr, SizeConst = 32)] public string Device;
        [MarshalAs(UnmanagedType.ByValTStr, SizeConst = 128)] public string Name;
        public int Flags;
        [MarshalAs(UnmanagedType.ByValTStr, SizeConst = 128)] public string Id;
        [MarshalAs(UnmanagedType.ByValTStr, SizeConst = 128)] public string Key; }
    [DllImport("user32.dll", CharSet = CharSet.Unicode)] static extern bool EnumDisplayDevicesW(string dev, uint i, ref DD d, uint flags);
    public static string[] List() {
        var l = new List<string>();
        for (uint i = 0; ; i++) {
            DD d = new DD(); d.cb = Marshal.SizeOf(typeof(DD));
            if (!EnumDisplayDevicesW(null, i, ref d, 0)) break;
            string s = d.Name + "|" + d.Id;
            if (d.Id.StartsWith("PCI\\VEN_", StringComparison.OrdinalIgnoreCase) && !l.Contains(s)) l.Add(s);
        }
        return l.ToArray();
    }
}
'@
        }
        $list = @([StivenPlaca]::List() | ForEach-Object { $n, $i = $_ -split '\|', 2; [pscustomobject]@{ Name = $n; Id = $i } })
    } catch { }
    $list
}

function Select-Gpu($list) {
    # devolve a placa que vai rodar o jogo: Vendor = nvidia | amd | intel | '' (nao descobriu), Name = nome dela
    $of = { param($ven) @($list | Where-Object { $_ -and $_.Id -match "VEN_$ven" }) }
    $nv = & $of '10DE'; $amd = & $of '1002'; $intel = & $of '8086'
    $rx = @($amd | Where-Object { $_.Name -match '\bRX\s*(Vega|\d{3,4})' })       # Radeon RX = placa separada
    $rtx = @($nv | Where-Object { $_.Name -match 'RTX' })
    $arc = @($intel | Where-Object { $_.Name -match '\bArc\b.*\b[AB]\d{3}' })      # Arc A770, B580...
    $vendor, $pick = if ($rtx) { 'nvidia', $rtx }
        elseif ($nv -and -not $rx) { 'nvidia', $nv }      # inclui notebook com AMD integrada + NVIDIA
        elseif ($rx) { 'amd', $rx }                       # inclui PC com Radeon RX e uma NVIDIA antiga
        elseif ($arc) { 'intel', $arc }                   # Arc + video integrado do Ryzen: quem joga e a Arc
        elseif ($amd) { 'amd', $amd }
        elseif ($intel) { 'intel', $intel }
        else { '', @() }
    @{ Vendor = $vendor; Name = (@($pick | ForEach-Object { $_.Name } | Select-Object -Unique) -join ' / ') }
}
