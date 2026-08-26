#!/usr/bin/env bash
set -euo pipefail

# ==============================================================================
# Bifrost App Local Development Runner
# Launches the interactive terminal emulator with sandboxed Lua host APIs
# ==============================================================================

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
APP_DIR="$(cd "${SCRIPT_DIR}/.." && pwd)"

RUNNER=""

if [ -x "${APP_DIR}/bin/bifrost-runner" ]; then
    RUNNER="${APP_DIR}/bin/bifrost-runner"
elif command -v bifrost-runner >/dev/null 2>&1; then
    RUNNER="$(command -v bifrost-runner)"
elif [ -x "${APP_DIR}/../bifrost/target/release/bifrost-runner" ]; then
    RUNNER="${APP_DIR}/../bifrost/target/release/bifrost-runner"
else
    echo "==> bifrost-runner not found. Installing now..."
    "${SCRIPT_DIR}/install-dev-tools.sh"
    RUNNER="${APP_DIR}/bin/bifrost-runner"
fi

echo "==> Launching Bifrost App Runner for: ${APP_DIR}"
exec "${RUNNER}" "${APP_DIR}" "$@"
