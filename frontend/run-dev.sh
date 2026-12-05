#!/bin/sh
#Lance l'environnement de DEV 
cd "$(dirname "$0")"
docker compose -f compose.dev.yaml up --build
