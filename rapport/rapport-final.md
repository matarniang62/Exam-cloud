# Rapport de Projet : SOC Lab Conteneurisé
**Module : Cloud et Infrastructures Virtuelles**
**Étudiant : Ndiaga Matar Niang**
**Classe : L2 SIMAC**

---

## 1. Introduction
Ce projet s'inscrit dans le cadre du module "Cloud et Infrastructures Virtuelles" et vise à déployer un Centre Opérationnel de Sécurité (SOC) complet et conteneurisé pour l'entreprise fictive **TechCorp SA**. L'objectif principal est de démontrer la capacité à orchestrer une stack de sécurité complexe (SIEM, IDS, SIRP) en utilisant Docker Compose, tout en respectant les principes de segmentation réseau et de persistance des données.

## 2. Architecture du Système
L'architecture repose sur une segmentation stricte en deux réseaux Docker distincts pour assurer une isolation optimale :
- **soc-frontend** : Regroupe les interfaces accessibles (Wazuh Dashboard, Grafana, TheHive, DVWA).
- **soc-backend** : Isole les services de traitement et de stockage (Wazuh Manager, Indexer, Cassandra).

### Schéma d'Architecture
```mermaid
graph TD
    subgraph Internet
        User((Utilisateur))
    end

    subgraph "Réseau soc-frontend"
        WD[Wazuh Dashboard]
        GR[Grafana]
        TH[TheHive]
        DV[DVWA]
    end

    subgraph "Réseau soc-backend"
        WM[Wazuh Manager]
        WI[Wazuh Indexer]
        CS[Cassandra]
    end

    subgraph "Hôte Docker"
        SU[Suricata IDS]
    end

    User -->|HTTPS/443| WD
    User -->|HTTP/3000| GR
    User -->|HTTP/9000| TH
    User -->|HTTP/8080| DV

    WD --- WI
    WM --- WI
    TH --- CS
    TH --- WI
    SU ---|Logs| WM
```

## 3. Déploiement et Configuration
Le déploiement a été réalisé sur un VPS sous Kali Linux. Une attention particulière a été portée à l'optimisation des ressources, le serveur disposant de 4 Go de RAM.

### Paramétrage Kernel
L'utilisation de Wazuh Indexer (basé sur Elasticsearch) nécessite une augmentation du paramètre `vm.max_map_count` pour permettre la création de suffisamment de zones de mémoire virtuelle.
```bash
sudo sysctl -w vm.max_map_count=262144
echo "vm.max_map_count=262144" | sudo tee -a /etc/sysctl.conf
```

### Difficultés rencontrées
La principale difficulté a été la gestion de la mémoire. Pour y remédier, les options Java (`ES_JAVA_OPTS` et `CASSANDRA_HEAP_SIZE`) ont été limitées à 512 Mo dans le fichier `docker-compose.yml`.

## 4. Résultats des Attaques et Détection

### Phase 1 : Reconnaissance (Nmap)
Un scan SYN a été effectué contre l'hôte.
- **Détection** : Wazuh a généré une alerte de niveau 10 (ID 86602).
- **Preuve** : Suricata a logué l'événement comme `ET SCAN Nmap SYN Scan`.

### Phase 2 : Brute Force SSH
Simulation d'une attaque par dictionnaire sur le port 22.
- **Réponse Active** : Wazuh a été configuré pour bannir l'IP source après 5 tentatives infructueuses pendant 600 secondes.
- **Analyse** : Le seuil par défaut est de 8 tentatives, modifié à 5 dans `active-response.xml`.

### Phase 3 : Injection SQL (DVWA)
Attaque `UNION SELECT` sur l'application DVWA.
- **Gestion d'incident** : Un cas a été ouvert dans TheHive suivant le cycle **PICERL**.
- **Containment** : Isolation du conteneur DVWA via `docker network disconnect`.

## 5. Analyse de Sécurité
La stack est robuste pour la détection, mais la faible RAM du VPS constitue un point de défaillance unique (SPOF). Les faux positifs sont limités grâce à l'utilisation des règles `Emerging Threats` de Suricata.

## 6. Recommandations
1. **Gestion des Secrets** : Utiliser **Docker Secrets** ou **HashiCorp Vault** au lieu d'un fichier `.env` en clair pour une production réelle.
2. **Durcissement** : Configurer les conteneurs en `read-only` filesystem et utiliser des utilisateurs non-root.
3. **Supervision** : Intégrer des notifications **Slack** via les webhooks de Wazuh pour une alerte en temps réel.

## 7. Conclusion
Ce projet a permis de valider la mise en place d'une infrastructure SOC agile et performante. Les compétences acquises en orchestration Docker et en réponse sur incident sont directement transposables dans un environnement professionnel.
