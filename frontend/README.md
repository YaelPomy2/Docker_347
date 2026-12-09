# Notes App — Docker 347 
## Niels, Isaïe et Yael

## 1. Fonctionnalités de l'application

Application de prise de notes (React) permettant de créer, modifier, supprimer et rechercher des notes. Les notes sont stockées dans le `localStorage` du navigateur, nous ne dépendont pas d'une base de données.

## 2. Prérequis

- Docker Desktop (ou Docker + Docker Compose dans un Codespace comme nous l'avons fait)
- Git

## 3. Architecture générale
**Technologies** : React (frontend uniquement), Node.js pour le build, `serve` pour servir les fichiers statiques en production.
**Conteneurs** :
    - `app-dev` : conteneur de développement, construit depuis `Dockerfile.dev`, expose le port **3000**, monte le code source via bind mount.
    - `app-prod` : conteneur de production/test, construit depuis `Dockerfile.prod`, expose le port **3001**, code fixe copié dans l'image, servi par `serve`.
**Volumes** : en DEV uniquement, `./src` et `./public` sont montés dans le conteneur pour permettre la modification du code sans rebuild.
**Pas de base de données** : l'app n'en utilise pas.

## 4. Installation et exécution

### Environnement DEV

```bash
cd frontend
docker compose -f compose.dev.yaml up --build