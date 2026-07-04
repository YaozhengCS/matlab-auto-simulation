#!/bin/bash
# ================================================================
# GitHub Self-Hosted Runner Setup Script for Intel Mac
# ================================================================
# This script automates the GitHub Runner setup (Step 2 of the guide).
# Run AFTER you have created the repository on GitHub.
#
# Prerequisites:
#   1. You have created the repository on GitHub
#   2. You have the runner token from GitHub Settings → Actions → Runners
#
# Usage:
#   chmod +x scripts/setup_runner.sh
#   ./scripts/setup_runner.sh <YOUR_REPO_URL> <YOUR_TOKEN>
#
# Example:
#   ./scripts/setup_runner.sh https://github.com/yourname/matlab-auto-simulation ABCDEF123
# ================================================================

set -e

if [ $# -lt 2 ]; then
    echo "Usage: $0 <GITHUB_REPO_URL> <RUNNER_TOKEN>"
    echo ""
    echo "Example:"
    echo "  $0 https://github.com/yourname/matlab-auto-simulation ABCDEF123"
    echo ""
    echo "Where to find your runner token:"
    echo "  GitHub → Your Repo → Settings → Actions → Runners → New self-hosted runner"
    echo "  Copy the full config.sh command, extract the --token value"
    exit 1
fi

REPO_URL="$1"
TOKEN="$2"
RUNNER_VERSION="2.321.0"

echo "========================================"
echo "  GitHub Runner Setup for Intel Mac"
echo "========================================"
echo "Repo: $REPO_URL"
echo "Version: $RUNNER_VERSION"
echo ""

# Step 1: Create and enter runner directory
RUNNER_DIR="$HOME/actions-runner"
echo "[1/5] Creating runner directory: $RUNNER_DIR"
mkdir -p "$RUNNER_DIR"
cd "$RUNNER_DIR"

# Step 2: Download the Intel Mac runner (X64)
echo "[2/5] Downloading actions-runner-osx-x64-${RUNNER_VERSION}.tar.gz ..."
curl -o "actions-runner-osx-x64-${RUNNER_VERSION}.tar.gz" -L \
    "https://github.com/actions/runner/releases/download/v${RUNNER_VERSION}/actions-runner-osx-x64-${RUNNER_VERSION}.tar.gz"

# Verify download
if [ ! -f "actions-runner-osx-x64-${RUNNER_VERSION}.tar.gz" ]; then
    echo "ERROR: Download failed. Check internet connection and proxy settings."
    echo "If behind a corporate proxy, run:"
    echo "  export http_proxy=http://proxy:port https_proxy=http://proxy:port"
    echo "Then re-run this script."
    exit 1
fi

# Step 3: Extract
echo "[3/5] Extracting..."
tar xzf "actions-runner-osx-x64-${RUNNER_VERSION}.tar.gz"

# Step 4: Configure
echo "[4/5] Configuring runner for $REPO_URL ..."
./config.sh --url "$REPO_URL" --token "$TOKEN" --name "$(hostname -s)-matlab-runner" --labels "macos,intel,matlab"

echo ""
echo "Configuration complete!"
echo ""

# Step 5: Install and start as a service
echo "[5/5] Installing and starting runner service..."
sudo ./svc.sh install
sudo ./svc.sh start

echo ""
echo "========================================"
echo "  Setup Complete!"
echo "========================================"
echo "Check status: sudo ./svc.sh status"
echo "View logs:    sudo ./svc.sh log"
echo ""
echo "In GitHub, go to Settings → Actions → Runners"
echo "Your runner should now show as green 'Idle' status."
echo "========================================"
