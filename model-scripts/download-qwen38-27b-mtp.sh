#!/usr/bin/env bash
set -euo pipefail

readonly REPO="unsloth/Qwen3.8-27B-GGUF"
readonly MTP_DIR="${HOME}/models/qwen3.8-27b-mtp"

mkdir -p "${MTP_DIR}"

hf download "${REPO}" \
  MTP/mtp-Qwen3.8-27B-Q4_0.gguf \
  --local-dir "${MTP_DIR}"
