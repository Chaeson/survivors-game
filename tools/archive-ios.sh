#!/bin/bash
# Only build and sign. App Store upload and review are separate actions.
set -euo pipefail
cd "$(dirname "$0")/.."

out="$PWD/build/appstore"
name=NightfallSurvivors
team="${IOS_TEAM_ID:-94X56XRSCU}"
godot="${GODOT_BIN:-godot}"
mkdir -p "$out/ios"
touch build/.gdignore
"$godot" --headless --path . --editor --import --quit
"$godot" --headless --path . --export-release iOS "$out/ios/$name.zip"
python3 tools/finalize_ios.py --release

archive="$out/$name.xcarchive"
xcodebuild -project "$out/ios/$name.xcodeproj" -scheme "$name" \
  -configuration Release -destination 'generic/platform=iOS' \
  -derivedDataPath "$out/DerivedData" -archivePath "$archive" \
  -allowProvisioningUpdates "DEVELOPMENT_TEAM=$team" CODE_SIGN_STYLE=Automatic archive

app="$archive/Products/Applications/$name.app"
codesign --verify --strict --deep "$app"
cmp "$out/ios/$name.pck" "$app/$name.pck"
plutil -lint "$app/PrivacyInfo.xcprivacy"
if plutil -extract GADApplicationIdentifier raw "$app/Info.plist" >/dev/null 2>&1 ||
   find "$app" \( -iname '*.storekit' -o -iname '*GoogleMobileAds*' \) | grep -q .; then
  echo "Paid build must not contain an ads SDK or store configuration" >&2
  exit 1
fi
echo "Archive ready: $archive"
