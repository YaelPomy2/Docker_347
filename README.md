# Notes App - Docker 347 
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
- Serve pour servir le build React
- Nginx (image officielle) comme proxy d'authentification en PROD

**Architecture Docker** :
- app-dev : conteneur de développement, construit depuis Dockerfile.dev sur le port **3000**, monte le code source via bind mount.
- app-prod : conteneur de production/test, construit depuis Dockerfile.prod, code fixe copié dans l'image (aucun bind mount), servi par "serve" sur le port interne 3001.
- proxy : nginx officiel, expose le port **8080** et demande un mot de passe avant de transmettre à app-prod.

- Volumes : en DEV uniquement, "./src" est monté dans le conteneur pour permettre la modification du code sans rebuild. En PROD, seule la configuration nginx est montée, en lecture seule.
- Pas de DB : L'app stocke tout dans le localstorage


## 4. Installation et exécution

### Environnement DEV

**Sous Windows** : double-cliquer sur "frontend/run-dev.bat" (Docker Desktop doit être lancé).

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

Le premier lancement prend quelques minutes (téléchargement de l'image Node et "npm install"), les suivants quelques secondes grâce au cache.

L'app se trouve sur **http://localhost:3000** une fois que les logs affichent "Compiled".

Pour arrêter : "Ctrl + C" dans le terminal.

### Environnement PROD

```bash
cd frontend
docker compose -f compose.prod.yaml up -d --build
```

- URL : **http://localhost:8080**
- Identifiant nginx : "admin"
- Mot de passe nginx : "notes347"
- Arrêt : "docker compose -f compose.prod.yaml down"

**Conteneurs PROD**

En production, "app-prod" utilise l'image "kme1800/noteapp:prod", construite depuis "Dockerfile.prod". Elle contient le build React, servi par "serve" sur le port interne 3001.

Le service "proxy" utilise l'image officielle "nginx:1.27-alpine" et demande un mot de passe avant de transmettre les requetes à "app-prod". Le proxy est accessible sur le port 8080.

La config nginx ("nginx/default.conf", "nginx/htpasswd") est montée en lecture seule.

**Configuration PROD** ("compose.prod.yaml")

- "DEBUG=false"
- "VERBOSE=false" : "serve" est lancé avec "-L", donc aucun log de requête
- nginx : "access_log off"
- authentification HTTP basic obligatoire


## 5. Différences entre les deux environnements

En DEV, l'application est accessible sur le port 3000. Le code du dossier "./src" est dans le conteneur et active le hot reload. On lance avec "npm start", affiche le titre **M3 Notes DEV** et produit des logs de compilation. Les variables "DEBUG=true", "VERBOSE=true" et "REACT_APP_DEBUG=true" sont activées. Aucune authentification n'est demandée.

En PROD, l'application est accessible sur le port 8080 derrière nginx. Le code est dans l'image et ne change pas sans reconstruire celle-ci. Le build optimisé est servi par "serve", le titre affiché est **M3 Notes**, et les logs de requête sont désactivés. Les variables "DEBUG=false" et "VERBOSE=false" sont utilisées. L'accès est protégé par le mot de passe "admin" / "notes347".

Autres variables du "compose.dev.yaml" : "WATCHPACK_POLLING=true" et "WDS_SOCKET_PORT=0" servent à faire fonctionner le hot reload sous Windows et dans Codespaces.

### Vérifications

**Hot reload**

1. Lancer l'environnement DEV et ouvrir http://localhost:3000
2. Modifier un texte dans "frontend/src/components/Home.tsx", par exemple le titre, puis sauvegarder
3. Les logs affiche "Compiling..." et la page se met à jour toute seule, sans relancer le conteneur

**Mode debug activé**

1. Au démarrage, les logs du conteneur affichent :
```bash
DEBUG=true VERBOSE=true
App DEV sur http://localhost:3000 (attendre Compiled)
```
2. Dans l'app, le titre affiche **M3 Notes DEV** au lieu de M3 Notes
3. Pour revoir les logs à tout moment :
```bash
cd frontend
docker compose -f compose.dev.yaml logs app-dev
```

### Comparer DEV et PROD dans le navigateur

Dans Docker Desktop, ouvre l'onglet Containers et vérifie que les conteneurs DEV et PROD sont démarrés. S'ils sont arrêtés, sélectionne-les et clique sur Start.

Ouvre ensuite ces deux adresses dans des onglets séparés :
- DEV : http://localhost:3000
- PROD : http://localhost:8080

En DEV, l'application s'affiche directement, sans authentification, avec le titre **M3 Notes DEV**. En PROD, le navigateur demande un identifiant et un mot de passe : saisis "admin" et "notes347". Le titre affiché est **M3 Notes**.

Pour vérifier le rechargement à chaud, ouvre "frontend/src/components/Home.tsx" dans l'éditeur de code, modifie un texte visible puis enregistre. Le navigateur DEV reflète la modification automatiquement. En PROD, le texte ne change pas : son image doit être reconstruite pour intégrer le changement. Rétablis ensuite le texte d'origine.

Le script "frontend/preuves-b4.sh" lance les deux environnements et enregistre les résultats dans "frontend/docs/preuves-b4/".


## 6. Images Docker Hub

### Environnement :
DEV :
"kme1800/noteapp:dev"
https://hub.docker.com/repository/docker/kme1800/noteapp/tags/dev/

PROD :
"kme1800/noteapp:prod"
https://hub.docker.com/repository/docker/kme1800/noteapp/tags/prod/

Les deux images DEV et PROD ont été publiées sur Docker Hub sous le compte "kme1800". Le proxy PROD utilise l'image officielle "nginx:1.27-alpine" et n'est pas publié dans ce dépôt.

Pour reconstruire et republier les images depuis la racine du dépôt :

```bash
cd frontend
docker compose -f compose.dev.yaml build
docker compose -f compose.dev.yaml push
docker compose -f compose.prod.yaml build
docker compose -f compose.prod.yaml push
```

Pour télécharger les images publiées :

```bash
docker pull kme1800/noteapp:dev
docker pull kme1800/noteapp:prod
```


## 7. Preuves de démo

- Statuts HTTP et logs DEV/PROD : "frontend/docs/preuves-b4/"
- Captures d'écran : "frontend/docs/captures/"

## 8. Sources communes
### Repo github de l'app de base :
https://github.com/AndraxDev/notes-app


### Image ningx : 
https://hub.docker.com/layers/library/nginx/latest/images/sha256-f26fbadb0acab4a21ecb4e337a326907e61fbec36c9a9b52e725669d99ed1261

### Autres :
- https://www.datacamp.com/fr/tutorial/docker-compose-guide
- https://docs.docker.com/reference/cli/docker/image/build/
- https://stackoverflow.com/questions/66648993 how-does-docker-compose-yml-and-dockerfile-work-together
- https://www.baeldung.com/ops/docker-compose
- https://docs.docker.com/compose/gettingstarted/
- https://www.datacamp.com/tutorial/how-to-expose-a-docker-port
