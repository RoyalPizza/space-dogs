extends Node2D
## Art review page: a mock of the main menu layout with Ace, the logo and the ship.

const ACE := preload("res://art/ace/ace_art.gd")
const LOGO := preload("res://art/logo/logo_art.gd")
const SHIP := preload("res://art/player/good_boy_art.gd")


func _ready() -> void:
	var ace: Node2D = ACE.new()
	ace.position = Vector2(400, 570)
	ace.scale = Vector2(1.0, 1.0)
	add_child(ace)

	var logo: Node2D = LOGO.new()
	logo.position = Vector2(1250, 340)
	add_child(logo)

	var ship: Node2D = SHIP.new()
	ship.position = Vector2(1250, 800)
	ship.scale = Vector2(1.6, 1.6)
	add_child(ship)
