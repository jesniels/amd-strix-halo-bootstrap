#!/usr/bin/env bash
set -euo pipefail

MODEL="$HOME/models/qwen3.8-27b-bf16/BF16/Qwen3.8-27B-BF16-00001-of-00002.gguf"
MTP_MODEL="$HOME/models/qwen3.8-27b-mtp/MTP/mtp-Qwen3.8-27B-Q4_0.gguf"
usage() {
  echo "Usage: $(basename "$0") [--mtp|--no-mtp] [-- llama-server options...]"
}

use_mtp=1
while (( $# )); do
  case "$1" in
    --mtp) use_mtp=1; shift ;;
    --no-mtp) use_mtp=0; shift ;;
    -h|--help) usage; exit 0 ;;
    --) shift; break ;;
    *) echo "Unknown option: $1" >&2; usage >&2; exit 2 ;;
  esac
done

mtp_args=()
if (( use_mtp )); then
  mtp_args=(-md "$MTP_MODEL" --spec-type draft-mtp --spec-draft-n-max 3 --spec-draft-p-min 0.75 -ngld 999)
fi

exec llama-server \
  -m "$MODEL" \
  --host 0.0.0.0 --port 8080 \
  -c 262144 \
  -b 2048 --ubatch-size 1024 \
  --threads 16 --threads-batch 16 \
  -ngl 999 \
  --flash-attn on \
  --cache-type-k q8_0 --cache-type-v q8_0 \
  --jinja \
  "${mtp_args[@]}" \
  "$@"
