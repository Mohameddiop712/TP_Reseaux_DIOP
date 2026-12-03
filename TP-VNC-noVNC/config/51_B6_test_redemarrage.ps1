# Partie B.6 - Test de demarrage automatique apres arret complet de WSL
$host.UI.RawUI.WindowTitle = "Test redemarrage WSL - client Windows"
function Show-Cmd($c) { Write-Host -NoNewline "PS C:\Users\mathl> " ; Write-Host $c -ForegroundColor Yellow }
Set-Location $env:USERPROFILE
[Console]::OutputEncoding = [System.Text.Encoding]::UTF8
Show-Cmd 'wsl --shutdown'
wsl --shutdown
Show-Cmd 'wsl -l -v'
(wsl -l -v) -replace "`0","" | Where-Object { $_ -match 'Ubuntu|NAME' }
Show-Cmd 'wsl -d Ubuntu-24.04 -- bash -c "sleep 15; uptime -p; systemctl status vncserver@:1 novnc --no-pager -n 0 | grep -E ''\.service -|Loaded|Active:|Main PID''; ss -tlnp | grep -E '':5901 |:6080 ''"'
wsl -d Ubuntu-24.04 -- bash -c "sleep 15; uptime -p; systemctl status vncserver@:1 novnc --no-pager -n 0 | grep -E '\.service -|Loaded|Active:|Main PID'; ss -tlnp | grep -E ':5901 |:6080 '"
New-Item -ItemType File -Force "$env:TEMP\tp_reboot.done" | Out-Null
