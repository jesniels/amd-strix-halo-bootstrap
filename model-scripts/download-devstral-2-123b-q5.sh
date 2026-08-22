#!/usr/bin/env bash
set -euo pipefail

MODEL_DIR="$HOME/models/devstral-2-123b-q5"

mkdir -p "$MODEL_DIR"

hf download unsloth/Devstral-2-123B-Instruct-2512-GGUF \
  --include "Q5_K_M/*" \
  --local-dir "$MODEL_DIR"
