@tool
class_name HairballArt
extends Node2D
## A hairball: a small fuzzy olive blob, from the Hairball Mine's burst.

const FUR := Color(0.85, 0.85, 0.35)
const FUR_FILL := Color(0.3, 0.3, 0.08)
const RADIUS := 7.0
const TUFTS := 13

var _time := 0.0


func _process(delta: float) -> void:
	_time += delta
	queue_redraw()


func _draw() -> void:
	draw_circle(Vector2.ZERO, RADIUS * 2.0, Color(FUR.r, FUR.g, FUR.b, 0.15))
	var outline := PackedVector2Array()
	for i in TUFTS * 2:
		var angle := _time * 3.0 + TAU * i / (TUFTS * 2)
		var reach := RADIUS * (1.2 + 0.3 * absf(sin(i * 2.7)) if i % 2 == 0 else 0.85)
		outline.append(Vector2(cos(angle), sin(angle)) * reach)
	Neon.shape(self, outline, FUR_FILL, FUR, 1.2)
	var turn := _time * 3.0
	var curl := Neon.arc(Vector2.ZERO, Vector2(RADIUS * 0.5, RADIUS * 0.5), turn, turn + 3.5, 8)
	draw_polyline(curl, Neon.fill(FUR, 0.8), 1.2, true)
