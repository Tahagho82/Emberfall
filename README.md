<p align="center">
  <img src="assets/icon.svg" width="128" height="128" alt="Emberfall Icon" />
</p>

<h1 align="center">Emberfall</h1>

<p align="center">
  <strong>A tight-control 2D minimalist Metroidvania set in the Citadel of Ash</strong><br />
  Built with <strong>Godot 4.8</strong> (strictly typed GDScript) for <strong>Windows</strong> &amp; <strong>Android</strong> from a single codebase.
</p>

<p align="center">
  <a href="README.fa.md"><strong>فارسی (Persian README)</strong></a> ·
  <a href="#features">Features</a> ·
  <a href="#controls">Controls</a> ·
  <a href="#how-to-play--install">How to Play</a> ·
  <a href="#building-from-source">Build</a>
</p>

---

## About

**Emberfall** is a Hollow Knight-inspired 2D action-platformer rendered in a stark **charcoal, ash gray, deep black, and glowing ember orange** palette. Explore interconnected citadel chambers, unlock new traversal and spell abilities, shatter secret walls, light Ash Braziers, and battle **The Cinder Warden**.

## Features

- **Crisp Platforming:** Variable jump height, coyote time, jump buffering, snappy turnaround, wall slide, wall jump with wall-coyote time & input lock, and zero-gravity horizontal Dash with i-frames and ember afterimages.
- **4-Directional Combat & Pogo:** Run/jump while slashing (`left`, `right`, `up`, airborne `down`), **Pogo Attack** bounces (resets air dash & double jump), hitstop freeze frames, damped camera shake, spark bursts, and horizontal recoil.
- **Health, Ember & Checkpoints:** 5 starting ember-mask HP (upgradeable via backtracking relic), Ember gauge earned from hitting enemies, focus **Heal** channel, and **Ash Brazier** checkpoints with automatic JSON saves (`user://emberfall_save.json`).
- **Unlockable Abilities:**
  - **Ember Blast** (ranged piercing spell that breaks Cracked Walls and deals heavy damage)
  - **Cinder Wings** (mid-air Double Jump resetting on floor, wall, or Pogo)
- **Interconnected 4-Room World & Fog-of-War Map:**
  - `Citadel Courtyard` (hub & starting brazier)
  - `Ash Crypts` (combat/platforming gauntlet, Ember Seal, shortcut lever, secret Max HP Vessel)
  - `Ashen Spire` (vertical tower housing both Ability Shrines and a Cracked Wall)
  - `Warden's Gate` (Boss Arena with lockable gate, pre-boss brazier, and Rematch)
- **Enemies & Multi-Phase Boss:**
  - **Ash Walker** (patrol, wall/ledge detection, orange telegraph, lunge)
  - **Cinder Wisp** (sine-wave hover, smooth player chase)
  - **The Cinder Warden** (hyper-armor boss with 3 telegraphed attacks — *Dash Slash*, *Leap Slam* shockwaves, *Ember Pillars* — plus a Phase 2 escalation at 50% HP)
- **Audio, UI & Cross-Platform Touch Controls:**
  - Procedural `AudioStreamWAV` SFX manager (13 synthesized clips, mute toggle)
  - Smooth scene fade transitions, **Main Menu** (`CONTINUE` / `NEW GAME` / `BOSS RUSH` / `TEST ARENA`), **Pause Menu**
  - Responsive **Android `TouchScreenButton` HUD** (4-way D-pad, action cluster with dynamically revealed `Cast` button, `MAP`, and `PAUSE`)

```text
                      ┌──────────────────┐
                      │   ASHEN SPIRE    │
                      │  (Ember Blast &  │
                      │  Cinder Wings)   │
                      └────────┬─────────┘
                               │
  ┌──────────────────┐  ┌──────┴───────────┐  ┌──────────────────┐
  │   ASH CRYPTS     ├──┤CITADEL COURTYARD ├──┤  WARDEN'S GATE   │
  │ (Seal, Shortcut  │  │   (Hub Brazier)  │  │ (Cinder Warden)  │
  │  & Secret HP+1)  │  └──────────────────┘  └──────────────────┘
  └──────────────────┘
```

## Controls

| Action | Keyboard | Gamepad | Android Touch |
| :--- | :--- | :--- | :--- |
| **Move Left / Right** | `A` / `D` or `←` / `→` | D-Pad / Left Stick | Bottom-left D-Pad |
| **Look Up** *(up-slash / rest)* | `W` or `↑` | D-Pad Up / Stick Up | Bottom-left D-Pad Up |
| **Look Down** *(air Pogo)* | `S` or `↓` | D-Pad Down / Stick Down | Bottom-left D-Pad Down |
| **Jump / Double Jump** | `Space` or `Z` | `A` / `Cross` | `Jump` button |
| **Dash** | `Shift` | `RT` / `R2` | `Dash` button |
| **Slash / Pogo** | `J` or `X` | `X` / `Square` | `Attack` button |
| **Ember Blast (Cast)** *(unlockable)* | `F` or `C` | `RB` / `R1` or `Y` / `Triangle` | `Cast` button *(appears once unlocked)* |
| **Heal / Focus** *(33 Ember, grounded)* | `K` | `B` / `Circle` | `Heal` button |
| **Map** | `Tab` or `M` | `Back` / `Select` | Top-right `MAP` button |
| **Pause** | `Esc` | `Start` / `Options` | Top-right `Pause` button |

## How to Play / Install

### Option 1 — Run Directly in Godot 4.8 *(Recommended for testing)*
1. Download **[Godot Engine 4.8](https://godotengine.org/download/)** (Standard version — no .NET needed).
2. Clone this repository:
   ```bash
   git clone https://github.com/Tahagho82/Emberfall.git
   ```
3. Open Godot → click **Import** → select `Emberfall/project.godot`.
4. Press **`F5`** (or the Play button) to start from the Main Menu.

### Option 2 — Prebuilt Binaries *(Windows `.exe` / Android `.apk`)*
When binaries are uploaded, grab them from the repository's **[Releases](https://github.com/Tahagho82/Emberfall/releases)** page.

## Building from Source

Release presets (`export_presets.cfg`) and PowerShell build scripts are included:

```powershell
# Optional: point to your Godot console executable if 'godot' is not in PATH
$env:GODOT_BIN = "C:\Path\To\Godot_v4.8-stable_win64_console.exe"

# Windows standalone executable -> builds/windows/Emberfall.exe
.\scripts\build_windows.ps1

# Android APK -> builds/android/Emberfall.apk
.\scripts\build_android.ps1
```

See **[EXPORT_GUIDE.md](EXPORT_GUIDE.md)** for manual prerequisites (Godot Export Templates, OpenJDK 17, Android SDK, and Keystore setup).

## Project Structure & Docs

```text
Emberfall/
├── assets/
│   ├── icon.svg               # App icon (512x512)
│   ├── shaders/hit_flash.gdshader
│   └── sprites/               # Ready for final sprite sheets (see ART_ASSET_SPEC.md)
├── scripts/
│   ├── build_windows.ps1      # One-click Windows export script
│   └── build_android.ps1      # One-click Android export script
├── src/
│   ├── autoload/              # GameConfig, GameJuice, AudioManager, SceneTransition, SaveManager
│   ├── core/                  # Reusable FSM, Hitbox/Hurtbox, HealthComponent, ProceduralSprites
│   ├── player/                # Player controller, CombatController, EmberBlast & FSM states
│   ├── enemies/               # AshWalker & CinderWisp
│   ├── bosses/                # The Cinder Warden & arena hazards (Shockwave, EmberPillar)
│   ├── world/                 # RoomBase, rooms/, objects/ (Shrines, Levers, Gates, CrackedWall, etc.)
│   └── ui/                    # MainMenu, PauseMenu, HUD, BossHUD, MapUI, TouchControls
├── ART_ASSET_SPEC.md          # Sprite replacement & animation guide
├── EXPORT_GUIDE.md            # Windows & Android export checklist
├── PLAN.md                    # Development roadmap
├── RULES.md                   # Coding & architecture rules
├── export_presets.cfg         # Godot 4 Windows & Android presets
└── project.godot
```

- **[RULES.md](RULES.md)** — Strict typing, FSM, centralized tuning, and collision-layer conventions
- **[PLAN.md](PLAN.md)** — Vertical slice & Metroidvania expansion roadmap
- **[ART_ASSET_SPEC.md](ART_ASSET_SPEC.md)** — How to swap procedural placeholders for pixel art or hand-drawn sprites
- **[EXPORT_GUIDE.md](EXPORT_GUIDE.md)** — Step-by-step release export instructions

## License

Source code is published publicly for learning, playtesting, and collaboration. No external copyrighted assets are included — all visuals and SFX are generated procedurally.
