# Partie B.5 - Tunnel SSH pour noVNC (port local 16080 -> localhost:6080 du serveur)
$host.UI.RawUI.WindowTitle = "Tunnel SSH noVNC - client Windows"
function Show-Cmd($c) { Write-Host -NoNewline "PS C:\Users\mathl> " ; Write-Host $c -ForegroundColor Yellow }
Set-Location $env:USERPROFILE
Show-Cmd 'netstat -ano | findstr ":16080"   # avant le tunnel : rien n''ecoute'
netstat -ano | findstr ":16080"
Write-Host "(aucune ligne : port 16080 ferme)" -ForegroundColor DarkGray
Show-Cmd 'ssh -L 16080:localhost:6080 diop@172.22.100.238'
ssh -L 16080:localhost:6080 diop@172.22.100.238
