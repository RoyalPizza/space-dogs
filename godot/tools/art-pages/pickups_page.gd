extends Node2D
## Art review page: the seven pickups, the bare icons at HUD size, the Pup Wingman and HUD icons.

const Pickup := preload("res://art/pickups/pickup_art.gd")
const Icons := preload("res://art/pickups/pickup_icons.gd")
const PupWingman := preload("res://art/pickups/pup_wingman_art.gd")
const LifeIcon := preload("res://art/hud/life_icon_art.gd")
const BombIcon := preload("res://art/hud/bomb_icon_art.gd")
const KIND_COUNT := 7


func _ready() -> void:
	for i in KIND_COUNT:
		var large := _add(Pickup, Vector2(170 + i * 250, 220), 3.0)
		large.set(&"kind", i)
		var small := _add(Pickup, Vector2(170 + i * 250, 450), 1.0)
		small.set(&"kind", i)

	_add(PupWingman, Vector2(300, 780), 3.5)
	_add(PupWingman, Vector2(520, 800), 1.0)

	for i in 5:
		var life := _add(LifeIcon, Vector2(760 + i * 90, 700), 2.0)
		life.set(&"is_spent", i >= 3)
	for i in 3:
		var bomb := _add(BombIcon, Vector2(760 + i * 90, 820), 2.0)
		bomb.set(&"is_spent", i == 2)
	for i in 5:
		_add(LifeIcon, Vector2(1300 + i * 36, 980), 1.0)
	for i in 3:
		_add(BombIcon, Vector2(1520 + i * 36, 980), 1.0)


func _draw() -> void:
	# The bare icons at HUD size, as the upgrade timer rings will show them.
	for i in KIND_COUNT:
		Icons.draw_icon(self, i, Vector2(1300 + (i % 4) * 130, 690 + (i / 4) * 130), 2.0)


func _add(script: GDScript, at: Vector2, size: float) -> Node2D:
	var node: Node2D = script.new()
	node.position = at
	node.scale = Vector2(size, size)
	add_child(node)
	return node
