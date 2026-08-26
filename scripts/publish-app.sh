#!/usr/bin/env bash
set -euo pipefail

# ==============================================================================
# Bifrost App Publishing & Catalog Submission Automation
# Generates catalog metadata from manifest.toml and submits a PR to app-catalog
# ==============================================================================

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
APP_DIR="$(cd "${SCRIPT_DIR}/.." && pwd)"
MANIFEST_FILE="${APP_DIR}/manifest.toml"

if [ ! -f "${MANIFEST_FILE}" ]; then
    echo "ERROR: manifest.toml not found at ${MANIFEST_FILE}"
    exit 1
fi

echo "==> Reading application metadata from manifest.toml..."

# Extract fields from manifest.toml
APP_ID=$(grep -E '^\s*id\s*=' "${MANIFEST_FILE}" | head -n1 | cut -d'=' -f2 | tr -d ' "' | tr -d "'")
APP_NAME=$(grep -E '^\s*name\s*=' "${MANIFEST_FILE}" | head -n1 | cut -d'=' -f2 | sed -e 's/^[[:space:]]*["'\'']//' -e 's/["'\''][[:space:]]*$//')
APP_DESC=$(grep -E '^\s*description\s*=' "${MANIFEST_FILE}" | head -n1 | cut -d'=' -f2 | sed -e 's/^[[:space:]]*["'\'']//' -e 's/["'\''][[:space:]]*$//')
APP_AUTHOR=$(grep -E '^\s*author\s*=' "${MANIFEST_FILE}" | head -n1 | cut -d'=' -f2 | sed -e 's/^[[:space:]]*["'\'']//' -e 's/["'\''][[:space:]]*$//')
APP_VERSION=$(grep -E '^\s*version\s*=' "${MANIFEST_FILE}" | head -n1 | cut -d'=' -f2 | tr -d ' "' | tr -d "'")
APP_CATEGORY=$(grep -E '^\s*category\s*=' "${MANIFEST_FILE}" | head -n1 | cut -d'=' -f2 | tr -d ' "' | tr -d "'" || echo "utilities")
APP_ICON=$(grep -E '^\s*icon\s*=' "${MANIFEST_FILE}" | head -n1 | cut -d'=' -f2 | sed -e 's/^[[:space:]]*["'\'']//' -e 's/["'\''][[:space:]]*$//' || echo "📦")

if [ -z "${APP_ID}" ] || [ -z "${APP_VERSION}" ]; then
    echo "ERROR: Missing required 'id' or 'version' in manifest.toml"
    exit 1
fi

# Detect repository URL
REPO_URL=""
if git -C "${APP_DIR}" remote get-url origin >/dev/null 2>&1; then
    REPO_URL=$(git -C "${APP_DIR}" remote get-url origin | sed -e 's/\.git$//' -e 's|^git@github.com:|https://github.com/|')
fi

if [ -z "${REPO_URL}" ]; then
    REPO_URL="https://github.com/bifrost-bbs/app-${APP_ID}"
fi

TAG="v${APP_VERSION}"
NOW_ISO=$(date -u +"%Y-%m-%dT%H:%M:%SZ")
TARBALL_URL="${REPO_URL}/archive/refs/tags/${TAG}.tar.gz"

echo "--------------------------------------------------"
echo "App ID:        ${APP_ID}"
echo "Name:          ${APP_NAME}"
echo "Version:       ${APP_VERSION} (Tag: ${TAG})"
echo "Author:        ${APP_AUTHOR}"
echo "Category:      ${APP_CATEGORY}"
echo "Icon:          ${APP_ICON}"
echo "Repository:    ${REPO_URL}"
echo "Tarball URL:   ${TARBALL_URL}"
echo "--------------------------------------------------"

# Check for git tag in current repo
if [ -d "${APP_DIR}/.git" ]; then
    if ! git -C "${APP_DIR}" rev-parse "${TAG}" >/dev/null 2>&1; then
        echo "==> Creating git tag ${TAG} in current repo..."
        git -C "${APP_DIR}" tag -a "${TAG}" -m "Release ${TAG}" || true
        echo "==> Push tags using: git push origin ${TAG}"
    fi
fi

# Locate or clone app-catalog
CATALOG_DIR="${APP_DIR}/../app-catalog"
if [ ! -d "${CATALOG_DIR}" ]; then
    echo "==> Sibling app-catalog directory not found. Cloning to /tmp/bifrost-app-catalog..."
    CATALOG_DIR="/tmp/bifrost-app-catalog"
    rm -rf "${CATALOG_DIR}"
    gh repo clone bifrost-bbs/app-catalog "${CATALOG_DIR}"
fi

CATALOG_JSON="${CATALOG_DIR}/catalog.json"

if [ ! -f "${CATALOG_JSON}" ]; then
    echo "ERROR: catalog.json not found in ${CATALOG_DIR}"
    exit 1
fi

echo "==> Updating catalog.json with ${APP_ID} v${APP_VERSION}..."

python3 - <<EOF
import json
import os

catalog_file = "${CATALOG_JSON}"
with open(catalog_file, "r") as f:
    data = json.load(f)

app_id = "${APP_ID}"
version = "${APP_VERSION}"
tag = "${TAG}"
tarball_url = "${TARBALL_URL}"
now_iso = "${NOW_ISO}"

new_release = {
    "version": version,
    "tag": tag,
    "published_at": now_iso,
    "min_bifrost_version": "0.1.0",
    "tarball_url": tarball_url,
    "changelog": f"Release {tag} for Bifrost MeshBBS."
}

existing_app = None
for app in data.get("apps", []):
    if app.get("id") == app_id:
        existing_app = app
        break

if existing_app:
    existing_app["name"] = "${APP_NAME}"
    existing_app["author"] = "${APP_AUTHOR}"
    existing_app["description"] = "${APP_DESC}"
    existing_app["category"] = "${APP_CATEGORY}"
    existing_app["repository"] = "${REPO_URL}"
    existing_app["latest_version"] = version
    existing_app["latest_tag"] = tag
    existing_app["icon"] = "${APP_ICON}"
    
    # Check if release exists
    releases = existing_app.get("releases", [])
    rel_found = False
    for r in releases:
        if r.get("version") == version:
            r.update(new_release)
            rel_found = True
            break
    if not rel_found:
        releases.insert(0, new_release)
    existing_app["releases"] = releases
else:
    data["apps"].append({
        "id": app_id,
        "name": "${APP_NAME}",
        "author": "${APP_AUTHOR}",
        "description": "${APP_DESC}",
        "category": "${APP_CATEGORY}",
        "repository": "${REPO_URL}",
        "latest_version": version,
        "latest_tag": tag,
        "icon": "${APP_ICON}",
        "releases": [new_release]
    })

data["updated_at"] = now_iso

with open(catalog_file, "w") as f:
    json.dump(data, f, indent=2)

print("==> catalog.json updated successfully!")
EOF

echo "==> Done! Review ${CATALOG_JSON} and submit your Pull Request to bifrost-bbs/app-catalog."
