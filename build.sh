#!/bin/bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
IMAGE_NAME="${CLAUDE_SANDBOX_IMAGE:-claude-sandbox}"

echo "Building $IMAGE_NAME..."
docker build \
    --build-arg TZ="$(cat /etc/timezone 2>/dev/null || echo UTC)" \
    --build-arg CLAUDE_CODE_VERSION="${CLAUDE_CODE_VERSION:-latest}" \
    -t "$IMAGE_NAME" \
    "$SCRIPT_DIR"

echo "Done. Image: $IMAGE_NAME"
echo "Run with: $SCRIPT_DIR/run.sh /path/to/project"
