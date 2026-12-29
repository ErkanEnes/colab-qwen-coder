#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "${SCRIPT_DIR}/.." && pwd)"
CONFIG_DIR="${REPO_ROOT}/config"
TIMESTAMP="$(date +%Y%m%d-%H%M%S)"

install_file() {
  local src="$1"
  local dst="$2"
  if [[ ! -f "$src" ]]; then
    echo "Error: missing template file: $src" >&2
    exit 1
  fi
  if [[ -f "$dst" ]]; then
    cp "$dst" "${dst}.bak.${TIMESTAMP}"
    echo "Backed up existing file to: ${dst}.bak.${TIMESTAMP}"
  fi
  cp "$src" "$dst"
  echo "Installed: $dst"
}

install_file "${CONFIG_DIR}/aider.model.settings.yml" "${HOME}/.aider.model.settings.yml"
install_file "${CONFIG_DIR}/aider.model.metadata.json" "${HOME}/.aider.model.metadata.json"

echo ""
echo "Done. Aider is now configured for openai/qwen3.8-27b-colab."
