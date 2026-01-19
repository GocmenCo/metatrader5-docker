#!/bin/bash
# Wait for Colima/Docker to be ready
MAX_ATTEMPTS=60
ATTEMPT=0

while ! /opt/homebrew/bin/docker info > /dev/null 2>&1; do
    ATTEMPT=$((ATTEMPT + 1))
    if [ $ATTEMPT -ge $MAX_ATTEMPTS ]; then
        echo "Docker not ready after ${MAX_ATTEMPTS} attempts, giving up"
        exit 1
    fi
    echo "Waiting for Docker... (attempt $ATTEMPT/$MAX_ATTEMPTS)"
    sleep 5
done

echo "Docker is ready, starting MT5 container..."
cd /Users/koraygocmen/Code/src/github.com/gocmenco/silicon-metatrader5/docker
/opt/homebrew/bin/docker compose up -d
