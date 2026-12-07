@tool
class_name PixAndPurrPortraitArt
extends Node2D
## Comms portrait of Pix and Purr, pilots of the Twin Siamese: two Siamese cats sharing one split
## portrait. Pix is on the left (pink bow), Purr on the right (headset mic).
## Head-and-shoulders bust centered on the origin, fits a 300x300 box. No frame.

const FUR := Color(0.98, 0.93, 0.82)
const FUR_SHADE := Color(0.85, 0.76, 0.62)
const FUR_EDGE := Color(1.0, 0.85, 0.65)
const POINT := Color(0.36, 0.22, 0.15)
const POINT_LIGHT := Color(0.7, 0.54, 0.42)
const NOSE := Color(0.25, 0.14, 0.12)
const INNER_EAR := Color(0.55, 0.32, 0.32)
const EYE_WHITE := Color(1.0, 1.0, 1.0)
const IRIS := Color(0.25, 0.62, 1.0)
const PUPIL := Color(0.02, 0.02, 0.05)
const HIGHLIGHT := Color(1.0, 1.0, 1.0)
const OUTLINE := Color(0.1, 0.05, 0.04)
const MOUTH := Color(0.35, 0.03, 0.08)
const TONGUE := Color(1.0, 0.45, 0.55)
const TOOTH := Color(1.0, 1.0, 0.95)
const WHISKER := Color(1.0, 0.95, 0.9)
const SUIT := Color(0.3, 0.15, 0.36)
const SUIT_DARK := Color(0.14, 0.06, 0.18)
const TRIM := Color(1.0, 0.25, 0.8)
const BOW := Color(1.0, 0.3, 0.65)
const MIC := Color(0.35, 0.9, 1.0)
const BACKDROP_PIX := Color(0.14, 0.03, 0.12)
const BACKDROP_PURR := Color(0.08, 0.04, 0.16)
const BACKDROP_EDGE := Color(1.0, 0.3, 0.8, 0.4)
const SHIP := Color(0.24, 0.07, 0.22)
const SWEAT := Color(0.55, 0.85, 1.0)
const DIM := Color(0.4, 0.4, 0.48)

const PIX := 1
const PURR := 2
const TWIN_OFFSET := 70.0
## Heads are drawn a little larger than the bodies, so the faces read at small sizes.
const HEAD_SCALE := 1.14
const BLINK_EVERY := 3.9
const BLINK_TIME := 0.12
const TALK_SPEED := 14.0
const EYE_RADIUS := 13.0
const EYE_SPREAD := 23.0
const EYE_Y := -6.0
const MOUTH_Y := 28.0
const MOUTH_HALF_WIDTH := 14.0

## The face to show, on both twins.
@export var mood := Enums.Mood.NEUTRAL
## Dark with no glow, for the portrait that isn't speaking.
@export var is_dimmed := false
## Which twin is talking: 0 both, 1 Pix (left), 2 Purr (right). The quiet twin looks at the other.
@export_range(0, 2) var speaker := 0

var _time := 0.0
var _eye_open := 1.0
var _lid_tilt := 0.0
var _brow_tilt := 0.0
var _brow_raise := 0.0
var _mouth_open := 0.0
var _mouth_smile := 0.0
var _mouth_skew := 0.0
var _pupil_width := 1.0
var _look := Vector2.ZERO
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
	_draw_backdrop()
	_draw_twin(PURR, Vector2(TWIN_OFFSET, 0))
	_draw_twin(PIX, Vector2(-TWIN_OFFSET, 0))
	var split := PackedVector2Array([Vector2(8, -140), Vector2(-8, 140)])
	Neon.line(self, split, TRIM, 2.0)


func _draw_twin(twin: int, center: Vector2) -> void:
	var side := -1.0 if twin == PIX else 1.0
	_update_face(twin)
	_draw_body(center, side)
	var head_center := center + Vector2(0, -6)
	draw_set_transform(head_center * (1.0 - HEAD_SCALE), 0.0, Vector2(HEAD_SCALE, HEAD_SCALE))
	center = head_center
	_draw_ears(center, side)
	_draw_head(center)
	_draw_eye(center + Vector2(-EYE_SPREAD, EYE_Y), -1.0)
	_draw_eye(center + Vector2(EYE_SPREAD, EYE_Y), 1.0)
	_draw_brow(center + Vector2(-EYE_SPREAD, EYE_Y), -1.0)
	_draw_brow(center + Vector2(EYE_SPREAD, EYE_Y), 1.0)
	_draw_nose(center)
	_draw_mouth(center + Vector2(0, MOUTH_Y))
	_draw_whiskers(center)
	if twin == PIX:
		_draw_bow(center)
	else:
		_draw_mic(center)
	if mood == Enums.Mood.DEFEATED:
		_draw_sweat(center + Vector2(48 * side, -44))
	draw_set_transform(Vector2.ZERO)


func _update_face(twin: int) -> void:
	var is_speaking := speaker == 0 or speaker == twin
	var twin_phase := 0.0 if twin == PIX else 0.7

	_eye_open = 0.72
	_lid_tilt = 0.15
	_brow_tilt = 0.1
	_brow_raise = 2.0
	_mouth_open = 0.0
	_mouth_smile = 3.0
	_mouth_skew = 4.0 if twin == PURR else -4.0
	_pupil_width = 0.9
	_look = Vector2(-0.2, 0.0)
	if not is_speaking:
		# The quiet twin glances at the one talking.
		_look = Vector2(0.3 if twin == PIX else -0.3, 0.0)
	_ear_droop = 0.0
	_is_dizzy = false
	_is_squeezed = false
	_is_gritted = false
	_is_wavy = false

	match mood:
		Enums.Mood.TALKING:
			if is_speaking:
				_mouth_open = 0.1 + 0.55 * absf(sin(_time * TALK_SPEED + twin_phase))
		Enums.Mood.GRIN:
			_eye_open = 0.45
			_lid_tilt = 0.0
			_brow_raise = 6.0
			_mouth_smile = 7.0
			_mouth_skew = 8.0 if twin == PURR else -8.0
		Enums.Mood.WINCE:
			_is_squeezed = true
			_is_gritted = true
			_brow_tilt = -0.5
			_ear_droop = 0.3
		Enums.Mood.SHOUT:
			_eye_open = 1.1
			_lid_tilt = 0.35
			_brow_tilt = 0.7
			_mouth_open = 1.0
			_mouth_smile = -4.0
			_mouth_skew = 0.0
			_pupil_width = 0.4
		Enums.Mood.ANGRY:
			_eye_open = 0.66
			_lid_tilt = 0.6
			_brow_tilt = 0.85
			_mouth_open = 0.28
			_mouth_smile = -6.0
			_mouth_skew = 0.0
			_pupil_width = 0.55
			_ear_droop = -0.2
		Enums.Mood.DEFEATED:
			_is_dizzy = true
			_is_wavy = true
			_brow_tilt = -0.6
			_ear_droop = 0.5

	var is_blinking := fmod(_time + twin_phase, BLINK_EVERY) < BLINK_TIME
	if is_blinking:
		_eye_open *= 0.05


func _draw_backdrop() -> void:
	var ring := Neon.ellipse(Vector2.ZERO, Vector2(140, 140), 48)
	var left_half := Geometry2D.intersect_polygons(ring, PackedVector2Array([
		Vector2(-150, -150), Vector2(8, -150), Vector2(-8, 150), Vector2(-150, 150),
	]))
	var right_half := Geometry2D.intersect_polygons(ring, PackedVector2Array([
		Vector2(8, -150), Vector2(150, -150), Vector2(150, 150), Vector2(-8, 150),
	]))
	for part in left_half:
		Neon.solid(self, part, BACKDROP_PIX)
	for part in right_half:
		Neon.solid(self, part, BACKDROP_PURR)

	# The Twin Siamese: two mirrored ships, one behind each twin.
	for side: float in [-1.0, 1.0]:
		var ship := PackedVector2Array([
			Vector2(70 * side, -136),
			Vector2(118 * side, -96),
			Vector2(132 * side, -40),
			Vector2(70 * side, -66),
			Vector2(14 * side, -40),
			Vector2(26 * side, -96),
		])
		Neon.solid(self, ship, SHIP)
	draw_polyline(_closed(ring), BACKDROP_EDGE, 3.0, true)


func _draw_body(center: Vector2, side: float) -> void:
	var suit := PackedVector2Array([
		center + Vector2(-40, 48),
		center + Vector2(40, 48),
		center + Vector2(66, 70),
		center + Vector2(76, 150),
		center + Vector2(-76, 150),
		center + Vector2(-66, 70),
	])
	Neon.gradient(self, suit, SUIT, SUIT_DARK)
	Neon.line(self, suit, TRIM, 2.0, true)

	var neck := Neon.ellipse(center + Vector2(0, 50), Vector2(30, 14), 20)
	Neon.solid(self, neck, FUR_SHADE)

	var zip := PackedVector2Array([center + Vector2(0, 64), center + Vector2(0, 150)])
	Neon.line(self, zip, TRIM, 2.0)
	var badge := center + Vector2(-34 * side, 96)
	Neon.circle(self, badge, 10.0, SUIT_DARK, TRIM, 2.0)
	var letter := PackedVector2Array([
		badge + Vector2(-3, 6),
		badge + Vector2(-3, -6),
		badge + Vector2(3, -6),
		badge + Vector2(4, -2),
		badge + Vector2(3, 1),
		badge + Vector2(-3, 1),
	])
	Neon.line(self, letter, TRIM, 1.5)


func _draw_ears(center: Vector2, _side: float) -> void:
	for ear_side: float in [-1.0, 1.0]:
		var pivot := center + Vector2(34 * ear_side, -40)
		var ear := PackedVector2Array([
			center + Vector2(10 * ear_side, -52),
			center + Vector2(62 * ear_side, -110),
			center + Vector2(64 * ear_side, -22),
		])
		ear = _droop(ear, pivot, _ear_droop * ear_side)
		Neon.shape(self, ear, POINT, FUR_EDGE, 2.5)
		var inner := PackedVector2Array([
			center + Vector2(22 * ear_side, -50),
			center + Vector2(56 * ear_side, -94),
			center + Vector2(56 * ear_side, -34),
		])
		Neon.solid(self, _droop(inner, pivot, _ear_droop * ear_side), INNER_EAR)


func _draw_head(center: Vector2) -> void:
	# Siamese heads are a sleek wedge.
	var half := PackedVector2Array([
		Vector2(0, -60),
		Vector2(34, -56),
		Vector2(56, -32),
		Vector2(64, 0),
		Vector2(54, 26),
		Vector2(30, 44),
		Vector2(0, 50),
	])
	var head := Neon.place(Neon.smooth(Neon.mirror(half), 3, true), center)
	Neon.gradient(self, head, FUR, FUR_SHADE)
	Neon.line(self, head, FUR_EDGE, 2.5, true)

	# Seal-point mask over the eyes and muzzle.
	var mask := Neon.place(Neon.ellipse(Vector2(0, 18), Vector2(36, 30), 28), center)
	for part in Geometry2D.intersect_polygons(mask, head):
		Neon.gradient(self, part, POINT_LIGHT, POINT)
	var forehead := Neon.place(PackedVector2Array([Vector2(-12, -30), Vector2(12, -30), Vector2(0, -12)]), center)
	Neon.solid(self, forehead, POINT_LIGHT)

	var muzzle := Neon.place(Neon.ellipse(Vector2(0, 26), Vector2(18, 12), 20), center)
	Neon.solid(self, muzzle, POINT)


func _draw_eye(center: Vector2, side: float) -> void:
	var radii := Vector2(EYE_RADIUS * 1.35, EYE_RADIUS)
	var ball := Neon.ellipse(center, radii, 32)

	if _is_dizzy:
		Neon.solid(self, ball, EYE_WHITE)
		var spiral := PackedVector2Array()
		for i in 30:
			var angle := i * 0.6 + _time * 7.0 * side
			var distance := EYE_RADIUS * 0.9 * i / 30.0
			spiral.append(center + Vector2(cos(angle), sin(angle)) * distance)
		draw_polyline(spiral, OUTLINE, 2.0, true)
		draw_polyline(_closed(ball), OUTLINE, 2.5, true)
		return

	if _is_squeezed:
		var tip := center + Vector2(-side * radii.x * 0.6, 0)
		var squint := PackedVector2Array([
			center + Vector2(side * radii.x, -EYE_RADIUS * 0.7),
			tip,
			center + Vector2(side * radii.x, EYE_RADIUS * 0.7),
		])
		draw_polyline(squint, OUTLINE, 4.5, true)
		return

	if _eye_open < 0.12:
		var closed := Neon.arc(center, radii, 0.1 * PI, 0.9 * PI, 10)
		draw_polyline(closed, OUTLINE, 3.5, true)
		return

	# Almond eyes slant up at the outer corner.
	var top_y := center.y + EYE_RADIUS - 2.0 * EYE_RADIUS * _eye_open
	var inner_x := center.x - side * radii.x * 1.6
	var outer_x := center.x + side * radii.x * 1.6
	var lid := PackedVector2Array([
		Vector2(inner_x, top_y + _lid_tilt * EYE_RADIUS),
		Vector2(outer_x, top_y - _lid_tilt * EYE_RADIUS * 0.4 - 4.0),
		Vector2(outer_x, center.y + EYE_RADIUS * 3.0),
		Vector2(inner_x, center.y + EYE_RADIUS * 3.0),
	])
	var parts := Geometry2D.intersect_polygons(ball, lid)
	if parts.is_empty():
		return

	var eye: PackedVector2Array = parts[0]
	Neon.solid(self, eye, EYE_WHITE)

	var look := _look * EYE_RADIUS
	var iris := Neon.ellipse(center + look, Vector2(EYE_RADIUS * 0.85, EYE_RADIUS * 0.85), 24)
	for part in Geometry2D.intersect_polygons(iris, eye):
		draw_colored_polygon(part, Neon.edge(IRIS, 1.3))

	var pupil_radii := Vector2(EYE_RADIUS * 0.2 * _pupil_width, EYE_RADIUS * 0.62)
	if _pupil_width < 0.5:
		pupil_radii = Vector2(EYE_RADIUS * 0.24, EYE_RADIUS * 0.24)
	var pupil := Neon.ellipse(center + look, pupil_radii, 20)
	for part in Geometry2D.intersect_polygons(pupil, eye):
		draw_colored_polygon(part, PUPIL)

	var shine := center + look + Vector2(-EYE_RADIUS * 0.3, -EYE_RADIUS * 0.3)
	if Geometry2D.is_point_in_polygon(shine, eye):
		draw_circle(shine, EYE_RADIUS * 0.18, HIGHLIGHT)

	draw_polyline(_closed(eye), OUTLINE, 2.5, true)
	var lid_line := PackedVector2Array([lid[0], lid[1]])
	var lid_parts := Geometry2D.intersect_polyline_with_polygon(lid_line, Neon.ellipse(center, radii * 1.08, 32))
	for part in lid_parts:
		draw_polyline(part, OUTLINE, 4.0, true)


func _draw_brow(eye: Vector2, side: float) -> void:
	var base_y := eye.y - EYE_RADIUS * 1.55 - _brow_raise
	var inner := Vector2(eye.x - side * EYE_RADIUS * 1.0, base_y + _brow_tilt * EYE_RADIUS * 0.8)
	var outer := Vector2(eye.x + side * EYE_RADIUS * 1.3, base_y - _brow_tilt * EYE_RADIUS * 0.5)
	var middle := inner.lerp(outer, 0.5) + Vector2(0, -4)
	draw_polyline(Neon.smooth(PackedVector2Array([inner, middle, outer]), 4), POINT, 3.5, true)


func _draw_nose(center: Vector2) -> void:
	var nose := Neon.place(PackedVector2Array([Vector2(-7, 14), Vector2(7, 14), Vector2(0, 21)]), center)
	nose = Neon.smooth(nose, 4, true)
	Neon.solid(self, nose, NOSE)
	draw_line(center + Vector2(0, 21), center + Vector2(0, MOUTH_Y), FUR_SHADE, 2.0, true)


func _draw_mouth(anchor: Vector2) -> void:
	var half := MOUTH_HALF_WIDTH
	var left := anchor + Vector2(-half, -_mouth_smile + minf(_mouth_skew, 0.0))
	var right := anchor + Vector2(half, -_mouth_smile - maxf(_mouth_skew, 0.0))

	if _is_wavy:
		var wave := PackedVector2Array()
		for i in 11:
			var t := i / 10.0
			var x := lerpf(-half, half, t)
			var y := 7.0 + absf(x) * 0.3 + sin(t * TAU * 2.0) * 2.0
			wave.append(anchor + Vector2(x, y))
		draw_polyline(wave, FUR, 3.0, true)
		return

	if _is_gritted:
		var teeth := PackedVector2Array([
			anchor + Vector2(-half, 1),
			anchor + Vector2(half, 1),
			anchor + Vector2(half * 0.9, 12),
			anchor + Vector2(-half * 0.9, 12),
		])
		Neon.solid(self, teeth, TOOTH)
		draw_line(anchor + Vector2(-half * 0.95, 6.5), anchor + Vector2(half * 0.95, 6.5), OUTLINE, 1.5)
		for i in 4:
			var x := lerpf(-half * 0.6, half * 0.6, i / 3.0)
			draw_line(anchor + Vector2(x, 1), anchor + Vector2(x, 12), OUTLINE, 1.5)
		draw_polyline(_closed(teeth), OUTLINE, 2.0, true)
		return

	if _mouth_open < 0.05:
		var closed := PackedVector2Array([
			left,
			anchor + Vector2(-half * 0.45, 5),
			anchor,
			anchor + Vector2(half * 0.45, 5),
			right,
		])
		draw_polyline(Neon.smooth(closed, 4), FUR, 3.0, true)
		return

	var depth := maxf(half * 1.6 * _mouth_open, 8.0)
	var control := PackedVector2Array([
		left,
		anchor + Vector2(-half * 0.45, 3),
		anchor + Vector2(0, 1),
		anchor + Vector2(half * 0.45, 3),
		right,
		anchor + Vector2(half * 0.55, 4 + depth * 0.85),
		anchor + Vector2(0, 4 + depth),
		anchor + Vector2(-half * 0.55, 4 + depth * 0.85),
	])
	var mouth := Neon.smooth(control, 4, true)
	Neon.solid(self, mouth, MOUTH)

	var tongue := Neon.ellipse(anchor + Vector2(0, 4 + depth * 0.95), Vector2(half * 0.5, depth * 0.4), 20)
	for part in Geometry2D.intersect_polygons(tongue, mouth):
		draw_colored_polygon(part, TONGUE)

	for fang_side: float in [-1.0, 1.0]:
		var x := half * 0.42 * fang_side
		var fang := PackedVector2Array([
			anchor + Vector2(x - 3, 2),
			anchor + Vector2(x + 3, 2),
			anchor + Vector2(x, 2 + minf(8.0, depth * 0.6)),
		])
		draw_colored_polygon(fang, TOOTH)

	draw_polyline(_closed(mouth), FUR, 2.0, true)


func _draw_whiskers(center: Vector2) -> void:
	var sag := 7.0 if mood == Enums.Mood.DEFEATED else 0.0
	for side: float in [-1.0, 1.0]:
		for i in 2:
			var start := center + Vector2(22 * side, 28 + i * 6)
			var finish := center + Vector2(76 * side, 18 + i * 14 + sag * (i + 1))
			var middle := start.lerp(finish, 0.5) + Vector2(0, -5 + sag)
			Neon.line(self, Neon.smooth(PackedVector2Array([start, middle, finish]), 5), WHISKER, 1.3)


func _draw_bow(center: Vector2) -> void:
	var knot := center + Vector2(-46, -66)
	if _ear_droop != 0.0:
		knot = center + Vector2(-34, -40) + (Vector2(-12, -26)).rotated(-_ear_droop * 0.9)
	var bob := sin(_time * 3.0) * 0.1
	for side: float in [-1.0, 1.0]:
		var loop := PackedVector2Array([
			knot,
			knot + Vector2(20 * side, -14).rotated(bob),
			knot + Vector2(24 * side, 4).rotated(bob),
		])
		Neon.shape(self, Neon.smooth(loop, 4, true), Neon.fill(BOW, 0.7), BOW, 2.0)
	Neon.glow_dot(self, knot, 4.5, BOW)


func _draw_mic(center: Vector2) -> void:
	var band := Neon.arc(center + Vector2(0, -8), Vector2(66, 62), PI * 1.05, PI * 1.95, 16)
	Neon.line(self, band, MIC, 2.0)
	var ear_cup := center + Vector2(62, -6)
	Neon.circle(self, ear_cup, 11.0, SUIT, MIC, 2.0)
	var boom := Neon.smooth(PackedVector2Array([
		ear_cup,
		ear_cup + Vector2(0, 26),
		center + Vector2(28, 38),
	]), 5)
	Neon.line(self, boom, MIC, 2.0)
	var blink := 1.0 if fmod(_time, 1.0) < 0.5 else 0.5
	Neon.glow_dot(self, center + Vector2(26, 38), 3.5 * blink, MIC)


func _draw_sweat(top: Vector2) -> void:
	var bob := sin(_time * 3.0) * 3.0
	top.y += bob
	var drop := PackedVector2Array([
		top,
		top + Vector2(7, 12),
		top + Vector2(5, 18),
		top + Vector2(0, 20),
		top + Vector2(-5, 18),
		top + Vector2(-7, 12),
	])
	Neon.shape(self, Neon.smooth(drop, 3, true), Color(0.25, 0.5, 0.8), SWEAT, 2.0)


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
