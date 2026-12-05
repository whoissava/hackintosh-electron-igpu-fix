#!/bin/bash
# Creates a clickable macOS app that launches an Electron app with GPU acceleration disabled.
# Usage: ./create-launcher.sh [AppName] ["flags"]

set -e

APP_NAME="${1:-Discord}"
FLAGS="${2:---disable-gpu --disable-gpu-compositing}"

SRC="/Applications/$APP_NAME.app"
if [ ! -d "$SRC" ]; then
  echo "App not found: $SRC"
  exit 1
fi

SLUG=$(echo "$APP_NAME" | tr -cd '[:alnum:]')
APP="$HOME/Applications/$APP_NAME GPU off.app"

rm -rf "$APP"
mkdir -p "$APP/Contents/MacOS" "$APP/Contents/Resources"

cat > "$APP/Contents/MacOS/launcher" <<EOF
#!/bin/bash
pkill -x "$APP_NAME" 2>/dev/null
sleep 1
open -a "$APP_NAME" --args $FLAGS
EOF
chmod +x "$APP/Contents/MacOS/launcher"

cat > "$APP/Contents/Info.plist" <<EOF
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
  <key>CFBundleExecutable</key><string>launcher</string>
  <key>CFBundleIdentifier</key><string>local.gpuoff.$SLUG</string>
  <key>CFBundleName</key><string>$APP_NAME GPU off</string>
  <key>CFBundleIconFile</key><string>icon</string>
  <key>CFBundlePackageType</key><string>APPL</string>
</dict>
</plist>
EOF

# Copy the icon from the installed app (nothing is bundled in this repo)
ICON=$(defaults read "$SRC/Contents/Info" CFBundleIconFile 2>/dev/null || true)
if [ -n "$ICON" ]; then
  case "$ICON" in *.icns) ;; *) ICON="$ICON.icns" ;; esac
  cp "$SRC/Contents/Resources/$ICON" "$APP/Contents/Resources/icon.icns" 2>/dev/null || true
fi

touch "$APP"
echo "Created: $APP"
echo "Drag it into the Dock and use it instead of the regular $APP_NAME."
