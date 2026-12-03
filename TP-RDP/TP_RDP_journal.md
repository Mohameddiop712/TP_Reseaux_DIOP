# Journal du TP RDP — DGI-ESP L3 GLSI — Services Réseaux Avancés (Dr. GUEYE)

Étudiant : Mohamadou Ndiouma DIOP — Année 2026-2027
Date d'exécution : 26/11/2026 — PC : MOHAMEDDIOP712 (Windows 11 Pro 26H2, build 26300.9974)
Outils de capture : `scripts\capture.ps1` (CopyFromScreen, DPI-aware, 1920×1200), `scripts\show_and_capture.ps1` (console visible + capture), VBoxManage `screenshotpng` pour la VM.

## Étape 0 — Préparation
- Commande : vérification droits admin, `VBoxManage --version / list vms / list runningvms / list extpacks`
- Résultat : session administrateur = True ; VirtualBox 7.2.22r175245 ; VM « Ubuntu » en cours d'exécution ; **Extension Packs : 0** (à traiter en Partie 4).
- Problème : Python absent du PC (le rapport .docx sera généré autrement).

## Partie 1 — Activer le Bureau à distance (vérifications, configuration déjà faite)

| # | Étape | Commande / action | Résultat | Capture |
|---|---|---|---|---|
| 1 | Édition Windows (GUI) | `ms-settings:about` > Windows info | Windows 11 Pro, 26H2, build 26300.9974 | 01_edition_windows_parametres.png |
| 2 | Bureau à distance activé | `ms-settings:remotedesktop` | Remote Desktop **On**, PC name MOHAMEDDIOP712 | 02_bureau_distance_active_parametres.png |
| 3 | NLA + port | Volet Remote Desktop déplié | NLA cochée (Recommended), port 3389 | 03_nla_parametres.png |
| 4 | Utilisateurs autorisés | « Remote Desktop users » | ******@… (compte Microsoft) et **rdpuser** | 04_utilisateurs_bureau_distance.png |
| 5 | Registre | `Get-ItemProperty 'HKLM:\...\Terminal Server'` et `...\WinStations\RDP-Tcp` | fDenyTSConnections=0 ; UserAuthentication=1 (NLA) ; SecurityLayer=2 (TLS) ; PortNumber=3389 ; MinEncryptionLevel=2 | 05_registre_rdp.png |
| 6 | Édition (commande) | `Get-ItemProperty ...\CurrentVersion` + `Win32_OperatingSystem` | ProductName = « Windows 10 Pro » (bug connu, valeur héritée), EditionID=Professional, CurrentBuild 26300 ; Caption WMI = « Microsoft Windows 11 Pro » | 06_edition_windows_cmd.png |
| 7 | Services | `Get-Service TermService, SessionEnv, UmRdpService` | Les 3 services Running (démarrage Manual) | 07_service_termservice.png |
| 8 | Port 3389 | `Get-NetTCPConnection -LocalPort 3389 -State Listen`, `netstat -ano`, `tasklist /svc` | TCP+UDP 3389 en écoute sur 0.0.0.0 et [::], PID 9716 = svchost.exe → TermService | 08_port_3389_ecoute.png |
| 9 | Adresses IP | `Get-NetIPAddress`, `Get-NetConnectionProfile`, `hostname` | Wi-Fi 2 : 172.20.10.2/28 (profil **Public**) ; Ethernet 3 (Host-Only VirtualBox) : 192.168.56.1/24 | 09_adresses_ip.png |
| 10 | Groupe RDP | `Get-LocalGroup/-Member -SID S-1-5-32-555`, `Get-LocalUser rdpuser` | Groupe « Remote Desktop Users » : MOHAMEDDIOP712\mathl (MicrosoftAccount), MOHAMEDDIOP712\rdpuser (Local) ; rdpuser activé, « Compte test TP RDP » | 10_groupe_remote_desktop_users.png |
| 11 | Pare-feu (commande) | `Get-NetFirewallRule -Group '@FirewallAPI.dll,-28752'` + port filter | User Mode TCP-In 3389 / UDP-In 3389 / Shadow TCP-In : Enabled, Profile Any, Inbound Allow | 11_parefeu_regles_rdp.png |
| 12 | Pare-feu (GUI) | Panneau de config > Pare-feu > Applications autorisées | Remote Desktop et Remote Desktop (WebSocket) cochés Privé + Public | 12_parefeu_applications_autorisees.png |

Problèmes / remarques Partie 1 :
- Première capture 11 prise pendant la barre de progression → refaite avec `$ProgressPreference='SilentlyContinue'` et attente plus longue.
- `ProductName` du registre affiche « Windows 10 Pro » : bug connu de Windows 11 (clé non mise à jour), la source fiable est `Win32_OperatingSystem.Caption` / Paramètres.
- `Get-LocalUser rdpuser` indique `PasswordRequired = False` (attribut du compte, pas la présence du mot de passe) → à durcir (voir analyse de sécurité).

## Partie 3 — Client Linux (Ubuntu + Remmina) → serveur Windows

Pilotage de la VM : `VBoxManage controlvm Ubuntu keyboardputscancode` via `scripts\vmtype.ps1` (conversion caractères → scancodes AZERTY) ; captures : `VBoxManage controlvm Ubuntu screenshotpng`.

| # | Étape | Commande / action | Résultat | Capture |
|---|---|---|---|---|
| 13 | Client + réseau | `lsb_release -d; ip -4 -br addr; dpkg -l remmina remmina-plugin-rdp; remmina --version; nc -zv 192.168.56.1 3389` | Ubuntu 26.10 ; enp0s3 10.0.2.15 (NAT), enp0s8 192.168.56.101 (Host-Only) ; remmina + remmina-plugin-rdp 1.4.43 ; `Connection to 192.168.56.1 3389 port [tcp/ms-wbt-server] succeeded!` | 13_vm_remmina_installe_reseau.png |
| 14 | Profil Remmina (fichier) | `grep -HE '^(name|protocol|server|username|...)=' ~/.local/share/remmina/*.remmina` (sans le champ password) | name=TP RDP Windows, protocol=RDP, server=192.168.56.1, username=rdpuser, colordepth=99 (auto), quality=0 | 14_vm_profil_remmina.png |
| 15 | Profil Remmina (GUI) | `remmina -e <fichier>.remmina` | Protocole RDP, serveur 192.168.56.1, utilisateur rdpuser, mot de passe masqué | 15_vm_remmina_edition_connexion.png |
| 16 | Connexion | `remmina -c <fichier>.remmina` (01:01:16) | NLA réussie ; écran Windows « Utilisateur RDP — Another user is signed in… » ; journal FreeRDP : `Certificate verification failure 'self-signed certificate (18)' CN = MOHAMEDDIOP712` | 16_vm_remmina_autre_utilisateur_connecte.png |
| 17 | Session ouverte | Shift+Tab + Entrée (Yes) | qwinsta : rdpuser **Active** sur rdp-tcp#0, mathl **Disc** ; dans la session distante, boîte « Do you want to allow MicrosoftAccount\… to connect to this machine? … 30 seconds » | 17_vm_session_distante_reprise_console.png |
| 18 | Coupure | — | FreeRDP : `ERRINFO_RPC_INITIATED_DISCONNECT … initiated by an administrative tool on the server in another session` (01:02:29) | 18_vm_remmina_deconnexion_errinfo.png |
| 19 | Bureau distant rdpuser | 3e essai (01:07:44) + Échap pour refuser la reprise console | Session de rdpuser affichée dans Remmina : assistant de 1re connexion « Choose privacy settings for your device » | 19_vm_session_rdpuser_bureau_distant_oobe.png |
| 20 | Preuve qwinsta | `scripts\preuve_qwinsta.ps1` (relevés de `vm_loop.ps1`) | 103 relevés avec `rdp-tcp#0 rdpuser 16 Active` (01:08:29 → 01:11:03) | 20_qwinsta_session_rdpuser_active.png |
| 21 | Preuve journaux | `scripts\preuve_4624.ps1` | 4624 LogonType 10, MOHAMEDDIOP712\rdpuser, IP 192.168.56.101, User32/Negotiate à 23:57:07, 01:01:21, 01:03:57, 01:07:44 ; LSM 21 « Session logon succeeded: rdpuser » + 22 « Shell start » à 01:01:54 | 21_evenements_4624_type10_lsm.png |

Problèmes Partie 3 :
- Première saisie clavier dans la VM tronquée (paquets de scancodes trop gros) → envoi par paquets de 12 avec pause.
- **Limite d'une seule session interactive de Windows 11 Pro** : la connexion de rdpuser déconnecte mathl (console). Ensuite la console relance automatiquement une ouverture de mathl (événements 41 « Begin session arbitration: mathl » à 01:01:53, 01:04:25, 01:08:52, 01:09:29, 01:09:51, 01:10:10, 01:10:29 — toutes les ~20 s, utilisateur éloigné du PC → déverrouillage automatique type Windows Hello). Chaque tentative affiche dans la session distante une demande « OK / Cancel » et, sans réponse en 30 s, rdpuser est déconnecté (événements 24/25).
- Contournement partiel : garde automatique (`scripts\guard.ps1`) qui envoie Échap (= Cancel) dans la session distante → session maintenue de 01:08:28 à 01:11:04, mais l'assistant de 1re connexion (OOBE) de rdpuser n'a pas pu être terminé au clavier avant une nouvelle reprise. Le bureau Windows complet de rdpuser n'a donc pas été capturé ; la connexion RDP Ubuntu → Windows est prouvée par NLA, 4624 type 10, LSM 21/22 et qwinsta.
- Session rdpuser déconnectée fermée ensuite : `logoff 16`.
- Incident : batterie à 5-6 % pendant les essais → chargeur branché.

## Partie 2 — Client Windows (mstsc) → serveur xrdp dans la VM Ubuntu

Choix (validé par l'étudiant) : un seul PC Windows 11 Pro → mstsc ne peut pas ouvrir une session RDP sur la machine qui l'exécute (une seule session interactive). Rôles inversés : **client mstsc sur Windows**, **serveur xrdp dans la VM** (192.168.56.101). Le serveur est Linux et non Windows : écart assumé par rapport à l'énoncé.

| # | Étape | Commande / action | Résultat | Capture |
|---|---|---|---|---|
| 22 | Installation xrdp (VM) | `sudo apt update && sudo apt install -y xrdp && sudo adduser xrdp ssl-cert && sudo systemctl enable --now xrdp && sudo adduser --gecos '' tpxrdp` (mots de passe saisis par l'étudiant) puis `systemctl is-active xrdp xrdp-sesman; dpkg -l xrdp xorgxrdp; id tpxrdp; ss -tlnp | grep 3389; sudo ufw status` | xrdp 0.10.6.1, xorgxrdp 0.10.5 ; services active ; LISTEN *:3389 ; tpxrdp uid 1001 ; ufw inactif | 22_vm_xrdp_installe_actif.png |
| 23 | Test du port depuis Windows | `Test-NetConnection 192.168.56.101 -Port 3389` | TcpTestSucceeded True, source 192.168.56.1 (Ethernet 3) | 23_test_port_3389_vm_xrdp.png |
| 24-27 | Options mstsc | Fichier `C:\TP_RDP\TP_xrdp_Ubuntu.rdp` ouvert par `mstsc /edit` | Général : 192.168.56.101 / tpxrdp ; Affichage : 1280×800, True Color 24 bits ; Ressources locales : presse-papiers, son lu sur cet ordinateur, touches Windows en plein écran ; More… : Local Disk (C:) ; Expérience : LAN (10 Mbps+), tous les effets, cache bitmap, reconnexion auto | 24_mstsc_general, 25_mstsc_affichage, 26_mstsc_ressources_locales, 26b_mstsc_ressources_lecteurs, 27_mstsc_experience |
| 28 | Avertissement .rdp non signé | Connect | « Caution: Unknown remote connection — Unknown publisher » : redirections (Drives, Clipboard, WebAuthn) **décochées par défaut** → Drives + Clipboard cochés manuellement | 28_…non_signe, 28b_…ressources_cochees, 28c_…ouverture_fichier_rdp |
| 29 | Identité non vérifiée (1er essai) | — | « The identity of the remote computer cannot be verified » (pas d'authentification serveur) | 29_mstsc_identite_non_verifiee.png |
| 30 | Écran xrdp | — | Login xrdp (session Xorg, username tpxrdp) | 30_mstsc_ecran_login_xrdp.png |
| 32 | Échec 1er essai | `journalctl -u xrdp-sesman -u xrdp` | `Cannot read private key file /etc/xrdp/key.pem: Permission denied` ; login OK 01:25:30 puis `Xorg server closed connection` 01:25:35 | 32_vm_journal_xrdp_erreurs.png |
| — | Correctif | `sudo apt install -y --no-install-recommends xfce4 xfce4-terminal dbus-x11 && echo xfce4-session | sudo tee /home/tpxrdp/.xsession && sudo chown tpxrdp: /home/tpxrdp/.xsession && sudo systemctl restart xrdp xrdp-sesman` | XFCE 4.20 installé ; xrdp redémarré (prend en compte le groupe ssl-cert) | — |
| 31 | Bureau distant | 2e connexion (01:37:31) + certificat accepté + mot de passe tpxrdp | Bureau XFCE de tpxrdp dans mstsc, icône `thinclient_drives` | 31_mstsc_bureau_xrdp_xfce.png |
| 33 | Interaction | Terminal distant : `whoami; hostname; echo DISPLAY=$DISPLAY`, `ss -tn state established '( sport = :3389 )'`, `ls $HOME/thinclient_drives/*/TP_RDP`, `echo` + Ctrl+Maj+V | tpxrdp / mohamed-VirtualBox / :10.0 ; 192.168.56.101:3389 ↔ 192.168.56.1:56423 ; fichiers de C:\TP_RDP visibles (lecteur redirigé) ; texte copié sous Windows collé à distance (presse-papiers) | 33_mstsc_session_xrdp_interaction.png |
| 34 | Journal client | `scripts\preuve_client_mstsc.ps1` (RDPClient/Operational) | 01:24 « Server supports SSL = not supported » ; 01:37 « supported », 1025 connecté ; 1026 déconnecté 01:40:21 | 34_journal_client_mstsc.png |
| 35 | Journal serveur | `journalctl … --since 01:36` | « Selected TLS security » ; « TLS connection established from 192.168.56.1:56423 TLSv1.3 with cipher TLS_AES_256_GCM_SHA384 » ; login tpxrdp ; session terminée 01:40:21 | 35_vm_journal_xrdp_tls13.png |
| — | Fin de session | `xfce4-session-logout --logout --fast` dans la session | Session fermée proprement | — |

Problèmes Partie 2 :
1. **Clé TLS illisible** : xrdp ajouté au groupe `ssl-cert` après son démarrage par apt → le processus n'avait pas le nouveau groupe → TLS impossible, repli sur la sécurité RDP « standard » (chiffrement RC4 propriétaire, pas d'authentification serveur). Solution : `systemctl restart xrdp`.
2. **Session fermée après 3 s** : Ubuntu 26.10 / GNOME Shell 51 n'a plus de session X11 (`/usr/share/xsessions` absent, seulement `wayland-sessions/ubuntu.desktop`) ; xrdp démarre un serveur Xorg (xorgxrdp) → GNOME ne peut pas s'y lancer. Solution : bureau XFCE (X11) pour l'utilisateur tpxrdp via `~/.xsession`.
3. Utilisateur dédié `tpxrdp` : l'utilisateur `mohamed` est déjà connecté localement dans la VM ; une 2e session graphique du même utilisateur entre en conflit (D-Bus/systemd --user).
4. Erreur de manipulation : une commande tapée par scancodes est arrivée dans l'écran de verrouillage Ubuntu (tentative de mot de passe échouée, sans conséquence) → vérification systématique de l'écran avant frappe ; verrouillage auto de la VM désactivé par l'étudiant.
5. Pilotage : SendKeys interprète `~` (Entrée) et `( )` → utilisation de `$HOME` et `{(}` `{)}` ; Verr. Maj actif sur l'hôte → désactivé.
6. La capture du dialogue de certificat TLS (nom « mohamed-VirtualBox » ≠ 192.168.56.101, autorité non approuvée) a échoué (fenêtre masquée au premier plan) : observée à l'écran mais non conservée.

## Partie 4 — Serveur RDP de VirtualBox (VRDE)

| # | Étape | Commande / action | Résultat | Capture |
|---|---|---|---|---|
| — | Téléchargement Extension Pack | `Invoke-WebRequest https://download.virtualbox.org/virtualbox/7.2.22/…vbox-extpack` + `SHA256SUMS` | 20 042 319 octets, SHA256 cd5fb32c…9d207 conforme | — |
| — | Installation | `VBoxManage extpack install --accept-license=<sha256 de ExtPack-license.txt> …` (licence PUEL acceptée avec l'accord de l'étudiant) | « Successfully installed », Usable: true, **VRDE Module: (vide)** | 38 |
| — | Constat | `Get-ChildItem …\VirtualBox -Filter *VRDP*` | `VBoxVRDP.dll` 7.2.22 présent dans l'installation de base : depuis VirtualBox 7.1 le serveur VRDP n'est plus dans l'Extension Pack | 38 |
| 36 | Conflit de port | `controlvm Ubuntu vrde on` (port par défaut 3389) | `VirtualBox Remote Desktop Extension server can't bind to the port(s): 3389` (TermService PID 9716) | 36_vrde_erreur_port_3389_occupe.png |
| 38 | Configuration | `controlvm Ubuntu vrdeport 3390` ; `vrdeproperty "TCP/Address=192.168.56.1"` ; `vrde on` | VRDE enabled (Address 192.168.56.1, Port 3390, Authentication type: null), Security/Method TLS, écoute 192.168.56.1:3390 par VirtualBoxVM | 38_vrde_configuration_port_3390.png |
| 39 | GUI détails | VirtualBox Manager | « Remote Desktop Server Port: 3390 » | 39_virtualbox_details_port_3390.png |
| 40 | GUI réglages | Paramètres > Display > Remote Display (fermé par Cancel, sans modification) | Enable Server ✔, Port 3390, Security Method TLS, **Authentication Method Null**, timeout 5000 | 40_virtualbox_remote_display_null.png |
| 41 | Connexion mstsc | `mstsc C:\TP_RDP\TP_VRDE_VirtualBox.rdp` (192.168.56.1:3390, aucune redirection) | Certificat auto-généré « Ubuntu » (nom ≠ IP, autorité non approuvée) ; **aucun identifiant demandé** | 41_mstsc_vrde_certificat_autosigne.png |
| 42 | Contrôle de la VM via RDP | Saisie dans mstsc : `clear`, `id`, `ls` | Écran de la VM affiché ; `id` → uid=1000(mohamed) … 27(sudo) | 42_mstsc_vrde_controle_vm.png |
| 43 | Connexion active | `showvminfo --machinereadable` | vrdeauthtype="null", **VRDEUserName=""**, ClientIP 192.168.56.1, VRDEEncryption="RDP5 (X.509)" ; TCP 3390 Established | 43_vrde_connexion_active_sans_utilisateur.png |
| 44 | Désactivation après usage | `controlvm Ubuntu vrde off` | VRDE disabled, plus d'écoute sur 3390 | 44_vrde_desactive_apres_usage.png |

Problèmes / remarques Partie 4 :
- Conflit de port 3389 (TermService Windows) → VRDE sur 3390 (port configuré **avant** `vrde on`).
- Licence de l'Extension Pack : acceptation interactive impossible en script → `--accept-license=` avec le SHA-256 du fichier `ExtPack-license.txt` extrait de l'archive (eb31505e…f9ae).
- Écran noir au début dans mstsc (1 180 octets envoyés) : VRDE n'envoie l'image qu'au premier changement de l'écran invité (contrôleur VMSVGA) → rafraîchissement provoqué, puis 350 Ko envoyés.
- Saisie via VRDE : clavier hôte US / invité AZERTY → premiers caractères perdus et `a`→`q` (« clear » devenu « leqr ») ; commandes `id`, `ls` correctes.
- **Faille : authentification Null** — toute personne atteignant le port obtient la console de la VM sans identifiant (ici une session ouverte d'un membre de `sudo`). Atténuation appliquée : écoute limitée à l'adresse host-only 192.168.56.1, VRDE désactivé après usage. Correctif recommandé : `VBoxManage modifyvm Ubuntu --vrde-auth-type=external` (VM arrêtée) + certificat signé.
- Pare-feu : l'alerte Windows « autoriser VirtualBox Virtual Machine » est apparue à 01:42:45 (règles Block créées), puis les règles ont été passées en **Allow, profil Public** à 01:42:53 par le compte mathl (bouton Allow). Capture de l'alerte perdue (fenêtre fermée avant la capture). Recommandation : repasser ces règles en Block ou les limiter à l'interface host-only.

## Rapport final
- Contenu : `scripts\rapport_contenu.md` (texte) ; images préparées dans `captures\rapport\` (`scripts\preparer_images.ps1` : consoles recadrées, dialogues recadrés).
- Génération : `scripts\generer_rapport.ps1` (Word 16 via COM) → **C:\TP_RDP\TP_RDP_Rapport.docx** : 33 pages, 45 figures, sommaire automatique, en-tête et numéros de page.
- Vérification visuelle des pages dans Word (aperçus 2 pages) : sommaire sur 1 page, images à la largeur du texte.
- Correction : la ligne « i7-1185G7, 16 Go » du tableau d'environnement a été vérifiée par `Win32_Processor` / `Win32_ComputerSystem` (Lenovo 20XXS24W18, 15,7 Go utilisables) avant publication.

## État laissé sur le PC
- RDP Windows toujours **activé** (règles de pare-feu profil Any) ; xrdp toujours actif dans la VM ; VRDE **désactivé** (vrdeport 3390 conservé dans la config).
- Règles de pare-feu « VirtualBox Virtual Machine » (TCP/UDP, Allow, Public) créées pendant la partie 4 : non modifiées.
- Extension Pack 7.2.22 installé ; fichiers téléchargés dans `downloads\`.

## Remise en état (26/11/2026, à la demande de l'étudiant)
- `Set-ItemProperty '…\Terminal Server' fDenyTSConnections 1` → RDP Windows désactivé, plus d'écoute sur 3389.
- `Disable-NetFirewallRule -Group '@FirewallAPI.dll,-28752'` → règles Remote Desktop (TCP/UDP/Shadow) désactivées.
- Suppression des 2 règles « VirtualBox Virtual Machine » (TCP/UDP Query User, Allow, Public).
- `net user rdpuser /passwordreq:yes` → PasswordRequired = True.
- VM (par l'étudiant) : `sudo systemctl disable --now xrdp xrdp-sesman` → inactive ; port 3389 de la VM injoignable depuis l'hôte.
- VRDE déjà désactivé.
- `Disable-LocalUser rdpuser` → rdpuser désactivé (Enabled = False), conservé pour la correction du TP.
- VM (par l'étudiant) : `sudo usermod -L -e 1 tpxrdp` → tpxrdp verrouillé et expiré, conservé.
