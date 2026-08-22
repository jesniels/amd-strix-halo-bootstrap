#!/usr/bin/env bash
set -euo pipefail

MODEL_DIR="$HOME/models/qwen3.5-122b-a10b-q5"

mkdir -p "$MODEL_DIR"

hf download unsloth/Qwen3.5-122B-A10B-GGUF \
  --include "Q5_K_M/*" \
  --local-dir "$MODEL_DIR"
