extends "res://tools/art-pages/stage_page_base.gd"
## Art review page: Stage 2, Asteroid Yard.


func _backdrop_script() -> GDScript:
	return preload("res://art/backgrounds/asteroid_yard_art.gd")


func _star_tint() -> Color:
	return Color(1.0, 0.85, 0.8)
