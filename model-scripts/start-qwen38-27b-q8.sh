#!/usr/bin/env bash
set -euo pipefail

source "$(dirname "$(realpath "${BASH_SOURCE[0]}")")/toolbox-check.sh"
TOOLBOX="llama-rocm-10.0"

MODEL="$HOME/models/qwen3.8-27b-q8/Qwen3.8-27B-UD-Q8_K_XL.gguf"
MTP_MODEL="$HOME/models/qwen3.8-27b-mtp/MTP/mtp-Qwen3.8-27B-Q4_0.gguf"
usage() {
  echo "Usage: $(basename "$0") [-y] [--mtp|--no-mtp] [-- llama-server options...]"
  echo "  -y, --yes  Start the model in the toolbox $TOOLBOX without asking"
}

original_args=("$@")
use_mtp=1
yes=0
while (( $# )); do
  case "$1" in
    -y|--yes) yes=1; shift ;;
    --mtp) use_mtp=1; shift ;;
    --no-mtp) use_mtp=0; shift ;;
    -h|--help) usage; exit 0 ;;
    --) shift; break ;;
    *) echo "Unknown option: $1" >&2; usage >&2; exit 2 ;;
  esac
done

ensure_no_model_running
ensure_toolbox "$TOOLBOX" "$yes" "${original_args[@]}"

mtp_args=()
if (( use_mtp )); then
  mtp_args=(-md "$MTP_MODEL" --spec-type draft-mtp --spec-draft-n-max 3 --spec-draft-p-min 0.75 -ngld 999)
fi

exec llama-server \
  -m "$MODEL" \
  --host 0.0.0.0 --port 8080 \
  -c 262144 \
  -b 4096 --ubatch-size 2048 \
  --threads 16 --threads-batch 16 \
  -ngl 999 \
  --flash-attn on \
  --cache-type-k q8_0 --cache-type-v q8_0 \
  --jinja \
  "${mtp_args[@]}" \
  "$@"
