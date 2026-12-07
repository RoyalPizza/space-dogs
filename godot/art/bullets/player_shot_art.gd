@tool
class_name PlayerShotArt
extends Node2D
## The twin blaster's shot: a cyan energy bolt with a white core and a short trail. Points up.

const COLOR := Neon.CYAN
const CORE := Color(2.4, 2.6, 2.8)
const LENGTH := 22.0
const WIDTH := 5.0
const TRAIL := 18.0


func _draw() -> void:
	var trail := PackedVector2Array([
		Vector2(-WIDTH * 0.5, 0),
		Vector2(WIDTH * 0.5, 0),
		Vector2(0, TRAIL),
	])
	draw_colored_polygon(trail, Color(COLOR.r, COLOR.g, COLOR.b, 0.35))
	var bolt := PackedVector2Array([Vector2(0, -LENGTH * 0.5), Vector2(0, LENGTH * 0.5)])
	draw_polyline(bolt, Color(COLOR.r, COLOR.g, COLOR.b, 0.25), WIDTH * 2.6, true)
	draw_polyline(bolt, Neon.edge(COLOR, 1.6), WIDTH, true)
	draw_polyline(bolt, CORE, WIDTH * 0.4, true)
