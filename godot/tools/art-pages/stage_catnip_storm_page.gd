extends "res://tools/art-pages/stage_page_base.gd"
## Art review page: Stage 4, Catnip Storm. Strikes lightning just before the shot.

var _has_struck := false
var _time := 0.0


func _backdrop_script() -> GDScript:
	return preload("res://art/backgrounds/catnip_storm_art.gd")


func _star_tint() -> Color:
	return Color(1.0, 0.8, 0.95)


func _process(delta: float) -> void:
	_time += delta
	if not _has_struck and _time > 0.4:
		_has_struck = true
		_backdrop.call("strike")
