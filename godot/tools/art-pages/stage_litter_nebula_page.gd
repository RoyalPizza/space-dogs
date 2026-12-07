extends "res://tools/art-pages/stage_page_base.gd"
## Art review page: Stage 3, Litter Nebula.


func _backdrop_script() -> GDScript:
	return preload("res://art/backgrounds/litter_nebula_art.gd")


func _star_tint() -> Color:
	return Color(0.8, 1.0, 0.92)
