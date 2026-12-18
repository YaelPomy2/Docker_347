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
docker compose -f compose.prod.yaml up -d --build
```

- URL : **http://localhost:8080**
- Identifiants : `admin` / `notes347`
- Arrêt : `docker compose -f compose.prod.yaml down`

**Conteneurs PROD**

| Service | Image | Rôle | Port |
|---|---|---|---|
| `app-prod` | `tmax420/noteapp:prod`, construite depuis `Dockerfile.prod` | build React servi par `serve`, code copié dans l'image, aucun bind mount | 3001 (interne) |
| `proxy` | `nginx:1.27-alpine` (image officielle, non republiée) | demande un mot de passe puis transmet à `app-prod` | 8080 |

La config nginx (`nginx/default.conf`, `nginx/htpasswd`) est montée en lecture seule.

**Configuration PROD** (`compose.prod.yaml`)

- `DEBUG=false`
- `VERBOSE=false` : `serve` est lancé avec `-L`, donc aucun log de requête
- nginx : `access_log off`
- authentification HTTP basic obligatoire


## 5. Différences entre les deux environnements

| | DEV | PROD |
|---|---|---|
| Port | 3000 | 8080 |
| Chargement du code | bind mount `./src`, rechargement à chaud | code copié dans l'image, fixe |
| Serveur | `npm start` (serveur de développement) | build optimisé servi par `serve` + nginx |
| Variables | `DEBUG=true`, `VERBOSE=true`, `REACT_APP_DEBUG=true` | `DEBUG=false`, `VERBOSE=false` |
| Titre de l'app | **M3 Notes DEV** | **M3 Notes** |
| Logs | logs de compilation et `DEBUG=true` au démarrage | aucun log de requête |
| Authentification | aucune | mot de passe (`admin` / `notes347`) |

Autres variables du `compose.dev.yaml` : `WATCHPACK_POLLING=true` et `WDS_SOCKET_PORT=0` servent à faire fonctionner le hot reload sous Windows et dans Codespaces.

### Comment vérifier le DEV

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

### Comment comparer DEV et PROD

```bash
cd frontend
docker compose -f compose.dev.yaml up -d --build
docker compose -f compose.prod.yaml up -d --build
```

1. Authentification : `curl -i localhost:3000` répond 200, `curl -i localhost:8080` répond 401, `curl -i -u admin:notes347 localhost:8080` répond 200.
2. Titre : le DEV affiche **M3 Notes DEV**, la PROD affiche **M3 Notes**.
3. Logs : ouvrir les deux URL dans le navigateur, puis comparer `docker compose -f compose.dev.yaml logs app-dev` et `docker compose -f compose.prod.yaml logs app-prod` (PROD : aucune ligne de requête).
4. Code : modifier un texte dans `src/components/Home.tsx`. Le DEV se met à jour, la PROD reste inchangée tant qu'elle n'est pas reconstruite.
5. Effet de `VERBOSE` : mettre `VERBOSE=true` dans `compose.prod.yaml`, relancer, et les requêtes apparaissent dans `logs app-prod`.

Le script `frontend/preuves-b4.sh` lance les deux environnements et enregistre les résultats dans `frontend/docs/preuves-b4/`.


## 6. Images Docker Hub

| Environnement | Image | Lien |
|---|---|---|
| DEV | `tmax420/noteapp:dev` | https://hub.docker.com/r/tmax420/noteapp/tags |
| PROD | `tmax420/noteapp:prod` | https://hub.docker.com/r/tmax420/noteapp/tags |

```bash
docker pull tmax420/noteapp:dev
docker pull tmax420/noteapp:prod
```

Les images sont construites en `linux/amd64`. Seules nos images sont publiées, `nginx` est référencée directement depuis l'image officielle.


## 7. Preuves de démo

- Statuts HTTP et logs DEV/PROD : `frontend/docs/preuves-b4/`
- Captures d'écran : `frontend/docs/captures/`
