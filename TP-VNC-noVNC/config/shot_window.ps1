# Capture d'ecran reelle d'une fenetre existante, retrouvee par son titre (regex).
# Usage : powershell -File shot_window.ps1 -TitleRegex "TigerVNC" -Out ..\captures\05_x.png
param(
  [Parameter(Mandatory)] [string]$TitleRegex,
  [Parameter(Mandatory)] [string]$Out,
  [int]$Timeout = 30
)
Add-Type -AssemblyName System.Drawing
Add-Type @"
using System; using System.Text; using System.Collections.Generic; using System.Runtime.InteropServices;
public class W2 {
  public delegate bool EnumProc(IntPtr h, IntPtr p);
  [DllImport("user32.dll")] public static extern bool EnumWindows(EnumProc cb, IntPtr p);
  [DllImport("user32.dll", CharSet=CharSet.Unicode)] public static extern int GetWindowText(IntPtr h, StringBuilder s, int n);
  [DllImport("user32.dll")] public static extern bool IsWindowVisible(IntPtr h);
  [DllImport("user32.dll")] public static extern bool SetProcessDPIAware();
  [DllImport("user32.dll")] public static extern bool SetForegroundWindow(IntPtr h);
  [DllImport("user32.dll")] public static extern bool ShowWindow(IntPtr h, int c);
  [DllImport("user32.dll")] public static extern bool BringWindowToTop(IntPtr h);
  [DllImport("user32.dll")] public static extern bool SetWindowPos(IntPtr h, IntPtr after, int x, int y, int cx, int cy, uint f);
  [DllImport("dwmapi.dll")] public static extern int DwmGetWindowAttribute(IntPtr h, int a, out RECT r, int s);
  [StructLayout(LayoutKind.Sequential)] public struct RECT { public int L, T, R, B; }
  public static List<KeyValuePair<IntPtr,string>> List() {
    var l = new List<KeyValuePair<IntPtr,string>>();
    EnumWindows((h, p) => { if (IsWindowVisible(h)) { var sb = new StringBuilder(512); GetWindowText(h, sb, 512);
      if (sb.Length > 0) l.Add(new KeyValuePair<IntPtr,string>(h, sb.ToString())); } return true; }, IntPtr.Zero);
    return l;
  }
}
"@
[W2]::SetProcessDPIAware() | Out-Null
$h = [IntPtr]::Zero; $title = ""; $t0 = Get-Date
while ($h -eq [IntPtr]::Zero -and ((Get-Date) - $t0).TotalSeconds -lt $Timeout) {
  $m = [W2]::List() | Where-Object { $_.Value -match $TitleRegex } | Select-Object -First 1
  if ($m) { $h = $m.Key; $title = $m.Value } else { Start-Sleep -Milliseconds 300 }
}
if ($h -eq [IntPtr]::Zero) { throw "fenetre introuvable : $TitleRegex" }
# premier plan via "toujours visible" temporaire (aucune touche envoyee, aucun redimensionnement)
[W2]::SetWindowPos($h, [IntPtr](-1), 0, 0, 0, 0, 0x0013) | Out-Null
[W2]::SetForegroundWindow($h) | Out-Null
Start-Sleep -Milliseconds 1500
$r = New-Object W2+RECT
[W2]::DwmGetWindowAttribute($h, 9, [ref]$r, 16) | Out-Null
$w = $r.R - $r.L; $hh = $r.B - $r.T
$bmp = New-Object System.Drawing.Bitmap $w, $hh
$g = [System.Drawing.Graphics]::FromImage($bmp)
$g.CopyFromScreen($r.L, $r.T, 0, 0, $bmp.Size)
$g.Dispose()
[W2]::SetWindowPos($h, [IntPtr](-2), 0, 0, 0, 0, 0x0013) | Out-Null
$crop = $bmp.Clone((New-Object System.Drawing.Rectangle 2, 2, ($w - 4), ($hh - 4)), $bmp.PixelFormat)
$crop.Save($Out, [System.Drawing.Imaging.ImageFormat]::Png)
$crop.Dispose(); $bmp.Dispose()
Write-Output "Capture : $Out ($w x $hh) - fenetre : $title"
