extends Node2D
## Art review page: Scratch Post Fortress at 1x, plus rotation, lost turrets, damage and hit flash.

const Fortress := preload("res://art/bosses/scratch_post_fortress_art.gd")


func _ready() -> void:
	var main: Node2D = Fortress.new()
	main.position = Vector2(480, 470)
	main.set(&"rotation_phase", 0.4)
	add_child(main)

	var turned: Node2D = Fortress.new()
	turned.position = Vector2(1000, 330)
	turned.scale = Vector2(0.55, 0.55)
	turned.set(&"rotation_phase", 1.2)
	turned.set(&"is_turret_2_alive", false)
	turned.set(&"damage", 0.3)
	add_child(turned)

	var two_left: Node2D = Fortress.new()
	two_left.position = Vector2(1330, 330)
	two_left.scale = Vector2(0.55, 0.55)
	two_left.set(&"rotation_phase", 2.0)
	two_left.set(&"is_turret_1_alive", false)
	two_left.set(&"is_turret_3_alive", false)
	two_left.set(&"damage", 0.6)
	add_child(two_left)

	var none_left: Node2D = Fortress.new()
	none_left.position = Vector2(1660, 330)
	none_left.scale = Vector2(0.55, 0.55)
	none_left.set(&"rotation_phase", 0.8)
	none_left.set(&"is_turret_1_alive", false)
	none_left.set(&"is_turret_2_alive", false)
	none_left.set(&"is_turret_3_alive", false)
	none_left.set(&"is_turret_4_alive", false)
	none_left.set(&"damage", 1.0)
	add_child(none_left)

	var flash: Node2D = Fortress.new()
	flash.position = Vector2(1330, 820)
	flash.scale = Vector2(0.55, 0.55)
	flash.set(&"flash", 1.0)
	add_child(flash)
