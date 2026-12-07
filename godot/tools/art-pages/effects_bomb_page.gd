extends Node2D
## Art review page: the Bark Bomb shockwave at early and mid progress over a starfield.

const STARFIELD: GDScript = preload("res://art/backgrounds/starfield_art.gd")
const SHOCKWAVE: GDScript = preload("res://art/effects/bomb_shockwave_art.gd")
const SHIP: GDScript = preload("res://art/player/good_boy_art.gd")


func _ready() -> void:
	add_child(STARFIELD.new())
	var early: Node2D = SHOCKWAVE.new()
	early.set("progress", 0.08)
	early.set("max_radius", 1400.0)
	early.position = Vector2(480.0, 900.0)
	add_child(early)

	var mid: Node2D = SHOCKWAVE.new()
	mid.set("progress", 0.25)
	mid.set("max_radius", 1400.0)
	mid.position = Vector2(1440.0, 900.0)
	add_child(mid)

	for x: float in [480.0, 1440.0]:
		var ship: Node2D = SHIP.new()
		ship.position = Vector2(x, 900.0)
		add_child(ship)
