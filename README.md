# Notes App — Docker 347 
## Niels, Isaïe et Yael

## 1. Fonctionnalités de l'application

Application de prise de notes (React) permettant de créer, modifier, supprimer et rechercher des notes. Les notes sont stockées dans le localStorage du navigateur, nous ne dépendont pas d'une base de données.


## 2. Prérequis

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

**Sous Windows** : double-cliquer sur `frontend/run-dev.bat` (Docker Desktop doit être lancé).

**Sous Linux / Codespaces** :

```bash
cd frontend
./run-dev.sh
```

**Ou à la main** :

```bash
cd frontend
docker compose -f compose.dev.yaml up --build
```

Le premier lancement prend quelques minutes (téléchargement de l'image Node et `npm install`), les suivants quelques secondes grâce au cache.

L'app se trouve sur **http://localhost:3000** une fois que les logs affichent `Compiled`.

Pour arrêter : `Ctrl + C` dans le terminal.

### Environnement PROD
```bash
cd frontend
docker compose -f compose.prod.yaml up --build 
```
L'app se trouve sur le port 3001

## 5. Différences entre les deux environnements
**DEV**: 

| Caractéristique | Configuration DEV |
|---|---|
| Chargement du code | Le dossier `src` est monté dans le conteneur (bind mount) : le code est modifiable depuis le PC, sans rebuild |
| Variables d'environnement | `DEBUG=true`, `VERBOSE=true`, `REACT_APP_DEBUG=true` |

Autres variables du `compose.dev.yaml` : `WATCHPACK_POLLING=true` et `WDS_SOCKET_PORT=0` servent à faire fonctionner le hot reload sous Windows et dans Codespaces.

**Comment vérifier :**

**1. Code modifiable en direct (hot reload)**

1. Lancer l'environnement DEV et ouvrir http://localhost:3000
2. Modifier un texte dans `frontend/src/components/Home.tsx`, par exemple le titre, puis sauvegarder
3. Les logs affichent `Compiling...` et la page se met à jour toute seule, sans relancer le conteneur

**2. Mode debug activé**

1. Au démarrage, les logs du conteneur affichent :
   ```
   DEBUG=true VERBOSE=true
   App DEV sur http://localhost:3000 (attendre Compiled)
   ```
2. Dans l'app, le titre affiche **M3 Notes DEV** au lieu de M3 Notes
3. Pour revoir les logs à tout moment :
   ```bash
   cd frontend
   docker compose -f compose.dev.yaml logs app-dev
   ```