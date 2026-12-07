@tool
class_name PurrcillaPortraitArt
extends Node2D
## Comms portrait of Queen Purrcilla, pilot of the Yarn Queen: a haughty white Persian with a
## jewelled crown and pink yarn tangled in her fur.
## Head-and-shoulders bust centered on the origin, fits a 300x300 box. No frame.

const FUR := Color(0.97, 0.95, 1.0)
const FUR_SHADE := Color(0.86, 0.84, 0.95)
const FUR_EDGE := Color(0.85, 0.8, 1.0)
const NOSE := Color(0.98, 0.55, 0.65)
const INNER_EAR := Color(1.0, 0.7, 0.78)
const EYE_WHITE := Color(1.0, 1.0, 1.0)
const IRIS := Color(0.3, 0.7, 1.0)
const PUPIL := Color(0.02, 0.02, 0.06)
const HIGHLIGHT := Color(1.0, 1.0, 1.0)
const OUTLINE := Color(0.18, 0.12, 0.28)
const MOUTH := Color(0.4, 0.04, 0.12)
const TONGUE := Color(1.0, 0.5, 0.6)
const TOOTH := Color(1.0, 1.0, 0.96)
const LIPSTICK := Color(0.9, 0.15, 0.45)
const LASH := Color(0.12, 0.06, 0.18)
const BROW := Color(0.55, 0.5, 0.7)
const WHISKER := Color(0.85, 0.9, 1.0)
const YARN := Color(1.0, 0.38, 0.7)
const YARN_DARK := Color(0.75, 0.15, 0.45)
const GOLD := Color(1.0, 0.8, 0.25)
const GOLD_DARK := Color(0.65, 0.45, 0.08)
const RUBY := Color(1.0, 0.15, 0.3)
const SAPPHIRE := Color(0.2, 0.6, 1.0)
const EMERALD := Color(0.2, 1.0, 0.5)
const GOWN := Color(0.6, 0.22, 0.9)
const GOWN_DARK := Color(0.32, 0.1, 0.52)
const GOWN_EDGE := Color(0.8, 0.45, 1.0)
const ERMINE := Color(1.0, 1.0, 1.0)
const ERMINE_SPOT := Color(0.08, 0.06, 0.1)
const PEARL := Color(1.0, 0.96, 0.92)
const BACKDROP := Color(0.08, 0.03, 0.12)
const BACKDROP_EDGE := Color(0.8, 0.3, 1.0, 0.4)
const SHIP := Color(0.18, 0.07, 0.25)
const SWEAT := Color(0.55, 0.85, 1.0)
const DIM := Color(0.4, 0.4, 0.48)

const BLINK_EVERY := 4.1
const BLINK_TIME := 0.13
const TALK_SPEED := 13.0
const EYE_RADIUS := 20.0
const LEFT_EYE := Vector2(-38, -12)
const RIGHT_EYE := Vector2(38, -12)
const MOUTH_ANCHOR := Vector2(0, 30)
const MOUTH_HALF_WIDTH := 18.0
const FLUFF_TUFTS := 26
## Pupils look a little left, toward Ace's portrait.
const LOOK := Vector2(-0.18, 0.05)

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
var _crown_tilt := 0.0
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
	_draw_yarn()
	_draw_eye(LEFT_EYE, -1.0)
	_draw_eye(RIGHT_EYE, 1.0)
	_draw_brow(LEFT_EYE, -1.0)
	_draw_brow(RIGHT_EYE, 1.0)
	_draw_nose()
	_draw_mouth()
	_draw_whiskers()
	_draw_crown()
	if mood == Enums.Mood.DEFEATED:
		_draw_sweat()


func _update_face() -> void:
	# Her resting face is bored royalty: heavy lids, brows up.
	_eye_open = 0.62
	_lid_tilt = -0.05
	_brow_tilt = -0.2
	_brow_raise = 6.0
	_mouth_open = 0.0
	_mouth_smile = 1.0
	_mouth_skew = 3.0
	_pupil_width = 1.0
	_crown_tilt = 0.12
	_is_dizzy = false
	_is_squeezed = false
	_is_gritted = false
	_is_wavy = false

	match mood:
		Enums.Mood.TALKING:
			_mouth_open = 0.1 + 0.6 * absf(sin(_time * TALK_SPEED))
		Enums.Mood.GRIN:
			_eye_open = 0.42
			_brow_raise = 10.0
			_mouth_open = 0.0
			_mouth_smile = 6.0
			_mouth_skew = 7.0
		Enums.Mood.WINCE:
			_is_squeezed = true
			_is_gritted = true
			_brow_tilt = -0.6
			_crown_tilt = 0.3
		Enums.Mood.SHOUT:
			_eye_open = 1.12
			_lid_tilt = 0.3
			_brow_tilt = 0.6
			_brow_raise = 2.0
			_mouth_open = 1.0
			_mouth_smile = -4.0
			_mouth_skew = 0.0
			_pupil_width = 0.4
			_crown_tilt = -0.08
		Enums.Mood.ANGRY:
			_eye_open = 0.72
			_lid_tilt = 0.6
			_brow_tilt = 0.85
			_brow_raise = 0.0
			_mouth_open = 0.32
			_mouth_smile = -6.0
			_mouth_skew = 0.0
			_pupil_width = 0.6
		Enums.Mood.DEFEATED:
			_is_dizzy = true
			_is_wavy = true
			_brow_tilt = -0.7
			_crown_tilt = 0.6

	var is_blinking := fmod(_time, BLINK_EVERY) < BLINK_TIME
	if is_blinking:
		_eye_open *= 0.05


func _draw_backdrop() -> void:
	var ring := Neon.ellipse(Vector2.ZERO, Vector2(140, 140), 48)
	Neon.solid(self, ring, BACKDROP)
	draw_polyline(_closed(ring), BACKDROP_EDGE, 3.0, true)

	# The Yarn Queen ship: a giant yarn ball with spindle arms, behind her.
	Neon.solid(self, Neon.ellipse(Vector2(0, -40), Vector2(120, 92), 40), SHIP)
	for i in 5:
		var wrap := Neon.arc(Vector2(0, -40), Vector2(110 - i * 18, 84 - i * 12), PI * 1.05, PI * 1.95, 14)
		draw_polyline(wrap, Color(0.3, 0.12, 0.4), 3.0, true)


func _draw_body() -> void:
	var half := PackedVector2Array([
		Vector2(0, 62),
		Vector2(60, 64),
		Vector2(112, 86),
		Vector2(142, 118),
		Vector2(150, 150),
		Vector2(0, 150),
	])
	var gown := Neon.mirror(half)
	Neon.gradient(self, gown, GOWN, GOWN_DARK)
	Neon.line(self, gown, GOWN_EDGE, 2.5, true)

	# Ermine collar: white fur with black spots.
	var collar_half := PackedVector2Array([
		Vector2(0, 66),
		Vector2(70, 66),
		Vector2(120, 90),
		Vector2(140, 116),
		Vector2(112, 118),
		Vector2(70, 96),
		Vector2(0, 98),
	])
	var collar := Neon.smooth(Neon.mirror(collar_half), 3, true)
	Neon.shape(self, collar, ERMINE, FUR_EDGE, 2.0)
	for side: float in [-1.0, 1.0]:
		for i in 4:
			var spot := Vector2((32 + i * 26) * side, 80 + i * 6)
			var tail := PackedVector2Array([spot + Vector2(-3, -4), spot + Vector2(3, -4), spot + Vector2(0, 7)])
			draw_colored_polygon(tail, ERMINE_SPOT)

	# Pearl necklace.
	for i in 11:
		var t := i / 10.0
		var at := Vector2(lerpf(-48, 48, t), 104 + sin(t * PI) * 22)
		draw_circle(at, 5.0, PEARL)
		draw_circle(at + Vector2(-1.5, -1.5), 1.6, Neon.edge(Neon.WHITE, 1.3))
	Neon.glow_dot(self, Vector2(0, 134), 6.0, RUBY)


func _draw_ears() -> void:
	# Persians have small ears, mostly buried in fluff.
	for side: float in [-1.0, 1.0]:
		var ear := PackedVector2Array([
			Vector2(46 * side, -92),
			Vector2(92 * side, -122),
			Vector2(96 * side, -66),
		])
		Neon.shape(self, ear, FUR, FUR_EDGE, 2.5)
		var inner := PackedVector2Array([
			Vector2(58 * side, -90),
			Vector2(86 * side, -110),
			Vector2(88 * side, -76),
		])
		Neon.solid(self, inner, INNER_EAR)


func _draw_head() -> void:
	var fluff := PackedVector2Array()
	for i in FLUFF_TUFTS:
		var angle := TAU * i / FLUFF_TUFTS
		var radius := 112.0 if i % 2 == 0 else 98.0
		# Wider cheeks, flatter top.
		var stretch := Vector2(1.08, 0.86)
		fluff.append(Vector2(cos(angle), sin(angle)) * radius * stretch + Vector2(0, -8))
	fluff = Neon.smooth(fluff, 3, true)
	Neon.gradient(self, fluff, FUR, FUR_SHADE)
	Neon.line(self, fluff, FUR_EDGE, 2.5, true)

	# Inner fluff strokes.
	for side: float in [-1.0, 1.0]:
		for i in 3:
			var start := Vector2((84 + i * 6) * side, -20 + i * 26)
			var tuft := PackedVector2Array([start, start + Vector2(14 * side, 6), start + Vector2(4 * side, 14)])
			draw_polyline(tuft, FUR_SHADE, 2.5, true)

	# Flat Persian muzzle.
	Neon.solid(self, Neon.ellipse(Vector2(-14, 28), Vector2(20, 15), 20), Color(1.0, 0.98, 1.0))
	Neon.solid(self, Neon.ellipse(Vector2(14, 28), Vector2(20, 15), 20), Color(1.0, 0.98, 1.0))
	draw_circle(Vector2(-66, 22), 14.0, Color(1.0, 0.6, 0.72, 0.35))
	draw_circle(Vector2(66, 22), 14.0, Color(1.0, 0.6, 0.72, 0.35))


func _draw_yarn() -> void:
	# A strand looping across her head fluff, ending in a tangle on one side.
	var strand := Neon.smooth(PackedVector2Array([
		Vector2(-118, -10),
		Vector2(-96, -60),
		Vector2(-60, -88),
		Vector2(-70, -60),
		Vector2(-40, -78),
		Vector2(-10, -96),
		Vector2(20, -90),
		Vector2(56, -72),
		Vector2(74, -58),
	]), 6)
	Neon.line(self, strand, YARN, 3.0)

	var tangle_center := Vector2(84, -52)
	Neon.circle(self, tangle_center, 18.0, YARN_DARK, YARN, 2.5)
	for i in 4:
		var wrap := Neon.arc(tangle_center, Vector2(15, 7 + i * 2), PI * 0.1 + i * 0.6, PI * 0.9 + i * 0.6, 8)
		draw_polyline(wrap, Neon.edge(YARN, 1.1), 2.0, true)

	var loose := Neon.smooth(PackedVector2Array([
		Vector2(100, -44),
		Vector2(118, -30),
		Vector2(108, -10),
		Vector2(122, 6),
	]), 6)
	Neon.line(self, loose, YARN, 2.5)


func _draw_eye(center: Vector2, side: float) -> void:
	var radii := Vector2(EYE_RADIUS * 1.12, EYE_RADIUS)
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
		_draw_lashes(center + Vector2(side * radii.x * 0.8, 4), side)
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
	var iris := Neon.ellipse(center + look, Vector2(EYE_RADIUS * 0.82, EYE_RADIUS * 0.82), 24)
	for part in Geometry2D.intersect_polygons(iris, eye):
		draw_colored_polygon(part, Neon.edge(IRIS, 1.25))

	var pupil_radii := Vector2(EYE_RADIUS * 0.26 * _pupil_width, EYE_RADIUS * 0.6)
	if _pupil_width < 0.5:
		pupil_radii = Vector2(EYE_RADIUS * 0.22, EYE_RADIUS * 0.22)
	var pupil := Neon.ellipse(center + look, pupil_radii, 20)
	for part in Geometry2D.intersect_polygons(pupil, eye):
		draw_colored_polygon(part, PUPIL)

	for shine: Vector2 in [Vector2(-0.3, -0.32), Vector2(0.25, 0.3)]:
		var at := center + look + shine * EYE_RADIUS
		if Geometry2D.is_point_in_polygon(at, eye):
			draw_circle(at, EYE_RADIUS * (0.17 if shine.x < 0.0 else 0.08), HIGHLIGHT)

	draw_polyline(_closed(eye), OUTLINE, 2.5, true)
	var lid_line := PackedVector2Array([lid[0], lid[1]])
	var lid_parts := Geometry2D.intersect_polyline_with_polygon(lid_line, Neon.ellipse(center, radii * 1.08, 32))
	for part in lid_parts:
		draw_polyline(part, LASH, 5.0, true)

	var outer_top := lid[1].lerp(lid[0], 0.22)
	_draw_lashes(Vector2(center.x + side * radii.x * 0.85, outer_top.y + 2), side)


func _draw_lashes(at: Vector2, side: float) -> void:
	for i in 3:
		var angle := -0.9 + i * 0.35
		var direction := Vector2(cos(angle) * side, sin(angle))
		draw_line(at, at + direction * 11.0, LASH, 3.0, true)


func _draw_brow(eye: Vector2, side: float) -> void:
	var base_y := eye.y - EYE_RADIUS * 1.5 - _brow_raise
	var inner := Vector2(eye.x - side * EYE_RADIUS * 0.9, base_y + _brow_tilt * EYE_RADIUS * 0.8)
	var outer := Vector2(eye.x + side * EYE_RADIUS * 1.2, base_y - _brow_tilt * EYE_RADIUS * 0.4)
	var middle := inner.lerp(outer, 0.5) + Vector2(0, -6)
	var brow := Neon.smooth(PackedVector2Array([inner, middle, outer]), 5)
	draw_polyline(brow, BROW, 4.0, true)


func _draw_nose() -> void:
	var nose := PackedVector2Array([Vector2(-7, 15), Vector2(7, 15), Vector2(0, 22)])
	nose = Neon.smooth(nose, 4, true)
	Neon.solid(self, nose, NOSE)
	draw_polyline(_closed(nose), OUTLINE, 1.5, true)
	draw_line(Vector2(0, 22), MOUTH_ANCHOR, OUTLINE, 2.0, true)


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
			var y := 8.0 + absf(x) * 0.3 + sin(t * TAU * 2.0) * 2.5
			wave.append(anchor + Vector2(x, y))
		draw_polyline(wave, LIPSTICK, 3.5, true)
		return

	if _is_gritted:
		var teeth := PackedVector2Array([
			anchor + Vector2(-half, 2),
			anchor + Vector2(half, 2),
			anchor + Vector2(half * 0.9, 14),
			anchor + Vector2(-half * 0.9, 14),
		])
		Neon.solid(self, teeth, TOOTH)
		draw_line(anchor + Vector2(-half * 0.95, 8), anchor + Vector2(half * 0.95, 8), OUTLINE, 1.5)
		for i in 4:
			var x := lerpf(-half * 0.6, half * 0.6, i / 3.0)
			draw_line(anchor + Vector2(x, 2), anchor + Vector2(x, 14), OUTLINE, 1.5)
		draw_polyline(_closed(teeth), LIPSTICK, 3.0, true)
		return

	if _mouth_open < 0.05:
		var closed := PackedVector2Array([
			left,
			anchor + Vector2(-half * 0.45, 6),
			anchor,
			anchor + Vector2(half * 0.45, 6),
			right,
		])
		draw_polyline(Neon.smooth(closed, 4), LIPSTICK, 3.5, true)
		return

	var depth := maxf(half * 1.6 * _mouth_open, 9.0)
	var control := PackedVector2Array([
		left,
		anchor + Vector2(-half * 0.45, 4),
		anchor + Vector2(0, 2),
		anchor + Vector2(half * 0.45, 4),
		right,
		anchor + Vector2(half * 0.55, 5 + depth * 0.85),
		anchor + Vector2(0, 5 + depth),
		anchor + Vector2(-half * 0.55, 5 + depth * 0.85),
	])
	var mouth := Neon.smooth(control, 4, true)
	Neon.solid(self, mouth, MOUTH)

	var tongue := Neon.ellipse(anchor + Vector2(0, 5 + depth * 0.95), Vector2(half * 0.5, depth * 0.4), 20)
	for part in Geometry2D.intersect_polygons(tongue, mouth):
		draw_colored_polygon(part, TONGUE)

	for side: float in [-1.0, 1.0]:
		var x := half * 0.42 * side
		var fang := PackedVector2Array([
			anchor + Vector2(x - 3.5, 3),
			anchor + Vector2(x + 3.5, 3),
			anchor + Vector2(x, 3 + minf(9.0, depth * 0.6)),
		])
		draw_colored_polygon(fang, TOOTH)

	draw_polyline(_closed(mouth), LIPSTICK, 3.0, true)


func _draw_whiskers() -> void:
	var sag := 9.0 if mood == Enums.Mood.DEFEATED else 0.0
	for side: float in [-1.0, 1.0]:
		for i in 3:
			var start := Vector2(30 * side, 26 + i * 6)
			var finish := Vector2(128 * side, 10 + i * 16 + sag * (i + 1))
			var middle := start.lerp(finish, 0.5) + Vector2(0, -8 + sag)
			var whisker := Neon.smooth(PackedVector2Array([start, middle, finish]), 6)
			Neon.line(self, whisker, WHISKER, 1.2)


func _draw_crown() -> void:
	var base := Vector2(14, -104)
	var points := PackedVector2Array([
		Vector2(-42, 0),
		Vector2(-46, -36),
		Vector2(-26, -16),
		Vector2(-14, -46),
		Vector2(0, -20),
		Vector2(14, -46),
		Vector2(26, -16),
		Vector2(46, -36),
		Vector2(42, 0),
	])
	var crown := PackedVector2Array()
	for point in points:
		crown.append(base + point.rotated(_crown_tilt))
	Neon.gradient(self, crown, GOLD, GOLD_DARK)
	Neon.line(self, crown, GOLD, 2.5, true)

	var band_left := base + Vector2(-42, -8).rotated(_crown_tilt)
	var band_right := base + Vector2(42, -8).rotated(_crown_tilt)
	draw_line(band_left, band_right, GOLD_DARK, 3.0, true)

	var gems: Array[Color] = [SAPPHIRE, RUBY, EMERALD]
	var gem_spots: Array[Vector2] = [Vector2(-24, -4), Vector2(0, -6), Vector2(24, -4)]
	for i in gems.size():
		var twinkle := 1.0 + 0.25 * sin(_time * 4.0 + i * 2.0)
		Neon.glow_dot(self, base + gem_spots[i].rotated(_crown_tilt), 4.5 * twinkle, gems[i])
	for tip: Vector2 in [Vector2(-46, -36), Vector2(-14, -46), Vector2(14, -46), Vector2(46, -36)]:
		draw_circle(base + tip.rotated(_crown_tilt), 3.5, Neon.edge(PEARL, 1.2))


func _draw_sweat() -> void:
	var bob := sin(_time * 3.0) * 3.0
	var top := Vector2(-96, -66 + bob)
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


func _closed(points: PackedVector2Array) -> PackedVector2Array:
	var closed := points.duplicate()
	if not points.is_empty():
		closed.append(points[0])
	return closed
