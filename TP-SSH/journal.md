# Journal – TP « Mise en place du protocole SSH »

L3 GLSI – ESP/UCAD – Services Réseaux Avancés – Dr GUEYE – 2026-2027
Réalisé par : Mohamadou Ndiouma DIOP – 03/12/2026

> Aucun mot de passe ni aucune clé privée ne figure dans ce journal.

## 0. Vérification des machines

| Commande | Résultat |
|---|---|
| `VBoxManage showvminfo Ubuntu` | VM éteinte (`poweroff`) ; carte 1 NAT, carte 2 Host-Only |
| `VBoxManage startvm Ubuntu --type gui` | VM démarrée ; ping 192.168.56.101 OK ; port 22 ouvert après ~60 s |
| bannière TCP 22 | `SSH-2.0-OpenSSH_10.5p1 Ubuntu-1ubuntu3.1` |
| `ssh -V` (Windows) | `OpenSSH_for_Windows_9.5p2, LibreSSL 3.8.2` ; carte Host-Only Windows = 192.168.56.1 |
| `wsl -d Ubuntu-24.04 -u diop` | Ubuntu 24.04.5 LTS, utilisateur `diop`, IP WSL 172.22.100.238 (NAT WSL) ; openssh-server 9.6p1 déjà installé et actif |
| `nc -zv 192.168.56.101 22` (WSL) | 1er essai : *timed out* (VM éteinte) ; après démarrage : *succeeded* |

- **Problème** : l'énoncé n'était pas dans Téléchargements. **Solution** : trouvé dans `OneDrive\Dokumenter\TP SSH 2026-2027 GLSI.pdf`.
- **Problème** : `known_hosts` de Windows contenait déjà les clés de 192.168.56.101 (TP précédents) : la question d'empreinte de la 1re connexion n'apparaîtrait pas. **Solution** : sauvegarde de `known_hosts` puis `ssh-keygen -R 192.168.56.101` (sauvegarde restaurée à la fin).
- **Problème** : la VM ne peut pas joindre WSL (WSL 2 en NAT, 172.22.x non routé depuis le réseau Host-Only). **Solution** : redirection de port Windows `netsh interface portproxy` 192.168.56.1:2222 → WSL:22 (retirée à la fin).

## 1. Installation du serveur SSH (VM)

- **Problème** : saisie via `VBoxManage controlvm keyboardputstring` sur la console tty3 : le clavier de la VM est en AZERTY, `mohamed` est arrivé en `,ohq,ed`. **Solution** : traduction AZERTY pour la connexion, puis `sudo loadkeys us` sur la console (remise en `fr` à la fin) ; police agrandie avec `setfont Uni2-TerminusBold20x10` pour des captures lisibles.
- `whoami` → `mohamed` ; `hostname` → `mohamed-VirtualBox` ; `lsb_release -ds` → `Ubuntu 26.10` (noyau 7.3.0-11).

| Commande | Résultat |
|---|---|
| `sudo apt update` | 4 dépôts « Atteint », 55 paquets pouvant être mis à jour |
| `sudo apt install -y openssh-server` | « openssh-server est déjà la version la plus récente (1:10.5p1-1ubuntu3.1) » (installé lors d'un TP précédent) |
| `sudo systemctl enable ssh && sudo systemctl start ssh` | OK |
| `apt policy openssh-server` | Installé = Candidat = 1:10.5p1-1ubuntu3.1 |
| `systemctl status ssh` | `loaded … enabled`, `active (running)`, PID 1185 (sshd) |
| `sudo ss -tlnp \| grep -w 22` | `LISTEN 0.0.0.0:22` et `[::]:22`, processus `sshd` pid 1185 |

Captures : `01_installation_openssh_server.png`, `02_policy_status_port22.png`.
- Remarque : `clear; commande` efface la ligne de commande tapée → `clear` envoyé seul avant les commandes à capturer.

## 2. Connexion SSH depuis le client Windows

| Commande | Résultat |
|---|---|
| `ip a` (VM) | `enp0s3` 10.0.2.15/24 (NAT) ; `enp0s8` **192.168.56.101/24** (Host-Only, DHCP) |
| copie de `known_hosts` puis `ssh-keygen -R 192.168.56.101` (Windows) | 3 entrées (ed25519, rsa, ecdsa) retirées ; copie conservée hors dépôt |
| `ssh mohamed@192.168.56.101` (PowerShell) | « authenticity of host … can't be established », `ED25519 key fingerprint is SHA256:3tLOoNXlzWsmxDoZ/mA8sxStfHUyEcGp9v2/0oVYkiQ` → `yes` → mot de passe → « Welcome to Ubuntu 26.10 » |
| `whoami; hostname; echo $SSH_CONNECTION` | `mohamed`, `mohamed-VirtualBox`, `192.168.56.1 57565 192.168.56.101 22` |
| `ssh-keygen -lf /etc/ssh/ssh_host_ed25519_key.pub` (serveur) | même empreinte `SHA256:3tLOoNX…oVYkiQ` → la clé d'hôte acceptée est bien celle du serveur |

Captures : `03_ip_a_serveur.png`, `04_connexion_windows_empreinte.png`.
- **Problème** : Verr. Maj active sur le PC → commande tapée « SSH MOHAMED@… » ; la saisie par `SendKeys` dépendait en plus du focus de fenêtre (risque d'écrire dans une autre application). **Solution** : connexion interrompue avant `yes` (rien n'est enregistré), puis saisie par écriture directe dans le tampon d'entrée de la console ciblée (`AttachConsole` + `WriteConsoleInput`), indépendante du focus et de Verr. Maj. Les mots de passe sont transmis par variable d'environnement, jamais écrits dans un fichier.

## 3a. Clés SSH – méthode de l'énoncé (clé générée sur le serveur)

| Commande | Résultat |
|---|---|
| `ls -la ~/.ssh` (VM) | une paire `id_ed25519` existait déjà (21/11, TP précédent) et `authorized_keys` vide |
| `ssh-keygen -t rsa` (VM, 3 × Entrée) | paire RSA 3072 bits `~/.ssh/id_rsa` + `id_rsa.pub`, empreinte `SHA256:r8RAp3J4dgGpv2J/r9rvwvpA9K/uY2rOkMTzaYkYnEs` |
| `ls -a` ; `cd .ssh/` ; `ls -l` ; `cat id_rsa.pub` | `.ssh` présent ; `id_rsa` (600) et `id_rsa.pub` (644) ; seule la clé **publique** est affichée |
| netsh `portproxy` 192.168.56.1:2222 → 172.22.100.238:22 + règle pare-feu entrante TCP 2222 limitée à 192.168.56.0/24 | bannière reçue via 192.168.56.1:2222 : `SSH-2.0-OpenSSH_9.6p1 Ubuntu-3ubuntu13.20` (sshd de WSL) |
| `scp -P 2222 id_rsa.pub diop@192.168.56.1:/home/diop` (VM) | empreinte ED25519 de WSL `SHA256:KNc/B8PjVyWWmmRGtOmO+8UMwdiq10cLWcaAwr1X3p8` acceptée (identique à `/etc/ssh/ssh_host_ed25519_key.pub` de WSL) ; mot de passe de `diop` ; `id_rsa.pub 100% 580` |
| `ls -l ~/id_rsa.pub ; ls -la ~/.ssh` (WSL) | fichier présent (580 o, même empreinte RSA) ; **pas de répertoire `~/.ssh`** sur le client |
| `ssh mohamed@192.168.56.101` (WSL) | empreinte du serveur acceptée puis **`mohamed@192.168.56.101's password:`** → le mot de passe est toujours demandé (annulé par Ctrl+C) |

- **Problème** : `ssh-keygen -t ed25519` aurait écrasé la paire `id_ed25519` existante du serveur. **Solution** : `ssh-keygen -t rsa` (option également prévue par l'énoncé) → nouveaux fichiers `id_rsa*`, rien d'écrasé.
- **Problème** : test `ssh -o BatchMode=yes` → « Host key verification failed » (hôte encore inconnu du client, BatchMode refuse la question). **Solution** : test interactif normal, qui montre la demande de mot de passe.
- **Constat** : copier la clé publique du *serveur* dans le *home* du client ne permet pas une connexion client → serveur sans mot de passe : le client n'a pas la clé privée correspondante, et le fichier n'est pas dans `~/.ssh/authorized_keys` du serveur.

Captures : `05_ssh_keygen_serveur.png`, `06_contenu_ssh_cle_publique.png`, `07_scp_cle_publique_vers_client.png`, `08_methode_enonce_mot_de_passe_demande.png`.

## 3b. Clés SSH – méthode correcte (clé générée sur le client)

| Commande | Résultat |
|---|---|
| `ssh-keygen -t ed25519` (WSL, 3 × Entrée) | `~/.ssh/id_ed25519` (privée, 600, jamais affichée) + `id_ed25519.pub`, empreinte `SHA256:8bYzuuW6wZDFZZhzfdqlrN7OZDZ8kWuEOvbD5ZJtwOE diop@srv-vnc` |
| `ssh-copy-id mohamed@192.168.56.101` | « 1 key(s) remain to be installed » → mot de passe de `mohamed` (une seule fois) → « Number of key(s) added: 1 » |
| `ssh -o BatchMode=yes mohamed@192.168.56.101 'whoami; hostname; echo $SSH_CONNECTION; tail -n1 ~/.ssh/authorized_keys'` | `mohamed`, `mohamed-VirtualBox`, `192.168.56.1 64132 192.168.56.101 22`, `ssh-ed25519 AAAAC3…Gq1 diop@srv-vnc` → aucun mot de passe (BatchMode l'interdit) |
| `ssh -v -o BatchMode=yes … true \| grep …` | `Offering public key … SHA256:8bYzuu…` → `Server accepts key` → `Authenticated to 192.168.56.101 … using "publickey"` |

- Remarque : `$SSH_CONNECTION` montre 192.168.56.1 comme source, car le trafic de WSL (NAT) sort par l'interface Host-Only de Windows.
- **Explication** : l'authentification par clé est vérifiée par le **serveur** : il doit trouver la clé **publique** du client dans `~/.ssh/authorized_keys` du compte visé, et le **client** doit posséder la clé **privée** correspondante pour signer le défi. La méthode de l'énoncé fait l'inverse (clé du serveur déposée dans le home du client), elle ne peut servir qu'à un sens serveur → client, et à condition que la clé soit ajoutée à `~/.ssh/authorized_keys` du client.
- Fenêtre console agrandie / défilement par `WM_VSCROLL` pour capturer la commande `ssh-keygen` et le résultat de `ssh-copy-id` sur une même image.

Captures : `09_keygen_client_ssh_copy_id.png`, `10_connexion_sans_mot_de_passe.png`.

## 4. Tunnels SSH (redirection de port locale `-L`)

### Préparation du serveur
| Commande | Résultat |
|---|---|
| `dpkg -l apache2 mariadb-server` | MariaDB 11.8.9 déjà installé (écoute **127.0.0.1:3306** seulement) ; apache2 absent |
| `sudo apt install -y apache2 mariadb-server` (VM) | apache2 2.4.68-1ubuntu6.2 installé et actif, écoute `*:80` ; mariadb-server « déjà la version la plus récente » |
| page `/var/www/html/index.html` | titre « TP SSH – Tunnel SSH OK », nom du serveur et de l'étudiant |
| base `tp_ssh`, table `etudiants` (2 lignes) ; compte `tp_ssh`@`localhost`/`127.0.0.1` avec **SELECT seul** | vérifié en local sur la VM |
| `mariadb-client` installé dans WSL (`wsl -u root`) | `mariadb Ver 15.1 Distrib 10.11.14` |

- **Problème** : pas de client MariaDB sous Windows, et WSL (NAT) ne peut pas joindre le 127.0.0.1 de Windows où écouterait un tunnel ouvert depuis Windows. **Solution** : tunnel web depuis Windows (navigateur), tunnel base de données depuis le client WSL.
- **Problème** : guillemets perdus entre PowerShell et `wsl bash -c` ; `curl` absent de la VM (vérification finale du script interrompue par `set -e`, page et base déjà créées). **Solution** : petits scripts lanceurs sans secret, mots de passe transmis par variables d'environnement (`WSLENV`) puis par l'entrée standard de `sudo -S` ; vérification avec `grep` au lieu de `curl`.
- Ports locaux 1024 (Windows) et 3307 (WSL) libres → aucun changement de port nécessaire.

### Tunnel web (Windows)
| Commande | Résultat |
|---|---|
| AVANT : `Get-NetTCPConnection -LocalPort 1024 -State Listen` ; `curl.exe http://localhost:1024` ; `Test-NetConnection 127.0.0.1 -Port 1024` | rien en écoute ; curl code 7 (connexion impossible) ; `TcpTestSucceeded False` |
| `ssh -L 1024:127.0.0.1:80 mohamed@192.168.56.101` | mot de passe → session ouverte (« Welcome to Ubuntu 26.10 ») |
| APRÈS : mêmes tests | `127.0.0.1:1024` et `::1:1024` en écoute par `C:\WINDOWS\System32\OpenSSH\ssh.exe` ; `TcpTestSucceeded True` ; curl renvoie `<title>TP SSH - Tunnel</title>` |
| navigateur Edge (profil isolé) sur `http://localhost:1024` | page « TP SSH – Tunnel SSH OK – servie par Apache2 sur mohamed-VirtualBox » |

### Tunnel base de données (WSL)
| Commande | Résultat |
|---|---|
| AVANT : `nc -zv 192.168.56.101 3306` ; `nc -zv 127.0.0.1 3307` | les deux : *Connection refused* (3306 non exposé sur le réseau) |
| `ssh -f -N -L 3307:127.0.0.1:3306 mohamed@192.168.56.101` | tunnel en arrière-plan, sans mot de passe (clé de l'étape 3b) |
| APRÈS : `ss -tlnp \| grep 3307` ; `nc -zv 127.0.0.1 3307` | `127.0.0.1:3307` et `[::1]:3307` en écoute par `ssh` (pid 1812) ; *succeeded* |
| `mariadb -h 127.0.0.1 -P 3307 -u tp_ssh -p tp_ssh` | connecté au serveur 11.8.9-MariaDB |
| `SELECT @@hostname, CURRENT_USER(), @@port;` | `mohamed-VirtualBox`, `tp_ssh@localhost`, `3306` |
| `SELECT * FROM etudiants;` | 2 lignes (DIOP / Test tunnel MariaDB) |

### Preuve côté serveur
| Commande | Résultat |
|---|---|
| `sudo ss -tnp state established dport = :80 or dport = :3306 or sport = :22` (connexion HTTP maintenue ouverte via le tunnel 1024 + session mariadb ouverte) | `127.0.0.1:55066 → 127.0.0.1:80` par `sshd-session` pid 5321 ; `127.0.0.1:55006 → 127.0.0.1:3306` par `sshd-session` pid 5393 ; connexions entrantes `192.168.56.101:22 ← 192.168.56.1:64265` (pid 5321) et `← 192.168.56.1:64214` (pid 5393) |

→ Apache et MariaDB voient un client **local** (127.0.0.1) qui est le démon SSH : le trafic arrive chiffré sur le port 22 et `sshd` le relaie localement.

- **Problème** : une capture par `CopyFromScreen` a copié le bureau de l'utilisateur (fenêtre console non passée au premier plan). **Solution** : image supprimée aussitôt ; capture désormais précédée de `AttachThreadInput`/`SetForegroundWindow` avec **vérification** que la fenêtre est bien au premier plan, sinon rendu de la fenêtre seule par `PrintWindow`.
- **Problème** : bulle « Translate » d'Edge sur la page, fenêtre maximisée. **Solution** : instance Edge à profil isolé (`--user-data-dir`), `--disable-features=Translate`, fenêtre redimensionnée.

Captures : `11_tunnel_web_ssh_L_1024.png`, `12_navigateur_localhost_1024.png`, `13_preuve_port_1024_avant_apres.png`, `14_tunnel_mariadb_3307.png`, `15_ss_serveur_sshd_client.png`.

## 5. Nettoyage

| Action | Vérification |
|---|---|
| `exit` de mariadb, arrêt du tunnel `ssh -f -N -L 3307…` (WSL) | `ss -tln \| grep 3307` → rien ; aucun `ssh -f` restant |
| `exit` de la session `ssh -L 1024…` (Windows) | 0 processus `ssh.exe` ; port 1024 plus en écoute |
| `netsh interface portproxy delete v4tov4 listenaddress=192.168.56.1 listenport=2222` | `portproxy show` vide ; port 2222 plus en écoute |
| `Remove-NetFirewallRule 'TP_SSH portproxy 2222 (temporaire)'` | règle absente |
| restauration de `known_hosts` (et `known_hosts.old`) depuis la copie | hash SHA-256 identique à l'original |
| VM : `sudo loadkeys fr ; setfont ; exit` sur tty3, retour à l'écran graphique | « qw » tapé en US donne « az » → AZERTY rétabli ; session tty3 fermée |
| instance Edge isolée fermée, profil temporaire supprimé | — |

Conservé (résultats du TP) : apache2 + page de test, base `tp_ssh` et compte `tp_ssh` (SELECT seul, localhost), paire `id_rsa` du serveur, paire `id_ed25519` de `diop` dans WSL et sa clé publique dans `~/.ssh/authorized_keys` de `mohamed`, `/home/diop/id_rsa.pub`.
