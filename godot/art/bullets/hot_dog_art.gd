@tool
class_name HotDogArt
extends Node2D
## The Hot Dog Cannon's shot: a spinning hot dog in a bun with a mustard squiggle, trailing steam.
## It flies up, so the steam trails down.

const BUN := Color(1.0, 0.8, 0.48)
const BUN_DARK := Color(0.72, 0.44, 0.18)
const SAUSAGE := Color(0.9, 0.25, 0.18)
const SAUSAGE_DARK := Color(0.45, 0.08, 0.05)
const MUSTARD := Color(1.0, 0.88, 0.15)
const STEAM := Color(1.0, 0.95, 0.85)
const HALF_LENGTH := 24.0
const BUN_HALF_WIDTH := 9.0
const SAUSAGE_HALF_LENGTH := 29.0
const SAUSAGE_RADIUS := 5.0
const BUN_GAP := 3.0
const STEAM_PUFFS := 6
const MUSTARD_POINTS := 40
const STEAM_LENGTH := 46.0

## Spin speed in turns per second.
@export var spin := 1.6
## Draw the steam trail. Off for still icons.
@export var is_trail_visible := true

var _time := 0.0


func _process(delta: float) -> void:
	_time += delta
	queue_redraw()


func _draw() -> void:
	if is_trail_visible:
		_draw_steam()

	draw_set_transform(Vector2.ZERO, _time * spin * TAU, Vector2.ONE)
	draw_hot_dog(self, Vector2.ZERO, 1.0)
	draw_set_transform(Vector2.ZERO)


## Draws a hot dog lying along the x axis, centered on [param center]. Shared with the pickup icon.
static func draw_hot_dog(canvas: CanvasItem, center: Vector2, size: float) -> void:
	var bun_top := Neon.arc(center, Vector2(HALF_LENGTH, BUN_HALF_WIDTH) * size, PI, TAU, 14)
	var bun_bottom := Neon.arc(center, Vector2(HALF_LENGTH, BUN_HALF_WIDTH) * size, 0.0, PI, 14)
	bun_top = Neon.place(bun_top, Vector2(0, -BUN_GAP * size))
	bun_bottom = Neon.place(bun_bottom, Vector2(0, BUN_GAP * size))
	Neon.gradient(canvas, bun_top, BUN, BUN_DARK)
	Neon.gradient(canvas, bun_bottom, BUN_DARK, BUN)
	Neon.line(canvas, bun_top, BUN, 2.0 * size, true)
	Neon.line(canvas, bun_bottom, BUN, 2.0 * size, true)

	var sausage := PackedVector2Array()
	sausage.append_array(Neon.arc(
			center + Vector2(SAUSAGE_HALF_LENGTH - SAUSAGE_RADIUS, 0) * size,
			Vector2(SAUSAGE_RADIUS, SAUSAGE_RADIUS) * size,
			-PI * 0.5,
			PI * 0.5,
			8,
	))
	sausage.append_array(Neon.arc(
			center - Vector2(SAUSAGE_HALF_LENGTH - SAUSAGE_RADIUS, 0) * size,
			Vector2(SAUSAGE_RADIUS, SAUSAGE_RADIUS) * size,
			PI * 0.5,
			PI * 1.5,
			8,
	))
	Neon.gradient(canvas, sausage, SAUSAGE, SAUSAGE_DARK)
	sausage.append(sausage[0])
	canvas.draw_polyline(sausage, SAUSAGE_DARK, 1.5 * size, true)
	var shine := PackedVector2Array([
		center + Vector2(-SAUSAGE_HALF_LENGTH * 0.6, -SAUSAGE_RADIUS * 0.45) * size,
		center + Vector2(SAUSAGE_HALF_LENGTH * 0.4, -SAUSAGE_RADIUS * 0.45) * size,
	])
	canvas.draw_polyline(shine, Color(1.0, 0.7, 0.6, 0.6), 1.2 * size, true)

	var squiggle := PackedVector2Array()
	for i in MUSTARD_POINTS:
		var t := float(i) / (MUSTARD_POINTS - 1)
		var x := lerpf(-HALF_LENGTH + 4.0, HALF_LENGTH - 4.0, t)
		squiggle.append(center + Vector2(x, sin(t * TAU * 3.0) * 2.6) * size)
	canvas.draw_polyline(squiggle, Neon.edge(MUSTARD, 1.5), 2.0 * size, true)


func _draw_steam() -> void:
	for i in STEAM_PUFFS:
		var t := fmod(_time * 2.2 + float(i) / STEAM_PUFFS, 1.0)
		var drift := sin(_time * 5.0 + i * 1.9) * 5.0 * t
		var center := Vector2(drift, 10.0 + t * STEAM_LENGTH)
		var alpha := 0.5 * (1.0 - t)
		draw_circle(center, 2.0 + t * 6.0, Color(STEAM.r * 1.3, STEAM.g * 1.3, STEAM.b * 1.3, alpha))
	for i in 3:
		var t := fmod(_time * 3.0 + i / 3.0, 1.0)
		var drop := Vector2(sin(i * 2.4) * 8.0, 8.0 + t * 30.0)
		draw_circle(drop, 1.8 * (1.0 - t), Neon.edge(MUSTARD, 1.5))
