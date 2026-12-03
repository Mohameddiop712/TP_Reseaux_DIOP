# TP RDP – Configuration et utilisation de Remote Desktop Protocol

**Rapport final :** [rapport/TP_RDP_Rapport_DIOP.pdf](rapport/TP_RDP_Rapport_DIOP.pdf)

## Objectif
Activer et sécuriser un serveur RDP, s'y connecter depuis différents clients et analyser la sécurité des connexions :
- serveur RDP Windows (NLA, TLS, pare-feu, groupe Remote Desktop Users) avec un client Linux **Remmina** ;
- client Windows **mstsc** vers un serveur **xrdp** dans une VM Ubuntu (redirection du presse-papiers et des lecteurs, TLS 1.3) ;
- serveur RDP intégré de VirtualBox (**VRDE**) et ses risques (authentification Null).

## Environnement
- Hôte : Windows 11 Pro 26H2 (build 26300)
- VirtualBox 7.2.22 avec une VM Ubuntu 26.10 (réseau Host-Only 192.168.56.0/24)
- Clients : Remmina 1.4.43 (FreeRDP), Connexion Bureau à distance (mstsc)
- Serveurs : Services Bureau à distance de Windows (TermService), xrdp 0.10.6 + XFCE, VirtualBox VRDE

## Structure du dossier
```
TP-RDP/
├── README.md
├── TP_RDP_journal.md      # journal de bord : commandes, résultats, problèmes rencontrés
├── captures/              # captures d'écran brutes (01 à 44)
│   └── rapport/           # captures recadrées utilisées dans le rapport
└── rapport/
    └── TP_RDP_Rapport_DIOP.pdf
```

Les scripts PowerShell mentionnés dans le journal (`scripts\...`) ne sont pas inclus dans ce dépôt.
