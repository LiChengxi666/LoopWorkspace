#!/usr/bin/env bash
set -euo pipefail

# Switch & build Loop variants:
#   ./build-variant.sh virtual  [install]   -> Loop Virtual (com.UL8G98GU73.loopvirtual, built-in simulators)
#   ./build-variant.sh hardware [install]   -> Loop         (com.UL8G98GU73.loopkit, real hardware pumps)

ROOT="$(cd "$(dirname "$0")" && pwd)"
VARIANT="${1:-virtual}"
ACTION="${2:-build}"
DEVICE_UDID="${DEVICE_UDID:-00008150-001179E01169401C}"
DEVICECTL_ID="${DEVICECTL_ID:-686865D9-FE1F-5AAA-AEE5-962DF95BF7A2}"

case "$VARIANT" in
  virtual)
    echo '#include "LoopConfigVirtual.xcconfig"' > "$ROOT/LoopConfigOverride.xcconfig"
    BUNDLE_ID="com.UL8G98GU73.loopvirtual"
    DERIVED="$ROOT/.derived-virtual"
    APP_NAME="Loop Virtual.app"
    ;;
  hardware)
    echo '#include "LoopConfigHardware.xcconfig"' > "$ROOT/LoopConfigOverride.xcconfig"
    BUNDLE_ID="com.UL8G98GU73.loopkit"
    DERIVED="$ROOT/.derived-hardware"
    APP_NAME="Loop.app"
    ;;
  *)
    echo "Usage: $0 [virtual|hardware] [build|install]" >&2
    exit 1
    ;;
esac

echo "=== Building Loop ($VARIANT, bundle=$BUNDLE_ID) for device $DEVICE_UDID ==="
xcodebuild \
  -workspace "$ROOT/LoopWorkspace.xcworkspace" \
  -scheme "LoopWorkspace" \
  -configuration Debug \
  -destination "id=$DEVICE_UDID" \
  -derivedDataPath "$DERIVED" \
  -allowProvisioningUpdates \
  build

APP_PATH=$(find "$DERIVED/Build/Products/Debug-iphoneos" -maxdepth 1 -name "*.app" | head -n 1)
echo "Built app: $APP_PATH"

if [ "$ACTION" = "install" ]; then
  ACTUAL_BUNDLE_ID=$(/usr/libexec/PlistBuddy -c "Print :CFBundleIdentifier" "$APP_PATH/Info.plist")
  echo "=== Installing $ACTUAL_BUNDLE_ID onto connected iPhone ($DEVICECTL_ID) ==="
  xcrun devicectl device install app --device "$DEVICECTL_ID" "$APP_PATH"
  echo "=== Installed! Launching $ACTUAL_BUNDLE_ID ==="
  xcrun devicectl device process launch --device "$DEVICECTL_ID" "$ACTUAL_BUNDLE_ID" || true
fi
