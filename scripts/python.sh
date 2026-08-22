#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(dirname "$(realpath "${BASH_SOURCE[0]}")")" 
source "$SCRIPT_DIR/config.sh"

echo "== Python 3.12 =="

if ! command -v python3.12 &>/dev/null; then
  sudo dnf install -y python3.12

  python3.12 -m ensurepip --upgrade || true
  python3.12 -m pip install --upgrade pip || true
fi

echo "== Python venv (~/.venv) =="

VENV_DIR="$HOME/.venv"

if [ ! -d "$VENV_DIR" ]; then
  echo "Creating virtual environment at $VENV_DIR ..."
  python3.12 -m venv "$VENV_DIR"
else
  echo "Virtual environment already exists at $VENV_DIR, skipping."
fi

# Activate and upgrade pip inside the venv
# shellcheck source=/dev/null
source "$VENV_DIR/bin/activate"
pip install --upgrade pip --quiet

echo "== Installing ds4-strix-halo-cockpit =="

COCKPIT_DIR="$DS4_REPO_DIR/ds4-strix-halo-cockpit"

if [ -d "$COCKPIT_DIR" ]; then
  pip install -e "$COCKPIT_DIR"
else
  echo "WARNING: $COCKPIT_DIR not found — skipping cockpit install."
fi
