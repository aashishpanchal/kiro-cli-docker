#!/bin/bash

# kiro-cli Docker wrapper script
# Usage: ./kiro.sh [build|run|login|chat|--help]

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
IMAGE_NAME="kiro-cli:latest"
CONTAINER_NAME="kiro-cli-run"

# Colors for output
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m' # No Color

# Function to build image
build_image() {
    echo -e "${YELLOW}Building kiro-cli Docker image...${NC}"
    cd "$SCRIPT_DIR"
    docker build -t kiro-cli:latest .
    if [ $? -eq 0 ]; then
        echo -e "${GREEN}✓ Build successful!${NC}"
    else
        echo -e "${RED}✗ Build failed!${NC}"
        exit 1
    fi
}

# Function to check if image exists
image_exists() {
    docker image inspect "$IMAGE_NAME" >/dev/null 2>&1
}

# Function to safely cleanup joker folder (Docker mount artifact)
cleanup_joker() {
    local joker_dir="$(pwd)/joker"

    # Only cleanup if:
    # 1. joker folder exists
    # 2. It's empty (Docker unmounted it)
    # 3. We're NOT in the actual Developer folder
    if [ -d "$joker_dir" ] && \
       [ -z "$(ls -A "$joker_dir" 2>/dev/null)" ] && \
       [ "$(pwd)" != "$HOME/Developer" ]; then
        rm -rf "$joker_dir"
        echo -e "${GREEN}✓ Cleaned up Docker mount artifact${NC}"
    fi
}

# Function to run kiro-cli
run_kiro() {
    # Check if image exists, if not build it
    if ! image_exists; then
        echo -e "${YELLOW}Image not found. Building first...${NC}"
        build_image
    fi

    # Run kiro-cli with all volumes mounted
    docker run --rm -it \
        --name "$CONTAINER_NAME" \
        -v "$SCRIPT_DIR/kiro-cli:/root/.local/share/kiro-cli" \
        -v "$HOME/Developer:/workspace/joker" \
        -v "$(pwd):/workspace" \
        -w /workspace \
        "$IMAGE_NAME" "$@"

    # Cleanup Docker mount artifact
    cleanup_joker
}

# Function to run bash shell
run_shell() {
    # Check if image exists, if not build it
    if ! image_exists; then
        echo -e "${YELLOW}Image not found. Building first...${NC}"
        build_image
    fi

    echo -e "${GREEN}Opening bash shell in kiro-cli container...${NC}"

    # Run bash shell with all volumes mounted
    docker run --rm -it \
        --name "$CONTAINER_NAME-shell" \
        -v "$SCRIPT_DIR/kiro-cli:/root/.local/share/kiro-cli" \
        -v "$HOME/Developer:/workspace/joker" \
        -v "$(pwd):/workspace" \
        -w /workspace \
        --entrypoint /bin/bash \
        "$IMAGE_NAME"

    # Cleanup Docker mount artifact
    cleanup_joker
}

# Main script logic
case "$1" in
    build)
        build_image
        ;;
    shell|bash|sh)
        run_shell
        ;;
    run)
        shift
        run_kiro "$@"
        ;;
    *)
        # If no specific command, just run kiro-cli with all args
        run_kiro "$@"
        ;;
esac
