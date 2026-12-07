@tool
class_name SphynxGuardArt
extends Node2D
## Sphynx Guard: a heavy lavender armour ship shaped like a hairless cat's head, with huge ears,
## wrinkled plating and a front energy shield. Faces down.

const BODY := Color(0.82, 0.6, 1.0)
const BODY_FILL := Color(0.2, 0.12, 0.3)
const BODY_FILL_LIGHT := Color(0.42, 0.28, 0.55)
const SKIN := Color(1.0, 0.68, 0.8)
const EYE := Color(0.7, 1.0, 0.35)
const PUPIL := Color(0.03, 0.06, 0.02)
const SHIELD := Color(1.0, 0.45, 0.95)
const FLAME := Color(0.85, 0.55, 1.0)
const SHIELD_CENTER := Vector2(0, 6)
const SHIELD_RADII := Vector2(54, 40)
const SHIELD_FROM := 0.12 * PI
const SHIELD_TO := 0.88 * PI

## 0 normal, 1 fully white. The hit flash.
@export_range(0.0, 1.0) var flash := 0.0
@export var is_shield_up := true
## 0 calm, 1 just blocked a shot. The shield flares bright.
@export_range(0.0, 1.0) var shield_hit := 0.0

var _time := 0.0


func _process(delta: float) -> void:
	_time += delta
	queue_redraw()


func _draw() -> void:
	_draw_flames()
	_draw_ears()
	_draw_body()
	_draw_wrinkles()
	_draw_eyes()
	if is_shield_up:
		draw_shield()


func _c(color: Color) -> Color:
	return color.lerp(Neon.WHITE, flash)


## The front shield arc. Called by [method _draw] while [member is_shield_up].
func draw_shield() -> void:
	var flicker := 0.85 + 0.15 * sin(_time * 23.0) * sin(_time * 7.0)
	var strength := clampf(flicker + shield_hit, 0.0, 2.0)
	var outer := Neon.arc(SHIELD_CENTER, SHIELD_RADII, SHIELD_FROM, SHIELD_TO, 24)
	var inner := Neon.arc(SHIELD_CENTER, SHIELD_RADII - Vector2(7, 7), SHIELD_TO, SHIELD_FROM, 24)
	var band := outer.duplicate()
	band.append_array(inner)
	var tint := SHIELD.lerp(Neon.WHITE, shield_hit * 0.6)
	draw_colored_polygon(band, Color(tint.r, tint.g, tint.b, 0.22 * strength))
	Neon.line(self, outer, Color(tint.r, tint.g, tint.b, strength * 0.9), 3.0)
	draw_polyline(inner, Neon.edge(Color(tint.r, tint.g, tint.b, 0.5 * strength), 1.2), 1.5, true)

	for i in 7:
		var t := (i + 0.5) / 7.0
		var angle := lerpf(SHIELD_FROM, SHIELD_TO, t)
		var shimmer := 0.5 + 0.5 * sin(_time * 6.0 - i * 0.9)
		var radii := SHIELD_RADII - Vector2(3.5, 3.5)
		var on_arc := SHIELD_CENTER + Vector2(cos(angle) * radii.x, sin(angle) * radii.y)
		draw_circle(on_arc, 1.6, Neon.edge(Color(tint.r, tint.g, tint.b, shimmer * strength), 1.6))


func _draw_flames() -> void:
	for x: float in [-12.0, 12.0]:
		var flicker := 0.8 + 0.2 * sin(_time * 35.0 + x)
		var base := Vector2(x, -26)
		var flame := PackedVector2Array([
			base + Vector2(-4, 0),
			base + Vector2(4, 0),
			base + Vector2(0, -14.0 * flicker),
		])
		draw_colored_polygon(flame, Neon.edge(_c(FLAME), 1.3))


func _draw_ears() -> void:
	var ear := PackedVector2Array([
		Vector2(14, -20),
		Vector2(40, -52),
		Vector2(44, -36),
		Vector2(34, -8),
	])
	var inner := PackedVector2Array([
		Vector2(20, -20),
		Vector2(38, -43),
		Vector2(39, -33),
		Vector2(32, -14),
	])
	for side: float in [-1.0, 1.0]:
		var points := ear if side > 0.0 else Neon.flip_x(ear)
		var inner_points := inner if side > 0.0 else Neon.flip_x(inner)
		Neon.shape(self, points, _c(BODY_FILL), _c(BODY), 2.5)
		Neon.solid(self, inner_points, _c(Neon.fill(SKIN, 0.6)))


func _draw_body() -> void:
	var body := Neon.mirror(PackedVector2Array([
		Vector2(0, -28),
		Vector2(22, -24),
		Vector2(34, -6),
		Vector2(31, 14),
		Vector2(16, 28),
		Vector2(0, 31),
	]))
	Neon.gradient(self, body, _c(BODY_FILL_LIGHT), _c(BODY_FILL))
	Neon.line(self, body, _c(BODY), 3.0, true)

	var plate := Neon.mirror(PackedVector2Array([
		Vector2(0, 12),
		Vector2(10, 14),
		Vector2(6, 24),
		Vector2(0, 26),
	]))
	Neon.shape(self, plate, _c(Neon.fill(SKIN, 0.4)), _c(SKIN), 1.5)


func _draw_wrinkles() -> void:
	for i in 3:
		var y := -21.0 + i * 5.0
		var width := 13.0 - i * 2.5
		var wrinkle := PackedVector2Array([
			Vector2(-width, y + 2),
			Vector2(-width * 0.4, y - 1),
			Vector2(0, y + 1),
			Vector2(width * 0.4, y - 1),
			Vector2(width, y + 2),
		])
		draw_polyline(wrinkle, _c(Neon.fill(BODY, 0.85)), 1.8, true)


func _draw_eyes() -> void:
	for side: float in [-1.0, 1.0]:
		var center := Vector2(12.0 * side, 2)
		var eye := Neon.ellipse(center, Vector2(7, 6), 20)
		Neon.solid(self, eye, Neon.edge(_c(EYE), 1.25))
		var pupil := PackedVector2Array([
			center + Vector2(0, -5),
			center + Vector2(1.6, 0),
			center + Vector2(0, 5),
			center + Vector2(-1.6, 0),
		])
		draw_colored_polygon(pupil, _c(PUPIL))
		var brow := PackedVector2Array([
			center + Vector2(-8.0 * side, -9),
			center + Vector2(7.0 * side, -6),
		])
		draw_polyline(brow, _c(BODY), 2.0, true)
