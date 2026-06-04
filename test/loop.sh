#!/usr/bin/env bash
# loop.sh — two-prompt codex exec loop with an image attachment
#
# Usage:
#   bash loop.sh <image_path> <prompt1> <prompt2>
#
# Example:
#   bash loop.sh screenshot.png \
#     "Look at this UI and list every bug you can see" \
#     "Now fix all the bugs you listed"

set -Eeuo pipefail

IMAGE_PATH="${1:-}"
PROMPT1="${2:-}"
PROMPT2="${3:-}"

MODEL="${MODEL:-gpt-4o}"
SANDBOX="${SANDBOX:-workspace-write}"

# ── validation ────────────────────────────────────────────────────────────────

if [[ -z "$IMAGE_PATH" || -z "$PROMPT1" || -z "$PROMPT2" ]]; then
  echo "Usage: bash loop.sh <image_path> <prompt1> <prompt2>" >&2
  exit 1
fi

if [[ ! -f "$IMAGE_PATH" ]]; then
  echo "Error: image not found: $IMAGE_PATH" >&2
  exit 1
fi

if ! command -v codex >/dev/null 2>&1; then
  echo "Error: 'codex' CLI not found. Install with: npm i -g @openai/codex" >&2
  exit 1
fi

# ── helpers ───────────────────────────────────────────────────────────────────

log() {
  printf '\n[%s] %s\n' "$(date '+%H:%M:%S')" "$*"
}

run_turn() {
  local turn="$1"
  local prompt="$2"
  local image="${3:-}"   # optional — only passed on turn 1

  log "=== Turn $turn starting ==="

  local -a cmd
  cmd=(codex exec -m "$MODEL" -s "$SANDBOX" -)

  if [[ -n "$image" ]]; then
    # codex reads the prompt from stdin; embed the image path in the prompt text
    # so the model can see it via its file-reading tools.
    printf '%s\n\nImage file to examine: %s' "$prompt" "$image" | "${cmd[@]}"
  else
    printf '%s' "$prompt" | "${cmd[@]}"
  fi

  log "=== Turn $turn finished ==="
}

# ── main ──────────────────────────────────────────────────────────────────────

log "Starting loop"
log "Image : $IMAGE_PATH"
log "Prompt 1: $PROMPT1"
log "Prompt 2: $PROMPT2"

run_turn 1 "$PROMPT1" "$IMAGE_PATH"

run_turn 2 "$PROMPT2"

log "All done."
