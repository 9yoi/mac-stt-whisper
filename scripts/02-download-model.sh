#!/usr/bin/env bash
set -euo pipefail

MODEL_DIR="${HOME}/.local/share/whisper"
MODEL_NAME="${1:-ggml-large-v3.bin}"
MODEL_URL="https://huggingface.co/ggerganov/whisper.cpp/resolve/main/${MODEL_NAME}"

mkdir -p "${MODEL_DIR}"

echo "Downloading ${MODEL_NAME} ..."
curl -fL -o "${MODEL_DIR}/${MODEL_NAME}" "${MODEL_URL}"

echo "Model downloaded to ${MODEL_DIR}/${MODEL_NAME}"
