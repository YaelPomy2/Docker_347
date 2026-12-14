# Notes App — Docker 347 
## Niels, Isaïe et Yael

## 1. Fonctionnalités de l'application

Application de prise de notes (React) permettant de créer, modifier, supprimer et rechercher des notes. Les notes sont stockées dans le localStorage du navigateur, nous ne dépendont pas d'une base de données.


## 2. Prérequiss

- Docker Desktop (ou Docker + Docker Compose dans un Codespace comme nous l'avons fait)
- Git


## 3. Architecture générale
**Technologies** : 
- React et TypeScript
- Node.js pour le build
- Docker et Docker Compose
- Serve pour la version PROD/TEST

**Architecture Docker** :
- app-dev : conteneur de développement, construit depuis Dockerfile.dev sur     le port **3000**, monte le code source via bind mount.
- app-prod : conteneur de production/test, construit depuis Dockerfile.prod, expose le port **3001**, code fixe copié dans l'image, servi par "serve".


- Volumes : en DEV uniquement, "./src" et "./public" sont montés dans le conteneur pour permettre la modification du code sans rebuild.
- Pas de DB : L'app stocke tout dans le localstorage


## 4. Installation et exécution

### Environnement DEV

```bash
cd frontend
docker compose -f compose.dev.yaml up --build
```
L'app se trouve sur le port 3000

### Environnement PROD
```bash
cd frontend
docker compose -f compose.prod.yaml up --build 
```
L'app se trouve sur le port 3001

## 5. Différences entre les deux environnements
**DEV**: 
- 
