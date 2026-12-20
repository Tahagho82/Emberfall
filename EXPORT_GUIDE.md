# Emberfall — Release Export Guide

`export_presets.cfg`, `res://assets/icon.svg`, `.gitignore` (`builds/`), and CLI scripts (`scripts/build_windows.ps1`, `scripts/build_android.ps1`) are already configured. Complete only the manual prerequisites below before exporting.

---

## 1. Install Godot 4 Export Templates *(Windows & Android)*
1. Open **Emberfall** in Godot **4.8.stable**.
2. Open **Editor → Manage Export Templates…**
3. Click **Download and Install** (matching your exact engine version).

---

## 2. Android Toolchain & Keystore *(Android Only)*
1. Install **OpenJDK 17**.
2. Install **Android SDK** (via Android Studio or Android Command-line Tools) with `platform-tools`, `build-tools`, and an API 34+ platform.
3. Generate a **Debug Keystore** *(or private Release Keystore for Google Play — never commit keystores to Git!)*:
   ```powershell
   keytool -keyalg RSA -genkeypair -alias androiddebugkey -keypass android -keystore debug.keystore -storepass android -dname "CN=Android Debug,O=Android,C=US" -validity 9999 -deststoretype pkcs12
   ```
4. Configure paths in **Editor → Editor Settings → Export → Android**:
   - **Java SDK Path:** path to OpenJDK 17 root folder
   - **Android SDK Path:** path to Android SDK folder
   - **Debug Keystore** (and Release Keystore + user/password for store builds)

---

## 3. Switching Android Between `.apk` and `.aab`
1. Open **Project → Export… → Android**.
2. **Direct Phone Install / Testing (`.apk`):**
   - `Gradle Build → Use Gradle Build`: `OFF` *(default in `export_presets.cfg`)*
   - `Export Format`: `Export APK`
   - Export path: `builds/android/Emberfall.apk`
3. **Google Play Upload (`.aab`):**
   - Run **Project → Install Android Build Template…** (once per project)
   - `Gradle Build → Use Gradle Build`: `ON`
   - `Export Format`: `Export AAB`
   - Export path: `builds/android/Emberfall.aab`
   - Sign with your private **Release Keystore**

---

## 4. One-Click CLI Build Scripts
Ensure `godot` is in `PATH` (or set `$env:GODOT_BIN`), then run:

```powershell
# Windows standalone .exe (embed_pck=true)
.\scripts\build_windows.ps1

# Android .apk (arm64-v8a + armeabi-v7a)
.\scripts\build_android.ps1
```

Example with custom Godot path:
```powershell
$env:GODOT_BIN = "C:\Path\To\Godot_v4.8-stable_win64_console.exe"
.\scripts\build_windows.ps1
```
