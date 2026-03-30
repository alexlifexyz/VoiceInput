#!/bin/bash
set -e

BUNDLE_ID="com.user.VoiceInput"
APP_NAME="VoiceInput"
BUILD_DIR=".build/release"
APP_BUNDLE="$BUILD_DIR/$APP_NAME.app"
INSTALL_DIR="$HOME/Applications"

echo "🔨 Building VoiceInput..."

# Try to build with swift
if ! swift build -c release 2>&1; then
    echo "❌ Swift build failed. Trying alternative approach..."

    # Create app bundle structure manually
    mkdir -p "$APP_BUNDLE/Contents/MacOS"
    mkdir -p "$APP_BUNDLE/Contents/Resources"

    # Copy Info.plist
    cp Sources/VoiceInput/Resources/Info.plist "$APP_BUNDLE/Contents/"

    echo "⚠️  Manual app bundle created at $APP_BUNDLE"
    echo "Note: You need to compile the Swift code separately and place the executable at:"
    echo "  $APP_BUNDLE/Contents/MacOS/$APP_NAME"
    exit 1
fi

echo "✓ Build complete"
echo "App bundle: $APP_BUNDLE"

# Install
if [ "$1" = "install" ]; then
    echo "📦 Installing to $INSTALL_DIR..."
    mkdir -p "$INSTALL_DIR"
    rm -rf "$INSTALL_DIR/$APP_NAME.app"
    cp -r "$APP_BUNDLE" "$INSTALL_DIR/"
    codesign --force --deep --sign - "$INSTALL_DIR/$APP_NAME.app"
    echo "✓ Installed to $INSTALL_DIR/$APP_NAME.app"
fi
