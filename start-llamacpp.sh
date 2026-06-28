#!/usr/bin/env bash
# Start llama.cpp's server for this project.
#
# Loads a GGUF model and serves an OpenAI-compatible API on :8080 with tool
# calling enabled (--jinja). Memory flags (flash-attention, q8 KV cache, small
# batch) are required to fit a 14B model on ~18GB of RAM.
#
# Usage:
#   ./start-llamacpp.sh                # auto-detect the GGUF Ollama downloaded
#   ./start-llamacpp.sh /path/to.gguf  # use a specific GGUF file
set -euo pipefail

PORT="${LLAMACPP_PORT:-8080}"
ALIAS="qwen2.5-14b"   # must match the model name after "openai/" in litellm_config.yaml

MODEL="${1:-}"

# Auto-detect: largest GGUF blob in Ollama's store (the model weights).
if [[ -z "$MODEL" ]]; then
  blob_dir="$HOME/.ollama/models/blobs"
  for f in $(ls -S "$blob_dir"/sha256-* 2>/dev/null); do
    if [[ "$(head -c 4 "$f")" == "GGUF" ]]; then
      MODEL="$f"
      break
    fi
  done
fi

if [[ -z "$MODEL" || ! -f "$MODEL" ]]; then
  echo "No GGUF model found." >&2
  echo "Pass a path:  ./start-llamacpp.sh /path/to/model.gguf" >&2
  echo "or download one first (e.g. 'ollama pull qwen2.5:14b')." >&2
  exit 1
fi

echo "Loading model: $MODEL"
echo "Serving on http://127.0.0.1:$PORT  (alias: $ALIAS)"

exec llama-server \
  -m "$MODEL" \
  --jinja \
  -c 4096 -np 1 \
  -fa on \
  --cache-type-k q8_0 --cache-type-v q8_0 \
  -b 1024 -ub 512 \
  -ngl 999 \
  --host 127.0.0.1 --port "$PORT" \
  --alias "$ALIAS"
