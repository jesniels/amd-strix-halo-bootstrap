#!/usr/bin/env bash
set -euo pipefail

MODEL_DIR="$HOME/models/qwen3.8-27b-bf16"
mkdir -p "$MODEL_DIR"

hf download unsloth/Qwen3.8-27B-GGUF \
  BF16/Qwen3.8-27B-BF16-00001-of-00002.gguf \
  BF16/Qwen3.8-27B-BF16-00002-of-00002.gguf \
  --local-dir "$MODEL_DIR"