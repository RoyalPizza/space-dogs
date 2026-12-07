@tool
class_name HitSparkArt
extends Node2D
## A quick star-shaped burst where a bullet hits, driven by [member progress] from 0 to 1.

const RAY_COUNT := 6
const CORE := Color(1.0, 1.0, 0.9)

@export_range(0.0, 1.0) var progress := 0.0:
	set(value):
		progress = value
		queue_redraw()
@export var size := 22.0:
	set(value):
		size = value
		queue_redraw()
@export var color := Neon.CYAN:
	set(value):
		color = value
		queue_redraw()
## Turns the burst so repeated hits don't look identical.
@export var spin := 0.0:
	set(value):
		spin = value
		queue_redraw()


func _draw() -> void:
	if progress >= 1.0:
		return
	var out := 1.0 - pow(1.0 - progress, 2.0)
	var fade := 1.0 - progress
	var ray_color := Neon.edge(color, 1.8)
	ray_color.a = fade
	for i in RAY_COUNT:
		var direction := Vector2.from_angle(spin + TAU * i / RAY_COUNT)
		var side := direction.orthogonal()
		var reach := size * (0.45 + 0.55 * out) * (1.0 if i % 2 == 0 else 0.6)
		var base := size * 0.15 * out
		var ray := PackedVector2Array([
			direction * base + side * 2.5 * fade,
			direction * reach,
			direction * base - side * 2.5 * fade,
		])
		draw_colored_polygon(ray, ray_color)
	var core := Neon.edge(CORE, 2.2)
	core.a = fade
	draw_circle(Vector2.ZERO, size * 0.25 * (1.0 - out * 0.7), core)
