#!/bin/bash
set -e

APP_NAME="DropVault"
BUILD_DIR=".build"
APP_BUNDLE="$APP_NAME.app"

echo "=== Building $APP_NAME ==="
swift build -c release 2>&1

echo ""
echo "=== Creating app bundle ==="
rm -rf "$APP_BUNDLE"
mkdir -p "$APP_BUNDLE/Contents/MacOS"
mkdir -p "$APP_BUNDLE/Contents/Resources"

cp "$BUILD_DIR/release/$APP_NAME" "$APP_BUNDLE/Contents/MacOS/$APP_NAME"
cp Resources/Info.plist "$APP_BUNDLE/Contents/"

# Copy app icon if available
if [ -f "Resources/AppIcon.icns" ]; then
    cp Resources/AppIcon.icns "$APP_BUNDLE/Contents/Resources/AppIcon.icns"
fi

echo ""
echo "=== Build complete ==="
echo "App bundle: $APP_BUNDLE"
echo ""
echo "Run with:  open $APP_BUNDLE"
echo "   or:     ./$APP_BUNDLE/Contents/MacOS/$APP_NAME"
