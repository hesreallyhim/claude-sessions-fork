#!/bin/bash

# Claude Sessions Installation Script
# This script sets up the claude-sessions system in your project

set -e

# Colors for output
GREEN='\033[0;32m'
BLUE='\033[0;34m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m' # No Color

# Default paths
DEFAULT_CLAUDE_DIR=".claude"
DEFAULT_SESSIONS_DIR="sessions"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

echo -e "${BLUE}Claude Sessions Installation Script${NC}"
echo "===================================="
echo ""

# Function to display usage
usage() {
    echo "Usage: $0 [OPTIONS]"
    echo ""
    echo "Options:"
    echo "  -d, --dir PATH       Target directory (default: current directory)"
    echo "  -c, --claude-dir     Claude directory name (default: .claude)"
    echo "  -s, --sessions-dir   Sessions directory name (default: sessions)"
    echo "  -g, --gitignore      Add sessions to .gitignore"
    echo "  -h, --help          Show this help message"
    echo ""
    echo "Examples:"
    echo "  $0                              # Install in current directory"
    echo "  $0 -d /path/to/project          # Install in specific directory"
    echo "  $0 -c .claude -s sessions -g    # Custom paths with gitignore"
}

# Parse command line arguments
TARGET_DIR="."
CLAUDE_DIR="$DEFAULT_CLAUDE_DIR"
SESSIONS_DIR="$DEFAULT_SESSIONS_DIR"
ADD_GITIGNORE=false

while [[ $# -gt 0 ]]; do
    case $1 in
        -d|--dir)
            TARGET_DIR="$2"
            shift 2
            ;;
        -c|--claude-dir)
            CLAUDE_DIR="$2"
            shift 2
            ;;
        -s|--sessions-dir)
            SESSIONS_DIR="$2"
            shift 2
            ;;
        -g|--gitignore)
            ADD_GITIGNORE=true
            shift
            ;;
        -h|--help)
            usage
            exit 0
            ;;
        *)
            echo -e "${RED}Unknown option: $1${NC}"
            usage
            exit 1
            ;;
    esac
done

# Validate target directory
if [ ! -d "$TARGET_DIR" ]; then
    echo -e "${RED}Error: Target directory '$TARGET_DIR' does not exist${NC}"
    exit 1
fi

# Change to target directory
cd "$TARGET_DIR"

echo -e "${BLUE}Installing claude-sessions in: $(pwd)${NC}"
echo ""

# Create directory structure
echo -e "${GREEN}Creating directory structure...${NC}"
mkdir -p "$CLAUDE_DIR/commands"
mkdir -p "$CLAUDE_DIR/$SESSIONS_DIR"

# Copy command files
echo -e "${GREEN}Copying command files...${NC}"
if [ -d "$SCRIPT_DIR/commands" ]; then
    # Update paths in command files during copy
    for cmd_file in "$SCRIPT_DIR/commands"/*.md; do
        if [ -f "$cmd_file" ]; then
            filename=$(basename "$cmd_file")
            echo "  - Installing $filename"
            
            # Replace session paths if using custom directory
            if [ "$SESSIONS_DIR" != "$DEFAULT_SESSIONS_DIR" ]; then
                sed "s|sessions/|$SESSIONS_DIR/|g" "$cmd_file" > "$CLAUDE_DIR/commands/$filename"
            else
                cp "$cmd_file" "$CLAUDE_DIR/commands/$filename"
            fi
            
            # Update paths to use .claude directory
            sed -i.bak "s|sessions/|$CLAUDE_DIR/$SESSIONS_DIR/|g" "$CLAUDE_DIR/commands/$filename"
            sed -i.bak "s|\`sessions/|\`$CLAUDE_DIR/$SESSIONS_DIR/|g" "$CLAUDE_DIR/commands/$filename"
            rm "$CLAUDE_DIR/commands/$filename.bak"
        fi
    done
else
    echo -e "${YELLOW}Warning: Command files not found in $SCRIPT_DIR/commands${NC}"
fi

# Create .current-session file
echo -e "${GREEN}Creating session tracking file...${NC}"
touch "$CLAUDE_DIR/$SESSIONS_DIR/.current-session"

# Add to .gitignore if requested
if [ "$ADD_GITIGNORE" = true ]; then
    echo -e "${GREEN}Updating .gitignore...${NC}"
    if [ -f .gitignore ]; then
        # Check if already in gitignore
        if ! grep -q "^$CLAUDE_DIR/$SESSIONS_DIR/" .gitignore; then
            echo "" >> .gitignore
            echo "# Claude session files" >> .gitignore
            echo "$CLAUDE_DIR/$SESSIONS_DIR/" >> .gitignore
            echo -e "  ${GREEN}✓${NC} Added to .gitignore"
        else
            echo -e "  ${YELLOW}!${NC} Already in .gitignore"
        fi
    else
        echo "# Claude session files" > .gitignore
        echo "$CLAUDE_DIR/$SESSIONS_DIR/" >> .gitignore
        echo -e "  ${GREEN}✓${NC} Created .gitignore"
    fi
fi

# Summary
echo ""
echo -e "${GREEN}✅ Installation complete!${NC}"
echo ""
echo "Claude Sessions has been installed with:"
echo "  - Commands directory: $CLAUDE_DIR/commands/"
echo "  - Sessions directory: $CLAUDE_DIR/$SESSIONS_DIR/"
echo ""
echo "Available commands:"
echo "  /project:session-start [name]  - Start a new session"
echo "  /project:session-update        - Update current session"
echo "  /project:session-end          - End current session"
echo "  /project:session-current      - View current session"
echo "  /project:session-list         - List all sessions"
echo "  /project:session-help         - Show help"
echo ""
echo -e "${BLUE}Happy coding with Claude! 🤖${NC}"