#!/bin/bash

# Simple WSL Docker Sync Launcher
# Run this in WSL after installing Docker Desktop

echo "🚀 WSL Docker Sync Launcher"
echo "============================"

# Check if we're in WSL
if [[ ! -f /proc/version ]] || ! grep -q Microsoft /proc/version; then
    echo "❌ This script must be run in WSL"
    exit 1
fi

# Navigate to project directory
PROJECT_DIR="/mnt/c/Users/skill/Desktop/test2 - Copy - Copy (2)/Altrd-youtube-main"
cd "$PROJECT_DIR" || {
    echo "❌ Failed to navigate to project directory"
    exit 1
}

echo "✅ Project directory: $(pwd)"

# Make sync script executable and run it
if [[ -f "sync-with-docker-wsl.sh" ]]; then
    chmod +x sync-with-docker-wsl.sh
    echo "✅ Running sync script..."
    ./sync-with-docker-wsl.sh
else
    echo "❌ Sync script not found"
    exit 1
fi
