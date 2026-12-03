# Capture d'ecran reelle d'une fenetre de terminal executant une demo dans Ubuntu WSL.
# Usage : powershell -File shot.ps1 -Demo demo.txt -Out ..\captures\01_x.png [-Width 1100 -Height 700]
param(
  [Parameter(Mandatory)] [string]$Demo,
  [Parameter(Mandatory)] [string]$Out,
  [int]$Width = 1100, [int]$Height = 700, [int]$Timeout = 300,
  [string]$Title = "TP VNC - diop@srv-vnc",
  [switch]$KeepOpen
)
Add-Type -AssemblyName System.Windows.Forms, System.Drawing
Add-Type @"
using System; using System.Runtime.InteropServices;
public class W {
  [DllImport("user32.dll")] public static extern bool SetProcessDPIAware();
  [DllImport("user32.dll")] public static extern bool SetForegroundWindow(IntPtr h);
  [DllImport("user32.dll")] public static extern bool ShowWindow(IntPtr h, int c);
  [DllImport("user32.dll")] public static extern bool MoveWindow(IntPtr h, int x, int y, int w, int hh, bool r);
  [DllImport("dwmapi.dll")] public static extern int DwmGetWindowAttribute(IntPtr h, int a, out RECT r, int s);
  [StructLayout(LayoutKind.Sequential)] public struct RECT { public int L, T, R, B; }
}
"@
[W]::SetProcessDPIAware() | Out-Null

function ToWsl([string]$p) { $f = (Resolve-Path $p).Path; '/mnt/' + $f.Substring(0,1).ToLower() + ($f.Substring(2) -replace '\\','/') }
$cfg = $PSScriptRoot
$mark = Join-Path $env:TEMP ("shot_" + [guid]::NewGuid().ToString("N") + ".done")
$markW = '/mnt/' + $mark.Substring(0,1).ToLower() + ($mark.Substring(2) -replace '\\','/')
$argline = "wsl.exe -d Ubuntu-24.04 --cd ~ -- bash $(ToWsl "$cfg\show.sh") $(ToWsl $Demo) `"$Title`" $markW"
$p = Start-Process conhost.exe -ArgumentList $argline -PassThru

# attendre la fenetre
$h = [IntPtr]::Zero
for ($i=0; $i -lt 75 -and $h -eq [IntPtr]::Zero; $i++) {
  Start-Sleep -Milliseconds 200
  $wp = Get-Process | Where-Object { $_.MainWindowTitle -eq $Title } | Select-Object -First 1
  if ($wp) { $h = $wp.MainWindowHandle; $owner = $wp }
}
if ($h -eq [IntPtr]::Zero) { throw "fenetre introuvable" }
[W]::ShowWindow($h, 9) | Out-Null
[W]::MoveWindow($h, 40, 40, $Width, $Height, $true) | Out-Null

# attendre la fin des commandes
$t0 = Get-Date
while (-not (Test-Path $mark) -and ((Get-Date) - $t0).TotalSeconds -lt $Timeout) { Start-Sleep -Milliseconds 500 }
Start-Sleep -Milliseconds 800
[W]::SetForegroundWindow($h) | Out-Null
Start-Sleep -Milliseconds 600

# rectangle visible reel (sans l'ombre DWM)
$r = New-Object W+RECT
[W]::DwmGetWindowAttribute($h, 9, [ref]$r, 16) | Out-Null
$w = $r.R - $r.L; $hh = $r.B - $r.T
$bmp = New-Object System.Drawing.Bitmap $w, $hh
$g = [System.Drawing.Graphics]::FromImage($bmp)
$g.CopyFromScreen($r.L, $r.T, 0, 0, $bmp.Size)
$g.Dispose()

# recadrage : supprime les zones vides en bas et a droite (fond sombre)
function IsInk($c) { ($c.R + $c.G + $c.B) -gt 150 }
$top = 45
$last = $top
for ($y = $hh - 1; $y -gt $top; $y -= 2) {
  $found = $false
  for ($x = 10; $x -lt $w - 30; $x += 3) { if (IsInk $bmp.GetPixel($x, $y)) { $found = $true; break } }
  if ($found) { $last = $y; break }
}
$right = 0
for ($x = $w - 30; $x -gt 10; $x -= 2) {
  $found = $false
  for ($y = $top; $y -lt $last; $y += 3) { if (IsInk $bmp.GetPixel($x, $y)) { $found = $true; break } }
  if ($found) { $right = $x; break }
}
$cw = [Math]::Min($w, $right + 25); $ch = [Math]::Min($hh, $last + 14)
$crop = $bmp.Clone((New-Object System.Drawing.Rectangle 3, 3, ($cw - 6), ($ch - 6)), $bmp.PixelFormat)
$crop.Save($Out, [System.Drawing.Imaging.ImageFormat]::Png)
$crop.Dispose(); $bmp.Dispose()
Remove-Item $mark -ErrorAction SilentlyContinue
if ($KeepOpen) { Write-Output "Capture : $Out ($cw x $ch) - fenetre laissee ouverte"; return }
Stop-Process -Id $p.Id -Force -ErrorAction SilentlyContinue
if ($owner) { Stop-Process -Id $owner.Id -Force -ErrorAction SilentlyContinue }
Write-Output "Capture : $Out ($cw x $ch)"
