#!/usr/bin/env bash
set -euo pipefail

mkdir -p ~/models/qwen3.5-4b-q4

hf download unsloth/Qwen3.5-4B-GGUF \
  --include "Qwen3.5-4B-Q4_K_M.gguf" \
  --local-dir ~/models/qwen3.5-4b-q4
