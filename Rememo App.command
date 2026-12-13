#!/bin/bash
# Double-click: starts the cloud server + website (Docker), then the Pendant app.
cd "$(dirname "$0")"
REPO="$(pwd)"

if ! docker info >/dev/null 2>&1; then
    echo "Starting Docker Desktop..."
    open -a Docker
    for i in $(seq 1 60); do
        docker info >/dev/null 2>&1 && break
        sleep 3
    done
fi
if ! docker info >/dev/null 2>&1; then
    echo "Docker did not start. Please open Docker Desktop once and try again."
    read -n 1 -s -r -p "Press any key to close..."
    exit 1
fi

cd server
[ -f .env ] || cp .env.example .env
docker compose up -d --build || {
    echo "Could not start the server - see the message above."
    read -n 1 -s -r -p "Press any key to close..."
    exit 1
}
echo "Waiting for the server..."
for i in $(seq 1 60); do
    curl -fs http://localhost:8000/health >/dev/null 2>&1 && break
    sleep 2
done
open "http://localhost:3000"
cd "$REPO"

echo "Starting the Pendant app (keep this window open for automatic sync)..."
source ./_bootstrap.sh
# caffeinate keeps the Mac awake while the app runs, so automatic sync keeps working
caffeinate -i python3 -m pendant.cli gui || {
    echo ""
    echo "The Pendant app failed to start - see the message above."
    read -n 1 -s -r -p "Press any key to close..."
    exit 1
}
