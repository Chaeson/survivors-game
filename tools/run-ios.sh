#!/bin/bash
set -euo pipefail

PROJECT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$PROJECT_DIR"
DEVICE_ID="${1:-${IOS_DEVICE_ID:-}}"
TEAM_ID="${IOS_TEAM_ID:-94X56XRSCU}"
GODOT_BIN="${GODOT_BIN:-godot}"

if [[ -z "$DEVICE_ID" ]]; then
  echo 'Usage: ./tools/run-ios.sh <iPhone UDID>' >&2
  xcrun devicectl list devices
  exit 2
fi
if [[ ! -f '.build-tools/templates/ios.zip' ]]; then
  echo 'Missing Godot 4.7 iOS template. See README.md for setup.' >&2
  exit 2
fi
mkdir -p build/ios
touch build/.gdignore
"$GODOT_BIN" --headless --path . --editor --import --quit
"$GODOT_BIN" --headless --path . --export-debug iOS build/ios/NightfallSurvivors.zip
python3 tools/finalize_ios.py
xcodebuild -project build/ios/NightfallSurvivors.xcodeproj \
  -scheme NightfallSurvivors -configuration Debug \
  -destination "id=$DEVICE_ID" -derivedDataPath build/DerivedData \
  -allowProvisioningUpdates -allowProvisioningDeviceRegistration \
  "DEVELOPMENT_TEAM=$TEAM_ID" CODE_SIGN_STYLE=Automatic build
APP_PATH="$PROJECT_DIR/build/DerivedData/Build/Products/Debug-iphoneos/NightfallSurvivors.app"
xcrun devicectl device install app --device "$DEVICE_ID" "$APP_PATH"
xcrun devicectl device process launch --device "$DEVICE_ID" --terminate-existing com.chaeson.nightfallsurvivors
