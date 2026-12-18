#!/usr/bin/env bash
# Helper for the start scripts, not meant to be run on its own.

# Stops if a model is already running, on the host or in any toolbox.
ensure_no_model_running() {
  local running
  running=$(pgrep -af '^([^ ]*/)?llama-server ' | sed -nE 's/^([0-9]+) .* (-m|--model) ([^ ]*\/)?([^ ]+).*/  \4 (PID \1)/p' || true)
  if pgrep -f '^([^ ]*/)?llama-server ' >/dev/null; then
    echo "A model is already running. Stop it first:" >&2
    echo "${running:-  llama-server}" >&2
    exit 1
  fi
}

# Makes sure a start script runs in the right toolbox:
#   ensure_toolbox <toolbox> <yes: 0|1> [original script arguments...]
# On the host it asks first (unless yes is 1), then reruns the script in the
# toolbox. "toolbox run" starts the toolbox if it is stopped.
ensure_toolbox() {
  local name="$1" yes="$2" current answer
  shift 2

  if [[ -f /run/.containerenv ]]; then
    current=$(sed -n 's/^name="\(.*\)"$/\1/p' /run/.containerenv)
    [[ "$current" == "$name" ]] && return
    echo "This model needs the toolbox $name, but you are in ${current:-another container}." >&2
    echo "Type 'exit' to leave it, then run this script again." >&2
    exit 1
  fi

  if ! podman container exists "$name"; then
    echo "The toolbox $name does not exist. Create it with: create-${name#llama-}.sh" >&2
    exit 1
  fi

  if (( ! yes )); then
    if [[ ! -t 0 ]]; then
      echo "Not in the toolbox $name. Use -y to start the model in it without asking." >&2
      exit 1
    fi
    read -rp "Not in a toolbox. Start the model in $name? [Y/n] " answer
    [[ "$answer" =~ ^([Yy]|[Yy]es)?$ ]] || exit 1
  fi

  exec toolbox run -c "$name" "$(realpath "$0")" "$@"
}
