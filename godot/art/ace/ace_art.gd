@tool
class_name AceArt
extends Node2D
## Commander Ace Barkley, full figure, for the main menu, game over and victory screens.
## About 940 px tall at scale 1, centered on the origin (feet at y = 470).

enum Pose {
	STAND,
	SALUTE,
	TROPHY,
}

const SUIT := Color(0.15, 0.2, 0.42)
const SUIT_LIGHT := Color(0.32, 0.42, 0.74)
const ARMOUR := Color(0.78, 0.83, 0.92)
const ARMOUR_DARK := Color(0.3, 0.34, 0.45)
const SEAM := Neon.CYAN
const BACK_RIM := Color(0.85, 0.3, 1.0)
const SCARF := Color(0.92, 0.12, 0.16)
const SCARF_DARK := Color(0.45, 0.03, 0.07)
const GLOVE := Color(0.26, 0.26, 0.34)
const GOLD := Color(1.0, 0.78, 0.25)
const GOLD_DARK := Color(0.6, 0.38, 0.06)
const HELMET_GLASS := Color(0.45, 0.85, 1.0, 0.28)
const BLASTER := Color(0.22, 0.24, 0.3)
const OUTLINE := Color(0.04, 0.03, 0.07)
const OUTLINE_WIDTH := 3.5
const THIGH_WIDTH := 74.0
## How far each toe points outward.
const BOOT_SPLAY := 12.0
const KNEE_WIDTH := 56.0
const ANKLE_WIDTH := 46.0
const SHADOW := Color(0.2, 0.75, 1.0, 0.18)
const HEAD_CENTER := Vector2(0, -300)
const HEAD_SIZE := 0.85
const BREATH_SPEED := 1.6
const BREATH_HEIGHT := 3.0
const BLINK_PERIOD := 4.1
const BLINK_SECONDS := 0.14
const TWITCH_PERIOD := 6.2
const WIND_SPEED := 3.2

@export var pose := Pose.STAND
@export var mood := Enums.Mood.GRIN

var _time := 0.0


func _process(delta: float) -> void:
	_time += delta
	queue_redraw()


func _draw() -> void:
	var breath := sin(_time * BREATH_SPEED) * BREATH_HEIGHT

	Neon.solid(self, Neon.ellipse(Vector2(0, 468), Vector2(190, 26), 32), SHADOW)
	_draw_scarf_tails(breath)
	_draw_tail()
	_draw_legs()

	draw_set_transform(Vector2(0, breath))
	_draw_torso()
	_draw_belt()
	if pose != Pose.TROPHY:
		_draw_helmet(Vector2(212, 46))
	_draw_arms()
	_draw_neck()
	draw_set_transform(Vector2.ZERO)

	AceHead.draw(
			self,
			HEAD_CENTER + Vector2(0, breath * 1.2),
			HEAD_SIZE,
			mood,
			_time,
			_blink(),
			_twitch(),
			absf(sin(_time * 15.0)),
	)

	if pose == Pose.SALUTE:
		draw_set_transform(Vector2(0, breath))
		_draw_salute_hand()
		draw_set_transform(Vector2.ZERO)


func _draw_scarf_tails(breath: float) -> void:
	for i in 2:
		var lag := float(i) * 0.6
		var wave_a := sin(_time * WIND_SPEED - lag) * 14.0
		var wave_b := sin(_time * WIND_SPEED - 1.2 - lag) * 22.0
		var drop := float(i) * 26.0
		var top := PackedVector2Array([
			Vector2(-40, -186 + breath),
			Vector2(-120, -200 + wave_a + drop),
			Vector2(-210, -184 + wave_b + drop),
			Vector2(-290, -196 + wave_a * 1.4 + drop),
		])
		var bottom := PackedVector2Array([
			Vector2(-276, -162 + wave_a * 1.4 + drop),
			Vector2(-205, -150 + wave_b + drop),
			Vector2(-120, -162 + wave_a + drop),
			Vector2(-40, -150 + breath),
		])
		var tail := Neon.smooth(top, 4)
		tail.append_array(Neon.smooth(bottom, 4))
		Neon.gradient(self, tail, SCARF if i == 0 else SCARF_DARK, SCARF_DARK)
		draw_polyline(_closed(tail), OUTLINE, OUTLINE_WIDTH, true)
		# Frayed end.
		var end := top[top.size() - 1]
		for j in 3:
			var start := end.lerp(bottom[0], (j + 0.5) / 3.0)
			draw_line(start, start + Vector2(-18, 4 + j * 3), SCARF_DARK, 5.0, true)


func _draw_tail() -> void:
	var sway := sin(_time * 1.3) * 8.0
	var tail := Neon.smooth(PackedVector2Array([
		Vector2(-40, 90),
		Vector2(-96, 150),
		Vector2(-132 + sway, 250),
		Vector2(-128 + sway, 330),
		Vector2(-104 + sway, 350),
		Vector2(-92 + sway, 280),
		Vector2(-70, 190),
		Vector2(-20, 120),
	]), 4, true)
	Neon.gradient(self, tail, AceHead.BLACK_FUR_LIGHT, AceHead.TAN_DARK)
	draw_polyline(_closed(tail), OUTLINE, OUTLINE_WIDTH, true)
	Neon.line(self, PackedVector2Array([Vector2(-134 + sway, 250), Vector2(-130 + sway, 330)]), BACK_RIM, 2.5)


func _draw_legs() -> void:
	for side: float in [-1.0, 1.0]:
		var hip := Vector2(48 * side, 110)
		var knee := Vector2(70 * side, 290)
		var ankle := Vector2(84 * side, 400)
		_draw_limb(hip, knee, THIGH_WIDTH, KNEE_WIDTH, SUIT_LIGHT, SUIT)
		_draw_limb(knee, ankle, KNEE_WIDTH, ANKLE_WIDTH, SUIT_LIGHT, SUIT)
		var rim := PackedVector2Array([
			hip + Vector2(THIGH_WIDTH * 0.5 * side, 0),
			knee + Vector2(KNEE_WIDTH * 0.5 * side, 0),
			ankle + Vector2(ANKLE_WIDTH * 0.5 * side, -20),
		])
		Neon.line(self, rim, SEAM if side > 0.0 else BACK_RIM, 2.5)

		var knee_pad := Neon.ellipse(knee + Vector2(0, -4), Vector2(32, 36), 18)
		Neon.gradient(self, knee_pad, ARMOUR, ARMOUR_DARK)
		draw_polyline(_closed(knee_pad), OUTLINE, 3.0, true)
		Neon.line(self, Neon.arc(knee + Vector2(0, -4), Vector2(18, 20), PI * 1.2, PI * 1.8, 8), SEAM, 2.0)

		_draw_boot(ankle, side)


## A front-facing boot: armoured shaft, a cuff seam and a rounded toe splayed a little outward.
func _draw_boot(ankle: Vector2, side: float) -> void:
	var splay := BOOT_SPLAY * side
	var shaft := PackedVector2Array([
		Vector2(ankle.x - 30, 372),
		Vector2(ankle.x + 30, 372),
		Vector2(ankle.x + 33, 440),
		Vector2(ankle.x - 33, 440),
	])
	Neon.gradient(self, shaft, ARMOUR, ARMOUR_DARK)
	draw_polyline(_closed(shaft), OUTLINE, OUTLINE_WIDTH, true)

	var foot := Neon.smooth(PackedVector2Array([
		Vector2(ankle.x - 36 + splay * 0.4, 428),
		Vector2(ankle.x + 36 + splay * 0.4, 428),
		Vector2(ankle.x + 44 + splay, 450),
		Vector2(ankle.x + 40 + splay, 470),
		Vector2(ankle.x - 40 + splay, 470),
		Vector2(ankle.x - 44 + splay, 450),
	]), 4, true)
	Neon.gradient(self, foot, ARMOUR, ARMOUR_DARK.darkened(0.2))
	draw_polyline(_closed(foot), OUTLINE, OUTLINE_WIDTH, true)
	# Sole and toe-cap shine.
	draw_line(Vector2(ankle.x - 38 + splay, 466), Vector2(ankle.x + 38 + splay, 466), GLOVE, 5.0, true)
	draw_line(Vector2(ankle.x - 18 + splay, 440), Vector2(ankle.x + 18 + splay, 440), Color(1.6, 1.7, 1.9, 0.6), 3.0, true)
	Neon.line(self, PackedVector2Array([Vector2(ankle.x - 31, 400), Vector2(ankle.x + 31, 400)]), SEAM, 2.5)


func _draw_torso() -> void:
	var body := Neon.mirror(PackedVector2Array([
		Vector2(0, -188),
		Vector2(70, -190),
		Vector2(136, -168),
		Vector2(128, -80),
		Vector2(96, 10),
		Vector2(86, 60),
		Vector2(98, 130),
		Vector2(0, 140),
	]))
	Neon.gradient(self, body, SUIT_LIGHT, SUIT)
	draw_polyline(_closed(body), OUTLINE, OUTLINE_WIDTH, true)

	var chest := Neon.mirror(PackedVector2Array([
		Vector2(0, -170),
		Vector2(60, -172),
		Vector2(110, -150),
		Vector2(104, -80),
		Vector2(70, -30),
		Vector2(0, -16),
	]))
	Neon.gradient(self, chest, ARMOUR, ARMOUR_DARK)
	draw_polyline(_closed(chest), OUTLINE, OUTLINE_WIDTH, true)
	Neon.line(self, PackedVector2Array([
		Vector2(-96, -90), Vector2(-60, -44), Vector2(0, -30), Vector2(60, -44), Vector2(96, -90),
	]), SEAM, 3.0)
	Neon.line(self, PackedVector2Array([Vector2(0, -160), Vector2(0, -36)]), SEAM, 2.0)

	# Abs plates.
	for row in 2:
		for side: float in [-1.0, 1.0]:
			var top := -6.0 + row * 34.0
			var plate := PackedVector2Array([
				Vector2(6 * side, top),
				Vector2(56 * side, top - 4),
				Vector2(52 * side, top + 26),
				Vector2(6 * side, top + 28),
			])
			Neon.gradient(self, plate, SUIT_LIGHT, SUIT)
			draw_polyline(_closed(plate), OUTLINE, 2.5, true)

	_draw_bone_emblem(Vector2(-52, -120), 1.6)

	# Two-tone rim light down the sides of the torso.
	Neon.line(self, PackedVector2Array([Vector2(136, -168), Vector2(128, -80), Vector2(96, 10)]), SEAM, 3.0)
	Neon.line(self, PackedVector2Array([Vector2(-136, -168), Vector2(-128, -80), Vector2(-96, 10)]), BACK_RIM, 3.0)


func _draw_belt() -> void:
	var belt := PackedVector2Array([
		Vector2(-92, 50), Vector2(92, 50), Vector2(96, 80), Vector2(-96, 80),
	])
	Neon.solid(self, belt, Color(0.08, 0.08, 0.12))
	draw_polyline(_closed(belt), OUTLINE, 3.0, true)
	Neon.line(self, PackedVector2Array([Vector2(-92, 52), Vector2(92, 52)]), SEAM, 2.0)

	var buckle := Neon.ellipse(Vector2(0, 65), Vector2(26, 18), 20)
	Neon.gradient(self, buckle, GOLD, GOLD_DARK)
	draw_polyline(_closed(buckle), OUTLINE, 3.0, true)
	_draw_bone_emblem(Vector2(0, 65), 0.9)

	# Holster and blaster on his right hip (the viewer's left), under his fist.
	var holster := PackedVector2Array([
		Vector2(-120, 78), Vector2(-80, 78), Vector2(-84, 170), Vector2(-112, 176),
	])
	Neon.gradient(self, holster, Color(0.3, 0.2, 0.14), Color(0.14, 0.09, 0.07))
	draw_polyline(_closed(holster), OUTLINE, 3.0, true)
	var grip := PackedVector2Array([
		Vector2(-114, 60), Vector2(-90, 60), Vector2(-86, 84), Vector2(-112, 86),
	])
	Neon.solid(self, grip, BLASTER)
	draw_polyline(_closed(grip), OUTLINE, 2.5, true)
	Neon.glow_dot(self, Vector2(-100, 150), 4.0, Neon.RED)


func _draw_helmet(center: Vector2) -> void:
	var radius := 84.0
	var dome := Neon.ellipse(center, Vector2(radius, radius), 48)
	Neon.solid(self, dome, HELMET_GLASS)
	var ring := Neon.ellipse(center + Vector2(0, radius * 0.62), Vector2(radius * 0.82, 20), 32)
	Neon.gradient(self, ring, ARMOUR, ARMOUR_DARK)
	draw_polyline(_closed(ring), OUTLINE, 3.0, true)
	Neon.line(self, dome, Color(0.6, 0.9, 1.0), 2.5, true)

	# Reflections on the glass.
	var glint := Neon.arc(center, Vector2(radius * 0.75, radius * 0.75), PI * 1.1, PI * 1.45, 10)
	draw_polyline(glint, Color(2.0, 2.0, 2.2, 0.8), 5.0, true)
	draw_circle(center + Vector2(radius * 0.4, -radius * 0.45), 6.0, Color(2.0, 2.0, 2.2, 0.6))

	var antenna_top := center + Vector2(radius * 0.5, -radius * 1.25)
	draw_line(center + Vector2(radius * 0.4, -radius * 0.9), antenna_top, ARMOUR_DARK, 4.0, true)
	Neon.glow_dot(self, antenna_top, 5.0 + sin(_time * 5.0) * 1.5, Neon.RED)


func _draw_arms() -> void:
	var right_shoulder := Vector2(-140, -156)
	var left_shoulder := Vector2(140, -156)

	# His right arm (viewer's left).
	match pose:
		Pose.SALUTE:
			_draw_arm(right_shoulder, Vector2(-226, -250), Vector2(-120, -330), false)
		_:
			_draw_arm(right_shoulder, Vector2(-218, -30), Vector2(-112, 56), true)

	# His left arm (viewer's right).
	match pose:
		Pose.TROPHY:
			_draw_arm(left_shoulder, Vector2(214, -300), Vector2(180, -440), false)
			_draw_golden_bone(Vector2(180, -500))
		_:
			_draw_arm(left_shoulder, Vector2(188, -20), Vector2(168, 96), false)

	for shoulder: Vector2 in [right_shoulder, left_shoulder]:
		var side := signf(shoulder.x)
		var pad := PackedVector2Array([
			shoulder + Vector2(-56 * side, -26),
			shoulder + Vector2(10 * side, -48),
			shoulder + Vector2(52 * side, -22),
			shoulder + Vector2(58 * side, 24),
			shoulder + Vector2(20 * side, 40),
			shoulder + Vector2(-40 * side, 14),
		])
		Neon.gradient(self, pad, ARMOUR, ARMOUR_DARK)
		draw_polyline(_closed(pad), OUTLINE, OUTLINE_WIDTH, true)
		var seam := PackedVector2Array([
			shoulder + Vector2(-36 * side, -14),
			shoulder + Vector2(10 * side, -30),
			shoulder + Vector2(42 * side, -10),
		])
		Neon.line(self, seam, SEAM if side > 0.0 else BACK_RIM, 2.5)


func _draw_arm(shoulder: Vector2, elbow: Vector2, hand: Vector2, is_fist_on_hip: bool) -> void:
	_draw_limb(shoulder, elbow, 44.0, 36.0, SUIT_LIGHT, SUIT)
	_draw_limb(elbow, hand, 38.0, 34.0, SUIT_LIGHT, SUIT)

	# Gauntlet over the forearm.
	var cuff_start := elbow.lerp(hand, 0.35)
	_draw_limb(cuff_start, hand, 42.0, 40.0, ARMOUR, ARMOUR_DARK)
	var direction := (hand - elbow).normalized()
	var across := direction.orthogonal() * 18.0
	Neon.line(self, PackedVector2Array([cuff_start + across * 0.2, hand - direction * 6.0 + across * 0.2]), SEAM, 2.0)

	var fist := Neon.ellipse(hand + direction * 10.0, Vector2(24, 22), 20, direction.angle())
	Neon.gradient(self, fist, GLOVE.lightened(0.2), GLOVE)
	draw_polyline(_closed(fist), OUTLINE, 3.0, true)
	if is_fist_on_hip:
		for i in 3:
			var knuckle := hand + direction * 22.0 + across * (float(i) - 1.0) * 0.55
			draw_circle(knuckle, 3.0, GLOVE.lightened(0.35))


func _draw_salute_hand() -> void:
	# Flat hand at the brow, drawn over the head.
	var hand := PackedVector2Array([
		Vector2(-150, -330),
		Vector2(-60, -372),
		Vector2(-46, -356),
		Vector2(-128, -306),
	])
	Neon.gradient(self, hand, GLOVE.lightened(0.25), GLOVE)
	draw_polyline(_closed(hand), OUTLINE, 3.0, true)


func _draw_golden_bone(center: Vector2) -> void:
	var size := 3.0
	var pulse := 0.5 + 0.5 * sin(_time * 4.0)

	var shaft := PackedVector2Array([
		center + Vector2(-12, -3.5) * size,
		center + Vector2(12, -3.5) * size,
		center + Vector2(12, 3.5) * size,
		center + Vector2(-12, 3.5) * size,
	])
	for x: float in [-12.0, 12.0]:
		for y: float in [-4.5, 4.5]:
			draw_circle(center + Vector2(x, y) * size, 5.5 * size + 3.0, GOLD_DARK)
	draw_rect(Rect2(center + Vector2(-12, -3.5) * size - Vector2(0, 3), Vector2(24, 7) * size + Vector2(0, 6)), GOLD_DARK)
	draw_colored_polygon(shaft, Neon.edge(GOLD, 1.15))
	for x: float in [-12.0, 12.0]:
		for y: float in [-4.5, 4.5]:
			draw_circle(center + Vector2(x, y) * size, 5.5 * size, Neon.edge(GOLD, 1.15))
	draw_line(center + Vector2(-10, -2) * size, center + Vector2(10, -2) * size, Color(2.0, 1.9, 1.4), 3.0, true)

	for i in 4:
		var angle := TAU * i / 4.0 + _time * 0.8
		var from := center + Vector2.from_angle(angle) * 62.0
		var to := center + Vector2.from_angle(angle) * (78.0 + 16.0 * pulse)
		draw_line(from, to, Neon.edge(GOLD, 1.8), 3.0, true)


func _draw_neck() -> void:
	var neck := PackedVector2Array([
		Vector2(-54, -250), Vector2(54, -250), Vector2(62, -180), Vector2(-62, -180),
	])
	Neon.gradient(self, neck, AceHead.TAN_DARK, AceHead.TAN)

	var collar := Neon.mirror(PackedVector2Array([
		Vector2(0, -170),
		Vector2(48, -186),
		Vector2(74, -214),
		Vector2(82, -180),
		Vector2(52, -156),
		Vector2(0, -150),
	]))
	Neon.gradient(self, collar, ARMOUR, ARMOUR_DARK)
	draw_polyline(_closed(collar), OUTLINE, OUTLINE_WIDTH, true)

	var wrap := PackedVector2Array([
		Vector2(-66, -200), Vector2(0, -186), Vector2(66, -200), Vector2(68, -176),
		Vector2(0, -162), Vector2(-68, -176),
	])
	Neon.gradient(self, wrap, SCARF, SCARF_DARK)
	draw_polyline(_closed(wrap), OUTLINE, 3.0, true)
	var knot := Neon.ellipse(Vector2(-44, -176), Vector2(20, 16), 18)
	Neon.gradient(self, knot, SCARF, SCARF_DARK)
	draw_polyline(_closed(knot), OUTLINE, 3.0, true)


func _draw_limb(
		from: Vector2,
		to: Vector2,
		from_width: float,
		to_width: float,
		light: Color,
		dark: Color,
) -> void:
	var across := (to - from).normalized().orthogonal()
	var limb := PackedVector2Array([
		from + across * from_width * 0.5,
		to + across * to_width * 0.5,
		to - across * to_width * 0.5,
		from - across * from_width * 0.5,
	])
	Neon.gradient(self, limb, light, dark)
	draw_polyline(_closed(limb), OUTLINE, OUTLINE_WIDTH, true)
	draw_circle(to, to_width * 0.5, dark)


func _draw_bone_emblem(center: Vector2, size: float) -> void:
	var color := Neon.edge(Color(1.0, 0.95, 0.8), 1.3)
	draw_rect(Rect2(center + Vector2(-9, -3) * size, Vector2(18, 6) * size), color)
	for x: float in [-9.0, 9.0]:
		for y: float in [-3.5, 3.5]:
			draw_circle(center + Vector2(x, y) * size, 4.2 * size, color)


func _blink() -> float:
	var phase := fmod(_time, BLINK_PERIOD)
	if phase > BLINK_SECONDS:
		return 0.0
	return sin(phase / BLINK_SECONDS * PI)


func _twitch() -> float:
	var phase := fmod(_time + 2.0, TWITCH_PERIOD)
	if phase > 0.3:
		return 0.0
	return sin(phase / 0.3 * TAU * 2.0)


func _closed(points: PackedVector2Array) -> PackedVector2Array:
	var closed := points.duplicate()
	closed.append(points[0])
	return closed
