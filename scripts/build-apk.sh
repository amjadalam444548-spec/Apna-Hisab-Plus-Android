#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT_DIR"

MODE="${1:-debug}"

echo "=== Building Apna Hisab Android APK (${MODE}) ==="
npm ci
npm run lint
npm run build
npx cap sync android

cd android
chmod +x ./gradlew

if [ "$MODE" = "release" ]; then
  if [ -z "${ANDROID_KEYSTORE_PATH:-}" ] || [ -z "${ANDROID_KEYSTORE_PASSWORD:-}" ] || [ -z "${ANDROID_KEY_ALIAS:-}" ] || [ -z "${ANDROID_KEY_PASSWORD:-}" ]; then
    echo "ERROR: Release signing environment variables are required (ANDROID_KEYSTORE_PATH, ANDROID_KEYSTORE_PASSWORD, ANDROID_KEY_ALIAS, ANDROID_KEY_PASSWORD)." >&2
    exit 1
  fi
  ./gradlew assembleRelease --no-daemon --stacktrace
  echo "Signed Release APK: android/app/build/outputs/apk/release/app-release.apk"
else
  ./gradlew assembleDebug --no-daemon --stacktrace
  echo "Debug APK: android/app/build/outputs/apk/debug/app-debug.apk"
fi
