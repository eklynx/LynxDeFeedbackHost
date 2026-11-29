#!/bin/sh
# Writes the entitlements the DMG's app is signed with (called by create-dmg.sh).
#
# Usage: write-entitlements.sh <Xcode .xcent file, or empty> <output .plist>
#
# - With an `.xcent` (a local archive, where Xcode signed the app and wrote the entitlements it derived from the
#   build settings): start from it, minus get-task-allow, which notarization rejects.
# - Without one (CI archives with CODE_SIGNING_ALLOWED=NO, so Xcode writes none): start empty.
# - Either way the entitlements the app can't work without are made sure of: audio input, and Apple Events (the
#   shutdown command; under the hardened runtime macOS silently refuses Automation without it and never shows the
#   permission prompt). scripts/ci/verify-release.sh fails a release whose signed app lacks them.
set -eu

[ $# -eq 2 ] || { echo "usage: write-entitlements.sh <xcent or empty> <output plist>" >&2; exit 1; }
XCENT="$1"
OUT="$2"
PLISTBUDDY=/usr/libexec/PlistBuddy

rm -f "${OUT}"
if [ -n "${XCENT}" ] && [ -f "${XCENT}" ]; then
    cp "${XCENT}" "${OUT}"
    "${PLISTBUDDY}" -c "Delete :com.apple.security.get-task-allow" "${OUT}" 2>/dev/null || true
fi
for key in com.apple.security.device.audio-input com.apple.security.automation.apple-events; do
    "${PLISTBUDDY}" -c "Delete :${key}" "${OUT}" >/dev/null 2>&1 || true
    "${PLISTBUDDY}" -c "Add :${key} bool true" "${OUT}" >/dev/null
done
