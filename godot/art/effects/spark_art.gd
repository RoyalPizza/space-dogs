@tool
class_name SparkArt
extends Node2D
## A glowing streak, bright at the head and tapering to the tail. It points up (-y); aim it with the
## node's rotation. Used for particles thrown off hits and explosions.

@export var length := 18.0:
	set(value):
		length = value
		queue_redraw()
@export var width := 3.0:
	set(value):
		width = value
		queue_redraw()
@export var color := Neon.YELLOW:
	set(value):
		color = value
		queue_redraw()
## 0 is full brightness, 1 is gone.
@export_range(0.0, 1.0) var fade := 0.0:
	set(value):
		fade = value
		queue_redraw()


func _draw() -> void:
	if fade >= 1.0:
		return
	var alpha := 1.0 - fade
	var halo := Color(color.r, color.g, color.b, 0.2 * alpha)
	draw_line(Vector2.ZERO, Vector2(0.0, -length), halo, width * 3.0, true)
	var streak := PackedVector2Array([
		Vector2(-width * 0.5, -length),
		Vector2(width * 0.5, -length),
		Vector2(0.0, 0.0),
	])
	var core := Neon.edge(color, 1.8)
	core.a = alpha
	draw_colored_polygon(streak, core)
	draw_circle(Vector2(0.0, -length), width * 0.5, core)
