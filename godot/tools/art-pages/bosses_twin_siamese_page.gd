extends Node2D
## Art review page: the Twin Siamese pair at 1x, plus berserk, damaged and hit flash states.

const Twin := preload("res://art/bosses/twin_siamese_art.gd")


func _ready() -> void:
	var pix: Node2D = Twin.new()
	pix.position = Vector2(390, 440)
	add_child(pix)

	var purr: Node2D = Twin.new()
	purr.position = Vector2(730, 440)
	purr.set(&"is_mirrored", true)
	add_child(purr)

	var berserk: Node2D = Twin.new()
	berserk.position = Vector2(1250, 330)
	berserk.scale = Vector2(0.7, 0.7)
	berserk.set(&"is_mirrored", true)
	berserk.set(&"is_berserk", true)
	berserk.set(&"damage", 0.5)
	add_child(berserk)

	var hurt: Node2D = Twin.new()
	hurt.position = Vector2(1650, 330)
	hurt.scale = Vector2(0.7, 0.7)
	hurt.set(&"damage", 1.0)
	add_child(hurt)

	var flash: Node2D = Twin.new()
	flash.position = Vector2(1450, 800)
	flash.scale = Vector2(0.7, 0.7)
	flash.set(&"flash", 1.0)
	add_child(flash)
