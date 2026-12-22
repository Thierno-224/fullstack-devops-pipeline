<p align="center">
  <img src="./front/src/favicon.png" width="192" alt="MicroCRM" />
</p>

# MicroCRM — Fullstack DevOps Pipeline

[![Fullstack CI/CD](https://github.com/Thierno-224/fullstack-devops-pipeline/actions/workflows/ci.yml/badge.svg?branch=main)](https://github.com/Thierno-224/fullstack-devops-pipeline/actions/workflows/ci.yml)

Projet P7 OpenClassrooms — Scénario Orion, option B.

MicroCRM est une application de gestion de la relation client (CRM) permettant de consulter, créer et modifier des personnes associées à des organisations.

L'objectif du projet est d'automatiser la construction, les tests, la livraison et le monitoring de l'application fournie dans le cadre de la formation.

**Contributions principales :** CI/CD pour le monorepo, collecte des rapports de tests, analyse SonarQube Cloud, conteneurisation multi-stage, publication GHCR multi-architecture, centralisation des logs avec ELK et mise à jour des dépendances Spring Boot.

[Voir une exécution réussie du pipeline](https://github.com/Thierno-224/fullstack-devops-pipeline/actions/runs/50482294135) · [Historique des workflows](https://github.com/Thierno-224/fullstack-devops-pipeline/actions).

## 1. Choix techniques

| Technologie | Justification |
| --- | --- |
| Angular 22 / Node.js 24 | Développement et construction du frontend |
| Java 21 / Spring Boot 3.5.16 | Développement du backend avec une version Java LTS |
| Gradle Wrapper 8.7 | Gestion des dépendances et construction reproductible |
| HSQLDB | Base de données embarquée, sans serveur supplémentaire |
| GitHub Actions | Automatisation du pipeline CI/CD |
| SonarQube Cloud | Analyse de la qualité et de la sécurité du code |
| Docker / Docker Compose | Isolation et orchestration des services |
| Caddy | Serveur web léger pour le frontend |
| GHCR | Distribution des images Docker AMD64 et ARM64 |
| ELK 8.19.26 | Centralisation et visualisation des logs |

Le monorepo facilite la gestion du frontend et du backend dans un pipeline unique.

Le Dockerfile multi-stage sépare la compilation de l'exécution afin de réduire la taille des images finales et leur surface d'attaque.

## 2. Prérequis

- Git
- Docker Engine ou Docker Desktop
- Docker Compose v2

Pour une exécution sans Docker :

- JDK 21
- Node.js 24.23.0 et npm
- Chrome ou Chromium pour les tests frontend

## 3. Installation et démarrage

Cloner le dépôt :

```bash
git clone https://github.com/Thierno-224/fullstack-devops-pipeline.git
cd fullstack-devops-pipeline
```

Construire et démarrer l'application :

```bash
docker compose up -d --build
```

| Service | Adresse |
| --- | --- |
| Frontend | http://localhost:4200 |
| Backend | http://localhost:8080 |

Arrêter l'application :

```bash
docker compose down
```

## 4. Exécution sans Docker

### Backend

```bash
cd back
./gradlew bootRun
```

### Frontend

Dans un second terminal, depuis la racine du projet :

```bash
cd front
npm ci
npm start
```

## 5. Tests automatisés

### Frontend — Jasmine, Karma et LCOV

```bash
cd front
npm ci
npm test -- --watch=false --browsers=ChromeHeadless --code-coverage
```

Rapports : `front/coverage/microcrm/`

### Backend — JUnit et JaCoCo

```bash
cd back
./gradlew build
```

Rapports : `back/build/reports/`

## 6. Pipeline CI/CD

Le workflow `.github/workflows/ci.yml` est déclenché lors
des push sur `main` et des Pull Requests ciblant `main`.

```mermaid
flowchart TD
    A[Push / Pull Request] --> B[Frontend : build et tests]
    A --> C[Backend : build et tests]
    B --> D[SonarQube Cloud]
    C --> D
    D --> E{Push sur main ?}
    E -->|Oui| F[Construction des images Docker]
    F --> G[Publication GHCR]
    E -->|Non| H[Fin]
```

La publication sur GHCR dépend de la réussite du job SonarQube. Le blocage selon le résultat du Quality Gate doit être vérifié séparément ; le workflow lance actuellement l'analyse.

Les rapports de tests et de couverture sont disponibles
dans les artifacts GitHub Actions pendant sept jours.

Les secrets `SONAR_TOKEN` et `GITHUB_TOKEN` permettent
l'authentification auprès de SonarQube Cloud et de GHCR.

## 7. Déploiement

Les images Docker sont automatiquement publiées sur GHCR :

- `ghcr.io/thierno-224/microcrm-frontend:latest`
- `ghcr.io/thierno-224/microcrm-backend:latest`

Après avoir arrêté toute instance utilisant les mêmes ports,
déployer les images sans reconstruire le code source :

```bash
docker compose -f compose.release.yml up -d --pull always
```

Arrêter le déploiement :

```bash
docker compose -f compose.release.yml down
```

## 8. Monitoring avec ELK

La stack ELK centralise les logs JSON de Spring Boot et Caddy.

```mermaid
flowchart LR
    A[Spring Boot] --> C[Logstash]
    B[Caddy] --> C
    C --> D[Elasticsearch]
    D --> E[Kibana]
```

Démarrer l'application avec le Compose de développement,
puis démarrer le monitoring :

```bash
docker compose up -d --build
docker compose -f docker-compose-elk.yml up -d
```

| Service | Adresse |
| --- | --- |
| Elasticsearch | http://localhost:9200 |
| Kibana | http://localhost:5601 |

Créer les Data Views `microcrm-backend` et
`microcrm-frontend` dans Kibana avec le champ `@timestamp`.

Le monitoring permet de suivre les erreurs, le volume des
logs, les statuts HTTP et les temps de réponse de Caddy.

Prévoir jusqu'à 4 Gio de mémoire pour ELK, en complément
des ressources nécessaires à MicroCRM.

Arrêter le monitoring :

```bash
docker compose -f docker-compose-elk.yml down
```

Les volumes Docker assurent la persistance des données.

**Note :** la sécurité Elasticsearch est désactivée pour
cet environnement pédagogique local. Cette configuration
n'est pas destinée à la production.

## Auteur

Thierno Mawiatou Bah — OpenClassrooms
