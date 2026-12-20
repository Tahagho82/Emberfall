# Emberfall — Vertical Slice Roadmap

**Theme:** Dark minimalist fantasy (*Citadel of Ash*)
**Palette:** Charcoal, ash gray, deep black, glowing ember orange
**Platforms:** Windows (`.exe`) & Android (`.apk` / `.aab`) from a single Godot 4 codebase

---

## Phase 0 — Architecture & Project Setup *(Current)*
- Initialize `project.godot` (`1280x720`, `canvas_items`, `expand`, `gl_compatibility`, `emulate_mouse_from_touch = false`).
- Configure cross-platform `InputMap` actions (Keyboard + Gamepad) for movement, look, jump, dash, attack, heal, and pause.
- Establish clean `res://src/` and `res://assets/` directory structure.
- Define `RULES.md` and `PLAN.md`.

## Phase 1 — Core Movement + Android Touch HUD + Test Arena
- Implement `GameConfig.gd` autoload with movement tuning parameters.
- Build reusable node-based `StateMachine` and base `State` classes in `res://src/core/`.
- Implement Player core movement: horizontal run with snappy accel/decel, variable jump height, coyote time, and jump buffering.
- Build responsive Android `TouchScreenButton` overlay bound directly to `InputMap` actions.
- Create a geometric placeholder Test Arena scene to verify controls across desktop and mobile aspect ratios.

## Phase 2 — Advanced Movement
- Add Dash with configurable speed, duration, cooldown, and invincibility frames (i-frames).
- Add Wall Slide with capped fall speed and directional wall detection.
- Add Wall Jump with brief horizontal input lockout so jumps feel crisp and controllable.
- Update Android Touch HUD with dash feedback/cooldown indicator.

## Phase 3 — Hollow Knight-Style Combat
- Implement 4-directional slash attacks (`left`, `right`, `up`, `down`) reading `look_up` / `look_down` + facing direction.
- Implement Pogo Attack (downward slash bounce on enemies/spikes/pogo targets).
- Add reusable `Hitbox` and `Hurtbox` components in `res://src/core/`.
- Implement game-feel systems: hitstop (freeze frames), camera screen shake, and directional knockback.

## Phase 4 — Enemy AI, Health/Damage & Ember Mechanic
- Add reusable `HealthComponent` in `res://src/core/` with invulnerability window and death signal.
- Implement 2 basic enemies using the shared FSM (e.g., patrolling/ground charger and hovering/flying hazard).
- Implement Ember energy resource gained by striking enemies.
- Implement `heal` action consuming Ember to restore health (with brief focus/channel state and visual feedback).
- Add minimal HUD showing HP masks/pips and Ember gauge.

## Phase 5 — First Boss Arena
- Build dedicated Boss Arena room with gate/lock-in trigger and checkpoint respawn point.
- Implement 1 multi-pattern Boss using the FSM with 3 clearly telegraphed attack patterns.
- Wire full death/respawn loop (player death -> respawn at checkpoint -> reset boss encounter cleanly).

## Phase 6 — Polish, Audio Hooks & Export Checklist *(Done)*
- Signal-driven procedural `AudioManager` (`13` `AudioStreamWAV` SFX + mute toggle).
- Smooth `SceneTransition`, `MainMenu`, `PauseMenu`, ambient ash particles, and Android safe margins.
- `export_presets.cfg`, `icon.svg`, CLI build scripts (`scripts/`), and `EXPORT_GUIDE.md`.

## Phase 7 — Metroidvania World, Interconnected Rooms & Save/Load *(Done)*
- `SaveManager` JSON persistence (`user://emberfall_save.json`).
- `CitadelCourtyard`, `AshCrypts`, updated `BossArena`, `ShortcutLever`/`ShortcutGate`, `EmberSealPickup`, and fog-of-war `MapUI`.

## Phase 8 — Unlockable Abilities & Backtracking *(Done)*
- Unlockable **Ember Blast** (`cast`) and **Cinder Wings** (Double Jump) via `AbilityShrine`s.
- New vertical room `AshenSpire`, destructible `CrackedWall`s, secret `MaxHPUpgrade` in `AshCrypts`, 4-room `MapUI`, and dynamic `CastButton` on `TouchControls`.
