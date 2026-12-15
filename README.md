# Apna Hisab Plus (`com.apnahisabplus.app`) — Complete Production Android & GitHub Actions Project

Complete **Apna Hisab Plus** React + TypeScript + Vite + Capacitor Android project preserving the green-and-orange UI, original green-and-white shield logo, 10 languages (Urdu, English, Arabic, Hindi, Bengali, Turkish, Indonesian, Malay, French, Spanish), separate Savings vs Expense accounting, 6+2 accounting tools, Savings Map, JSON backup/restore, owner-only update management, Kotlin DSL Android Gradle build system, helper build scripts, and GitHub Actions APK/AAB workflows.

## Verified Stack & Build Versions

- **Application ID / Package**: `com.apnahisabplus.app`
- **Android Version**: `versionName "1.0.0.1"` · `versionCode 2`
- **Node.js**: `20.x`
- **React / Vite / TypeScript**: React `19.0.1` · Vite `8.x` · TypeScript `7.x`
- **Capacitor Android**: `@capacitor/core` / `@capacitor/android` / `@capacitor/cli` `^8.6.3`
- **JDK**: `17` (Temurin)
- **Gradle Wrapper**: `8.14.3` (`android/gradle/wrapper/gradle-wrapper.jar`)
- **Android Gradle Plugin (AGP)**: `8.13.0`
- **Kotlin Gradle Plugin**: `2.0.21`
- **Android SDK**: `compileSdk 35` · `targetSdk 35` · `minSdk 24`
- **Main Activity**: `android/app/src/main/java/com/apnahisabplus/app/MainActivity.kt`

---

## Helper Scripts (`scripts/`)

```bash
chmod +x scripts/*.sh
./scripts/verify-project.sh     # Verify required files, TypeScript, Vite build, and Capacitor sync
./scripts/build-apk.sh          # Build Debug APK (or `./scripts/build-apk.sh release` with signing env vars)
./scripts/build-aab.sh          # Build Signed Release AAB (requires keystore env vars)
```

---

## Step 1: Extract & Upload from Termux (Preserving Nested Folders)

Never move files out of `src/`, `public/`, `android/`, `scripts/`, or `.github/`. Keep `Apna-Hisab-Android-Project/` intact:

```bash
pkg update && pkg install -y git unzip
cd ~/storage/downloads
unzip -o Apna-Hisab-Android-Project.zip -d ~/
cd ~/Apna-Hisab-Android-Project

# Confirm nested directories are preserved
ls -la
ls -la android/app/src/main .github/workflows scripts src

# Upload cleanly to your GitHub repository (including hidden files like .github and .gitignore)
git init
git branch -M main
git add -A
git status
git commit -m "Complete Apna Hisab Android project"
git remote add origin https://github.com/<your-username>/<your-repo>.git
git push -u origin main
```

---

## Step 2: Generate a Release Keystore (`.jks`) — Required for Signed Release APK & AAB

**Never commit `.jks` keystores or passwords inside the repository or ZIP.** Choose either option:

**Option A — Included GitHub Actions Keystore Generator (`.github/workflows/generate-keystore.yml`)**:
1. Open GitHub repo → **Settings → Secrets and variables → Actions**.
2. Add temporary secrets `KEYSTORE_PASSWORD` and `KEY_PASSWORD` (recommended 16+ characters).
3. Go to **Actions → Generate Android Release Keystore → Run workflow**.
4. Download the `apna-hisab-release-keystore` artifact to obtain `apna-hisab-release.jks` (alias: `apnahisab`), back it up securely offline, and delete the workflow run artifact.

**Option B — Locally with `keytool` (JDK 17)**:
```bash
keytool -genkeypair -v -storetype JKS \
  -keystore apna-hisab-release.jks \
  -alias apnahisab \
  -keyalg RSA -keysize 4096 -sigalg SHA256withRSA -validity 10000
```

Encode `.jks` to single-line Base64:
- Linux / Termux / macOS: `base64 -w 0 apna-hisab-release.jks`
- PowerShell (Windows): `[Convert]::ToBase64String([IO.File]::ReadAllBytes("apna-hisab-release.jks"))`

Add all 4 secrets in **GitHub → Settings → Secrets and variables → Actions**:
- `ANDROID_KEYSTORE_BASE64`
- `ANDROID_KEYSTORE_PASSWORD`
- `ANDROID_KEY_ALIAS` (`apnahisab`)
- `ANDROID_KEY_PASSWORD`

---

## Step 3: Download APK & AAB from GitHub Actions

1. Open your GitHub repository → **Actions → Android APK & AAB Build**.
2. Wait for the workflow on `main` (or click **Run workflow**).
3. Download from **Artifacts**:
   - `apna-hisab-debug-apk` → `app-debug.apk` (always built)
   - `apna-hisab-release-apk` → signed `app-release.apk` (built when all 4 signing secrets exist)
   - `apna-hisab-release-aab` → signed `app-release.aab` (built when all 4 signing secrets exist, ready for Google Play Console)
4. When signing secrets are configured, the workflow also publishes the verified signed APK & AAB to your repository's **Releases** page.

---

## Local Build Commands (JDK 17 + Android SDK 35)

```bash
npm ci
npm run lint
npm run build
npx cap sync android
cd android
chmod +x ./gradlew
./gradlew assembleDebug
```

For local signed Release APK & AAB:
```bash
export ANDROID_KEYSTORE_PATH=/absolute/path/to/apna-hisab-release.jks
export ANDROID_KEYSTORE_PASSWORD="your-keystore-password"
export ANDROID_KEY_ALIAS="apnahisab"
export ANDROID_KEY_PASSWORD="your-key-password"
cd android
./gradlew assembleRelease bundleRelease
```
