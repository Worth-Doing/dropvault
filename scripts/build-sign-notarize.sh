#!/bin/bash
set -e

# ─── Configuration ───────────────────────────────────────────────────────────
APP_NAME="DropVault"
BUNDLE_ID="com.dropvault.app"
VERSION="2.0.0"
SIGNING_IDENTITY="Developer ID Application: Simon-Pierre Boucher (3YM54G49SN)"
TEAM_ID="3YM54G49SN"
APPLE_ID="spbou4@icloud.com"
APP_PASSWORD="kmnu-cmfc-txwl-deuy"

BUILD_DIR=".build"
APP_BUNDLE="${APP_NAME}.app"
DMG_NAME="${APP_NAME}-${VERSION}.dmg"
ENTITLEMENTS="Resources/DropVault.entitlements"
ICNS_FILE="Resources/AppIcon.icns"
INFO_PLIST="Resources/Info.plist"

# ─── Step 1: Build release binary ───────────────────────────────────────────
echo ""
echo "══════════════════════════════════════════════════════════"
echo "  Step 1/6: Building ${APP_NAME} (release)"
echo "══════════════════════════════════════════════════════════"
swift build -c release 2>&1
echo "  Build OK"

# ─── Step 2: Create .app bundle ─────────────────────────────────────────────
echo ""
echo "══════════════════════════════════════════════════════════"
echo "  Step 2/6: Creating .app bundle"
echo "══════════════════════════════════════════════════════════"
rm -rf "${APP_BUNDLE}"
mkdir -p "${APP_BUNDLE}/Contents/MacOS"
mkdir -p "${APP_BUNDLE}/Contents/Resources"

cp "${BUILD_DIR}/release/${APP_NAME}" "${APP_BUNDLE}/Contents/MacOS/${APP_NAME}"
cp "${INFO_PLIST}" "${APP_BUNDLE}/Contents/"
cp "${ICNS_FILE}" "${APP_BUNDLE}/Contents/Resources/AppIcon.icns"

# Add CFBundleIconFile to Info.plist
/usr/libexec/PlistBuddy -c "Delete :CFBundleIconFile" "${APP_BUNDLE}/Contents/Info.plist" 2>/dev/null || true
/usr/libexec/PlistBuddy -c "Add :CFBundleIconFile string AppIcon" "${APP_BUNDLE}/Contents/Info.plist"

echo "  Bundle created: ${APP_BUNDLE}"

# ─── Step 3: Code sign ──────────────────────────────────────────────────────
echo ""
echo "══════════════════════════════════════════════════════════"
echo "  Step 3/6: Code signing"
echo "══════════════════════════════════════════════════════════"
codesign --force --options runtime \
    --entitlements "${ENTITLEMENTS}" \
    --sign "${SIGNING_IDENTITY}" \
    --timestamp \
    "${APP_BUNDLE}"

echo "  Verifying signature..."
codesign --verify --deep --strict --verbose=2 "${APP_BUNDLE}" 2>&1
echo "  Signature OK"

# ─── Step 4: Create DMG ─────────────────────────────────────────────────────
echo ""
echo "══════════════════════════════════════════════════════════"
echo "  Step 4/6: Creating DMG"
echo "══════════════════════════════════════════════════════════"
rm -f "${DMG_NAME}"

# Create a temporary DMG directory with app + symlink to Applications
DMG_STAGING="/tmp/dmg-staging-${APP_NAME}"
rm -rf "${DMG_STAGING}"
mkdir -p "${DMG_STAGING}"
cp -R "${APP_BUNDLE}" "${DMG_STAGING}/"
ln -s /Applications "${DMG_STAGING}/Applications"

hdiutil create \
    -volname "${APP_NAME}" \
    -srcfolder "${DMG_STAGING}" \
    -ov \
    -format UDZO \
    "${DMG_NAME}"

rm -rf "${DMG_STAGING}"

# Sign the DMG too
codesign --force --sign "${SIGNING_IDENTITY}" --timestamp "${DMG_NAME}"
echo "  DMG created: ${DMG_NAME}"

# ─── Step 5: Notarize ───────────────────────────────────────────────────────
echo ""
echo "══════════════════════════════════════════════════════════"
echo "  Step 5/6: Submitting for notarization"
echo "══════════════════════════════════════════════════════════"
xcrun notarytool submit "${DMG_NAME}" \
    --apple-id "${APPLE_ID}" \
    --team-id "${TEAM_ID}" \
    --password "${APP_PASSWORD}" \
    --wait

# ─── Step 6: Staple ─────────────────────────────────────────────────────────
echo ""
echo "══════════════════════════════════════════════════════════"
echo "  Step 6/6: Stapling notarization ticket"
echo "══════════════════════════════════════════════════════════"
xcrun stapler staple "${DMG_NAME}"

echo ""
echo "══════════════════════════════════════════════════════════"
echo "  SUCCESS"
echo "══════════════════════════════════════════════════════════"
echo ""
echo "  App:    ${APP_BUNDLE}"
echo "  DMG:    ${DMG_NAME} (signed + notarized)"
echo ""
echo "  Distribute: ${DMG_NAME}"
echo ""
