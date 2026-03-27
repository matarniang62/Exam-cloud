# SOC Lab Conteneurisé

Ce projet déploie un laboratoire SOC (Security Operations Center) conteneurisé utilisant Docker Compose. Il inclut les composants suivants :

- **Wazuh** : SIEM (Security Information and Event Management) pour la détection d'incidents et la surveillance de l'intégrité des fichiers.
- **Suricata** : IDS/IPS (Intrusion Detection/Prevention System) pour l'analyse du trafic réseau et la détection de menaces.
- **Grafana** : Plateforme d'analyse et de visualisation de données.
- **TheHive** : Plateforme de gestion des incidents de sécurité (SIRP - Security Incident Response Platform).
- **Cassandra** : Base de données NoSQL utilisée par TheHive.
- **DVWA** : (Damn Vulnerable Web Application) Application web volontairement vulnérable pour simuler des attaques.

## Prérequis

- Docker et Docker Compose installés.
- Au moins 16 Go de RAM (4 Go ont été alloués pour ce déploiement, mais des ajustements de mémoire ont été faits pour optimiser la performance).
- `vm.max_map_count` configuré à 262144 (paramètre kernel pour Elasticsearch/Wazuh).

## Structure du projet

```
soc-lab/
├── docker-compose.yml
├── .env.example
├── .env
├── .gitignore
├── README.md
├── wazuh/
│   └── config/
│       └── active-response.xml
├── suricata/
│   ├── rules/
│   │   └── custom.rules
│   └── logs/
│       └── .gitkeep
├── grafana/
│   └── dashboards/
│       └── dashboards.yml
├── thehive/
│   └── config/
│       └── application.conf
└── rapport/
    └── captures/
```

## Déploiement

1.  **Cloner le dépôt (si ce n'est pas déjà fait) et naviguer dans le dossier du projet :**

    ```bash
    git clone <URL_DU_DEPOT>
    cd soc-lab
    ```

2.  **Copier le fichier d'environnement et le modifier :**

    ```bash
    cp .env.example .env
    nano .env
    ```

    Modifiez les mots de passe et l'interface réseau pour Suricata (`SURICATA_INTERFACE`).

3.  **Appliquer le paramètre kernel (si ce n'est pas déjà fait) :**

    ```bash
    sudo sysctl -w vm.max_map_count=262144
    echo "vm.max_map_count=262144" | sudo tee -a /etc/sysctl.conf
    ```

4.  **Lancer la stack Docker Compose :**

    ```bash
    docker compose up -d
    ```

5.  **Vérifier le statut des services :**

    ```bash
    docker compose ps
    docker compose logs -f
    ```

## Accès aux interfaces

- **Wazuh Dashboard** : `https://localhost` (port 443)
- **Grafana** : `http://localhost:3000`
- **TheHive** : `http://localhost:9000`
- **DVWA** : `http://localhost:80`

## Fichiers de configuration

- `wazuh/config/active-response.xml` : Configuration de la réponse active de Wazuh.
- `suricata/rules/custom.rules` : Règles Suricata personnalisées.
- `grafana/dashboards/dashboards.yml` : Provisioning des dashboards Grafana.
- `thehive/config/application.conf` : Configuration de TheHive (connexion Cassandra).

## Optimisation pour faible RAM (4GB)

Des ajustements ont été faits dans le `docker-compose.yml` pour réduire la consommation de mémoire de Wazuh Indexer (Elasticsearch) et Cassandra. Si des problèmes de performance ou de démarrage surviennent, il est fortement recommandé d'augmenter la RAM du VPS.
