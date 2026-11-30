#!/bin/sh
# Builds the Help Book and puts it into the app. Run by the "Build Help Book" phase of an archive (install-only,
# before "Create DMG" so the book is signed with the app). Spec: docs/help-spec.md (H4); source: help/.
#
# Usage:
#   scripts/build-help.sh [<resources-dir>]
#
# <resources-dir> defaults to the built app's Resources folder from the Xcode build environment
# ($TARGET_BUILD_DIR/$UNLOCALIZED_RESOURCES_FOLDER_PATH). The book is written to <resources-dir>/DeFeedbackHost.help.
# Needs node and npm (Xcode's phase adds Homebrew to PATH). Fails, so the archive fails, if the help doesn't build.
set -eu

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
export PATH="${PATH}:/opt/homebrew/bin:/usr/local/bin"

case "${1:-}" in
    -h|--help) sed -n '2,11p' "$0"; exit 0 ;;
esac

DEST="${1:-${TARGET_BUILD_DIR:-}/${UNLOCALIZED_RESOURCES_FOLDER_PATH:-}}"
[ -n "${1:-}" ] || [ -n "${TARGET_BUILD_DIR:-}" ] || { echo "error: no <resources-dir> and no Xcode build environment" >&2; exit 1; }
[ -d "${DEST}" ] || { echo "error: ${DEST} is not a folder" >&2; exit 1; }
command -v node >/dev/null 2>&1 || { echo "error: node is needed to build the help (brew install node)" >&2; exit 1; }

cd "${ROOT}/help"
[ -d node_modules ] || npm ci --no-audit --no-fund
OUT="${TARGET_TEMP_DIR:-${TMPDIR:-/tmp}}/help-build"
node build.mjs --book --out "${OUT}"

rm -rf "${DEST}/DeFeedbackHost.help"
ditto "${OUT}/DeFeedbackHost.help" "${DEST}/DeFeedbackHost.help"
test -f "${DEST}/DeFeedbackHost.help/Contents/Resources/en.lproj/index.html" || { echo "error: the Help Book has no index.html" >&2; exit 1; }
echo "Help Book installed in ${DEST}/DeFeedbackHost.help"
