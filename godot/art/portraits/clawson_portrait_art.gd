@tool
class_name ClawsonPortraitArt
extends Node2D
## Comms portrait of Sergeant Clawson, commander of the Scratch Post Fortress: a gruff grey tabby
## with a flat-top buzz cut and a catnip stick chewed like a cigar.
## Head-and-shoulders bust centered on the origin, fits a 300x300 box. No frame.

const FUR := Color(0.74, 0.77, 0.82)
const FUR_SHADE := Color(0.56, 0.59, 0.66)
const FUR_DARK := Color(0.3, 0.32, 0.38)
const FUR_EDGE := Color(0.75, 0.85, 1.0)
const MUZZLE := Color(0.88, 0.9, 0.92)
const NOSE := Color(0.55, 0.32, 0.38)
const INNER_EAR := Color(0.85, 0.55, 0.6)
const EYE_WHITE := Color(1.0, 0.98, 0.88)
const IRIS := Color(1.0, 0.78, 0.15)
const PUPIL := Color(0.02, 0.02, 0.03)
const HIGHLIGHT := Color(1.0, 1.0, 1.0)
const OUTLINE := Color(0.08, 0.09, 0.12)
const MOUTH := Color(0.3, 0.03, 0.06)
const TONGUE := Color(0.95, 0.4, 0.5)
const TOOTH := Color(1.0, 1.0, 0.94)
const WHISKER := Color(0.92, 0.95, 1.0)
const STICK := Color(0.35, 0.75, 0.25)
const STICK_DARK := Color(0.16, 0.4, 0.1)
const EMBER := Color(1.0, 0.45, 0.1)
const SMOKE := Color(0.7, 1.0, 0.6, 0.35)
const UNIFORM := Color(0.48, 0.56, 0.27)
const UNIFORM_DARK := Color(0.28, 0.34, 0.15)
const UNIFORM_EDGE := Color(0.7, 0.9, 0.35)
const CHEVRON := Color(1.0, 0.8, 0.2)
const DOG_TAG := Color(0.8, 0.85, 0.9)
const BACKDROP := Color(0.05, 0.1, 0.08)
const BACKDROP_EDGE := Color(0.3, 1.0, 0.6, 0.4)
const SHIP := Color(0.08, 0.2, 0.15)
const SWEAT := Color(0.55, 0.85, 1.0)
const DIM := Color(0.4, 0.4, 0.48)

const BLINK_EVERY := 3.3
const BLINK_TIME := 0.12
const TALK_SPEED := 15.0
const EYE_RADIUS := 16.0
const LEFT_EYE := Vector2(-38, -18)
const RIGHT_EYE := Vector2(38, -18)
const MOUTH_ANCHOR := Vector2(0, 34)
const MOUTH_HALF_WIDTH := 30.0
## Pupils look a little left, toward Ace's portrait.
const LOOK := Vector2(-0.2, 0.0)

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
	_draw_eye(RIGHT_EYE, 1.0)
	_draw_brow(LEFT_EYE, -1.0)
	_draw_brow(RIGHT_EYE, 1.0)
	_draw_nose()
	_draw_mouth()
	_draw_whiskers()
	_draw_catnip_stick()
	if mood == Enums.Mood.DEFEATED:
		_draw_sweat()


func _update_face() -> void:
	# His resting face is a drill sergeant's glare.
	_eye_open = 0.7
	_lid_tilt = 0.45
	_brow_tilt = 0.55
	_brow_raise = 0.0
	_mouth_open = 0.0
	_mouth_smile = -3.0
	_mouth_skew = 0.0
	_pupil_width = 0.8
	_ear_droop = 0.0
	_is_dizzy = false
	_is_squeezed = false
	_is_gritted = false
	_is_wavy = false

	match mood:
		Enums.Mood.TALKING:
			_mouth_open = 0.1 + 0.5 * absf(sin(_time * TALK_SPEED))
		Enums.Mood.GRIN:
			_eye_open = 0.55
			_lid_tilt = 0.2
			_brow_tilt = 0.2
			_mouth_smile = 6.0
			_mouth_skew = -10.0
			_mouth_open = 0.0
		Enums.Mood.WINCE:
			_is_squeezed = true
			_is_gritted = true
			_brow_tilt = 0.8
			_ear_droop = 0.25
		Enums.Mood.SHOUT:
			_eye_open = 1.05
			_lid_tilt = 0.5
			_brow_tilt = 0.9
			_brow_raise = 4.0
			_mouth_open = 1.0
			_mouth_smile = -8.0
			_pupil_width = 0.4
		Enums.Mood.ANGRY:
			_eye_open = 0.62
			_lid_tilt = 0.7
			_brow_tilt = 1.0
			_mouth_open = 0.0
			_is_gritted = true
			_pupil_width = 0.55
			_ear_droop = -0.15
		Enums.Mood.DEFEATED:
			_is_dizzy = true
			_is_wavy = true
			_brow_tilt = -0.6
			_ear_droop = 0.55

	var is_blinking := fmod(_time, BLINK_EVERY) < BLINK_TIME
	if is_blinking:
		_eye_open *= 0.05


func _draw_backdrop() -> void:
	var ring := Neon.ellipse(Vector2.ZERO, Vector2(140, 140), 48)
	Neon.solid(self, ring, BACKDROP)
	draw_polyline(_closed(ring), BACKDROP_EDGE, 3.0, true)

	# The Scratch Post Fortress: a tall tower with turrets, behind him.
	var tower := PackedVector2Array([
		Vector2(-40, -138),
		Vector2(40, -138),
		Vector2(46, 40),
		Vector2(-46, 40),
	])
	Neon.solid(self, tower, SHIP)
	for i in 6:
		var y := -128.0 + i * 26.0
		draw_line(Vector2(-42, y), Vector2(42, y + 10), Color(0.12, 0.28, 0.2), 4.0, true)
	for side: float in [-1.0, 1.0]:
		Neon.solid(self, Neon.ellipse(Vector2(92 * side, -96), Vector2(26, 18), 20), SHIP)
		draw_line(Vector2(92 * side, -96), Vector2(124 * side, -118), SHIP, 8.0, true)


func _draw_body() -> void:
	var half := PackedVector2Array([
		Vector2(0, 58),
		Vector2(64, 60),
		Vector2(120, 82),
		Vector2(146, 114),
		Vector2(150, 150),
		Vector2(0, 150),
	])
	var shirt := Neon.mirror(half)
	Neon.gradient(self, shirt, UNIFORM, UNIFORM_DARK)
	Neon.line(self, shirt, UNIFORM_EDGE, 2.5, true)

	# Thick neck and collar.
	var neck_half := PackedVector2Array([
		Vector2(0, 50),
		Vector2(56, 50),
		Vector2(62, 76),
		Vector2(0, 84),
	])
	Neon.solid(self, Neon.mirror(neck_half), FUR_SHADE)
	for side: float in [-1.0, 1.0]:
		var collar := PackedVector2Array([
			Vector2(8 * side, 84),
			Vector2(62 * side, 72),
			Vector2(74 * side, 96),
			Vector2(30 * side, 104),
		])
		Neon.shape(self, collar, UNIFORM_DARK, UNIFORM_EDGE, 2.0)

		# Sergeant chevrons on the sleeve.
		for i in 3:
			var y := 112.0 + i * 10.0
			var chevron := PackedVector2Array([
				Vector2(108 * side, y),
				Vector2(124 * side, y - 10),
				Vector2(140 * side, y),
			])
			Neon.line(self, chevron, CHEVRON, 3.0)

	# Dog tags. Stolen, obviously.
	var chain := Neon.arc(Vector2(0, 80), Vector2(34, 36), 0.15 * PI, 0.85 * PI, 12)
	draw_polyline(chain, DOG_TAG, 2.0, true)
	var swing := sin(_time * 2.0) * 0.08
	for offset: float in [-6.0, 6.0]:
		var center := Vector2(offset, 124 + offset * 0.5)
		var tag := PackedVector2Array([
			center + Vector2(-9, -12).rotated(swing + offset * 0.03),
			center + Vector2(9, -12).rotated(swing + offset * 0.03),
			center + Vector2(9, 12).rotated(swing + offset * 0.03),
			center + Vector2(-9, 12).rotated(swing + offset * 0.03),
		])
		Neon.shape(self, tag, Color(0.5, 0.52, 0.56), DOG_TAG, 1.5)
		draw_circle(center + Vector2(0, -8).rotated(swing), 2.0, UNIFORM_DARK)


func _draw_ears() -> void:
	for side: float in [-1.0, 1.0]:
		var pivot := Vector2(70 * side, -66)
		var ear := PackedVector2Array([
			Vector2(40 * side, -76),
			Vector2(92 * side, -128),
			Vector2(108 * side, -48),
		])
		ear = _droop(ear, pivot, _ear_droop * side)
		Neon.shape(self, ear, FUR, FUR_EDGE, 3.0)
		var inner := PackedVector2Array([
			Vector2(54 * side, -74),
			Vector2(88 * side, -112),
			Vector2(98 * side, -60),
		])
		Neon.solid(self, _droop(inner, pivot, _ear_droop * side), INNER_EAR)
		# Ear tufts.
		var tuft := PackedVector2Array([Vector2(76 * side, -74), Vector2(84 * side, -96), Vector2(88 * side, -74)])
		Neon.solid(self, _droop(tuft, pivot, _ear_droop * side), MUZZLE)


func _draw_head() -> void:
	# Square jaw, flat top.
	var half := PackedVector2Array([
		Vector2(0, -82),
		Vector2(60, -82),
		Vector2(92, -66),
		Vector2(106, -30),
		Vector2(112, 4),
		Vector2(106, 40),
		Vector2(84, 62),
		Vector2(40, 72),
		Vector2(0, 74),
	])
	var head := Neon.smooth(Neon.mirror(half), 3, true)
	Neon.gradient(self, head, FUR, FUR_SHADE)
	Neon.line(self, head, FUR_EDGE, 3.0, true)

	# Flat-top buzz cut: a block of short bristles.
	var buzz := PackedVector2Array([
		Vector2(-74, -76),
		Vector2(-68, -100),
		Vector2(68, -100),
		Vector2(74, -76),
	])
	Neon.solid(self, buzz, FUR_SHADE)
	for i in 24:
		var x := -66.0 + i * 5.7
		var height := 8.0 + (i % 3) * 2.0
		draw_line(Vector2(x, -84), Vector2(x + 1.0, -100 - height * 0.4), FUR_DARK, 2.5, true)
		draw_line(Vector2(x + 2.0, -98), Vector2(x + 3.0, -100 - height), FUR_SHADE, 2.5, true)
	draw_line(Vector2(-68, -100), Vector2(68, -100), Neon.edge(FUR_EDGE, 1.1), 2.0, true)

	# Tabby stripes on the brow and cheeks.
	var stripes: Array[PackedVector2Array] = [
		PackedVector2Array([Vector2(-6, -80), Vector2(6, -80), Vector2(0, -50)]),
		PackedVector2Array([Vector2(-26, -80), Vector2(-16, -80), Vector2(-18, -58)]),
		PackedVector2Array([Vector2(26, -80), Vector2(16, -80), Vector2(18, -58)]),
		PackedVector2Array([Vector2(-108, -10), Vector2(-102, 0), Vector2(-74, -2)]),
		PackedVector2Array([Vector2(-110, 18), Vector2(-100, 26), Vector2(-78, 18)]),
		PackedVector2Array([Vector2(108, -10), Vector2(102, 0), Vector2(74, -2)]),
		PackedVector2Array([Vector2(110, 18), Vector2(100, 26), Vector2(78, 18)]),
	]
	for stripe in stripes:
		Neon.solid(self, stripe, FUR_DARK)

	# Big square muzzle with stubble.
	Neon.solid(self, Neon.ellipse(Vector2(-22, 32), Vector2(30, 24), 24), MUZZLE)
	Neon.solid(self, Neon.ellipse(Vector2(22, 32), Vector2(30, 24), 24), MUZZLE)
	Neon.solid(self, Neon.ellipse(Vector2(0, 54), Vector2(36, 16), 24), MUZZLE)
	for i in 14:
		var at := Vector2(-36 + (i % 7) * 12, 46.0 + floorf(i / 7.0) * 8.0 + (i % 2) * 3.0)
		draw_circle(at, 1.4, FUR_SHADE)

	# Battle-worn cheek scar.
	draw_line(Vector2(70, 10), Vector2(88, 34), Color(0.85, 0.55, 0.55), 3.0, true)


func _draw_eye(center: Vector2, side: float) -> void:
	var radii := Vector2(EYE_RADIUS * 1.25, EYE_RADIUS)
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
	var iris := Neon.ellipse(center + look, Vector2(EYE_RADIUS * 0.75, EYE_RADIUS * 0.75), 24)
	for part in Geometry2D.intersect_polygons(iris, eye):
		draw_colored_polygon(part, Neon.edge(IRIS, 1.25))

	var pupil_radii := Vector2(EYE_RADIUS * 0.2 * _pupil_width, EYE_RADIUS * 0.6)
	if _pupil_width < 0.5:
		pupil_radii = Vector2(EYE_RADIUS * 0.2, EYE_RADIUS * 0.2)
	var pupil := Neon.ellipse(center + look, pupil_radii, 20)
	for part in Geometry2D.intersect_polygons(pupil, eye):
		draw_colored_polygon(part, PUPIL)

	var shine := center + look + Vector2(-EYE_RADIUS * 0.28, -EYE_RADIUS * 0.25)
	if Geometry2D.is_point_in_polygon(shine, eye):
		draw_circle(shine, EYE_RADIUS * 0.15, HIGHLIGHT)

	draw_polyline(_closed(eye), OUTLINE, 3.0, true)
	var lid_line := PackedVector2Array([lid[0], lid[1]])
	var lid_parts := Geometry2D.intersect_polyline_with_polygon(lid_line, Neon.ellipse(center, radii * 1.08, 32))
	for part in lid_parts:
		draw_polyline(part, OUTLINE, 5.0, true)

	# Heavy bags under his eyes: too many years on watch.
	var bag := Neon.arc(center + Vector2(0, 4), radii * 1.05, 0.2 * PI, 0.8 * PI, 8)
	draw_polyline(bag, FUR_SHADE, 2.5, true)


func _draw_brow(eye: Vector2, side: float) -> void:
	var base_y := eye.y - EYE_RADIUS * 1.45 - _brow_raise
	var inner := Vector2(eye.x - side * EYE_RADIUS * 1.5, base_y + _brow_tilt * EYE_RADIUS * 0.8)
	var outer := Vector2(eye.x + side * EYE_RADIUS * 1.6, base_y - _brow_tilt * EYE_RADIUS * 0.5)
	# One brow cocked up when he grins.
	if mood == Enums.Mood.GRIN and side < 0.0:
		inner.y -= 10.0
		outer.y -= 8.0
	var brow := PackedVector2Array([
		inner + Vector2(0, -8),
		outer + Vector2(0, -6),
		outer + Vector2(side * 5, 3),
		inner + Vector2(0, 7),
	])
	Neon.solid(self, brow, FUR_DARK)


func _draw_nose() -> void:
	var nose := PackedVector2Array([Vector2(-13, 10), Vector2(13, 10), Vector2(0, 23)])
	nose = Neon.smooth(nose, 4, true)
	Neon.solid(self, nose, NOSE)
	draw_polyline(_closed(nose), OUTLINE, 2.0, true)
	draw_circle(Vector2(-4, 13), 2.0, Color(0.85, 0.65, 0.7))
	draw_line(Vector2(0, 23), MOUTH_ANCHOR, OUTLINE, 3.0, true)


func _draw_mouth() -> void:
	var anchor := MOUTH_ANCHOR
	var half := MOUTH_HALF_WIDTH
	var left := anchor + Vector2(-half, -_mouth_smile + minf(_mouth_skew, 0.0))
	var right := anchor + Vector2(half, -_mouth_smile - maxf(_mouth_skew, 0.0))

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
		draw_polyline(Neon.smooth(closed, 4), OUTLINE, 4.0, true)
		return

	var depth := maxf(half * 1.4 * _mouth_open, 10.0)
	var control := PackedVector2Array([
		left,
		anchor + Vector2(-half * 0.45, 5),
		anchor + Vector2(0, 2),
		anchor + Vector2(half * 0.45, 5),
		right,
		anchor + Vector2(half * 0.6, 6 + depth * 0.9),
		anchor + Vector2(0, 6 + depth),
		anchor + Vector2(-half * 0.6, 6 + depth * 0.9),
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


func _draw_catnip_stick() -> void:
	# Chewed in the left corner of his mouth. He drops it when he shouts or loses.
	if mood == Enums.Mood.SHOUT or mood == Enums.Mood.DEFEATED:
		return

	var bob := 0.0
	if mood == Enums.Mood.TALKING:
		bob = sin(_time * TALK_SPEED) * 3.0
	var tilt := -0.35 + bob * 0.03
	var start := MOUTH_ANCHOR + Vector2(-MOUTH_HALF_WIDTH * 0.75, 6 + bob)
	var direction := Vector2(-1, 0).rotated(tilt)
	var finish := start + direction * 62.0
	var normal := direction.orthogonal() * 5.0
	var stick := PackedVector2Array([start + normal, finish + normal, finish - normal, start - normal])
	Neon.shape(self, stick, STICK_DARK, STICK, 2.0)
	for i in 3:
		var at := start.lerp(finish, 0.25 + i * 0.22)
		draw_line(at + normal, at - normal, Neon.edge(STICK, 1.1), 2.0, true)

	var flicker := 0.85 + 0.15 * sin(_time * 17.0)
	Neon.glow_dot(self, finish, 5.0 * flicker, EMBER)

	for i in 3:
		var age := fmod(_time * 0.6 + i / 3.0, 1.0)
		var at := finish + Vector2(sin(age * 7.0 + i) * 8.0, -age * 70.0)
		draw_circle(at, 4.0 + age * 10.0, Color(SMOKE.r, SMOKE.g, SMOKE.b, SMOKE.a * (1.0 - age)))


func _draw_whiskers() -> void:
	var sag := 10.0 if mood == Enums.Mood.DEFEATED else 0.0
	for side: float in [-1.0, 1.0]:
		for i in 3:
			var start := Vector2(48 * side, 30 + i * 7)
			var finish := Vector2(134 * side, 16 + i * 16 + sag * (i + 1))
			var middle := start.lerp(finish, 0.5) + Vector2(0, -4 + sag)
			var whisker := Neon.smooth(PackedVector2Array([start, middle, finish]), 6)
			Neon.line(self, whisker, WHISKER, 1.6)


func _draw_sweat() -> void:
	var bob := sin(_time * 3.0) * 3.0
	var top := Vector2(90, -64 + bob)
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
