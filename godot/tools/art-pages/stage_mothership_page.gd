extends "res://tools/art-pages/stage_page_base.gd"
## Art review page: Stage 5, The Mothership.


func _backdrop_script() -> GDScript:
	return preload("res://art/backgrounds/mothership_art.gd")


func _star_tint() -> Color:
	return Color(1.0, 0.8, 0.8)
