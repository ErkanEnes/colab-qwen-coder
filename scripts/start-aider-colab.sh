#!/usr/bin/env bash
set -euo pipefail

COLAB_URL="${1:-}"
COLAB_KEY="${2:-}"

if [[ $# -ge 2 ]]; then
  shift 2
elif [[ $# -eq 1 ]]; then
  shift 1
fi

if [[ -z "$COLAB_URL" ]]; then
  read -r -p "Colab URL (e.g. https://xxxx.trycloudflare.com): " COLAB_URL
fi
if [[ -z "$COLAB_URL" ]]; then
  echo "Error: URL cannot be empty." >&2
  exit 1
fi

if [[ -z "$COLAB_KEY" ]]; then
  read -r -p "API Key (press Enter for 'local'): " COLAB_KEY
fi
COLAB_KEY="${COLAB_KEY:-local}"

while [[ "$COLAB_URL" == */ ]]; do
  COLAB_URL="${COLAB_URL%/}"
done

if [[ "${COLAB_URL,,}" != */v1 ]]; then
  COLAB_BASE="${COLAB_URL}/v1"
else
  COLAB_BASE="$COLAB_URL"
fi

echo "Connecting to: ${COLAB_BASE}"
exec aider \
  --openai-api-base "$COLAB_BASE" \
  --openai-api-key "$COLAB_KEY" \
  --model openai/qwen3.8-27b-colab \
  "$@"
