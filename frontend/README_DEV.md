# Lancer le conteneur DEV (au début de chaque session)
bash

cd /workspaces/Docker_347/frontend
docker compose -f compose.dev.yaml up -d --build

Le -d (detached) lance en arrière-plan et rend immédiatement le prompt, sans rester bloqué sur les logs. Le --build reconstruit l'image (utile si package.json a changé ; sinon vous pouvez l'omettre pour aller plus vite).

Vérifier qu'il tourne :
bash

docker compose -f compose.dev.yaml ps

Voir les logs sans rester attaché :
bash

docker compose -f compose.dev.yaml logs -f app-dev

(Ctrl+C ici n'arrête pas le conteneur, ça quitte seulement l'affichage des logs.)
Entrer dans le conteneur (shell)
bash

docker compose -f compose.dev.yaml exec app-dev sh

Vous êtes alors dans le conteneur, dans /app. Vous pouvez faire ls, node -v, cat package.json, etc. Tapez exit pour sortir (le conteneur continue de tourner).

sh et pas bash : l'image node:22-alpine n'a pas bash par défaut, seulement sh.
Arrêter / relancer
bash

# Arrêter sans supprimer
docker compose -f compose.dev.yaml stop

# Redémarrer
docker compose -f compose.dev.yaml start

# Arrêter et supprimer le conteneur
docker compose -f compose.dev.yaml down

Workflow typique d'une session
bash

cd /workspaces/Docker_347/frontend
docker compose -f compose.dev.yaml up -d        # démarre en fond
docker compose -f compose.dev.yaml logs -f app-dev   # regarde les logs (Ctrl+C pour quitter l'affichage)
# … vous codez dans VS Code, le bind mount fait le reste …
docker compose -f compose.dev.yaml down         # à la fin