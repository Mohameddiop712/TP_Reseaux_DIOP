# Journal du TP VNC / noVNC

## 2026-12-02 — Vérification de l'environnement
- `wsl -l -v` → une seule distribution : `docker-desktop` (arrêtée), pas d'Ubuntu.
- `wsl -e bash` → `execvpe(bash) failed` : docker-desktop n'est pas une distribution utilisable pour le TP.
- WSL 3.0.5, noyau 6.18, WSLg 1.0.79 présents.
- Windows : ni TigerVNC Viewer, ni LibreOffice, ni Python dans le PATH.
- Sujet du TP : `..\TP VNC noVNC 2026-2027.pdf`.
- **Problème :** Ubuntu absent de WSL pour le compte `mathl` (registre Lxss : seulement docker-desktop).

## 2026-12-02 — Installation d'Ubuntu et préparation
- `wsl --install -d Ubuntu-24.04 --no-launch` → Ubuntu 24.04.5 LTS installé.
- Création de l'utilisateur `diop` (groupe sudo) et de `/etc/wsl.conf` (`[boot] systemd=true`, `[user] default=diop`) : script `config/00_setup_wsl.sh`.
- sudo sans mot de passe temporaire pour le TP : `/etc/sudoers.d/tp-vnc` (à supprimer à la fin).
- **Erreur :** `chpasswd: pam_chauthtok() failed, Authentication token manipulation error` → PowerShell 5.1 ajoute un BOM UTF-8 (et `\r`) devant le texte envoyé à WSL, le nom d'utilisateur devient invalide.
  **Solution :** suppression du BOM/`\r` avec `sed` avant `chpasswd` (mot de passe transmis seulement via stdin, jamais écrit dans un fichier).
- **Erreur :** les commandes `wsl -- bash -c '...$(...)...'` sont tronquées (guillemets mal transmis par PowerShell 5.1).
  **Solution :** chaque étape est écrite dans un script `config/NN_*.sh` exécuté par `wsl -d Ubuntu-24.04 -- bash script.sh`.
- `wsl --terminate Ubuntu-24.04` puis vérification (`config/01_check_env.sh`) :
  utilisateur diop, PID 1 = systemd, `systemctl is-system-running` = running, IP = 172.22.100.238, aucun port VNC ouvert.

## Partie A.1 — Serveur VNC (TigerVNC + XFCE)
- `sudo apt-get update && sudo apt-get upgrade -y` puis `sudo apt-get install -y tigervnc-standalone-server tigervnc-common xfce4 xfce4-goodies dbus-x11` (script `config/10_A1_install.sh`, log `config/10_A1_install.log`, rc=0). TigerVNC 1.13.1, XFCE 4.18. → capture 01
- Nom de machine neutre : `[network] hostname=srv-vnc` dans `/etc/wsl.conf` (`config/02_hostname.sh`), redémarrage `wsl --terminate`.
- Mot de passe VNC : équivalent non interactif de `vncpasswd` → `vncpasswd -f > ~/.vnc/passwd` (stdin, chmod 600, `config/11_A1_vncpasswd.sh`). Mot de passe de TP, non affiché.
- TigerVNC 1.13 (Ubuntu 24.04) utilise bien `~/.vnc/` (pas `~/.config/tigervnc`, qui concerne la version 1.14+).
- **Erreur 1 :** `vncserver :1` → `/usr/bin/Xtigervnc did not start up` ; log : `_XSERVTransmkdir: Mode of /tmp/.X11-unix should be set to 1777 ... failed to create listener for unix`.
  Cause : WSLg monte `/tmp/.X11-unix` en tmpfs **lecture seule** (`mount` → `ro`). → capture P1
  Solution : `sudo mount -o remount,rw /tmp/.X11-unix` (rendu permanent dans le service systemd en partie B).
- **Erreur 2 :** sans xstartup, la session par défaut `/etc/X11/Xtigervnc-session` lance `gnome-session` → « cleanly exited too early (< 3 seconds) », le serveur est tué. → capture 02 (justifie l'étape xstartup du TP)
  Effet de bord : une notification IBus apparaissait sur le bureau Windows via WSLg (variable `WAYLAND_DISPLAY` héritée) → `unset WAYLAND_DISPLAY`.
- **Erreur 3 :** xstartup exact du TP (`xrdb ...` + `startxfce4 &`) :
  - `xrdb: can't open file '/home/diop/.Xresources'` → `touch ~/.Xresources` ;
  - le script se termine immédiatement (à cause du `&`), TigerVNC ≥ 1.11 considère la session terminée et tue Xtigervnc, alors que xfce4-session reste orphelin.
  Solution : ajouter `wait` après `startxfce4 &` (+ `unset SESSION_MANAGER` / `unset DBUS_SESSION_BUS_ADDRESS`). → capture 03
- **Piège 4 :** `vncserver :1` écoute seulement sur `127.0.0.1:5901` (défaut `-localhost yes` de TigerVNC récent) → `vncserver -kill :1` puis `vncserver :1 -localhost no` → `0.0.0.0:5901`. → capture 04
- Vérifié : `vncserver -list` (display 1, port 5901), `ss -tlnp` (0.0.0.0:5901), `xfce4-session` actif, IP 172.22.100.238. Le serveur survit à la fermeture du terminal.
- Outil de capture : `pkill -f xfce` dans un `bash -c "..."` tuait la commande elle-même (le motif apparaît dans sa propre ligne de commande) → utiliser `pkill <nom_exact>`.

## Partie A.2 — Connexion depuis le client (TigerVNC Viewer Windows)
- `winget install TigerVNC.TigerVNC` → TigerVNC Viewer 1.16.2 (`C:\Program Files\TigerVNC\vncviewer.exe`).
- Connexion à `172.22.100.238:1` (= port 5901). Le mot de passe VNC est fourni par `-PasswordFile` (copie du fichier chiffré `~/.vnc/passwd`), donc jamais tapé ni affiché. Option `-RemoteResize=1` : le bureau distant s'adapte à la fenêtre (1280x752 au lieu de 1920x1200).
- Terminal ouvert dans la session `:1` avec `ip a` (`config/20_A2_terminal_vnc.sh`) → on voit `inet 172.22.100.238/20` sur eth0. → capture 05
- **Erreur 5 :** premier affichage : bureau noir, sans panneau ni icônes. Log VNC : `xfce4-panel ... Unable to open display from environment variable DISPLAY='wayland-0'`, `xfwm4: cannot open display: wayland-0`.
  Cause : GTK trouve le socket Wayland de WSLg (`/run/user/1000/wayland-0`) et choisit le backend Wayland ; xfce4-session exporte alors `DISPLAY=wayland-0` à ses composants.
  Solution dans `~/.vnc/xstartup` : `unset WAYLAND_DISPLAY`, `export XDG_SESSION_TYPE=x11`, `export GDK_BACKEND=x11`. Ensuite xfwm4, xfce4-panel, xfdesktop et xfsettingsd démarrent → bureau XFCE complet. Capture 03 refaite avec le xstartup final.

## Partie A.3 — Tunnel SSH
- `sudo apt-get install -y openssh-server`, `sudo systemctl enable --now ssh` (`config/30_A3_ssh.sh`) → `ssh` active/enabled, `0.0.0.0:22`, `passwordauthentication yes`.
- **Piège 6 (WSL) :** sous Windows, `netstat -ano | findstr :5901` → `127.0.0.1:5901 LISTENING` tenu par **wslrelay.exe** (localhostForwarding de WSL 2 en mode NAT). Conséquences : `ssh -L 5901:...` ne peut pas réserver le port local, et `localhost:5901` atteint VNC **sans** tunnel (le test ne prouverait rien).
  Solution retenue : port local dédié au tunnel → `ssh -L 15901:localhost:5901 diop@172.22.100.238` (le principe du TP reste identique : port local → tunnel chiffré → localhost:5901 côté serveur). Désactiver le relais (`localhostForwarding=false` dans `.wslconfig`) était l'autre option, écartée car elle modifie toute la configuration WSL.
- `ssh-keyscan` Windows échoue (`choose_kex: unsupported KEX method sntrup761x25519-sha512@openssh.com`) → clé d'hôte ajoutée à `known_hosts` à partir de `/etc/ssh/ssh_host_ed25519_key.pub` (empreinte SHA256:KNc/B8Pj…).
- Tunnel ouvert dans une console Windows (`config/31_A3_tunnel_5901.ps1`), mot de passe tapé par l'étudiant. Avant : port 15901 fermé ; après : `127.0.0.1:15901 LISTENING` tenu par `ssh.exe`. → capture 06
- TigerVNC Viewer connecté à `localhost:15901`. Preuves dans un terminal de la session VNC (`config/32_A3_preuve_tunnel.sh`) → capture 07 :
  - `ss ... sport = :5901` : Xtigervnc connecté à 127.0.0.1:38572 ;
  - `ss ... dport = :5901` : 127.0.0.1:38572 appartient à **sshd** → le trafic VNC sort du tunnel SSH ;
  - `/var/log/auth.log` : `sshd[4535]: Accepted password for diop from 172.22.96.1 port 56747 ssh2`.
- **Problèmes d'affichage pour les captures :**
  - TigerVNC Viewer n'est pas « DPI aware » : à 150 % de mise à l'échelle Windows, un bureau 1600x900 déborde (barres de défilement) → bureau VNC fixé à 1280x752 (`xrandr --fb 1280x752`), viewer en `-RemoteResize=0`, police du terminal `DejaVu Sans Mono 8`.
  - Envoyer Alt (SendKeys) ou minimiser/restaurer le viewer pour le mettre au premier plan perturbait la session (Alt transmis à XFCE, RemoteResize) → premier plan via `SetWindowPos(HWND_TOPMOST)` temporaire.
  - Fenêtres XFCE lancées depuis WSL : forcer `GDK_BACKEND=x11` et attendre la fenêtre avec `xdotool search --sync` (`config/vnc_term.sh`).

## Partie B.1 à B.5 — noVNC
- `sudo apt-get install -y git python3-pip` ; `cd /opt && sudo git clone https://github.com/novnc/noVNC.git` (13955 objets) → capture 08.
  - Incident : 2e tentative de clone → `Could not resolve host: github.com` (coupure DNS passagère de WSL) ; `getent hosts github.com` OK quelques secondes après → relance réussie.
  - `git log` dans /opt/noVNC → `fatal: detected dubious ownership` (dépôt cloné par root, lu par diop) : sans conséquence pour noVNC, commande retirée de la démonstration.
- **Piège 7 :** `sudo pip3 install websockify` → `error: externally-managed-environment` (PEP 668, Ubuntu 24.04). Solution : `sudo apt-get install -y websockify` (0.10.0, `/usr/bin/websockify`). → capture 09
- B.2 : session VNC `:1` déjà active avec le xstartup XFCE corrigé (`vncserver -list`).
- B.3 : `cd /opt/noVNC && ./utils/novnc_proxy --vnc localhost:5901` → « Using installed websockify at /usr/bin/websockify », « proxying from :6080 to localhost:5901 », `ss` : `0.0.0.0:6080` websockify. → capture 10
- `Invoke-WebRequest http://172.22.100.238:6080/vnc.html` → HTTP 200, titre « noVNC ».
- Navigateur : profil Edge vierge et temporaire (`--user-data-dir=%TEMP%\edge_tp_novnc`) pour ne montrer aucune donnée personnelle ; URL `vnc.html?autoconnect=true&resize=scale` (le mot de passe n'est **pas** passé dans l'URL : il est collé dans le champ masqué de noVNC, `config/40_B_open_browser.ps1`).
  - Avertissement noVNC observé : « Running without HTTPS is not recommended » (pas de certificat `self.pem`).
  - **Erreur :** 1re tentative → « Authentication failure » : `SendKeys` tape mal `@` selon la disposition du clavier → mot de passe collé via le presse-papiers (vidé aussitôt).
  - Bulles Edge « Restore pages » / « Share clipboard? » masquant la page → `--hide-crash-restore-bubble`, `--deny-permission-prompts`.
- Bureau XFCE dans le navigateur ; terminal : `websockify` écoute sur 6080 et est le client connecté à `127.0.0.1:5901`. → capture 11
- **B.5 (tunnel)** : `netstat` Windows → `127.0.0.1:6080` tenu par **wslrelay.exe** (même piège qu'en A.3). Port local dédié : `ssh -L 16080:localhost:6080 diop@172.22.100.238` ; 16080 fermé avant, `ssh.exe` en écoute après. → capture 12
  - 1re tentative : `Connection reset by 172.22.100.238 port 22` (mot de passe non saisi à temps, LoginGraceTime 120 s) → relance.
- `http://localhost:16080/vnc.html` → bureau XFCE ; terminal : websockify (6080) connecté à 127.0.0.1:35236 qui appartient à **sshd** ; auth.log : `Accepted password for diop from 172.22.96.1 port 49232 ssh2`. → capture 13
- Mémoire : la tâche d'arrière-plan qui gardait WSL actif a été arrêtée par Claude Code (RAM Windows faible, ~3,2 Go libres / 16 Go) ; WSL est resté actif grâce aux fenêtres ouvertes.

## Partie B.6 — Démarrage automatique (systemd) et tests
- Services écrits dans `config/` puis installés dans `/etc/systemd/system/` (`config/50_B6_install_services.sh`) → capture 14 :
  - `vncserver@.service` (instance `vncserver@:1`, `User=diop`) : intègre les correctifs manuels —
    `ExecStartPre=+...mount -o remount,rw /tmp/.X11-unix` (en root grâce au préfixe `+`, après attente du montage WSLg),
    `ExecStartPre=+... rm -f /tmp/.X1-lock /tmp/.X11-unix/X1` (verrous laissés par un arrêt brutal),
    `ExecStart=/usr/bin/vncserver :1 -localhost no -geometry 1280x752 -fg` (`-fg` : reste au premier plan, `Type=simple`),
    xstartup corrigé (`GDK_BACKEND=x11`, `wait`) utilisé tel quel ; `Restart=on-failure`.
  - `novnc.service` : `ExecStart=/opt/noVNC/utils/novnc_proxy --vnc localhost:5901 --listen 6080`, `After=/Wants=vncserver@:1.service`.
  - `systemctl enable --now` → `active` / `enabled` ; Xtigervnc 0.0.0.0:5901, websockify 0.0.0.0:6080, XFCE complet.
- Test de redémarrage (`config/51_B6_test_redemarrage.ps1`, console Windows) : `wsl --shutdown` → `wsl -l -v` : Ubuntu-24.04 **Stopped** → relance → `up 0 minutes`, `vncserver@:1.service` et `novnc.service` **active (running)**, enabled ; ports 5901/6080 en écoute. Aucune intervention manuelle. → capture 15
- **Limite WSL constatée :** sans session `wsl.exe` ouverte, WSL éteint la distribution au bout de quelques secondes (journal : `systemd-logind: The system will power off now!` à 20:36:48, juste après la fermeture de la console de test). Les services redémarrent bien à chaque lancement d'Ubuntu, mais la distribution doit rester lancée (fenêtre `wsl -d Ubuntu-24.04 -- sleep infinity` minimisée pendant le test). Sur un vrai serveur Linux (ou une VM), ce problème n'existe pas ; sous WSL, il faudrait lancer la distribution à l'ouverture de session Windows (tâche planifiée) — non mis en place ici.
  - 1re tentative de navigateur : page d'erreur / chargement bloqué car la distribution s'éteignait.
- Navigateur après redémarrage : `http://172.22.100.238:6080/vnc.html` → bureau XFCE ; terminal : `up 3 minutes`, `vncserver@:1` et `novnc` active. → capture 16

## Rapport
- Généré avec docx-js (`rapport/build/rapport.js`, Node 26) → `rapport/Rapport_TP_VNC_noVNC_DIOP.docx` ; PDF par LibreOffice (`libreoffice-writer-nogui` installé dans WSL, `rapport/build/to_pdf.sh`).
- 1re version : 10 pages (garde + 9) > limite → hauteur des captures réduite et paragraphe redondant fusionné (police 10,5 pt et marges 2 cm inchangées) → **9 pages = garde + 8**, A4, 13 figures.
- Capture 01 refaite (ancien titre de fenêtre « diop@ubuntu »).

## Nettoyage de fin de TP
- Supprimés : `%TEMP%\tp_vnc_passwd` (mot de passe VNC chiffré pour le viewer), profil Edge temporaire `%TEMP%\edge_tp_novnc`, `/etc/sudoers.d/tp-vnc` (sudo redemande le mot de passe).
- Conservés : services `vncserver@:1` et `novnc` (enabled), openssh-server, entrée `172.22.100.238` dans `C:\Users\mathl\.ssh\known_hosts`, TigerVNC Viewer.

## Rapport — révision de la figure 6
- Figure 6 trop petite (terminal en police 8 dans une capture de 1908 px de large). Sans refaire la capture, deux recadrages de l'image d'origine `captures/07_viewer_localhost_15901_via_tunnel.png` (pixels non modifiés) :
  - `07a_viewer_fenetre_titre.png` (1662x484) : fenêtre du viewer avec barre de titre et terminal ;
  - `07b_auth_log_accepted_password.png` (1022x42) : commande `grep` + ligne `Accepted password for diop … ssh2`, affichée ~1,6x plus grande que dans (a).
- Constat : la barre de titre de TigerVNC Viewer affiche le nom du bureau (`srv-vnc.localdomain:1 (diop) - TigerVNC`), **pas** `localhost:15901` ; la légende le dit, et la preuve du tunnel reste la ligne `ss` (`sshd` client de 5901).
- Nombre de pages vérifié dans **Microsoft Word 2016** (COM, lecture seule, mode Page) : `ComputeStatistics(wdStatisticPages)` = 9 et `wdNumberOfPagesInDocument` = 9 → page de garde + 8. (Hors mode Page, Word invisible renvoyait 17 : mesure non fiable, écartée.) LibreOffice : 9 pages également.
- Le PDF final est désormais exporté par Word (`ExportAsFixedFormat`) pour correspondre exactement au .docx.
