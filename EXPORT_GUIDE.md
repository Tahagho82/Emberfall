# Emberfall — Windows & Android Export Guide

Project: **Emberfall** (*Citadel of Ash*)  
Renderer: `gl_compatibility` | Base Viewport: `1280x720` (`canvas_items`, `expand`) | Orientation: `sensor_landscape`

---

## Pre-Export Checklist (Both Platforms)
- [ ] Verify `application/config/name` is `"Emberfall"` in `project.godot`.
- [ ] Verify `run/main_scene` is `"res://src/ui/MainMenu.tscn"`.
- [ ] Verify `GameConfig.force_touch_controls` is `false` (touch HUD auto-shows on mobile, hidden on desktop).
- [ ] Verify `pointing/emulate_mouse_from_touch` is `false`.
- [ ] Verify there are **zero** console errors or warnings when launching from `MainMenu.tscn`.
- [ ] Run a quick smoke pass: `PLAY` -> Movement/Dash/Wall Jump/Pogo -> Enemies/Heal -> Portal -> **The Cinder Warden** -> Pause Menu -> Return to Main Menu.

---

## Windows Export (`.exe`)
1. Open **Emberfall** in Godot 4.8.
2. Go to **Editor → Manage Export Templates** and ensure **Godot 4.8.stable** export templates are installed.
3. Go to **Project → Export… → Add… → Windows Desktop**.
4. Recommended preset options:
   - **Export Path:** `builds/Emberfall.exe` (ignored by `.gitignore`)
   - **Binary Format → Embed PCK:** `ON` (single standalone `.exe` file!)
   - **Architecture:** `x86_64`
   - **Application → Icon:** Optional custom `.ico` once final art is added.
5. Click **Export Project…** (uncheck **Export With Debug** for release builds).
6. Test `builds/Emberfall.exe` on a clean desktop window (verify audio, fullscreen/resize scaling, keyboard, and gamepad).

---

## Android Export (`.apk` / `.aab`)

### 1. Toolchain Setup (One-Time)
- **OpenJDK 17** installed and set in **Editor → Editor Settings → Export → Android → Java SDK Path**.
- **Android SDK** (`platform-tools`, `build-tools`, `platforms;android-34+`, `cmdline-tools`, `ndk` if required) set in **Android SDK Path**.
- **Debug Keystore** (auto-created or generated via `keytool`):
  ```bash
  keytool -keyalg RSA -genkeypair -alias androiddebugkey -keypass android -keystore debug.keystore -storepass android -dname "CN=Android Debug,O=Android,C=US" -validity 9999 -deststoretype pkcs12
  ```
- For **Google Play Store (`.aab`)**: generate and safely back up a private **Release Keystore** (never commit `.keystore` / `.jks` files to git!).

### 2. Godot Export Preset
1. Install Android Build Template: **Project → Install Android Build Template…**
2. Go to **Project → Export… → Add… → Android**.
3. Recommended settings:
   - **Gradle Build → Use Gradle Build:** `ON` (required for `.aab` and modern Android targets)
   - **Export Format:**
     - `Export APK` for direct sideload testing on Android phones
     - `Export AAB` for Google Play upload
   - **Architectures:** Enable `arm64-v8a` (and `armeabi-v7a` if supporting older 32-bit devices)
   - **Package → Unique Name:** e.g. `com.emberfall.game`
   - **Package → Name:** `Emberfall`
   - **Screen → Orientation:** `Sensor Landscape` (matches `project.godot`)
   - **Screen → Immersive Mode:** `ON` (recommended for notch/cutout-safe wide screens)
4. Click **Export Project…** → output to `builds/Emberfall.apk` or `builds/Emberfall.aab`.

### 3. On-Device Verification
- [ ] Verify safe margins clear camera cutouts / rounded corners for `HUD`, `TouchControls`, and top-right `Pause` button.
- [ ] Test multitouch: hold D-Pad direction + tap `Jump` / `Dash` / `Attack` / `Heal` simultaneously.
- [ ] Verify `BossHUD` sits cleanly above touch buttons during **The Cinder Warden** fight.
- [ ] Verify Pause Menu, Victory Banner, and Main Menu buttons respond cleanly to single taps.
- [ ] Verify SFX playback and `SOUND: ON / OFF` toggle.
