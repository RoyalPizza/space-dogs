@tool
class_name YarnBomberArt
extends Node2D
## Yarn Bomber: a slow, chubby purple bomber with paw-shaped engine pods and a yarn ball in its open
## bomb bay. Faces down.

const BODY := Color(0.7, 0.4, 1.0)
const BODY_FILL := Color(0.16, 0.07, 0.3)
const BODY_FILL_LIGHT := Color(0.34, 0.16, 0.56)
const PAD := Color(1.0, 0.55, 0.75)
const EYE := Color(1.0, 0.85, 0.3)
const YARN := Color(1.0, 0.3, 0.35)
const YARN_DARK := Color(0.45, 0.06, 0.1)
const BAY := Color(0.04, 0.01, 0.08)
const FLAME := Color(0.8, 0.5, 1.0)
const BOB_SPEED := 2.0

## 0 normal, 1 fully white. The hit flash.
@export_range(0.0, 1.0) var flash := 0.0
## 0 bay empty, 1 yarn ball fully loaded and peeking out. Drops to 0 when a ball is released.
@export_range(0.0, 1.0) var load_amount := 1.0

var _time := 0.0


func _process(delta: float) -> void:
	_time += delta
	queue_redraw()


func _draw() -> void:
	_draw_flames()
	_draw_ears()
	_draw_body()
	_draw_bay()
	_draw_eyes()
	for side: float in [-1.0, 1.0]:
		_draw_paw(Vector2(46.0 * side, 2.0 + sin(_time * BOB_SPEED + side) * 1.5), side)


func _c(color: Color) -> Color:
	return color.lerp(Neon.WHITE, flash)


func _draw_flames() -> void:
	for x: float in [-16.0, 16.0]:
		var flicker := 0.8 + 0.2 * sin(_time * 33.0 + x)
		var base := Vector2(x, -24)
		var flame := PackedVector2Array([
			base + Vector2(-5, 0),
			base + Vector2(5, 0),
			base + Vector2(0, -15.0 * flicker),
		])
		draw_colored_polygon(flame, Neon.edge(_c(FLAME), 1.3))


func _draw_ears() -> void:
	var ear := PackedVector2Array([Vector2(12, -20), Vector2(28, -44), Vector2(32, -14)])
	var inner := PackedVector2Array([Vector2(17, -20), Vector2(27, -36), Vector2(29, -18)])
	for side: float in [-1.0, 1.0]:
		var points := ear if side > 0.0 else Neon.flip_x(ear)
		var inner_points := inner if side > 0.0 else Neon.flip_x(inner)
		Neon.shape(self, points, _c(BODY_FILL), _c(BODY), 2.0)
		Neon.solid(self, inner_points, _c(Neon.fill(PAD, 0.55)))


func _draw_body() -> void:
	var body := Neon.ellipse(Vector2(0, -2), Vector2(36, 27), 36)
	Neon.gradient(self, body, _c(BODY_FILL_LIGHT), _c(BODY_FILL))
	Neon.line(self, body, _c(BODY), 3.0, true)

	var panel := Neon.arc(Vector2(0, -2), Vector2(28, 19), PI * 1.15, PI * 1.85, 12)
	draw_polyline(panel, _c(Neon.fill(BODY, 0.7)), 2.0, true)


func _draw_bay() -> void:
	var bay := Neon.ellipse(Vector2(0, 16), Vector2(15, 10), 24)
	Neon.shape(self, bay, _c(BAY), _c(Neon.fill(BODY, 0.9)), 2.0)
	if load_amount <= 0.0:
		return

	var center := Vector2(0, 14.0 + 5.0 * load_amount)
	var radius := 9.0 * load_amount
	Neon.circle(self, center, radius, _c(YARN_DARK), _c(YARN), 2.0)
	var spin := _time * 1.5
	for i in 3:
		var angle := spin + i * PI / 3.0
		var wrap := Neon.arc(center, Vector2(radius * 0.8, radius * 0.35), 0.0, PI, 10)
		var turned := PackedVector2Array()
		for point in wrap:
			turned.append(center + (point - center).rotated(angle))
		draw_polyline(turned, Neon.edge(_c(YARN), 1.1), 1.3, true)


func _draw_eyes() -> void:
	for side: float in [-1.0, 1.0]:
		var center := Vector2(13.0 * side, -6)
		var lid := Neon.arc(center, Vector2(7, 4.5), 0.0, PI, 10)
		Neon.solid(self, lid, Neon.edge(_c(EYE), 1.2))
		draw_line(center + Vector2(0, 0.5), center + Vector2(0, 4), _c(BAY), 2.0, true)
		draw_line(center + Vector2(-8, -1), center + Vector2(8, -1), _c(BODY), 2.0, true)


func _draw_paw(center: Vector2, side: float) -> void:
	var strut := PackedVector2Array([Vector2(30.0 * side, -2), center + Vector2(-8.0 * side, 0)])
	Neon.line(self, strut, _c(BODY), 3.0)
	var pad := Neon.ellipse(center + Vector2(0, 3), Vector2(11, 10), 24)
	Neon.shape(self, pad, _c(BODY_FILL), _c(BODY), 2.0)
	var heel := Neon.ellipse(center + Vector2(0, 6), Vector2(6, 4.5), 16)
	Neon.solid(self, heel, Neon.edge(_c(PAD), 1.15))
	for i in 3:
		var toe := center + Vector2(-5.5 + i * 5.5, -2.0 - (1.5 if i == 1 else 0.0))
		draw_circle(toe, 2.3, Neon.edge(_c(PAD), 1.15))
