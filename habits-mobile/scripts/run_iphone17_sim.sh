#!/bin/bash
set -euo pipefail

REPO_ROOT="$(git -C "$(dirname "$0")" rev-parse --show-toplevel 2>/dev/null || true)"
if [[ -z "$REPO_ROOT" ]]; then
  REPO_ROOT="$(cd "$(dirname "$0")/.." && pwd)"
fi

WORKSPACE="$REPO_ROOT/Habits.xcworkspace"
SCHEME="${SCHEME:-Habits_Debug}"
DEVICE_NAME="${DEVICE_NAME:-iPhone 17}"
DERIVED_DATA="$REPO_ROOT/.build/DerivedData"

if [[ ! -d "$WORKSPACE" ]]; then
  echo "Workspace not found at $WORKSPACE" >&2
  exit 1
fi

UDID=$(xcrun simctl list devices available | grep -F "$DEVICE_NAME (" | head -n1 | awk -F '[()]' '{print $2}')
if [[ -z "$UDID" ]]; then
  echo "No available simulator found for: $DEVICE_NAME" >&2
  echo "Available devices:" >&2
  xcrun simctl list devices available >&2
  exit 1
fi

open -a Simulator >/dev/null 2>&1 || true
xcrun simctl boot "$UDID" >/dev/null 2>&1 || true
xcrun simctl bootstatus "$UDID" -b

xcodebuild \
  -workspace "$WORKSPACE" \
  -scheme "$SCHEME" \
  -destination "id=$UDID" \
  -configuration Debug \
  -derivedDataPath "$DERIVED_DATA" \
  build

APP_PATH=$(find "$DERIVED_DATA/Build/Products" -maxdepth 3 -type d -name "*.app" -path "*iphonesimulator*" | head -n1)
if [[ -z "$APP_PATH" ]]; then
  echo "No .app found under $DERIVED_DATA/Build/Products" >&2
  exit 1
fi

BUNDLE_ID=$(/usr/libexec/PlistBuddy -c "Print :CFBundleIdentifier" "$APP_PATH/Info.plist")
if [[ -z "$BUNDLE_ID" ]]; then
  echo "Failed to read CFBundleIdentifier from $APP_PATH/Info.plist" >&2
  exit 1
fi

xcrun simctl install "$UDID" "$APP_PATH"
xcrun simctl launch "$UDID" "$BUNDLE_ID"

echo "Launched $BUNDLE_ID on $DEVICE_NAME ($UDID)"
