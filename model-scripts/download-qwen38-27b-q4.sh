#!/usr/bin/env bash
set -euo pipefail

MODEL_DIR="$HOME/models/qwen3.8-27b-q4"
mkdir -p "$MODEL_DIR"

hf download unsloth/Qwen3.8-27B-GGUF \
  Qwen3.8-27B-UD-Q4_K_XL.gguf \
  --local-dir "$MODEL_DIR"