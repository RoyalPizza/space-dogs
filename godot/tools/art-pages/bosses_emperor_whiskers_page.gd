extends Node2D
## Art review page: Emperor Whiskers at 1x, plus phases 2 and 3, damage and hit flash.

const Whiskers := preload("res://art/bosses/emperor_whiskers_art.gd")


func _ready() -> void:
	var main: Node2D = Whiskers.new()
	main.position = Vector2(560, 470)
	main.scale = Vector2(0.95, 0.95)
	add_child(main)

	var phase_two: Node2D = Whiskers.new()
	phase_two.position = Vector2(1500, 230)
	phase_two.scale = Vector2(0.48, 0.48)
	phase_two.set(&"phase", 2)
	phase_two.set(&"damage", 0.3)
	add_child(phase_two)

	var phase_three: Node2D = Whiskers.new()
	phase_three.position = Vector2(1500, 560)
	phase_three.scale = Vector2(0.48, 0.48)
	phase_three.set(&"phase", 3)
	phase_three.set(&"damage", 0.8)
	add_child(phase_three)

	var flash: Node2D = Whiskers.new()
	flash.position = Vector2(1500, 880)
	flash.scale = Vector2(0.4, 0.4)
	flash.set(&"flash", 1.0)
	add_child(flash)
