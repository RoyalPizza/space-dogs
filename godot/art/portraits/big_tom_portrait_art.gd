@tool
class_name BigTomPortraitArt
extends Node2D
## Comms portrait of Big Tom: a huge orange tomcat with an eye patch, a chewed ear and a scar.
## Head-and-shoulders bust centered on the origin, fits a 300x300 box. No frame.

const FUR := Color(1.0, 0.6, 0.2)
const FUR_DARK := Color(0.6, 0.24, 0.05)
const FUR_EDGE := Color(1.0, 0.6, 0.22)
const CREAM := Color(1.0, 0.88, 0.7)
const NOSE := Color(0.92, 0.42, 0.52)
const INNER_EAR := Color(0.95, 0.55, 0.6)
const EYE_WHITE := Color(1.0, 0.97, 0.84)
const IRIS := Color(0.72, 0.95, 0.15)
const PUPIL := Color(0.02, 0.02, 0.03)
const HIGHLIGHT := Color(1.0, 1.0, 1.0)
const OUTLINE := Color(0.2, 0.06, 0.02)
const MOUTH := Color(0.32, 0.02, 0.05)
const TONGUE := Color(0.95, 0.4, 0.5)
const TOOTH := Color(1.0, 1.0, 0.94)
const PATCH := Color(0.07, 0.07, 0.09)
const PATCH_EDGE := Color(0.45, 0.45, 0.5)
const SCAR := Color(0.98, 0.6, 0.6)
const WHISKER := Color(1.0, 0.95, 0.85)
const JACKET := Color(0.6, 0.08, 0.14)
const JACKET_EDGE := Color(1.0, 0.25, 0.3)
const GOLD := Color(1.0, 0.76, 0.22)
const BACKDROP := Color(0.1, 0.03, 0.05)
const BACKDROP_EDGE := Color(0.9, 0.15, 0.2, 0.4)
const SWEAT := Color(0.55, 0.85, 1.0)
const DIM := Color(0.4, 0.4, 0.48)

const BLINK_EVERY := 3.6
const BLINK_TIME := 0.12
const TALK_SPEED := 14.0
const EYE_RADIUS := 18.0
const LEFT_EYE := Vector2(-40, -24)
const RIGHT_EYE := Vector2(40, -24)
const MOUTH_ANCHOR := Vector2(0, 26)
const MOUTH_HALF_WIDTH := 28.0
## Pupils look a little left, toward Ace's portrait.
const LOOK := Vector2(-0.18, 0.0)

## The face to show.
@export var mood := Enums.Mood.NEUTRAL
## Dark with no glow, for the portrait that isn't speaking.
@export var is_dimmed := false

var _time := 0.0
var _eye_open := 1.0
var _lid_tilt := 0.0
var _brow_tilt := 0.0
var _brow_raise := 0.0
var _mouth_open := 0.0
var _mouth_smile := 0.0
var _mouth_skew := 0.0
var _pupil_width := 1.0
var _ear_droop := 0.0
var _is_dizzy := false
var _is_squeezed := false
var _is_gritted := false
var _is_wavy := false


func _process(delta: float) -> void:
	_time += delta
	self_modulate = DIM if is_dimmed else Color.WHITE
	queue_redraw()


func _draw() -> void:
	_update_face()
	_draw_backdrop()
	_draw_body()
	_draw_ears()
	_draw_head()
	_draw_eye(LEFT_EYE, -1.0)
	_draw_patch()
	_draw_brow(LEFT_EYE, -1.0)
	_draw_brow(RIGHT_EYE, 1.0)
	_draw_nose()
	_draw_mouth()
	_draw_whiskers()
	if mood == Enums.Mood.DEFEATED:
		_draw_sweat()


func _update_face() -> void:
	_eye_open = 0.85
	_lid_tilt = 0.2
	_brow_tilt = 0.3
	_brow_raise = 0.0
	_mouth_open = 0.0
	_mouth_smile = 3.0
	_mouth_skew = 4.0
	_pupil_width = 1.0
	_ear_droop = 0.0
	_is_dizzy = false
	_is_squeezed = false
	_is_gritted = false
	_is_wavy = false

	match mood:
		Enums.Mood.TALKING:
			_mouth_open = 0.1 + 0.55 * absf(sin(_time * TALK_SPEED))
		Enums.Mood.GRIN:
			_eye_open = 0.5
			_lid_tilt = 0.0
			_brow_tilt = -0.1
			_brow_raise = 4.0
			_mouth_open = 0.22
			_mouth_smile = 7.0
			_mouth_skew = 12.0
		Enums.Mood.WINCE:
			_is_squeezed = true
			_is_gritted = true
			_brow_tilt = 0.6
			_ear_droop = 0.25
		Enums.Mood.SHOUT:
			_eye_open = 1.1
			_lid_tilt = 0.35
			_brow_tilt = 0.7
			_brow_raise = 6.0
			_mouth_open = 1.0
			_mouth_smile = -6.0
			_mouth_skew = 0.0
			_pupil_width = 0.45
		Enums.Mood.ANGRY:
			_eye_open = 0.7
			_lid_tilt = 0.55
			_brow_tilt = 0.8
			_mouth_open = 0.3
			_mouth_smile = -8.0
			_mouth_skew = 0.0
			_pupil_width = 0.6
		Enums.Mood.DEFEATED:
			_is_dizzy = true
			_is_wavy = true
			_brow_tilt = -0.6
			_ear_droop = 0.5

	var is_blinking := fmod(_time, BLINK_EVERY) < BLINK_TIME
	if is_blinking:
		_eye_open *= 0.05


func _draw_backdrop() -> void:
	var ring := Neon.ellipse(Vector2.ZERO, Vector2(140, 140), 48)
	Neon.solid(self, ring, BACKDROP)
	draw_polyline(_closed(ring), BACKDROP_EDGE, 3.0, true)

	# Big Tom's warship: a cat-head silhouette behind him.
	var ship_half := PackedVector2Array([
		Vector2(0, -120),
		Vector2(60, -112),
		Vector2(96, -138),
		Vector2(112, -80),
		Vector2(134, -40),
		Vector2(0, -40),
	])
	Neon.solid(self, Neon.mirror(ship_half), Color(0.24, 0.06, 0.09))


func _draw_body() -> void:
	var half := PackedVector2Array([
		Vector2(0, 56),
		Vector2(62, 58),
		Vector2(116, 82),
		Vector2(144, 116),
		Vector2(150, 150),
		Vector2(0, 150),
	])
	var jacket := Neon.mirror(half)
	Neon.gradient(self, jacket, JACKET, Color(0.3, 0.03, 0.07))
	Neon.line(self, jacket, JACKET_EDGE, 2.5, true)

	for side: float in [-1.0, 1.0]:
		var lapel := PackedVector2Array([
			Vector2(18 * side, 64),
			Vector2(58 * side, 62),
			Vector2(30 * side, 150),
		])
		Neon.shape(self, lapel, Color(0.4, 0.04, 0.09), GOLD, 2.0)

		var epaulette := Neon.ellipse(Vector2(112 * side, 92), Vector2(30, 12), 20, 0.5 * side)
		Neon.shape(self, epaulette, Color(0.55, 0.38, 0.06), GOLD, 2.0)
		for i in 4:
			var x := (96.0 + i * 9.0) * side
			draw_line(Vector2(x, 98 + i * 3), Vector2(x, 112 + i * 3), Neon.edge(GOLD, 1.2), 2.0, true)

	_draw_insignia(Vector2(66, 120))

	var fluff := PackedVector2Array([
		Vector2(-44, 54),
		Vector2(-30, 74),
		Vector2(-16, 62),
		Vector2(0, 80),
		Vector2(16, 62),
		Vector2(30, 74),
		Vector2(44, 54),
	])
	Neon.solid(self, fluff, CREAM)


func _draw_insignia(center: Vector2) -> void:
	var badge := PackedVector2Array([
		center + Vector2(-11, -6),
		center + Vector2(-13, -16),
		center + Vector2(-5, -9),
		center + Vector2(5, -9),
		center + Vector2(13, -16),
		center + Vector2(11, -6),
		center + Vector2(10, 6),
		center + Vector2(0, 12),
		center + Vector2(-10, 6),
	])
	Neon.shape(self, badge, Color(0.5, 0.35, 0.05), GOLD, 2.0)


func _draw_ears() -> void:
	var left := PackedVector2Array([
		Vector2(-36, -84),
		Vector2(-98, -140),
		Vector2(-102, -58),
	])
	left = _droop(left, Vector2(-70, -72), -_ear_droop)
	Neon.shape(self, left, FUR, FUR_EDGE, 3.0)
	var left_inner := PackedVector2Array([
		Vector2(-48, -84),
		Vector2(-90, -124),
		Vector2(-92, -70),
	])
	Neon.solid(self, _droop(left_inner, Vector2(-70, -72), -_ear_droop), INNER_EAR)

	# The chewed ear: two bites out of its edge.
	var right := PackedVector2Array([
		Vector2(36, -84),
		Vector2(60, -116),
		Vector2(70, -108),
		Vector2(76, -128),
		Vector2(98, -140),
		Vector2(100, -116),
		Vector2(90, -110),
		Vector2(100, -98),
		Vector2(102, -58),
	])
	right = _droop(right, Vector2(70, -72), _ear_droop)
	Neon.shape(self, right, FUR, FUR_EDGE, 3.0)
	var right_inner := PackedVector2Array([
		Vector2(50, -82),
		Vector2(84, -122),
		Vector2(90, -72),
	])
	Neon.solid(self, _droop(right_inner, Vector2(70, -72), _ear_droop), INNER_EAR)


func _draw_head() -> void:
	var half := PackedVector2Array([
		Vector2(0, -96),
		Vector2(36, -94),
		Vector2(72, -82),
		Vector2(96, -56),
		Vector2(108, -28),
		Vector2(124, -10),
		Vector2(108, 0),
		Vector2(128, 16),
		Vector2(104, 26),
		Vector2(112, 44),
		Vector2(86, 48),
		Vector2(60, 66),
		Vector2(30, 76),
		Vector2(0, 78),
	])
	var head := Neon.smooth(Neon.mirror(half), 3, true)
	Neon.gradient(self, head, FUR, Color(0.9, 0.46, 0.12))
	Neon.line(self, head, FUR_EDGE, 3.0, true)

	var stripes: Array[PackedVector2Array] = [
		PackedVector2Array([Vector2(-7, -95), Vector2(7, -95), Vector2(0, -58)]),
		PackedVector2Array([Vector2(-34, -93), Vector2(-22, -94), Vector2(-20, -66)]),
		PackedVector2Array([Vector2(34, -93), Vector2(22, -94), Vector2(20, -66)]),
		PackedVector2Array([Vector2(-110, -24), Vector2(-104, -12), Vector2(-76, -12)]),
		PackedVector2Array([Vector2(-114, 8), Vector2(-104, 18), Vector2(-80, 8)]),
		PackedVector2Array([Vector2(110, -24), Vector2(104, -12), Vector2(76, -12)]),
		PackedVector2Array([Vector2(114, 8), Vector2(104, 18), Vector2(80, 8)]),
	]
	for stripe in stripes:
		Neon.solid(self, stripe, FUR_DARK)

	# Muzzle and chin.
	Neon.solid(self, Neon.ellipse(Vector2(0, 50), Vector2(30, 18), 24), CREAM)
	Neon.solid(self, Neon.ellipse(Vector2(-21, 26), Vector2(28, 21), 24), CREAM)
	Neon.solid(self, Neon.ellipse(Vector2(21, 26), Vector2(28, 21), 24), CREAM)
	for side: float in [-1.0, 1.0]:
		for i in 3:
			draw_circle(Vector2((14 + i * 8) * side, 30 + (i % 2) * 6), 1.8, FUR_DARK)

	# Scar across the left brow and cheek.
	var scar := PackedVector2Array([Vector2(-66, -54), Vector2(-46, -26), Vector2(-28, 2)])
	draw_polyline(scar, SCAR, 4.0, true)
	for i in 3:
		var t := 0.2 + i * 0.3
		var at := Vector2(-66, -54).lerp(Vector2(-28, 2), t)
		draw_line(at + Vector2(-6, 3), at + Vector2(6, -3), SCAR, 2.0, true)


func _draw_eye(center: Vector2, side: float) -> void:
	var radii := Vector2(EYE_RADIUS * 1.2, EYE_RADIUS)
	var ball := Neon.ellipse(center, radii, 32)

	if _is_dizzy:
		Neon.solid(self, ball, EYE_WHITE)
		var spiral := PackedVector2Array()
		for i in 36:
			var angle := i * 0.55 + _time * 7.0 * side
			var distance := EYE_RADIUS * 0.9 * i / 36.0
			spiral.append(center + Vector2(cos(angle), sin(angle)) * distance)
		draw_polyline(spiral, OUTLINE, 2.5, true)
		draw_polyline(_closed(ball), OUTLINE, 3.0, true)
		return

	if _is_squeezed:
		var tip := center + Vector2(-side * radii.x * 0.6, 0)
		var squint := PackedVector2Array([
			center + Vector2(side * radii.x, -EYE_RADIUS * 0.7),
			tip,
			center + Vector2(side * radii.x, EYE_RADIUS * 0.7),
		])
		draw_polyline(squint, OUTLINE, 5.0, true)
		return

	if _eye_open < 0.12:
		var closed := Neon.arc(center, radii, 0.1 * PI, 0.9 * PI, 10)
		draw_polyline(closed, OUTLINE, 4.0, true)
		return

	var top_y := center.y + EYE_RADIUS - 2.0 * EYE_RADIUS * _eye_open
	var inner_x := center.x - side * radii.x * 1.6
	var outer_x := center.x + side * radii.x * 1.6
	var lid := PackedVector2Array([
		Vector2(inner_x, top_y + _lid_tilt * EYE_RADIUS),
		Vector2(outer_x, top_y - _lid_tilt * EYE_RADIUS * 0.4),
		Vector2(outer_x, center.y + EYE_RADIUS * 3.0),
		Vector2(inner_x, center.y + EYE_RADIUS * 3.0),
	])
	var parts := Geometry2D.intersect_polygons(ball, lid)
	if parts.is_empty():
		return

	var eye: PackedVector2Array = parts[0]
	Neon.solid(self, eye, EYE_WHITE)

	var look := LOOK * EYE_RADIUS
	var iris := Neon.ellipse(center + look, Vector2(EYE_RADIUS * 0.78, EYE_RADIUS * 0.78), 24)
	for part in Geometry2D.intersect_polygons(iris, eye):
		draw_colored_polygon(part, Neon.edge(IRIS, 1.25))

	var pupil_radii := Vector2(EYE_RADIUS * 0.2 * _pupil_width, EYE_RADIUS * 0.62)
	if _pupil_width < 0.5:
		pupil_radii = Vector2(EYE_RADIUS * 0.22, EYE_RADIUS * 0.22)
	var pupil := Neon.ellipse(center + look, pupil_radii, 20)
	for part in Geometry2D.intersect_polygons(pupil, eye):
		draw_colored_polygon(part, PUPIL)

	var shine := center + look + Vector2(-EYE_RADIUS * 0.28, -EYE_RADIUS * 0.3)
	if Geometry2D.is_point_in_polygon(shine, eye):
		draw_circle(shine, EYE_RADIUS * 0.16, HIGHLIGHT)

	draw_polyline(_closed(eye), OUTLINE, 3.0, true)
	var lid_line := PackedVector2Array([lid[0], lid[1]])
	var lid_parts := Geometry2D.intersect_polyline_with_polygon(lid_line, Neon.ellipse(center, radii * 1.08, 32))
	for part in lid_parts:
		draw_polyline(part, OUTLINE, 5.0, true)


func _draw_patch() -> void:
	var strap := PackedVector2Array([Vector2(18, -40), Vector2(-40, -80), Vector2(-90, -66)])
	draw_polyline(strap, PATCH, 6.0, true)
	draw_line(Vector2(64, -18), Vector2(108, -12), PATCH, 6.0, true)

	var patch := Neon.ellipse(RIGHT_EYE + Vector2(2, 2), Vector2(29, 24), 28, 0.15)
	Neon.shape(self, patch, PATCH, PATCH_EDGE, 2.5)
	var stitch := Neon.arc(RIGHT_EYE + Vector2(2, 2), Vector2(22, 17), PI * 1.1, PI * 1.6, 6)
	draw_polyline(stitch, Color(0.3, 0.3, 0.35), 2.0, true)


func _draw_brow(eye: Vector2, side: float) -> void:
	var base_y := eye.y - EYE_RADIUS * 1.45 - _brow_raise
	var inner := Vector2(eye.x - side * EYE_RADIUS * 1.35, base_y + _brow_tilt * EYE_RADIUS * 0.8)
	var outer := Vector2(eye.x + side * EYE_RADIUS * 1.4, base_y - _brow_tilt * EYE_RADIUS * 0.5)
	if mood == Enums.Mood.GRIN and side > 0.0:
		inner.y -= 8.0
		outer.y -= 10.0
	var brow := PackedVector2Array([
		inner + Vector2(0, -5),
		outer + Vector2(0, -4),
		outer + Vector2(side * 4, 2),
		inner + Vector2(0, 6),
	])
	Neon.solid(self, brow, FUR_DARK)


func _draw_nose() -> void:
	var nose := PackedVector2Array([Vector2(-11, 5), Vector2(11, 5), Vector2(0, 16)])
	nose = Neon.smooth(nose, 4, true)
	Neon.solid(self, nose, NOSE)
	draw_polyline(_closed(nose), OUTLINE, 2.0, true)
	draw_circle(Vector2(-3, 8), 2.0, Color(1.0, 0.85, 0.9))
	draw_line(Vector2(0, 16), MOUTH_ANCHOR, OUTLINE, 3.0, true)


func _draw_mouth() -> void:
	var anchor := MOUTH_ANCHOR
	var half := MOUTH_HALF_WIDTH
	var left := anchor + Vector2(-half, -_mouth_smile)
	var right := anchor + Vector2(half, -_mouth_smile - _mouth_skew)

	if _is_wavy:
		var wave := PackedVector2Array()
		for i in 13:
			var t := i / 12.0
			var x := lerpf(-half, half, t)
			var y := 10.0 + absf(x) * 0.25 + sin(t * TAU * 2.0) * 3.0
			wave.append(anchor + Vector2(x, y))
		draw_polyline(wave, OUTLINE, 3.5, true)
		return

	if _is_gritted:
		var teeth := PackedVector2Array([
			anchor + Vector2(-half, 2),
			anchor + Vector2(half, 2),
			anchor + Vector2(half * 0.9, 18),
			anchor + Vector2(-half * 0.9, 18),
		])
		Neon.solid(self, teeth, TOOTH)
		draw_line(anchor + Vector2(-half * 0.95, 10), anchor + Vector2(half * 0.95, 10), OUTLINE, 2.0)
		for i in 5:
			var x := lerpf(-half * 0.7, half * 0.7, i / 4.0)
			draw_line(anchor + Vector2(x, 2), anchor + Vector2(x, 18), OUTLINE, 2.0)
		draw_polyline(_closed(teeth), OUTLINE, 3.0, true)
		return

	if _mouth_open < 0.05:
		var closed := PackedVector2Array([
			left,
			anchor + Vector2(-half * 0.45, 7),
			anchor,
			anchor + Vector2(half * 0.45, 7),
			right,
		])
		draw_polyline(Neon.smooth(closed, 4), OUTLINE, 3.5, true)
		return

	var depth := maxf(half * 1.5 * _mouth_open, 10.0)
	var control := PackedVector2Array([
		left,
		anchor + Vector2(-half * 0.45, 5),
		anchor + Vector2(0, 2),
		anchor + Vector2(half * 0.45, 5),
		right,
		anchor + Vector2(half * 0.55, 6 + depth * 0.85),
		anchor + Vector2(0, 6 + depth),
		anchor + Vector2(-half * 0.55, 6 + depth * 0.85),
	])
	var mouth := Neon.smooth(control, 4, true)
	Neon.solid(self, mouth, MOUTH)

	var tongue := Neon.ellipse(anchor + Vector2(0, 6 + depth * 0.95), Vector2(half * 0.5, depth * 0.4), 20)
	for part in Geometry2D.intersect_polygons(tongue, mouth):
		draw_colored_polygon(part, TONGUE)

	for side: float in [-1.0, 1.0]:
		var x := half * 0.42 * side
		var fang := PackedVector2Array([
			anchor + Vector2(x - 5, 4),
			anchor + Vector2(x + 5, 4),
			anchor + Vector2(x, 4 + minf(13.0, depth * 0.7)),
		])
		draw_colored_polygon(fang, TOOTH)

	draw_polyline(_closed(mouth), OUTLINE, 3.0, true)


func _draw_whiskers() -> void:
	var sag := 10.0 if mood == Enums.Mood.DEFEATED else 0.0
	for side: float in [-1.0, 1.0]:
		for i in 3:
			var start := Vector2(44 * side, 22 + i * 8)
			var finish := Vector2(136 * side, 4 + i * 18 + sag * (i + 1))
			var middle := start.lerp(finish, 0.5) + Vector2(0, -6 + sag)
			var whisker := Neon.smooth(PackedVector2Array([start, middle, finish]), 6)
			Neon.line(self, whisker, WHISKER, 1.6)


func _draw_sweat() -> void:
	var bob := sin(_time * 3.0) * 3.0
	var top := Vector2(92, -70 + bob)
	var drop := PackedVector2Array([
		top,
		top + Vector2(9, 16),
		top + Vector2(6, 24),
		top + Vector2(0, 26),
		top + Vector2(-6, 24),
		top + Vector2(-9, 16),
	])
	drop = Neon.smooth(drop, 3, true)
	Neon.shape(self, drop, Color(0.25, 0.5, 0.8), SWEAT, 2.0)


func _droop(points: PackedVector2Array, pivot: Vector2, amount: float) -> PackedVector2Array:
	var drooped := PackedVector2Array()
	for point in points:
		drooped.append(pivot + (point - pivot).rotated(amount * 0.9))
	return drooped


func _closed(points: PackedVector2Array) -> PackedVector2Array:
	var closed := points.duplicate()
	if not points.is_empty():
		closed.append(points[0])
	return closed
