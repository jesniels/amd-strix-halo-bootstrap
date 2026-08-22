#!/usr/bin/env bash
set -euo pipefail

MODEL="$HOME/models/devstral-2-123b-q5/Q5_K_M/Devstral-2-123B-Instruct-2512-Q5_K_M-00001-of-00002.gguf"

if [[ ! -f "$MODEL" ]]; then
  echo "Model shard not found: $MODEL" >&2
  exit 1
fi

llama-server \
  -m "$MODEL" \
  -a devstral-2-123b \
  --host 0.0.0.0 \
  --port 8080 \
  -c 65536 \
  --temp 0.15 \
  --threads 16 \
  --threads-batch 16 \
  --parallel 1 \
  -ngl 999 \
  -fa on \
  --jinja \
  --cache-type-k q8_0 \
  --cache-type-v q8_0 \
  --cache-ram 4096 \
  --no-context-shift \
  -b 1024 \
  --ubatch-size 512
