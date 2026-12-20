# Emberfall — Art Asset & Sprite Pipeline Specification

All entities already use a decoupled **`VisualRoot` (`Node2D`)** containing a **`Sprite2D`** (with a per-instance `ShaderMaterial` using `res://assets/shaders/hit_flash.gdshader`, `resource_local_to_scene = true`) and an **`AnimationPlayer`**. Replacing fallback procedural art with final sprites requires **zero code changes** to state machines or collision logic.

---

## 1. Sprite Folder Structure

```text
res://assets/sprites/
├── player/        # Player sprite sheets & slash VFX
├── enemies/       # AshWalker & CinderWisp sprite sheets
├── bosses/        # CinderWarden body & greatsword sheets
├── world/         # Tiles, checkpoints, portals, pogo crystals, dummy
└── fx/            # Optional spark/ember/shockwave textures
```

---

## 2. Recommended Frame Sizes & Texture Filtering

| Style | Recommended Frame Size (Player) | Boss Frame Size | Default Texture Filter |
| :--- | :---: | :---: | :--- |
| **Pixel Art** | `48×48` or `64×64` px | `128×160` px | **`Nearest`** (crisp pixels, disable mipmaps) |
| **Hand-Drawn / HD** | `192×192` or `256×256` px | `512×640` px | **`Linear`** (smooth edges, adjust `Sprite2D.scale`) |

Set filter globally under **Project Settings → Rendering → Textures → Canvas Textures → Default Texture Filter** or per `Sprite2D` (`CanvasItem → Texture → Filter`).

**Facing Convention:** Draw all character sprites **facing RIGHT** (`+X`). Code flips `Sprite2D.flip_h` automatically without flipping `CollisionShape2D` or `RayCast2D` nodes.

---

## 3. Expected Animation Names

### Player (`res://src/player/Player.tscn`)
- `idle` — looping calm stance
- `run` — looping run cycle
- `jump` — rising jump pose
- `fall` — falling pose
- `wall_slide` — clinging/sliding along wall
- `dash` — horizontal dash burst
- `attack_side` — horizontal slash pose
- `attack_up` — upward slash pose
- `attack_down` — downward Pogo slash pose
- `heal` — focus/heal channeling pose
- `hurt` — recoil/impact pose

### Combat Slash VFX (`Player/CombatController/Pivot/SlashSprite` + `SlashAnim`)
- `slash` — brief sweeping ember arc facing **right (`+X`)**, played over `GameConfig.attack_duration` (`0.14s`).

### Enemies
- **AshWalker (`res://src/enemies/ash_walker/AshWalker.tscn`):** `idle`, `patrol`, `telegraph`, `lunge`, `hurt`, `dead`
- **CinderWisp (`res://src/enemies/cinder_wisp/CinderWisp.tscn`):** `hover`, `chase`, `hurt`, `dead`

### Boss (`res://src/bosses/CinderWarden.tscn`)
- **CinderWarden:** `dormant`, `intro`, `decide`, `dash_slash`, `leap_slam`, `ember_pillars`, `phase_shift`, `defeated`

---

## 4. How to Swap Textures Into Existing Scenes

1. Drop your `.png` sprite sheet into the matching folder under `res://assets/sprites/`.
2. Open the entity scene (e.g., `Player.tscn`), select `VisualRoot/Sprite2D`, and assign your sheet to **Texture**.
3. Set **Animation → Hframes / Vframes** to match your sheet grid, and adjust **Offset / Position** so the sprite's feet sit on the node origin `(0, 0)`.
4. Open the **Animation** panel, select the matching animation name (e.g., `run`), and add a keyframe track for `Sprite2D:frame` (keep `hit_flash` shader uniform `shader_parameter/flash_amount` free for damage flashes).
5. Ensure `VisualRoot/Sprite2D`'s **Material** keeps `hit_flash.gdshader` with **`Resource → Local To Scene = ON`** so flashing one enemy never flashes other enemies simultaneously.
6. Remove or leave the `if sprite.texture == null:` fallback guard in `_ready()` — once a real texture is assigned in the `.tscn`, the procedural fallback is automatically skipped!
