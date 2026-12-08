#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT_DIR"

echo "=== Verifying Apna Hisab Android Project ==="

REQUIRED_FILES=(
  "package.json"
  "package-lock.json"
  "index.html"
  "tsconfig.json"
  "vite.config.ts"
  "capacitor.config.ts"
  "src/main.tsx"
  "src/App.tsx"
  "android/build.gradle.kts"
  "android/settings.gradle.kts"
  "android/gradle.properties"
  "android/gradlew"
  "android/gradle/wrapper/gradle-wrapper.properties"
  "android/gradle/wrapper/gradle-wrapper.jar"
  "android/app/build.gradle.kts"
  "android/app/src/main/AndroidManifest.xml"
  ".github/workflows/android.yml"
)

for file in "${REQUIRED_FILES[@]}"; do
  if [ ! -s "$file" ]; then
    echo "ERROR: Missing or empty required file: $file" >&2
    exit 1
  fi
done

echo "[1/4] TypeScript check..."
npm run lint

echo "[2/4] Production Vite build..."
npm run build

echo "[3/4] Capacitor Android sync..."
npx cap sync android

echo "[4/4] Checking Java / Android SDK toolchain..."
if command -v java >/dev/null 2>&1; then
  java -version
else
  echo "INFO: Java (JDK 21) not detected in this environment. Android Gradle compilation must run in GitHub Actions or locally with JDK 21 + Android SDK."
fi

if [ -n "${ANDROID_HOME:-}" ] || [ -n "${ANDROID_SDK_ROOT:-}" ]; then
  echo "INFO: Android SDK detected (${ANDROID_HOME:-$ANDROID_SDK_ROOT})."
else
  echo "INFO: ANDROID_HOME / ANDROID_SDK_ROOT is not set in this environment."
fi

echo "=== Verification completed successfully ==="
