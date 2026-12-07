@tool
class_name EmperorWhiskersPortraitArt
extends Node2D
## Comms portrait of Emperor Whiskers, ruler of the Feline Fleet: a black cat on his throne, with
## enormous white whiskers, a monocle and a high-collared cape.
## Head-and-shoulders bust centered on the origin, fits a 300x300 box. No frame.

const FUR := Color(0.14, 0.12, 0.19)
const FUR_SHADE := Color(0.07, 0.06, 0.1)
const FUR_EDGE := Color(0.62, 0.42, 1.0)
const FUR_SHINE := Color(0.3, 0.26, 0.4)
const MUZZLE := Color(0.22, 0.2, 0.28)
const NOSE := Color(0.55, 0.3, 0.4)
const INNER_EAR := Color(0.38, 0.22, 0.32)
const EYE_WHITE := Color(0.98, 1.0, 0.85)
const IRIS := Color(0.55, 1.0, 0.25)
const PUPIL := Color(0.02, 0.02, 0.03)
const HIGHLIGHT := Color(1.0, 1.0, 1.0)
const OUTLINE := Color(0.02, 0.01, 0.04)
const FEATURE := Color(0.78, 0.72, 0.9)
const MOUTH := Color(0.3, 0.02, 0.08)
const TONGUE := Color(0.9, 0.35, 0.5)
const TOOTH := Color(1.0, 1.0, 0.94)
const WHISKER := Color(1.0, 1.0, 1.0)
const CAPE := Color(0.7, 0.06, 0.12)
const CAPE_DARK := Color(0.32, 0.02, 0.06)
const CAPE_EDGE := Color(1.0, 0.3, 0.3)
const COLLAR := Color(0.45, 0.04, 0.1)
const GOLD := Color(1.0, 0.8, 0.25)
const GOLD_DARK := Color(0.6, 0.42, 0.08)
const GLASS := Color(0.75, 0.9, 1.0, 0.22)
const THRONE := Color(0.2, 0.08, 0.3)
const THRONE_DARK := Color(0.1, 0.03, 0.16)
const THRONE_EDGE := Color(0.75, 0.4, 1.0)
const RUBY := Color(1.0, 0.15, 0.3)
const BACKDROP := Color(0.06, 0.02, 0.08)
const BACKDROP_EDGE := Color(0.7, 0.3, 1.0, 0.4)
const SWEAT := Color(0.55, 0.85, 1.0)
const DIM := Color(0.4, 0.4, 0.48)

const BLINK_EVERY := 4.6
const BLINK_TIME := 0.14
const TALK_SPEED := 12.0
const EYE_RADIUS := 16.0
const LEFT_EYE := Vector2(-36, -16)
const RIGHT_EYE := Vector2(36, -16)
const MOUTH_ANCHOR := Vector2(0, 30)
const MOUTH_HALF_WIDTH := 24.0
const MONOCLE_RADIUS := 25.0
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
var _whisker_lift := 0.0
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
	_draw_throne()
	_draw_collar()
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
	_draw_monocle()
	if mood == Enums.Mood.DEFEATED:
		_draw_sweat()


func _update_face() -> void:
	# His resting face: calm, superior, slightly amused.
	_eye_open = 0.6
	_lid_tilt = 0.05
	_brow_tilt = 0.15
	_brow_raise = 2.0
	_mouth_open = 0.0
	_mouth_smile = 4.0
	_mouth_skew = 5.0
	_pupil_width = 0.8
	_ear_droop = 0.0
	_whisker_lift = 0.0
	_is_dizzy = false
	_is_squeezed = false
	_is_gritted = false
	_is_wavy = false

	match mood:
		Enums.Mood.TALKING:
			_mouth_open = 0.08 + 0.5 * absf(sin(_time * TALK_SPEED))
		Enums.Mood.GRIN:
			_eye_open = 0.45
			_lid_tilt = 0.25
			_brow_tilt = 0.4
			_mouth_open = 0.25
			_mouth_smile = 9.0
			_mouth_skew = 6.0
			_whisker_lift = 8.0
		Enums.Mood.WINCE:
			_is_squeezed = true
			_is_gritted = true
			_brow_tilt = 0.6
			_ear_droop = 0.3
		Enums.Mood.SHOUT:
			_eye_open = 1.1
			_lid_tilt = 0.4
			_brow_tilt = 0.8
			_brow_raise = 6.0
			_mouth_open = 1.0
			_mouth_smile = -6.0
			_mouth_skew = 0.0
			_pupil_width = 0.4
			_whisker_lift = 12.0
		Enums.Mood.ANGRY:
			_eye_open = 0.7
			_lid_tilt = 0.6
			_brow_tilt = 0.9
			_mouth_open = 0.35
			_mouth_smile = -8.0
			_mouth_skew = 0.0
			_pupil_width = 0.5
			_ear_droop = -0.2
			_whisker_lift = 6.0
		Enums.Mood.DEFEATED:
			_is_dizzy = true
			_is_wavy = true
			_brow_tilt = -0.6
			_ear_droop = 0.5
			_whisker_lift = -18.0

	var is_blinking := fmod(_time, BLINK_EVERY) < BLINK_TIME
	if is_blinking:
		_eye_open *= 0.05


func _draw_backdrop() -> void:
	var ring := Neon.ellipse(Vector2.ZERO, Vector2(140, 140), 48)
	Neon.solid(self, ring, BACKDROP)
	draw_polyline(_closed(ring), BACKDROP_EDGE, 3.0, true)


func _draw_throne() -> void:
	var half := PackedVector2Array([
		Vector2(0, -150),
		Vector2(22, -132),
		Vector2(40, -146),
		Vector2(58, -126),
		Vector2(84, -136),
		Vector2(96, -108),
		Vector2(116, -100),
		Vector2(118, 40),
		Vector2(0, 40),
	])
	var throne := Neon.mirror(half)
	Neon.gradient(self, throne, THRONE, THRONE_DARK)
	Neon.line(self, throne, THRONE_EDGE, 2.5, true)

	var inner := Neon.mirror(PackedVector2Array([
		Vector2(0, -126),
		Vector2(60, -112),
		Vector2(98, -88),
		Vector2(100, 40),
		Vector2(0, 40),
	]))
	Neon.line(self, inner, GOLD, 2.0, true)
	Neon.glow_dot(self, Vector2(0, -138), 5.0 + sin(_time * 3.0), RUBY)
	for side: float in [-1.0, 1.0]:
		Neon.glow_dot(self, Vector2(40 * side, -136), 3.0, GOLD)
		Neon.glow_dot(self, Vector2(84 * side, -126), 3.0, GOLD)


func _draw_collar() -> void:
	# The cape's tall collar flares up behind his head.
	for side: float in [-1.0, 1.0]:
		var collar := PackedVector2Array([
			Vector2(30 * side, 60),
			Vector2(96 * side, -8),
			Vector2(124 * side, -34),
			Vector2(116 * side, 30),
			Vector2(92 * side, 84),
		])
		Neon.shape(self, collar, COLLAR, CAPE_EDGE, 2.5)
		var lining := PackedVector2Array([
			Vector2(42 * side, 58),
			Vector2(100 * side, 2),
			Vector2(108 * side, 30),
			Vector2(88 * side, 72),
		])
		Neon.solid(self, lining, Color(0.55, 0.12, 0.2))


func _draw_body() -> void:
	var half := PackedVector2Array([
		Vector2(0, 56),
		Vector2(60, 60),
		Vector2(116, 84),
		Vector2(146, 116),
		Vector2(150, 150),
		Vector2(0, 150),
	])
	var cape := Neon.mirror(half)
	Neon.gradient(self, cape, CAPE, CAPE_DARK)
	Neon.line(self, cape, CAPE_EDGE, 2.5, true)

	# Black fur chest under the cape, with a jewelled clasp.
	var chest := Neon.mirror(PackedVector2Array([
		Vector2(0, 56),
		Vector2(40, 58),
		Vector2(30, 150),
		Vector2(0, 150),
	]))
	Neon.solid(self, chest, FUR)
	var chain := PackedVector2Array([Vector2(-46, 78), Vector2(0, 92), Vector2(46, 78)])
	Neon.line(self, Neon.smooth(chain, 6), GOLD, 2.5)
	var clasp := Neon.ellipse(Vector2(0, 94), Vector2(14, 12), 20)
	Neon.shape(self, clasp, GOLD_DARK, GOLD, 2.0)
	Neon.glow_dot(self, Vector2(0, 94), 5.0, RUBY)

	for i in 3:
		var medal := Vector2(-72 + i * 16, 118 + (i % 2) * 6)
		Neon.circle(self, medal, 6.0, GOLD_DARK, GOLD, 1.5)


func _draw_ears() -> void:
	for side: float in [-1.0, 1.0]:
		var pivot := Vector2(62 * side, -62)
		var ear := PackedVector2Array([
			Vector2(30 * side, -76),
			Vector2(78 * side, -136),
			Vector2(98 * side, -40),
		])
		ear = _droop(ear, pivot, _ear_droop * side)
		Neon.shape(self, ear, FUR, FUR_EDGE, 2.5)
		var inner := PackedVector2Array([
			Vector2(44 * side, -72),
			Vector2(76 * side, -118),
			Vector2(88 * side, -54),
		])
		Neon.solid(self, _droop(inner, pivot, _ear_droop * side), INNER_EAR)
		var tuft := PackedVector2Array([
			Vector2(76 * side, -136),
			Vector2(72 * side, -150),
			Vector2(80 * side, -140),
			Vector2(86 * side, -152),
			Vector2(84 * side, -128),
		])
		Neon.solid(self, _droop(tuft, pivot, _ear_droop * side), FUR)


func _draw_head() -> void:
	var half := PackedVector2Array([
		Vector2(0, -82),
		Vector2(40, -80),
		Vector2(74, -62),
		Vector2(92, -30),
		Vector2(100, 2),
		Vector2(90, 36),
		Vector2(62, 58),
		Vector2(28, 68),
		Vector2(0, 70),
	])
	var head := Neon.smooth(Neon.mirror(half), 3, true)
	Neon.gradient(self, head, FUR_SHINE, FUR)
	Neon.line(self, head, FUR_EDGE, 3.0, true)

	# Glossy fur sheen across the brow.
	var sheen := Neon.arc(Vector2(0, -40), Vector2(60, 34), PI * 1.2, PI * 1.45, 8)
	draw_polyline(sheen, Color(0.55, 0.48, 0.75, 0.7), 3.0, true)

	Neon.solid(self, Neon.ellipse(Vector2(-18, 30), Vector2(24, 17), 24), MUZZLE)
	Neon.solid(self, Neon.ellipse(Vector2(18, 30), Vector2(24, 17), 24), MUZZLE)
	Neon.solid(self, Neon.ellipse(Vector2(0, 50), Vector2(22, 12), 20), MUZZLE)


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
		draw_polyline(_closed(ball), FEATURE, 2.5, true)
		return

	if _is_squeezed:
		var tip := center + Vector2(-side * radii.x * 0.6, 0)
		var squint := PackedVector2Array([
			center + Vector2(side * radii.x, -EYE_RADIUS * 0.7),
			tip,
			center + Vector2(side * radii.x, EYE_RADIUS * 0.7),
		])
		draw_polyline(squint, FEATURE, 4.5, true)
		return

	if _eye_open < 0.12:
		var closed := Neon.arc(center, radii, 0.1 * PI, 0.9 * PI, 10)
		draw_polyline(closed, FEATURE, 3.5, true)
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
	# Black cats' eyes are mostly iris, and they glow.
	Neon.solid(self, eye, Neon.edge(IRIS, 1.15))

	var look := LOOK * EYE_RADIUS
	var pupil_radii := Vector2(EYE_RADIUS * 0.2 * _pupil_width, EYE_RADIUS * 0.75)
	if _pupil_width < 0.5:
		pupil_radii = Vector2(EYE_RADIUS * 0.22, EYE_RADIUS * 0.22)
	var pupil := Neon.ellipse(center + look, pupil_radii, 20)
	for part in Geometry2D.intersect_polygons(pupil, eye):
		draw_colored_polygon(part, PUPIL)

	var shine := center + look + Vector2(-EYE_RADIUS * 0.4, -EYE_RADIUS * 0.25)
	if Geometry2D.is_point_in_polygon(shine, eye):
		draw_circle(shine, EYE_RADIUS * 0.14, HIGHLIGHT)

	draw_polyline(_closed(eye), OUTLINE, 3.0, true)
	var lid_line := PackedVector2Array([lid[0], lid[1]])
	var lid_parts := Geometry2D.intersect_polyline_with_polygon(lid_line, Neon.ellipse(center, radii * 1.08, 32))
	for part in lid_parts:
		draw_polyline(part, OUTLINE, 5.0, true)


func _draw_brow(eye: Vector2, side: float) -> void:
	var base_y := eye.y - EYE_RADIUS * 1.5 - _brow_raise
	var inner := Vector2(eye.x - side * EYE_RADIUS * 1.2, base_y + _brow_tilt * EYE_RADIUS * 0.8)
	var outer := Vector2(eye.x + side * EYE_RADIUS * 1.4, base_y - _brow_tilt * EYE_RADIUS * 0.5)
	# The monocle brow stays cocked up.
	if side > 0.0 and mood != Enums.Mood.DEFEATED:
		inner.y -= 8.0
		outer.y -= 10.0
	var middle := inner.lerp(outer, 0.5) + Vector2(0, -5)
	draw_polyline(Neon.smooth(PackedVector2Array([inner, middle, outer]), 4), FEATURE, 4.0, true)


func _draw_nose() -> void:
	var nose := PackedVector2Array([Vector2(-10, 13), Vector2(10, 13), Vector2(0, 23)])
	nose = Neon.smooth(nose, 4, true)
	Neon.solid(self, nose, NOSE)
	draw_circle(Vector2(-3, 16), 1.8, Color(0.85, 0.6, 0.7))
	draw_line(Vector2(0, 23), MOUTH_ANCHOR, FEATURE, 2.5, true)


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
			var y := 9.0 + absf(x) * 0.3 + sin(t * TAU * 2.0) * 3.0
			wave.append(anchor + Vector2(x, y))
		draw_polyline(wave, FEATURE, 3.5, true)
		return

	if _is_gritted:
		var teeth := PackedVector2Array([
			anchor + Vector2(-half, 2),
			anchor + Vector2(half, 2),
			anchor + Vector2(half * 0.9, 16),
			anchor + Vector2(-half * 0.9, 16),
		])
		Neon.solid(self, teeth, TOOTH)
		draw_line(anchor + Vector2(-half * 0.95, 9), anchor + Vector2(half * 0.95, 9), OUTLINE, 2.0)
		for i in 5:
			var x := lerpf(-half * 0.7, half * 0.7, i / 4.0)
			draw_line(anchor + Vector2(x, 2), anchor + Vector2(x, 16), OUTLINE, 2.0)
		draw_polyline(_closed(teeth), FEATURE, 2.5, true)
		return

	if _mouth_open < 0.05:
		var closed := PackedVector2Array([
			left,
			anchor + Vector2(-half * 0.45, 7),
			anchor,
			anchor + Vector2(half * 0.45, 7),
			right,
		])
		draw_polyline(Neon.smooth(closed, 4), FEATURE, 3.5, true)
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
			anchor + Vector2(x - 4.5, 4),
			anchor + Vector2(x + 4.5, 4),
			anchor + Vector2(x, 4 + minf(12.0, depth * 0.7)),
		])
		draw_colored_polygon(fang, TOOTH)

	draw_polyline(_closed(mouth), FEATURE, 2.5, true)


func _draw_whiskers() -> void:
	# Enormous handlebar whiskers that curl up at the tips. They twitch now and then.
	var twitch := 0.0
	var twitch_phase := fmod(_time, 2.8)
	if twitch_phase < 0.25:
		twitch = sin(twitch_phase / 0.25 * PI) * 5.0
	for side: float in [-1.0, 1.0]:
		for i in 3:
			var lift := _whisker_lift + twitch
			var start := Vector2(34 * side, 30 + i * 6)
			var middle := Vector2(96 * side, 32 + i * 12 - lift * 0.4)
			var outer := Vector2(140 * side, 18 + i * 16 - lift)
			var curl := Vector2(150 * side, -2 + i * 14 - lift * 1.4)
			var whisker := Neon.smooth(PackedVector2Array([start, middle, outer, curl]), 6)
			Neon.line(self, whisker, WHISKER, 2.6 - i * 0.5)


func _draw_monocle() -> void:
	var ring_center := RIGHT_EYE + Vector2(2, 1)
	var swing := 0.0
	if mood == Enums.Mood.DEFEATED:
		# Popped out, dangling from its chain.
		swing = sin(_time * 4.0) * 0.4
		ring_center = Vector2(52, 74) + Vector2(sin(swing) * 18.0, 0)

	var anchor := Vector2(70, 84)
	var chain := Neon.smooth(PackedVector2Array([
		ring_center + Vector2(MONOCLE_RADIUS * 0.7, MONOCLE_RADIUS * 0.7),
		ring_center.lerp(anchor, 0.5) + Vector2(10, 14),
		anchor,
	]), 6)
	draw_polyline(chain, GOLD, 2.0, true)

	var glass := Neon.ellipse(ring_center, Vector2(MONOCLE_RADIUS, MONOCLE_RADIUS), 32)
	draw_colored_polygon(glass, GLASS)
	Neon.line(self, glass, GOLD, 3.5, true)
	var glint := Neon.arc(ring_center, Vector2(MONOCLE_RADIUS * 0.7, MONOCLE_RADIUS * 0.7), PI * 1.1, PI * 1.4, 6)
	draw_polyline(glint, Color(2.0, 2.0, 2.0, 0.85), 3.0, true)
	var sweep := fmod(_time, 3.0)
	if sweep < 0.4:
		var angle := PI * (1.0 + sweep / 0.4)
		Neon.glow_dot(self, ring_center + Vector2(cos(angle), sin(angle)) * MONOCLE_RADIUS, 4.0, Neon.WHITE)


func _draw_sweat() -> void:
	var bob := sin(_time * 3.0) * 3.0
	var top := Vector2(-86, -60 + bob)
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
