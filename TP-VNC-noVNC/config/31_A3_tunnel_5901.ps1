# Partie A.3 - Tunnel SSH cote client Windows (port local 15901 -> localhost:5901 du serveur)
$host.UI.RawUI.WindowTitle = "Tunnel SSH VNC - client Windows"
function Show-Cmd($c) { Write-Host -NoNewline "PS C:\Users\mathl> " ; Write-Host $c -ForegroundColor Yellow }
Set-Location $env:USERPROFILE
Show-Cmd 'netstat -ano | findstr ":15901"   # avant le tunnel : rien n''ecoute'
netstat -ano | findstr ":15901"
Write-Host "(aucune ligne : port 15901 ferme)" -ForegroundColor DarkGray
Show-Cmd 'ssh -L 15901:localhost:5901 diop@172.22.100.238'
ssh -L 15901:localhost:5901 diop@172.22.100.238
