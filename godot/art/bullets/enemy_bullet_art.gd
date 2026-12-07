@tool
class_name EnemyBulletArt
extends Node2D
## A Feline Fleet bullet: a pulsing hot-pink orb with a white core. Bright, so it's never missed.

const DEFAULT_TINT := Neon.MAGENTA
const RADIUS := 6.0

@export var tint := DEFAULT_TINT

var _time := 0.0


func _process(delta: float) -> void:
	_time += delta
	queue_redraw()


func _draw() -> void:
	var pulse := 1.0 + 0.15 * sin(_time * 18.0)
	draw_circle(Vector2.ZERO, RADIUS * 2.0 * pulse, Color(tint.r, tint.g, tint.b, 0.2))
	draw_circle(Vector2.ZERO, RADIUS * pulse, Neon.edge(tint, 1.6))
	draw_circle(Vector2.ZERO, RADIUS * 0.45, Color(2.5, 2.3, 2.4))
