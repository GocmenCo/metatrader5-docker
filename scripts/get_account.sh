#!/bin/bash
set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_DIR="$(dirname "$SCRIPT_DIR")"
DOCKER_DIR="$PROJECT_DIR/docker"

# Parse arguments
VERBOSE=false
for arg in "$@"; do
    case $arg in
        -v|--verbose)
            VERBOSE=true
            shift
            ;;
    esac
done

log() {
    if [ "$VERBOSE" = true ]; then
        echo "$@" >&2
    fi
}

# Ensure colima is running (required for x86 emulation on Apple Silicon)
ensure_colima() {
    if ! command -v colima &> /dev/null; then
        echo "Error: colima is not installed. Install with: brew install colima" >&2
        exit 1
    fi

    # colima start is idempotent - just suppress the "already running" warning
    log "Ensuring colima is running..."
    if [ "$VERBOSE" = true ]; then
        colima start --arch x86_64 --vm-type vz --vz-rosetta --cpu 4 --memory 8 2>&1 || true
    else
        colima start --arch x86_64 --vm-type vz --vz-rosetta --cpu 4 --memory 8 >/dev/null 2>&1 || true
    fi
}

ensure_colima

# Save original docker context and switch to colima
ORIGINAL_CONTEXT=$(docker context show 2>/dev/null || echo "default")
log "Switching to colima docker context (was: $ORIGINAL_CONTEXT)..."
docker context use colima >/dev/null 2>&1

# Track if we started the container (so we know to stop it)
STARTED_CONTAINER=false

cleanup() {
    if [ "$STARTED_CONTAINER" = true ]; then
        log "Stopping MT5 container..."
        cd "$DOCKER_DIR"
        docker compose down >/dev/null 2>&1
    fi
    # Restore original docker context
    if [ -n "$ORIGINAL_CONTEXT" ] && [ "$ORIGINAL_CONTEXT" != "colima" ]; then
        log "Restoring docker context to $ORIGINAL_CONTEXT..."
        docker context use "$ORIGINAL_CONTEXT" >/dev/null 2>&1
    fi
}

# Always cleanup on exit
trap cleanup EXIT

# Check if container is running
container_running() {
    docker ps --filter "name=siliconmt5" --filter "status=running" -q | grep -q .
}

# Start container if not running
if ! container_running; then
    STARTED_CONTAINER=true
    log "Starting MT5 container..."
    cd "$DOCKER_DIR"
    if [ "$VERBOSE" = true ]; then
        docker compose up -d
    else
        docker compose up -d >/dev/null 2>&1
    fi

    # Wait for MT5 to fully initialize (not just port open)
    log "Waiting for MT5 to initialize (this takes ~45 seconds)..."
    sleep 45
fi

# Run the Python script (it has its own retry logic)
cd "$PROJECT_DIR"
uv run --quiet python scripts/get_account.py
