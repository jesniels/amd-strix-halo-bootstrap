#!/usr/bin/env bash
set -euo pipefail

MODEL="$HOME/models/qwen3.5-122b-a10b-q5/Q5_K_M/Qwen3.5-122B-A10B-Q5_K_M-00001-of-00003.gguf"

if [[ ! -f "$MODEL" ]]; then
  echo "Model shard not found: $MODEL" >&2
  exit 1
fi

llama-server \
  -m "$MODEL" \
  -a qwen3.5-122b-a10b \
  --host 0.0.0.0 \
  --port 8080 \
  -c 131072 \
  --threads 16 \
  --threads-batch 16 \
  --jinja \
  --reasoning-format none \
  -ngl 999 \
  -fa on \
  --temp 0.6 \
  --top-p 0.95 \
  --top-k 20 \
  --min-p 0.0 \
  --repeat-penalty 1.0 \
  --presence-penalty 0.0 \
  --parallel 1 \
  --cache-type-k q8_0 \
  --cache-type-v q8_0 \
  --no-context-shift \
  -b 2048 \
  --ubatch-size 1024 \
  --no-warmup \
  --no-perf \
  --no-mmap