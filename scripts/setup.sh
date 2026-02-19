#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
MODEL_NAME="ggml-medium.bin"
PROFILE="fast"
SKIP_DEPS=false
SKIP_DOWNLOAD=false
SKIP_VERIFY=false

usage() {
  cat <<EOF
Usage: $0 [options]

Run full mac-ptt-dictation setup end to end.

Options:
  --model <file>       Whisper model file name (default: ${MODEL_NAME})
  --profile <name>     Latency profile: fast|balanced|accurate (default: ${PROFILE})
  --skip-deps          Skip Homebrew dependency install
  --skip-download      Skip model download
  --skip-verify        Skip final verification
  -h, --help           Show this help
EOF
}

while [[ $# -gt 0 ]]; do
  case "$1" in
    --model)
      if [[ $# -lt 2 ]]; then
        echo "Missing value for --model"
        exit 1
      fi
      MODEL_NAME="$2"
      shift 2
      ;;
    --profile)
      if [[ $# -lt 2 ]]; then
        echo "Missing value for --profile"
        exit 1
      fi
      PROFILE="$2"
      shift 2
      ;;
    --skip-deps)
      SKIP_DEPS=true
      shift
      ;;
    --skip-download)
      SKIP_DOWNLOAD=true
      shift
      ;;
    --skip-verify)
      SKIP_VERIFY=true
      shift
      ;;
    -h|--help)
      usage
      exit 0
      ;;
    *)
      echo "Unknown argument: $1"
      usage
      exit 1
      ;;
  esac
done

if [[ "${PROFILE}" != "fast" && "${PROFILE}" != "balanced" && "${PROFILE}" != "accurate" ]]; then
  echo "Invalid profile: ${PROFILE}"
  echo "Use one of: fast, balanced, accurate"
  exit 1
fi

run_step() {
  local label="$1"
  shift
  echo
  echo "==> ${label}"
  "$@"
}

if [[ "${SKIP_DEPS}" == "false" ]]; then
  run_step "Installing dependencies" bash "${SCRIPT_DIR}/01-install-deps.sh"
else
  echo "Skipping dependency install (--skip-deps)"
fi

if [[ "${SKIP_DOWNLOAD}" == "false" ]]; then
  run_step "Downloading model (${MODEL_NAME})" bash "${SCRIPT_DIR}/02-download-model.sh" "${MODEL_NAME}"
else
  echo "Skipping model download (--skip-download)"
fi

run_step "Setting active model (${MODEL_NAME})" bash "${SCRIPT_DIR}/03-set-model.sh" "${MODEL_NAME}"
run_step "Applying latency profile (${PROFILE})" bash "${SCRIPT_DIR}/04-set-latency-profile.sh" "${PROFILE}"
run_step "Installing Hammerspoon config" bash "${SCRIPT_DIR}/05-install-hammerspoon-config.sh"

if [[ "${SKIP_VERIFY}" == "false" ]]; then
  run_step "Verifying setup" bash "${SCRIPT_DIR}/06-verify-setup.sh"
else
  echo "Skipping verification (--skip-verify)"
fi

cat <<EOF

Setup complete.

Next manual steps:
1. Open Hammerspoon.
2. Grant Accessibility, Input Monitoring, and Microphone permissions.
3. Reload Hammerspoon config.
EOF
