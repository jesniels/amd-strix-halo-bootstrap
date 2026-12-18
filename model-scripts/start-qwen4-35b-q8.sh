#!/usr/bin/env bash
# Qwen4 needs a recent llama.cpp; the toolboxes older than ROCm 10.0 can't load it.
set -euo pipefail

source "$(dirname "$(realpath "${BASH_SOURCE[0]}")")/toolbox-check.sh"
TOOLBOX="llama-rocm-10.0"

MODEL="$HOME/models/qwen4-35b-q8/UD-Q8_K_XL/Qwen4-35B-A3B-UD-Q8_K_XL-00001-of-00002.gguf"
MMPROJ="$HOME/models/qwen4-35b-q8/mmproj-F16.gguf"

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

if [[ ! -f "$MODEL" ]]; then
  echo "Model not found: $MODEL (run download-qwen4-35b-q8.sh)" >&2
  exit 1
fi

# The vision projector enables image input. llama.cpp recommends at least 1024
# tokens per image for Qwen models, to locate things in an image accurately.
vision_args=()
if [[ -f "$MMPROJ" ]]; then
  vision_args=(--mmproj "$MMPROJ" --image-min-tokens 1024)
else
  echo "No image input: $MMPROJ not found (run download-qwen4-35b-q8.sh)" >&2
fi

# The MTP layer is built into the model, so no separate draft model is needed.
mtp_args=()
if (( use_mtp )); then
  mtp_args=(--spec-type draft-mtp --spec-draft-n-max 3 --spec-draft-p-min 0.60)
fi

# The 20 GiB n-gram table (per_layer_token_embd) is read from disk on demand.
# Reasoning effort: low, high or xhigh. Qwen4 has no "medium".
exec llama-server \
  -m "$MODEL" \
  -a qwen4-35b-a3b \
  --host 0.0.0.0 --port 8080 \
  -c 262144 \
  --parallel 1 \
  -b 4096 --ubatch-size 2048 \
  --threads 16 --threads-batch 16 \
  -ngl 999 \
  --flash-attn on \
  --load-mode mmap --lazy-mode on -ot per_layer_token_embd=CPU \
  --temp 1.0 --top-p 0.95 --top-k 20 --min-p 0.0 \
  --reasoning-effort high \
  --jinja \
  "${vision_args[@]}" \
  "${mtp_args[@]}" \
  "$@"
