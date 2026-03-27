#!/bin/bash
set -e

cd "$(dirname "$0")/.."

swift build -c release

APP_NAME="ClaudeLight"
BUILD_DIR="build"
APP_DIR="$BUILD_DIR/$APP_NAME.app/Contents"

rm -rf "$BUILD_DIR"
mkdir -p "$APP_DIR/MacOS"

cp .build/release/ClaudeLight "$APP_DIR/MacOS/"

cat > "$APP_DIR/Info.plist" << 'PLIST'
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0"><dict>
  <key>CFBundleIdentifier</key><string>com.ailab.claudelight</string>
  <key>CFBundleName</key><string>ClaudeLight</string>
  <key>CFBundleExecutable</key><string>ClaudeLight</string>
  <key>CFBundleVersion</key><string>1.0.0</string>
  <key>CFBundleShortVersionString</key><string>1.0.0</string>
  <key>LSUIElement</key><true/>
  <key>LSMinimumSystemVersion</key><string>13.0</string>
</dict></plist>
PLIST

echo "Built $BUILD_DIR/$APP_NAME.app"
