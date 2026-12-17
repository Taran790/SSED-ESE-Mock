#!/usr/bin/env bash
set -euo pipefail
REGISTRY_HOST="${1:?Usage: $0 <REGISTRY_HOST>}"
printf '{"insecure-registries": ["%s:5000"]}\n' "$REGISTRY_HOST" | sudo tee /etc/docker/daemon.json >/dev/null
sudo systemctl restart docker
sudo docker pull "${REGISTRY_HOST}:5000/ssed-frontend:1.0.0"
sudo docker pull "${REGISTRY_HOST}:5000/ssed-backend:1.0.0"
cd /home/ubuntu/taskflow
REGISTRY_HOST="$REGISTRY_HOST" sudo -E docker compose -f docker-compose.vm.yml up -d
sleep 6
sudo docker ps --format "table {{.Names}}\t{{.Image}}\t{{.Status}}\t{{.Ports}}"
