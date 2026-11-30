#!/bin/sh
# Checks a finished release DMG before anything is published.
#
# Usage: verify-release.sh <dmg> <expected marketing version> <expected build number> <expected plugin version>
#
# Verifies: the DMG is notarized and stapled, Gatekeeper accepts it, and the app inside carries the
# expected CFBundleShortVersionString and CFBundleVersion (a wrong number would break update order), and the
# packed Stream Deck plugin carries the expected manifest version (otherwise the app can't tell an installed
# plugin is older; issue #64), the app contains the Help Book with its search index (issue #4), and the signed app carries the Apple Events and audio-input entitlements.
set -eu

USAGE="usage: verify-release.sh <dmg> <version> <build> <plugin version>"
DMG="${1:?${USAGE}}"
VERSION="${2:?${USAGE}}"
BUILD="${3:?${USAGE}}"
PLUGIN_VERSION="${4:?${USAGE}}"

[ -f "${DMG}" ] || { echo "error: ${DMG} not found" >&2; exit 1; }

xcrun stapler validate "${DMG}"
spctl --assess --type open --context context:primary-signature --verbose=2 "${DMG}"

MOUNT="$(mktemp -d "${TMPDIR:-/tmp}/verify-release.XXXXXX")"
cleanup() { hdiutil detach "${MOUNT}" -quiet 2>/dev/null || true; rmdir "${MOUNT}" 2>/dev/null || true; }
trap cleanup EXIT
hdiutil attach "${DMG}" -nobrowse -readonly -mountpoint "${MOUNT}" -quiet

APP="$(ls -d "${MOUNT}"/*.app | head -n 1)"
[ -d "${APP}" ] || { echo "error: no .app inside ${DMG}" >&2; exit 1; }
PLIST="${APP}/Contents/Info.plist"
GOT_VERSION="$(/usr/libexec/PlistBuddy -c 'Print :CFBundleShortVersionString' "${PLIST}")"
GOT_BUILD="$(/usr/libexec/PlistBuddy -c 'Print :CFBundleVersion' "${PLIST}")"

[ "${GOT_VERSION}" = "${VERSION}" ] || { echo "error: app version ${GOT_VERSION}, expected ${VERSION}" >&2; exit 1; }
[ "${GOT_BUILD}" = "${BUILD}" ] || { echo "error: app build ${GOT_BUILD}, expected ${BUILD}" >&2; exit 1; }

PLUGIN_ZIP="${APP}/Contents/Resources/com.eklynx.sound.defeedback.streamDeckPlugin"
[ -f "${PLUGIN_ZIP}" ] || { echo "error: no Stream Deck plugin in ${APP}" >&2; exit 1; }
# `streamdeck pack` minifies the manifest, so parse it as JSON rather than matching lines.
GOT_PLUGIN="$(unzip -p "${PLUGIN_ZIP}" 'com.eklynx.sound.defeedback.sdPlugin/manifest.json' \
    | plutil -extract Version raw -o - -)"
[ "${GOT_PLUGIN}" = "${PLUGIN_VERSION}" ] || { echo "error: plugin version ${GOT_PLUGIN}, expected ${PLUGIN_VERSION}" >&2; exit 1; }
HELP_INDEX="${APP}/Contents/Resources/DeFeedbackHost.help/Contents/Resources/en.lproj/search.helpindex"
[ -s "${HELP_INDEX}" ] || { echo "error: no Help Book (with its search index) in ${APP}" >&2; exit 1; }
codesign --verify --deep --strict --verbose=2 "${APP}"

# The signed app must carry the entitlements it can't work without. CI builds unsigned and the DMG step signs, so a
# missing one is easy to ship unnoticed: without Apple Events macOS never asks for the Automation permission.
ENTITLEMENTS_FILE="$(mktemp "${TMPDIR:-/tmp}/verify-entitlements.XXXXXX")"
trap 'rm -f "${ENTITLEMENTS_FILE}"; cleanup' EXIT
codesign -d --entitlements - --xml "${APP}" > "${ENTITLEMENTS_FILE}" 2>/dev/null || true
for key in com.apple.security.automation.apple-events com.apple.security.device.audio-input; do
    # PlistBuddy, not plutil: plutil reads the dots in these key names as nested keys.
    GOT="$(/usr/libexec/PlistBuddy -c "Print :${key}" "${ENTITLEMENTS_FILE}" 2>/dev/null || true)"
    [ "${GOT}" = "true" ] || { echo "error: the signed app lacks the ${key} entitlement" >&2; exit 1; }
done

echo "Verified ${DMG}: version ${GOT_VERSION}, build ${GOT_BUILD}, plugin ${GOT_PLUGIN}."
