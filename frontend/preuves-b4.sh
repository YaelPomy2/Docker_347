#!/bin/sh
cd "$(dirname "$0")" || exit 1
OUT=docs/preuves-b4
mkdir -p "$OUT"

docker compose -f compose.dev.yaml up -d --build || exit 1
docker compose -f compose.prod.yaml up -d --build || exit 1

i=0
until curl -s -o /dev/null localhost:3000; do
  i=$((i+1))
  [ "$i" -gt 60 ] && break
  sleep 3
done
i=0
until curl -s -o /dev/null localhost:8080; do
  i=$((i+1))
  [ "$i" -gt 30 ] && break
  sleep 2
done
sleep 10

curl -s -o /dev/null localhost:3000
curl -s -o /dev/null -u admin:notes347 localhost:8080

{
  echo "DEV  sans identifiants : HTTP $(curl -s -o /dev/null -w '%{http_code}' localhost:3000)"
  echo "PROD sans identifiants : HTTP $(curl -s -o /dev/null -w '%{http_code}' localhost:8080)"
  echo "PROD avec identifiants : HTTP $(curl -s -o /dev/null -w '%{http_code}' -u admin:notes347 localhost:8080)"
} | tee "$OUT/authentification.txt"

docker compose -f compose.dev.yaml logs --no-color app-dev > "$OUT/logs-dev.txt"
docker compose -f compose.prod.yaml logs --no-color app-prod proxy > "$OUT/logs-prod.txt"

{
  echo "DEV  : lignes contenant DEBUG=true : $(grep -c 'DEBUG=true' "$OUT/logs-dev.txt")"
  echo "DEV  : lignes de compilation       : $(grep -ci 'compil' "$OUT/logs-dev.txt")"
  echo "PROD : lignes DEBUG=true           : $(grep -c 'DEBUG=true' "$OUT/logs-prod.txt")"
  echo "PROD : lignes de requetes (GET)    : $(grep -c 'GET' "$OUT/logs-prod.txt")"
} | tee "$OUT/logs-resume.txt"

echo
echo "Preuves enregistrees dans frontend/$OUT"
echo "DEV  : http://localhost:3000"
echo "PROD : http://localhost:8080 (admin / notes347)"
