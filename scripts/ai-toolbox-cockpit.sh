#!/usr/bin/env bash
set -euo pipefail

echo "== AI Toolbox Cockpit =="

if ! command -v pipx &>/dev/null; then
  sudo dnf install -y pipx
fi

# --force makes this install the latest version, also when it is already installed
pipx install --force git+https://github.com/kyuz0/ai-toolbox-cockpit.git
