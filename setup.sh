#!/bin/bash

# Quick setup script for claude-sessions
# Usage: curl -sSL https://raw.githubusercontent.com/[username]/claude-sessions/main/setup.sh | bash

set -e

REPO_URL="https://github.com/iannuttall/claude-sessions.git"
TEMP_DIR=$(mktemp -d)

echo "Setting up Claude Sessions..."

# Clone the repository to temp directory
git clone --quiet "$REPO_URL" "$TEMP_DIR/claude-sessions" 2>/dev/null

# Run the install script
"$TEMP_DIR/claude-sessions/install.sh" "$@"

# Cleanup
rm -rf "$TEMP_DIR"

echo "Setup complete!"