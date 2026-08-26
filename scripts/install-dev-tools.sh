#!/usr/bin/env bash
set -euo pipefail

# ==============================================================================
# Bifrost Developer Tooling Installer
# Builds and installs `bifrost-runner` for local testing & interactive emulation
# ==============================================================================

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
APP_DIR="$(cd "${SCRIPT_DIR}/.." && pwd)"

echo "==> Checking prerequisites..."
if ! command -v cargo >/dev/null 2>&1; then
    echo "ERROR: Rust / Cargo is required to build bifrost-runner."
    echo "Install Rust via https://rustup.rs/ and retry."
    exit 1
fi

mkdir -p "${APP_DIR}/bin"

SIBLING_BIFROST="${APP_DIR}/../bifrost"

if [ -d "${SIBLING_BIFROST}/crates/bifrost-app-runner" ]; then
    echo "==> Found local Bifrost workspace at ${SIBLING_BIFROST}. Building bifrost-runner..."
    (
        cd "${SIBLING_BIFROST}"
        cargo build --release --bin bifrost-runner
    )
    cp "${SIBLING_BIFROST}/target/release/bifrost-runner" "${APP_DIR}/bin/bifrost-runner"
    chmod +x "${APP_DIR}/bin/bifrost-runner"
    echo "==> Successfully installed bifrost-runner to ${APP_DIR}/bin/bifrost-runner"
else
    echo "==> Sibling workspace not found. Installing bifrost-runner via cargo install..."
    cargo install --git https://github.com/bifrost-bbs/bifrost.git bifrost-app-runner --bin bifrost-runner --root "${APP_DIR}"
    echo "==> Successfully installed bifrost-runner to ${APP_DIR}/bin/bifrost-runner"
fi

echo "==> You can now run your app locally using: ./scripts/dev.sh"
