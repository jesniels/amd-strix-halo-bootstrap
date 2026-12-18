#!/usr/bin/env bash
set -euo pipefail

MODEL_DIR="$HOME/models/qwen4-35b-q8"
mkdir -p "$MODEL_DIR"

# Approx 58 GiB. The MTP layer is built into the first file, and the second
# file is the n-gram (engram) table. Both are required. The mmproj file is the
# vision projector, needed for image input.
hf download unsloth/Qwen4-35B-A3B-GGUF \
  UD-Q8_K_XL/Qwen4-35B-A3B-UD-Q8_K_XL-00001-of-00002.gguf \
  UD-Q8_K_XL/Qwen4-35B-A3B-UD-Q8_K_XL-00002-of-00002.gguf \
  mmproj-F16.gguf \
  --local-dir "$MODEL_DIR"
