# TP VNC / noVNC – Configuration et utilisation de VNC et noVNC

**Rapport final :** [rapport/Rapport_TP_VNC_noVNC_DIOP.pdf](rapport/Rapport_TP_VNC_noVNC_DIOP.pdf)

## Objectif
Mettre en place une prise de contrôle à distance d'un bureau Linux :
- serveur **TigerVNC** avec un bureau XFCE et connexion depuis TigerVNC Viewer ;
- sécurisation par **tunnel SSH** (redirection de port) ;
- accès depuis un navigateur web avec **noVNC** et websockify, lui aussi via un tunnel SSH ;
- démarrage automatique par des services **systemd**.

## Environnement
- Hôte : Windows 11 Pro, client TigerVNC Viewer, OpenSSH, Microsoft Edge
- Serveur : Ubuntu 24.04 LTS sous WSL 2 (systemd activé), hostname `srv-vnc`
- TigerVNC 1.13.1, XFCE 4.18, OpenSSH Server, noVNC + websockify

## Structure du dossier
```
TP-VNC-noVNC/
├── README.md
├── journal.md             # journal de bord : étapes, erreurs et solutions
├── captures/              # captures d'écran (00 à 16, P1)
├── config/                # scripts, fichiers de configuration (xstartup, services systemd) et logs
│   └── demos/             # commandes affichées pour les captures
└── rapport/
    └── Rapport_TP_VNC_noVNC_DIOP.pdf
```
