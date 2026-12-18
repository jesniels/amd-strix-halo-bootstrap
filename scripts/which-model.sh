#!/usr/bin/env bash
# Shows which models are running, and in which toolbox (if any).
# Exit code: 0 if at least one model is running, 1 if none.
set -euo pipefail

SCRIPT_DIR="$(dirname "$(realpath "${BASH_SOURCE[0]}")")"
MODEL_SCRIPTS_DIR="$SCRIPT_DIR/../model-scripts"

# Prints the value of an option: arg_value "-m --model" "${argv[@]}"
# If the option is repeated, the last one wins, as in llama-server.
arg_value() {
  local names=" $1 " value="" i
  shift
  local args=("$@")
  for ((i = 0; i < ${#args[@]}; i++)); do
    if [[ "${args[i]}" == --*=* && "$names" == *" ${args[i]%%=*} "* ]]; then
      value="${args[i]#*=}"
    elif [[ "$names" == *" ${args[i]} "* ]]; then
      value="${args[i + 1]:-}"
    fi
  done
  echo "$value"
}

# Prints the toolbox a process runs in. Its cgroup path holds the container ID.
toolbox_of() {
  local id
  id=$(grep -oE 'libpod-[0-9a-f]{64}' "/proc/$1/cgroup" 2>/dev/null | head -n1) || true
  [[ -n "$id" ]] || return 0
  id="${id#libpod-}"
  podman inspect --format '{{.Name}}' "$id" 2>/dev/null || echo "${id:0:12}"
}

# Prints the start scripts that reference this model file, ignoring comments.
start_scripts_for() {
  local file
  for file in "$MODEL_SCRIPTS_DIR"/start-*.sh; do
    [[ -f "$file" ]] || continue
    if grep -v '^[[:space:]]*#' "$file" | grep -F -- "/$1" >/dev/null; then
      basename "$file"
    fi
  done
}

field() {
  if [[ -n "$2" ]]; then
    printf '  %-9s %s\n' "$1:" "$2"
  fi
}

count=0
for pid in $(ps -eo pid=); do
  argv=()
  { mapfile -d '' -t argv < "/proc/$pid/cmdline"; } 2>/dev/null || continue
  (( ${#argv[@]} )) || continue

  program="${argv[0]##*/}"
  case "$program" in
    llama-server) default_port=8080 ;;
    ds4-server)   default_port=8000 ;;
    llama-cli|ds4) default_port="" ;;
    *) continue ;;
  esac

  model=$(arg_value "-m --model" "${argv[@]}")
  hf_repo=$(arg_value "-hf -hfr --hf-repo" "${argv[@]}")
  alias=$(arg_value "-a --alias" "${argv[@]}")
  draft=$(arg_value "-md --model-draft --spec-draft-model --mtp" "${argv[@]}")
  context=$(arg_value "-c --ctx-size --ctx" "${argv[@]}")
  port=$(arg_value "--port" "${argv[@]}")
  port="${port:-$default_port}"

  name="${model##*/}"
  name="${name%.gguf}"
  # Split models are started from their first shard
  [[ "$name" =~ ^(.*)-[0-9]{5}-of-[0-9]{5}$ ]] && name="${BASH_REMATCH[1]}"
  name="${name:-${hf_repo:-unknown model}}"

  scripts=""
  if [[ -n "$model" ]]; then
    scripts=$(start_scripts_for "${model##*/}" | paste -sd ' ')
  fi
  toolbox=$(toolbox_of "$pid")
  uptime=$(ps -o etime= -p "$pid" | tr -d ' ') || true

  (( count == 0 )) || echo
  count=$((count + 1))

  echo "$name"
  field "Alias" "$alias"
  field "File" "$model"
  field "Draft" "${draft##*/}"
  field "Context" "$context"
  field "Process" "$program (PID $pid)"
  field "Uptime" "$uptime"
  field "Toolbox" "${toolbox:-none (running on host)}"
  field "URL" "${port:+http://localhost:$port}"
  field "Script" "$scripts"
done

if (( count == 0 )); then
  echo "No models running."
  exit 1
fi
