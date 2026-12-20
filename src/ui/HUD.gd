extends CanvasLayer

## Minimalist Citadel of Ash HUD displaying ember HP masks and the Ember focus gauge.

const MASK_SPACING: float = 34.0
const GAUGE_WIDTH: float = 176.0

@onready var masks_container: Node2D = $Root/Masks
@onready var ember_fill: ColorRect = $Root/EmberBar/Fill
@onready var ember_border: ColorRect = $Root/EmberBar/Border
@onready var heal_tick: ColorRect = $Root/EmberBar/HealTick

var _mask_nodes: Array[Node2D] = []
var _player: Player


func _ready() -> void:
	_update_heal_tick_position()
	call_deferred("_bind_player")


func _bind_player() -> void:
	_player = get_tree().get_first_node_in_group("player") as Player
	if _player == null:
		return

	if _player.health_component != null:
		_build_masks(_player.health_component.max_hp)
		_update_masks(_player.health_component.current_hp)
		if not _player.health_component.health_changed.is_connected(_on_health_changed):
			_player.health_component.health_changed.connect(_on_health_changed)

	_update_ember(_player.current_ember, GameConfig.max_ember)
	if not _player.ember_changed.is_connected(_on_ember_changed):
		_player.ember_changed.connect(_on_ember_changed)


func _build_masks(max_hp: int) -> void:
	for child: Node in masks_container.get_children():
		child.queue_free()
	_mask_nodes.clear()

	for i: int in range(max_hp):
		var mask: Node2D = Node2D.new()
		mask.position = Vector2(float(i) * MASK_SPACING + 12.0, 14.0)

		var outline: Polygon2D = Polygon2D.new()
		outline.name = "Outline"
		outline.color = Color(0.38, 0.36, 0.42, 0.95)
		outline.polygon = PackedVector2Array([
			Vector2(0.0, -13.0),
			Vector2(11.0, 0.0),
			Vector2(0.0, 13.0),
			Vector2(-11.0, 0.0)
		])
		mask.add_child(outline)

		var hollow: Polygon2D = Polygon2D.new()
		hollow.name = "Hollow"
		hollow.color = Color(0.09, 0.085, 0.105, 0.95)
		hollow.polygon = PackedVector2Array([
			Vector2(0.0, -9.5),
			Vector2(7.5, 0.0),
			Vector2(0.0, 9.5),
			Vector2(-7.5, 0.0)
		])
		mask.add_child(hollow)

		var fill: Polygon2D = Polygon2D.new()
		fill.name = "Fill"
		fill.color = Color(1.0, 0.45, 0.12, 1.0)
		fill.polygon = PackedVector2Array([
			Vector2(0.0, -9.5),
			Vector2(7.5, 0.0),
			Vector2(0.0, 9.5),
			Vector2(-7.5, 0.0)
		])
		mask.add_child(fill)

		var core: Polygon2D = Polygon2D.new()
		core.name = "Core"
		core.color = Color(1.0, 0.85, 0.52, 1.0)
		core.polygon = PackedVector2Array([
			Vector2(0.0, -4.5),
			Vector2(3.5, 0.0),
			Vector2(0.0, 4.5),
			Vector2(-3.5, 0.0)
		])
		mask.add_child(core)

		masks_container.add_child(mask)
		_mask_nodes.append(mask)


func _update_masks(current_hp: int) -> void:
	for i: int in range(_mask_nodes.size()):
		var mask: Node2D = _mask_nodes[i]
		var lit: bool = i < current_hp
		var fill: CanvasItem = mask.get_node("Fill") as CanvasItem
		var core: CanvasItem = mask.get_node("Core") as CanvasItem
		var outline: Polygon2D = mask.get_node("Outline") as Polygon2D
		fill.visible = lit
		core.visible = lit
		outline.color = Color(1.0, 0.62, 0.28, 0.95) if lit else Color(0.36, 0.34, 0.4, 0.78)


func _update_heal_tick_position() -> void:
	if heal_tick == null or GameConfig.max_ember <= 0.0:
		return
	var ratio: float = clampf(GameConfig.heal_ember_cost / GameConfig.max_ember, 0.0, 1.0)
	var x_pos: float = 2.0 + ratio * (GAUGE_WIDTH - 4.0)
	heal_tick.offset_left = x_pos - 1.0
	heal_tick.offset_right = x_pos + 1.0


func _update_ember(current: float, max_val: float) -> void:
	if ember_fill == null or max_val <= 0.0:
		return
	var ratio: float = clampf(current / max_val, 0.0, 1.0)
	var can_focus: bool = current >= GameConfig.heal_ember_cost
	ember_fill.offset_right = 2.0 + ratio * (GAUGE_WIDTH - 4.0)
	ember_fill.color = Color(1.0, 0.56, 0.16, 1.0) if can_focus else Color(0.68, 0.34, 0.16, 0.9)
	if ember_border != null:
		ember_border.color = Color(1.0, 0.62, 0.25, 0.95) if can_focus else Color(0.36, 0.34, 0.4, 0.85)
	if heal_tick != null:
		heal_tick.color = Color(1.0, 0.94, 0.72, 1.0) if can_focus else Color(0.75, 0.72, 0.78, 0.75)


func _on_health_changed(current_hp: int, max_hp: int) -> void:
	if max_hp != _mask_nodes.size():
		_build_masks(max_hp)
	_update_masks(current_hp)


func _on_ember_changed(current: float, max_val: float) -> void:
	_update_ember(current, max_val)
