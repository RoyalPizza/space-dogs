@tool
class_name KittenDroneArt
extends Node2D
## Kitten Drone: the basic Feline Fleet fighter. A round cat-head pod with pointed ears, slit eyes
## and whisker antennae. Faces down.

const BODY := Color(1.0, 0.3, 0.72)
const BODY_FILL := Color(0.3, 0.05, 0.22)
const BODY_FILL_LIGHT := Color(0.55, 0.12, 0.42)
const EAR_INNER := Color(1.0, 0.62, 0.85)
const EYE := Color(1.0, 0.9, 0.25)
const PUPIL := Color(0.05, 0.02, 0.05)
const WHISKER := Color(1.0, 0.78, 0.92)
const FLAME := Color(1.0, 0.45, 0.8)
const BLINK_PERIOD := 3.2
const BLINK_TIME := 0.12

## 0 normal, 1 fully white. The hit flash.
@export_range(0.0, 1.0) var flash := 0.0

var _time := 0.0


func _process(delta: float) -> void:
	_time += delta
	queue_redraw()


func _draw() -> void:
	_draw_flame()
	_draw_wings()
	_draw_ears()
	_draw_head()
	_draw_face()
	_draw_whiskers()


func _c(color: Color) -> Color:
	return color.lerp(Neon.WHITE, flash)


func _draw_flame() -> void:
	for side: float in [-1.0, 1.0]:
		var flicker := 0.8 + 0.2 * sin(_time * 37.0 + side)
		var base := Vector2(36.0 * side, -6)
		var flame := PackedVector2Array([
			base + Vector2(-3, 0),
			base + Vector2(3, 0),
			base + Vector2(0, -12.0 * flicker),
		])
		draw_colored_polygon(flame, Neon.edge(_c(FLAME), 1.3))


func _draw_wings() -> void:
	var wing := PackedVector2Array([
		Vector2(20, -8),
		Vector2(33, -8),
		Vector2(40, -6),
		Vector2(42, 4),
		Vector2(36, 10),
		Vector2(22, 8),
	])
	Neon.shape(self, wing, _c(BODY_FILL), _c(BODY), 2.0)
	Neon.shape(self, Neon.flip_x(wing), _c(BODY_FILL), _c(BODY), 2.0)
	Neon.glow_dot(self, Vector2(39, 6), 2.0, _c(EYE))
	Neon.glow_dot(self, Vector2(-39, 6), 2.0, _c(EYE))


func _draw_ears() -> void:
	var ear := PackedVector2Array([Vector2(8, -16), Vector2(18, -36), Vector2(24, -8)])
	var inner := PackedVector2Array([Vector2(12, -16), Vector2(18, -29), Vector2(21, -12)])
	Neon.shape(self, ear, _c(BODY_FILL), _c(BODY), 2.0)
	Neon.shape(self, Neon.flip_x(ear), _c(BODY_FILL), _c(BODY), 2.0)
	Neon.solid(self, inner, _c(Neon.fill(EAR_INNER, 0.7)))
	Neon.solid(self, Neon.flip_x(inner), _c(Neon.fill(EAR_INNER, 0.7)))


func _draw_head() -> void:
	var head := Neon.ellipse(Vector2(0, 0), Vector2(25, 21), 32)
	Neon.gradient(self, head, _c(BODY_FILL), _c(BODY_FILL_LIGHT))
	Neon.line(self, head, _c(BODY), 2.5, true)


func _draw_face() -> void:
	var is_blinking := fmod(_time, BLINK_PERIOD) < BLINK_TIME
	for side: float in [-1.0, 1.0]:
		var center := Vector2(9.5 * side, 3)
		if is_blinking:
			draw_line(center + Vector2(-5, 0), center + Vector2(5, 0), Neon.edge(_c(EYE)), 2.0, true)
			continue
		var eye := PackedVector2Array([
			center + Vector2(-6, 0),
			center + Vector2(-2, -4),
			center + Vector2(4, -3) if side < 0.0 else center + Vector2(2, -4),
			center + Vector2(6, 0),
			center + Vector2(2, 4),
			center + Vector2(-2, 4),
		])
		Neon.solid(self, eye, Neon.edge(_c(EYE), 1.2))
		var pupil := PackedVector2Array([
			center + Vector2(0, -3.5),
			center + Vector2(1.2, 0),
			center + Vector2(0, 3.5),
			center + Vector2(-1.2, 0),
		])
		draw_colored_polygon(pupil, _c(PUPIL))

	var nose := PackedVector2Array([Vector2(-3, 10), Vector2(3, 10), Vector2(0, 13)])
	draw_colored_polygon(nose, Neon.edge(_c(EAR_INNER), 1.2))
	var mouth := PackedVector2Array([
		Vector2(-4, 15),
		Vector2(-2, 16.5),
		Vector2(0, 14),
		Vector2(2, 16.5),
		Vector2(4, 15),
	])
	draw_polyline(mouth, _c(EAR_INNER), 1.5, true)


func _draw_whiskers() -> void:
	var twitch := sin(_time * 5.0) * 1.5
	for side: float in [-1.0, 1.0]:
		for i in 2:
			var from := Vector2(13.0 * side, 9.0 + i * 4.0)
			var to := Vector2((34.0 + i * 2.0) * side, 13.0 + i * 8.0 + twitch * side)
			Neon.line(self, PackedVector2Array([from, to]), _c(WHISKER), 1.5)
		Neon.glow_dot(self, Vector2(36.0 * side, 21.0 + twitch * side), 1.8, _c(WHISKER))
