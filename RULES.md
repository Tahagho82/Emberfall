# Emberfall — Coding & Architecture Rules

These rules apply to every script, scene, and asset added to the project. Do not violate them without explicit approval.

## 1. Strictly Typed GDScript
- Every variable, constant, parameter, and function return value MUST be explicitly typed.
  - Good: `var speed: float = 300.0`
  - Good: `func apply_damage(amount: int) -> void:`
  - Bad: `var speed = 300.0`
  - Bad: `func apply_damage(amount):`
- Avoid untyped `Dictionary` or `Array` when a typed array (`Array[Node]`) or small class/resource fits better.

## 2. Modular Finite State Machine (FSM)
- Player, Enemies, and Bosses MUST use a reusable node-based Finite State Machine (`res://src/core/`) with dedicated child State nodes.
- Each state encapsulates its own `enter()`, `exit()`, `process_input()`, `physics_update(delta: float)`, and `update(delta: float)` logic.
- Avoid giant monolithic scripts with nested `if/elif` chains for character states.

## 3. Centralized Tuning Configuration
- All physics, movement, combat, enemy, and boss tuning numbers MUST live in `res://src/autoload/GameConfig.gd`.
- No magic numbers for speeds, gravity, jump heights, coyote time, buffer windows, dash cooldowns, hitstop duration, knockback, or damage values inside entity scripts.

## 4. InputMap-Only Input Handling
- All player input MUST read exclusively from `InputMap` actions defined in `project.godot`:
  `move_left`, `move_right`, `look_up`, `look_down`, `jump`, `dash`, `attack`, `heal`, `pause`.
- Never hardcode keycodes (`KEY_SPACE`, `Input.is_physical_key_pressed`, etc.) or raw mouse buttons for gameplay actions.
- This guarantees identical behavior across Keyboard, Gamepad, and Android `TouchScreenButton` controls.

## 5. Decoupled Visual Pipeline & Shaders
- Every entity (`Player`, enemies, bosses) keeps visuals inside a `VisualRoot` (`Node2D`) containing a `Sprite2D` + `AnimationPlayer`, completely decoupled from collision shapes.
- Flip `Sprite2D.flip_h` for facing — NEVER flip `CollisionShape2D`.
- Use `res://assets/shaders/hit_flash.gdshader` with `resource_local_to_scene = true` on every `ShaderMaterial` instance so hit flashes never bleed across instances.
- Procedural fallback textures (`ProceduralSprites.gd`) are only applied when `Sprite2D.texture == null`, allowing final art to be swapped straight in the Inspector.
- Color palette (**Citadel of Ash**): charcoal, ash gray, deep black, and glowing ember orange.

## 5b. Clean Collision Layers & Masks
- Layer 1 (`1`): `World` — floors, walls, platforms, dummy body
- Layer 2 (`2`): `Player` — Player `CharacterBody2D`
- Layer 3 (`4`): `PlayerHitbox` — Player melee slash (`mask = 16`)
- Layer 4 (`8`): `PlayerHurtbox` — Player damage volume (`layer = 8, mask = 0`)
- Layer 5 (`16`): `TargetHurtbox` — Dummy, spikes, enemies, boss (`layer = 16, mask = 0`)
- Layer 6 (`32`): `EnemyHitbox` — Enemy, boss, shockwave, pillar, spike hazards (`mask = 8`)

## 6. Cross-Platform Baseline
- Single codebase targeting both Windows (`.exe`) and Android (`.apk` / `.aab`).
- Renderer remains `gl_compatibility`.
- `emulate_mouse_from_touch` remains `false`; Android uses dedicated `TouchScreenButton` controls bound to `InputMap` actions.

## 7. Strict Phase Discipline
- Never implement features outside the currently requested phase.
- Complete each phase cleanly, summarize changes, and wait for review before starting the next phase.
