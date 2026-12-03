# Recadre une capture : crop.ps1 -In x.png -X 0 -Y 0 -W 100 -H 100 [-Out y.png]
param([string]$In, [int]$X, [int]$Y, [int]$W, [int]$H, [string]$Out = $In)
Add-Type -AssemblyName System.Drawing
$src = [System.Drawing.Image]::FromFile($In)
$bmp = New-Object System.Drawing.Bitmap $src
$src.Dispose()
$c = $bmp.Clone((New-Object System.Drawing.Rectangle $X, $Y, $W, $H), $bmp.PixelFormat)
$bmp.Dispose()
$c.Save($Out, [System.Drawing.Imaging.ImageFormat]::Png)
"$Out : $W x $H"
