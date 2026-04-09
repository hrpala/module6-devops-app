#!/bin/bash

set -e

LOG_FILE="deploy.log"
COMPOSE_FILE="docker-compose.yml"
APP_URL="http://localhost:3000"
INSPECT_OUTPUT="nginx-logs.txt"

exec > >(tee -a "$LOG_FILE") 2>&1

echo "=== STARTING DEPLOYMENT ==="
date

echo "=== CHECKING PREREQUISITES ==="
command -v docker >/dev/null || { echo "Docker not installed"; exit 1; }
docker compose version >/dev/null || { echo "Docker Compose missing"; exit 1; }
command -v curl >/dev/null || sudo apt install -y curl
command -v jq >/dev/null || sudo apt install -y jq

echo "=== CHECKING COMPOSE FILE ==="
[ -f "$COMPOSE_FILE" ] || { echo "docker-compose.yml missing"; exit 1; }

echo "=== CLEANING OLD CONTAINERS ==="
docker compose down -v || true

echo "=== BUILDING AND STARTING ==="
docker compose up --build -d

echo "=== WAITING FOR STARTUP ==="
sleep 10

echo "=== DOCKER IMAGES ==="
docker images

echo "=== RUNNING CONTAINERS ==="
docker ps

echo "=== HEALTH CHECK ==="
curl -I "$APP_URL" || true

echo "=== FINDING NGINX CONTAINER ==="
NGINX_CONTAINER=$(docker ps | grep studentportfolio | awk '{print $1}' | head -n 1)

echo "NGINX CONTAINER: $NGINX_CONTAINER"

echo "=== INSPECTING NGINX ==="
docker inspect "$NGINX_CONTAINER" > "$INSPECT_OUTPUT"

echo "=== EXTRACTING DATA ==="
echo "RepoTags:"
jq '.[0].RepoTags' "$INSPECT_OUTPUT"

echo "Created:"
jq '.[0].Created' "$INSPECT_OUTPUT"

echo "OS:"
jq '.[0].Os' "$INSPECT_OUTPUT"

echo "Config:"
jq '.[0].Config' "$INSPECT_OUTPUT"

echo "ExposedPorts:"
jq '.[0].Config.ExposedPorts' "$INSPECT_OUTPUT"

echo "=== DONE ==="
date