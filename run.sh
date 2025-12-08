#!/bin/bash
set -euo pipefail

IMAGE_NAME="${CLAUDE_SANDBOX_IMAGE:-claude-sandbox}"
FIREWALL="${CLAUDE_SANDBOX_FIREWALL:-true}"

# Determine workspace path (default to current directory)
if [ $# -ge 1 ]; then
    WORKSPACE_PATH="$(cd "$1" && pwd)"
else
    WORKSPACE_PATH="$(pwd)"
fi

echo "Starting claude-sandbox..."
echo "  Workspace: $WORKSPACE_PATH"
echo "  Firewall:  $FIREWALL"

# Build docker run command
# Key: mount $PWD at $PWD so paths match inside and outside
DOCKER_ARGS=(
    -it
    --rm
    --cap-add=NET_ADMIN
    # Mount workspace at same absolute path
    -v "$WORKSPACE_PATH:$WORKSPACE_PATH"
    -w "$WORKSPACE_PATH"
    # Set HOME to /home/ubuntu (matches container user)
    -e HOME=/home/ubuntu
    # Run as host user's UID/GID for file permission compatibility
    --user "$(id -u):$(id -g)"
    # Container name based on directory
    --name "claude-$(basename "$WORKSPACE_PATH")"
    # Mount Claude config
    -v "$HOME/.claude:/home/ubuntu/.claude"
    -v "$HOME/.claude.json:/home/ubuntu/.claude.json"
    # Mount git config
    -v "$HOME/.gitconfig:/home/ubuntu/.gitconfig:ro"
    # Mount bashrc for your aliases/functions
    -v "$HOME/.bashrc:/home/ubuntu/.bashrc:ro"
    # Persist bash history and logs
    -v "$HOME/.bash_eternal_history:/home/ubuntu/.bash_eternal_history"
    -v "$HOME/.bash_extended_log:/home/ubuntu/.bash_extended_log"
    # Pass through API key if set
    ${ANTHROPIC_API_KEY:+-e ANTHROPIC_API_KEY="$ANTHROPIC_API_KEY"}
)

if [ "$FIREWALL" = "true" ]; then
    echo "Initializing firewall..."
    docker run "${DOCKER_ARGS[@]}" "$IMAGE_NAME" bash -c '
        sudo /usr/local/bin/init-firewall.sh
        exec bash
    '
else
    echo "Firewall disabled (CLAUDE_SANDBOX_FIREWALL=false)"
    docker run "${DOCKER_ARGS[@]}" "$IMAGE_NAME" bash
fi
