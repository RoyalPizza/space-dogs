extends Node2D
## Base for the stage review pages: starfield, a stage backdrop, the player ship for scale, and a few
## bullets drawn on top to check that gameplay stays readable against the backdrop.

const STARFIELD_SCRIPT: GDScript = preload("res://art/backgrounds/starfield_art.gd")
const SHIP_SCRIPT: GDScript = preload("res://art/player/good_boy_art.gd")
const PLAYER_SHOT := Color(0.2, 0.9, 1.0)
const ENEMY_SHOT := Color(1.0, 0.2, 0.75)

var _backdrop: Node2D = null


## Returns the backdrop script for this page. Overridden by each stage page.
func _backdrop_script() -> GDScript:
	return null


## Returns the starfield tint for this page.
func _star_tint() -> Color:
	return Color(0.85, 0.92, 1.0)


func _ready() -> void:
	var stars: Node2D = STARFIELD_SCRIPT.new()
	stars.set("tint", _star_tint())
	add_child(stars)

	_backdrop = _backdrop_script().new()
	add_child(_backdrop)

	var ship: Node2D = SHIP_SCRIPT.new()
	ship.position = Vector2(960.0, 940.0)
	add_child(ship)

	var bullets := Node2D.new()
	bullets.draw.connect(_on_bullets_draw.bind(bullets))
	add_child(bullets)


func _on_bullets_draw(canvas: Node2D) -> void:
	for i in 4:
		var x := 930.0 + (i % 2) * 60.0
		var y := 820.0 - i * 90.0
		canvas.draw_line(Vector2(x, y), Vector2(x, y - 26.0), Neon.edge(PLAYER_SHOT), 5.0, true)
	for i in 8:
		var point := Vector2(600.0 + i * 95.0, 420.0 + (i % 3) * 70.0)
		Neon.glow_dot(canvas, point, 6.0, ENEMY_SHOT)
