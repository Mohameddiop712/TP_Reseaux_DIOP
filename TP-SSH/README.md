# TP SSH – Mise en place du protocole SSH

**Rapport final :** [rapport/TP_SSH_Rapport_DIOP.pdf](rapport/TP_SSH_Rapport_DIOP.pdf)

## Objectif
Sécuriser l'accès à une machine distante avec SSH :
- installation et vérification d'**OpenSSH Server** (service, port 22) ;
- connexion depuis un client **Windows** (vérification de l'empreinte du serveur) ;
- **clés SSH** : méthode de l'énoncé (clé du serveur copiée vers le client) comparée à la méthode correcte (`ssh-keygen` sur le client + `ssh-copy-id`) ;
- **tunnels SSH** `-L` vers Apache (port 1024 → 80) et MariaDB (port 3307 → 3306), avec preuves côté client et côté serveur.

## Environnement
- Serveur : VM VirtualBox Ubuntu 26.10, OpenSSH 10.5p1, Host-Only 192.168.56.101, Apache 2.4.68, MariaDB 11.8.9
- Client Windows : Windows 11 Pro, OpenSSH_for_Windows 9.5p2, Edge
- Client Linux : Ubuntu 24.04.5 sous WSL 2, OpenSSH 9.6p1, mariadb-client

## Structure du dossier
```
TP-SSH/
├── README.md
├── journal.md       # journal de bord : commandes, résultats, problèmes et solutions
├── captures/        # 15 captures (01 à 15)
└── rapport/
    └── TP_SSH_Rapport_DIOP.pdf
```

> Aucun mot de passe ni aucune clé privée ne figure dans ce dossier (seules des clés publiques et des empreintes apparaissent).
