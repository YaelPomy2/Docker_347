### Environnement PROD

```bash
cd frontend
docker compose -f compose.prod.yaml up -d --build
```

- URL : http://localhost:8080
- Identifiants : `admin` / `notes347`
- Arrêt : `docker compose -f compose.prod.yaml down`

**Conteneurs PROD (pas de base de données)**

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

## 5. Différences DEV vs PROD et comment les vérifier

| | DEV | PROD |
|---|---|---|
| Port | 3000 | 8080 |
| Chargement du code | bind mount `./src`, rechargement à chaud | code copié dans l'image, fixe |
| Serveur | `npm start` (serveur de développement) | build optimisé servi par `serve` + nginx |
| Variables | `DEBUG=true`, `VERBOSE=true` | `DEBUG=false`, `VERBOSE=false` |
| Logs | logs de compilation et `DEBUG=true` au démarrage | aucun log de requête |
| Authentification | aucune | mot de passe (`admin` / `notes347`) |

**Vérification**

```bash
docker compose -f compose.dev.yaml up -d --build
docker compose -f compose.prod.yaml up -d --build
```

1. Authentification : `curl -i localhost:3000` répond 200, `curl -i localhost:8080` répond 401, `curl -i -u admin:notes347 localhost:8080` répond 200.
2. Logs : ouvrir les deux URL dans le navigateur, puis comparer `docker compose -f compose.dev.yaml logs app-dev` et `docker compose -f compose.prod.yaml logs app-prod` (PROD : aucune ligne de requête).
3. Code : modifier un texte dans `src/components/Home.tsx`. Le DEV se met à jour après rafraîchissement, la PROD reste inchangée tant qu'elle n'est pas reconstruite.
4. Effet de `VERBOSE` : mettre `VERBOSE=true` dans `compose.prod.yaml`, relancer, et les requêtes apparaissent dans `logs app-prod`.

## 6. Images Docker Hub

| Environnement | Image | Lien |
|---|---|---|
| DEV | `tmax420/noteapp:dev` | https://hub.docker.com/r/tmax420/noteapp/tags |
| PROD | `tmax420/noteapp:prod` | https://hub.docker.com/r/tmax420/noteapp/tags |

```bash
docker pull tmax420/noteapp:dev
docker pull tmax420/noteapp:prod
```

Seules nos images sont publiées. `nginx` est référencée directement depuis l'image officielle.

**Preuves de démo** : captures et logs dans `docs/captures/` (à ajouter après B4).
