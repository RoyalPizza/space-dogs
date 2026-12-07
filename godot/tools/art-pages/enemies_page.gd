extends Node2D
## Art review page: the six Feline Fleet enemies, large, at game size, and in their special states.

const KittenDrone := preload("res://art/enemies/kitten_drone_art.gd")
const TabbyStriker := preload("res://art/enemies/tabby_striker_art.gd")
const YarnBomber := preload("res://art/enemies/yarn_bomber_art.gd")
const LaserLynx := preload("res://art/enemies/laser_lynx_art.gd")
const SphynxGuard := preload("res://art/enemies/sphynx_guard_art.gd")
const HairballMine := preload("res://art/enemies/hairball_mine_art.gd")
const LARGE := 2.6
const COLUMN := 300.0
const LEFT := 210.0


func _ready() -> void:
	var scripts: Array[GDScript] = [
		KittenDrone,
		TabbyStriker,
		YarnBomber,
		LaserLynx,
		SphynxGuard,
		HairballMine,
	]
	for i in scripts.size():
		var x := LEFT + i * COLUMN
		_add(scripts[i], Vector2(x, 300), LARGE)
		_add(scripts[i], Vector2(x, 620), 1.0)
		var state := _add(scripts[i], Vector2(x, 850), 1.6)
		match i:
			0, 1, 2:
				state.set(&"flash", 1.0 if i == 0 else 0.5)
			3:
				state.set(&"charge", 1.0)
			4:
				state.set(&"shield_hit", 1.0)
			5:
				state.set(&"swell", 1.0)


func _add(script: GDScript, at: Vector2, size: float) -> Node2D:
	var node: Node2D = script.new()
	node.position = at
	node.scale = Vector2(size, size)
	add_child(node)
	return node
