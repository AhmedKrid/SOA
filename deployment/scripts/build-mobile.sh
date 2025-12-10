#!/bin/bash

# PartySnap Mobile Build Script

echo "================================"
echo "Building PartySnap Mobile App"
echo "================================"

# Navigate to frontend directory
cd "$(dirname "$0")/../frontend" || exit

# Get Flutter dependencies
echo "Getting Flutter dependencies..."
flutter pub get

# Run code generation if needed
echo "Running code generation..."
flutter pub run build_runner build --delete-conflicting-outputs

# Clean previous builds
echo "Cleaning previous builds..."
flutter clean
flutter pub get

# Build for Android
echo "Building Android APK..."
flutter build apk --release

# Build for iOS (macOS only)
if [[ "$OSTYPE" == "darwin"* ]]; then
    echo "Building iOS app..."
    flutter build ios --release
fi

# Check if build was successful
if [ -f "build/app/outputs/flutter-apk/app-release.apk" ]; then
    echo "================================"
    echo "Android build successful!"
    echo "APK: build/app/outputs/flutter-apk/app-release.apk"
    echo "================================"
else
    echo "================================"
    echo "Build failed!"
    echo "================================"
    exit 1
fi
