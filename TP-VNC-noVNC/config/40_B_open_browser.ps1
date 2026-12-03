# Ouvre noVNC dans un profil Edge vierge (aucune donnee personnelle) et saisit le mot de passe VNC
# dans le champ masque de noVNC. Le mot de passe est lu sur l'entree standard (jamais dans l'URL).
param([Parameter(Mandatory)][string]$Url, [string]$Prof = "$env:TEMP\edge_tp_novnc")
Add-Type -AssemblyName System.Windows.Forms
Add-Type @"
using System; using System.Runtime.InteropServices;
public class E { [DllImport("user32.dll")] public static extern bool SetForegroundWindow(IntPtr h);
  [DllImport("user32.dll")] public static extern bool SetWindowPos(IntPtr h, IntPtr a, int x, int y, int cx, int cy, uint f); }
"@
$pw = [Console]::In.ReadLine().Trim([char]0xFEFF).Trim()
Get-Process msedge -ErrorAction SilentlyContinue | Where-Object { $_.MainWindowTitle -match 'noVNC' } | ForEach-Object { $_.CloseMainWindow() | Out-Null }
Start-Sleep 2
Get-CimInstance Win32_Process -Filter "Name='msedge.exe'" | Where-Object { $_.CommandLine -like "*edge_tp_novnc*" } | ForEach-Object { Stop-Process -Id $_.ProcessId -Force -ErrorAction SilentlyContinue }
for ($i=0; $i -lt 20; $i++) { if (-not (Get-CimInstance Win32_Process -Filter "Name='msedge.exe'" | Where-Object { $_.CommandLine -like "*edge_tp_novnc*" })) { break }; Start-Sleep -Milliseconds 500 }
Start-Process "C:\Program Files (x86)\Microsoft\Edge\Application\msedge.exe" -ArgumentList "--user-data-dir=`"$Prof`"","--no-first-run","--no-default-browser-check","--hide-crash-restore-bubble","--deny-permission-prompts","--window-position=20,10","--window-size=1180,780","--new-window",$Url
# attendre la fenetre "noVNC"
$h=[IntPtr]::Zero; for ($i=0; $i -lt 40 -and $h -eq [IntPtr]::Zero; $i++) { Start-Sleep -Milliseconds 300
  $p = Get-Process msedge -ErrorAction SilentlyContinue | Where-Object { $_.MainWindowTitle -match 'noVNC' } | Select-Object -First 1; if ($p) { $h = $p.MainWindowHandle } }
if ($h -eq [IntPtr]::Zero) { throw "fenetre Edge introuvable" }
[E]::SetWindowPos($h, [IntPtr]::Zero, 20, 10, 1000, 720, 0x0044) | Out-Null
Start-Sleep 4
[E]::SetWindowPos($h, [IntPtr](-1), 0,0,0,0, 0x0013) | Out-Null
[E]::SetForegroundWindow($h) | Out-Null
Start-Sleep -Milliseconds 500
# le champ mot de passe de noVNC a le focus apres autoconnect
# coller via le presse-papiers (independant de la disposition clavier), puis vider le presse-papiers
[System.Windows.Forms.Clipboard]::SetText($pw)
[System.Windows.Forms.SendKeys]::SendWait("^v")
Start-Sleep -Milliseconds 300
[System.Windows.Forms.Clipboard]::Clear()
[System.Windows.Forms.SendKeys]::SendWait("{ENTER}")
[E]::SetWindowPos($h, [IntPtr](-2), 0,0,0,0, 0x0013) | Out-Null
"mot de passe envoye ($($pw.Length) caracteres)"
