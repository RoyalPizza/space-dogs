extends Node2D
## Art review page: The Yarn Queen at 1x, plus arms shot off, damaged and hit flash states.

const YarnQueen := preload("res://art/bosses/yarn_queen_art.gd")


func _ready() -> void:
	var main: Node2D = YarnQueen.new()
	main.position = Vector2(520, 480)
	add_child(main)

	var one_arm: Node2D = YarnQueen.new()
	one_arm.position = Vector2(1200, 300)
	one_arm.scale = Vector2(0.55, 0.55)
	one_arm.set(&"has_left_arm", false)
	one_arm.set(&"damage", 0.4)
	add_child(one_arm)

	var no_arms: Node2D = YarnQueen.new()
	no_arms.position = Vector2(1640, 300)
	no_arms.scale = Vector2(0.55, 0.55)
	no_arms.set(&"has_left_arm", false)
	no_arms.set(&"has_right_arm", false)
	no_arms.set(&"damage", 1.0)
	no_arms.set(&"spin_rate", 3.0)
	add_child(no_arms)

	var flash: Node2D = YarnQueen.new()
	flash.position = Vector2(1200, 800)
	flash.scale = Vector2(0.55, 0.55)
	flash.set(&"flash", 1.0)
	add_child(flash)
