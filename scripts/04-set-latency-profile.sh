#!/usr/bin/env bash
set -euo pipefail

if [[ $# -ne 1 ]]; then
  echo "Usage: $0 <fast|balanced|accurate>"
  exit 1
fi

PROFILE="$1"
REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
TEMPLATE="${REPO_ROOT}/hammerspoon/init.lua"

if [[ ! -f "${TEMPLATE}" ]]; then
  echo "Template not found: ${TEMPLATE}"
  exit 1
fi

case "${PROFILE}" in
  fast)
    DELAY="0.05"
    THREADS="8"
    BEAM="1"
    BEST_OF="1"
    NO_FALLBACK="true"
    ;;
  balanced)
    DELAY="0.08"
    THREADS="8"
    BEAM="2"
    BEST_OF="2"
    NO_FALLBACK="false"
    ;;
  accurate)
    DELAY="0.12"
    THREADS="6"
    BEAM="5"
    BEST_OF="5"
    NO_FALLBACK="false"
    ;;
  *)
    echo "Invalid profile: ${PROFILE}"
    echo "Use one of: fast, balanced, accurate"
    exit 1
    ;;
esac

replace_setting() {
  local key="$1"
  local value="$2"
  sed -i '' -E "s|^local ${key} = .*|local ${key} = ${value}|" "${TEMPLATE}"
}

replace_setting "transcriptionDelaySeconds" "${DELAY}"
replace_setting "whisperThreads" "${THREADS}"
replace_setting "beamSize" "${BEAM}"
replace_setting "bestOf" "${BEST_OF}"
replace_setting "useNoFallback" "${NO_FALLBACK}"

echo "Applied latency profile '${PROFILE}' to ${TEMPLATE}"
echo "Now run: ./scripts/05-install-hammerspoon-config.sh"
