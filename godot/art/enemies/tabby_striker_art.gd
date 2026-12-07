@tool
class_name TabbyStrikerArt
extends Node2D
## Tabby Striker: an orange dart fighter with tabby stripes, swept wings, a curling tail fin and
## wingtip guns. Faces down.

const BODY := Color(1.0, 0.55, 0.15)
const BODY_FILL := Color(0.38, 0.15, 0.03)
const BODY_FILL_LIGHT := Color(0.7, 0.32, 0.08)
const STRIPE := Color(0.18, 0.06, 0.02)
const EYE := Color(0.55, 1.0, 0.35)
const PUPIL := Color(0.03, 0.05, 0.02)
const GUN := Color(1.0, 0.85, 0.4)
const FLAME := Color(1.0, 0.5, 0.15)
const TAIL_SWAY_SPEED := 4.0

## 0 normal, 1 fully white. The hit flash.
@export_range(0.0, 1.0) var flash := 0.0

var _time := 0.0


func _process(delta: float) -> void:
	_time += delta
	queue_redraw()


func _draw() -> void:
	_draw_tail()
	_draw_flames()
	_draw_wings()
	_draw_hull()
	_draw_ears()
	_draw_eyes()


func _c(color: Color) -> Color:
	return color.lerp(Neon.WHITE, flash)


func _draw_tail() -> void:
	var sway := sin(_time * TAIL_SWAY_SPEED) * 6.0
	var tail := Neon.smooth(PackedVector2Array([
		Vector2(0, -30),
		Vector2(4, -42),
		Vector2(-2 + sway * 0.5, -52),
		Vector2(6 + sway, -60),
	]), 6)
	draw_polyline(tail, _c(BODY_FILL_LIGHT), 7.0, true)
	Neon.line(self, tail, _c(BODY), 2.5)
	Neon.glow_dot(self, tail[tail.size() - 1], 3.0, _c(BODY))


func _draw_flames() -> void:
	for side: float in [-1.0, 1.0]:
		var flicker := 0.75 + 0.25 * sin(_time * 41.0 + side * 2.0)
		var base := Vector2(9.0 * side, -26)
		var flame := PackedVector2Array([
			base + Vector2(-3.5, 0),
			base + Vector2(3.5, 0),
			base + Vector2(0, -16.0 * flicker),
		])
		draw_colored_polygon(flame, Neon.edge(_c(FLAME), 1.4))


func _draw_wings() -> void:
	var wing := PackedVector2Array([
		Vector2(10, -16),
		Vector2(38, -34),
		Vector2(46, -30),
		Vector2(42, -8),
		Vector2(14, 12),
	])
	for side: float in [-1.0, 1.0]:
		var points := wing if side > 0.0 else Neon.flip_x(wing)
		Neon.shape(self, points, _c(BODY_FILL), _c(BODY), 2.0)
		for i in 2:
			var stripe := PackedVector2Array([
				Vector2((22.0 + i * 9.0) * side, -18.0 - i * 6.0),
				Vector2((28.0 + i * 9.0) * side, -22.0 - i * 6.0),
				Vector2((30.0 + i * 8.0) * side, -10.0 - i * 4.0),
				Vector2((25.0 + i * 8.0) * side, -6.0 - i * 4.0),
			])
			Neon.solid(self, stripe, _c(STRIPE))
		var gun := PackedVector2Array([Vector2(43.0 * side, -12), Vector2(43.0 * side, 2)])
		Neon.line(self, gun, _c(GUN), 3.0)
		Neon.glow_dot(self, Vector2(43.0 * side, 3), 2.2, _c(GUN))


func _draw_hull() -> void:
	var hull := Neon.mirror(PackedVector2Array([
		Vector2(0, -34),
		Vector2(8, -30),
		Vector2(13, -10),
		Vector2(11, 14),
		Vector2(5, 34),
		Vector2(0, 42),
	]))
	Neon.gradient(self, hull, _c(BODY_FILL_LIGHT), _c(BODY_FILL))
	for i in 4:
		var y := -22.0 + i * 11.0
		var width := 9.0 - i * 1.2
		var stripe := PackedVector2Array([
			Vector2(-width, y),
			Vector2(0, y + 4),
			Vector2(width, y),
			Vector2(width, y + 3),
			Vector2(0, y + 7),
			Vector2(-width, y + 3),
		])
		Neon.solid(self, stripe, _c(STRIPE))
	Neon.line(self, hull, _c(BODY), 2.5, true)


func _draw_ears() -> void:
	var ear := PackedVector2Array([Vector2(3, -30), Vector2(10, -44), Vector2(12, -24)])
	Neon.shape(self, ear, _c(BODY_FILL), _c(BODY), 2.0)
	Neon.shape(self, Neon.flip_x(ear), _c(BODY_FILL), _c(BODY), 2.0)


func _draw_eyes() -> void:
	for side: float in [-1.0, 1.0]:
		var center := Vector2(4.5 * side, 22)
		var eye := PackedVector2Array([
			center + Vector2(-4.0 * side, -3),
			center + Vector2(3.0 * side, -1),
			center + Vector2(2.0 * side, 3),
			center + Vector2(-3.0 * side, 1),
		])
		Neon.solid(self, eye, Neon.edge(_c(EYE), 1.3))
		draw_line(center + Vector2(0, -2.5), center + Vector2(0, 2.5), _c(PUPIL), 1.2, true)
