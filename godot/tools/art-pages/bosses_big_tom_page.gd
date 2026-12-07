extends Node2D
## Art review page: Big Tom at 1x, plus swiping, firing, damaged and hit flash states.

const BigTom := preload("res://art/bosses/big_tom_art.gd")


func _ready() -> void:
	var main: Node2D = BigTom.new()
	main.position = Vector2(520, 420)
	add_child(main)

	var swipe: Node2D = BigTom.new()
	swipe.position = Vector2(1180, 300)
	swipe.scale = Vector2(0.55, 0.55)
	swipe.set(&"left_paw_angle", 1.2)
	swipe.set(&"right_paw_angle", -0.6)
	swipe.set(&"mouth_open", 1.0)
	add_child(swipe)

	var hurt: Node2D = BigTom.new()
	hurt.position = Vector2(1620, 300)
	hurt.scale = Vector2(0.55, 0.55)
	hurt.set(&"damage", 1.0)
	add_child(hurt)

	var flash: Node2D = BigTom.new()
	flash.position = Vector2(1180, 780)
	flash.scale = Vector2(0.55, 0.55)
	flash.set(&"flash", 0.7)
	add_child(flash)

	var half: Node2D = BigTom.new()
	half.position = Vector2(1620, 780)
	half.scale = Vector2(0.55, 0.55)
	half.set(&"damage", 0.5)
	half.set(&"right_paw_angle", 1.3)
	add_child(half)
