@tool
class_name BigTomArt
extends Node2D
## Stage 1 boss: Big Tom's warship, a giant armoured cat head with an eye patch, a chewed ear
## and two paw arms that swipe. Faces down at the player. Spread-shot cannons sit in the mouth.

const Kit := preload("res://art/bosses/boss_art_kit.gd")

const FUR := Color(1.0, 0.5, 0.12)
const FUR_DARK := Color(0.32, 0.12, 0.03)
const STRIPE := Color(0.55, 0.2, 0.04)
const METAL := Color(0.16, 0.14, 0.16)
const METAL_EDGE := Color(0.75, 0.6, 0.5)
const MUZZLE := Color(1.0, 0.82, 0.62)
const EAR_INNER := Color(1.0, 0.45, 0.6)
const EYE := Color(0.75, 1.0, 0.2)
const PATCH := Color(0.06, 0.05, 0.07)
const PATCH_EDGE := Color(0.95, 0.2, 0.25)
const BONE := Color(1.0, 0.95, 0.85)
const NOSE := Color(1.0, 0.4, 0.55)
const MOUTH := Color(0.08, 0.0, 0.02)
const CANNON_GLOW := Color(1.0, 0.25, 0.2)
const CLAW := Color(0.95, 0.95, 1.0)
const BEAN := Color(1.0, 0.45, 0.65)
const THRUST := Color(1.0, 0.6, 0.15)
const SHOULDER := Vector2(225, 70)
const ARM_LENGTH := 210.0
## Resting arm direction: down and out.
const ARM_REST_ANGLE := deg_to_rad(48.0)
const MAX_CRACKS := 14

## Extra rotation of the left paw arm in radians. Positive swings it in toward the center.
@export_range(-1.5, 1.5) var left_paw_angle := 0.0
## Extra rotation of the right paw arm in radians. Positive swings it in toward the center.
@export_range(-1.5, 1.5) var right_paw_angle := 0.0
## 0 closed, 1 wide open (firing).
@export_range(0.0, 1.0) var mouth_open := 0.3
## Hit flash toward white.
@export_range(0.0, 1.0) var flash := 0.0
## Battle damage: cracks and sparks grow as health drops.
@export_range(0.0, 1.0) var damage := 0.0

var _time := 0.0


func _process(delta: float) -> void:
	_time += delta
	queue_redraw()


func _draw() -> void:
	_draw_thrusters()
	_draw_arm(-1.0, left_paw_angle)
	_draw_arm(1.0, right_paw_angle)
	_draw_ears()
	_draw_head()
	_draw_forehead()
	_draw_eyes()
	_draw_muzzle()
	_draw_mouth()
	_draw_paw_at(-1.0, left_paw_angle)
	_draw_paw_at(1.0, right_paw_angle)
	Kit.cracks(self, Vector2(0, 0), Vector2(190, 120), damage, MAX_CRACKS, 1.0, _time)


func _c(color: Color) -> Color:
	return Kit.tint(color, flash)


func _draw_thrusters() -> void:
	for x: float in [-110.0, 0.0, 110.0]:
		var flicker := 0.85 + 0.15 * sin(_time * 37.0 + x)
		var length := 95.0 * flicker
		var base := Vector2(x, -150 + absf(x) * 0.12)
		var flame := PackedVector2Array([
			base + Vector2(-16, 0),
			base + Vector2(16, 0),
			base + Vector2(0, -length),
		])
		draw_colored_polygon(flame, Neon.edge(THRUST, 1.3))
		var core := PackedVector2Array([
			base + Vector2(-7, 0),
			base + Vector2(7, 0),
			base + Vector2(0, -length * 0.55),
		])
		draw_colored_polygon(core, Neon.edge(Color(1.0, 0.95, 0.7), 2.0))


func _draw_arm(side: float, swing: float) -> void:
	var shoulder := Vector2(SHOULDER.x * side, SHOULDER.y)
	var angle := (ARM_REST_ANGLE - swing) * side
	var direction := Vector2(sin(angle), cos(angle))
	var elbow := shoulder + direction * ARM_LENGTH * 0.55
	var paw := shoulder + direction * ARM_LENGTH

	var normal := direction.orthogonal()
	var arm := PackedVector2Array([
		shoulder + normal * 36.0,
		elbow + normal * 28.0,
		paw + normal * 30.0,
		paw - normal * 30.0,
		elbow - normal * 28.0,
		shoulder - normal * 36.0,
	])
	Neon.shape(self, arm, _c(METAL), _c(METAL_EDGE), 3.0)
	for t: float in [0.25, 0.5, 0.75]:
		var band_center := shoulder.lerp(paw, t)
		var band := PackedVector2Array([band_center + normal * 24.0, band_center - normal * 24.0])
		Neon.line(self, band, _c(FUR), 3.0)
	Neon.circle(self, shoulder, 34.0, _c(Neon.fill(FUR, 0.5)), _c(FUR), 3.0)
	Kit.rivets(self, Neon.ellipse(shoulder, Vector2(22, 22), 6), _c(METAL_EDGE))
	Neon.circle(self, elbow, 18.0, _c(METAL), _c(METAL_EDGE), 2.5)


## Paws are drawn over the head, so a swipe across the face reads clearly.
func _draw_paw_at(side: float, swing: float) -> void:
	var shoulder := Vector2(SHOULDER.x * side, SHOULDER.y)
	var angle := (ARM_REST_ANGLE - swing) * side
	var direction := Vector2(sin(angle), cos(angle))
	_draw_paw(shoulder + direction * ARM_LENGTH, direction, direction.orthogonal())


func _draw_paw(center: Vector2, direction: Vector2, normal: Vector2) -> void:
	var pad := Neon.ellipse(center + direction * 18.0, Vector2(44, 50), 28, direction.angle())
	Neon.shape(self, pad, _c(Neon.fill(FUR, 0.75)), _c(FUR), 3.0)

	for i in 4:
		var spread := (i - 1.5) * 0.5
		var toe_dir := direction.rotated(spread)
		var toe := center + direction * 18.0 + toe_dir * 50.0
		Neon.circle(self, toe, 21.0, _c(Neon.fill(FUR, 0.75)), _c(FUR), 2.5)
		Neon.glow_dot(self, toe, 7.0, _c(BEAN))

		var claw_base := toe + toe_dir * 16.0
		var claw := PackedVector2Array([
			claw_base + toe_dir.orthogonal() * 7.0,
			claw_base + toe_dir * 36.0 + toe_dir.orthogonal() * -6.0,
			claw_base - toe_dir.orthogonal() * 7.0,
		])
		Neon.shape(self, claw, _c(CLAW), _c(CLAW), 1.5)

	Neon.glow_dot(self, center + direction * 14.0, 15.0, _c(BEAN))
	var lines := PackedVector2Array([center - normal * 28.0, center + normal * 28.0])
	draw_polyline(lines, _c(FUR_DARK), 3.0, true)


func _draw_ears() -> void:
	var left := PackedVector2Array([
		Vector2(-205, -70),
		Vector2(-200, -150),
		Vector2(-175, -265),
		Vector2(-150, -255),
		Vector2(-70, -150),
	])
	Neon.shape(self, left, _c(Neon.fill(FUR, 0.85)), _c(FUR), 3.5)
	var left_inner := PackedVector2Array([
		Vector2(-180, -110),
		Vector2(-172, -225),
		Vector2(-110, -140),
	])
	Neon.shape(self, left_inner, _c(Neon.fill(EAR_INNER, 0.5)), _c(EAR_INNER), 2.0)

	# The right ear has a bite taken out of it from an old fight.
	var right := PackedVector2Array([
		Vector2(70, -150),
		Vector2(140, -245),
		Vector2(152, -222),
		Vector2(165, -238),
		Vector2(170, -212),
		Vector2(186, -230),
		Vector2(200, -150),
		Vector2(205, -70),
	])
	Neon.shape(self, right, _c(Neon.fill(FUR, 0.85)), _c(FUR), 3.5)
	var right_inner := PackedVector2Array([
		Vector2(110, -140),
		Vector2(155, -205),
		Vector2(180, -110),
	])
	Neon.shape(self, right_inner, _c(Neon.fill(EAR_INNER, 0.5)), _c(EAR_INNER), 2.0)
	var stitches := PackedVector2Array([Vector2(145, -190), Vector2(175, -180)])
	draw_polyline(stitches, _c(METAL_EDGE), 2.0, true)
	for x: float in [150.0, 160.0, 170.0]:
		draw_line(Vector2(x, -192), Vector2(x + 3, -178), _c(METAL_EDGE), 2.0, true)


func _head_points() -> PackedVector2Array:
	var half := PackedVector2Array([
		Vector2(0, -160),
		Vector2(120, -150),
		Vector2(200, -95),
		Vector2(238, -10),
		Vector2(250, 60),
		Vector2(205, 95),
		Vector2(225, 120),
		Vector2(160, 135),
		Vector2(90, 170),
		Vector2(0, 182),
	])
	return Neon.smooth(Neon.mirror(half), 4, true)


func _draw_head() -> void:
	var head := _head_points()
	Neon.gradient(self, head, _c(Neon.fill(FUR, 1.0)), _c(Neon.fill(FUR, 0.42)))
	Neon.line(self, head, _c(FUR), 4.5, true)

	# Cheek fur tufts.
	for side: float in [-1.0, 1.0]:
		var tuft := PackedVector2Array([
			Vector2(205 * side, 40),
			Vector2(262 * side, 75),
			Vector2(222 * side, 85),
			Vector2(255 * side, 115),
			Vector2(200 * side, 110),
		])
		Neon.shape(self, tuft, _c(Neon.fill(FUR, 0.55)), _c(FUR), 2.5)

	# Armour jaw plate.
	var jaw := Neon.mirror(PackedVector2Array([
		Vector2(0, 150),
		Vector2(120, 128),
		Vector2(150, 150),
		Vector2(80, 180),
		Vector2(0, 188),
	]))
	Neon.shape(self, jaw, _c(METAL), _c(METAL_EDGE), 3.0)
	Kit.rivets(self, PackedVector2Array([
		Vector2(-110, 148),
		Vector2(-60, 168),
		Vector2(60, 168),
		Vector2(110, 148),
	]), _c(METAL_EDGE))


func _draw_forehead() -> void:
	var plate := Neon.mirror(PackedVector2Array([
		Vector2(0, -150),
		Vector2(95, -135),
		Vector2(125, -80),
		Vector2(60, -60),
		Vector2(0, -70),
	]))
	Neon.shape(self, plate, _c(METAL), _c(METAL_EDGE), 3.0)

	# Tabby stripes painted on the armour.
	for x: float in [-55.0, 0.0, 55.0]:
		var stripe := PackedVector2Array([
			Vector2(x - 12, -140 + absf(x) * 0.15),
			Vector2(x + 12, -140 + absf(x) * 0.15),
			Vector2(x + 5, -78),
			Vector2(x - 5, -78),
		])
		Neon.shape(self, stripe, _c(STRIPE), _c(FUR), 2.0)

	# Angry brows.
	for side: float in [-1.0, 1.0]:
		var brow := PackedVector2Array([
			Vector2(150 * side, -70),
			Vector2(40 * side, -40),
			Vector2(34 * side, -54),
			Vector2(140 * side, -92),
		])
		Neon.shape(self, brow, _c(METAL), _c(METAL_EDGE), 2.5)


func _draw_eyes() -> void:
	# Right eye (screen right): glowing, slit pupil, looking at the player.
	var eye_center := Vector2(92, -8)
	var eye := Neon.ellipse(eye_center, Vector2(44, 30), 32, deg_to_rad(-12))
	Neon.shape(self, eye, _c(Neon.edge(EYE, 0.7)), _c(EYE), 3.0)
	var look := sin(_time * 0.9) * 8.0
	var pupil := PackedVector2Array([
		eye_center + Vector2(look, -25),
		eye_center + Vector2(look + 7, 0),
		eye_center + Vector2(look, 25),
		eye_center + Vector2(look - 7, 0),
	])
	draw_colored_polygon(pupil, _c(Color(0.02, 0.03, 0.0)))
	draw_circle(eye_center + Vector2(-16, -10), 5.0, _c(Color(2.0, 2.0, 2.0)))

	# Left eye: eye patch with a fish bone emblem, strap over the head.
	var strap := PackedVector2Array([
		Vector2(-235, -40),
		Vector2(-150, -18),
		Vector2(-30, -60),
		Vector2(100, -150),
	])
	draw_polyline(strap, _c(PATCH), 9.0, true)
	draw_polyline(strap, _c(Neon.fill(PATCH_EDGE, 0.6)), 2.0, true)
	var patch_center := Vector2(-92, -8)
	var patch := Neon.ellipse(patch_center, Vector2(56, 42), 32, deg_to_rad(12))
	Neon.shape(self, patch, _c(PATCH), _c(PATCH_EDGE), 3.5)
	_draw_fish_bone(patch_center, 1.0)


func _draw_fish_bone(center: Vector2, size: float) -> void:
	var spine := PackedVector2Array([center + Vector2(-26, 0) * size, center + Vector2(20, 0) * size])
	Neon.line(self, spine, _c(BONE), 2.5)
	for x: float in [-14.0, -4.0, 6.0]:
		var rib := PackedVector2Array([
			center + Vector2(x - 5, -10) * size,
			center + Vector2(x, 0) * size,
			center + Vector2(x - 5, 10) * size,
		])
		Neon.line(self, rib, _c(BONE), 2.0)
	var tail := PackedVector2Array([
		center + Vector2(-26, 0) * size,
		center + Vector2(-36, -10) * size,
		center + Vector2(-36, 10) * size,
	])
	Neon.line(self, tail, _c(BONE), 2.0, true)
	Neon.circle(self, center + Vector2(26, 0) * size, 7.0 * size, _c(PATCH), _c(BONE), 2.0)


func _draw_muzzle() -> void:
	for side: float in [-1.0, 1.0]:
		var cheek := Neon.ellipse(Vector2(42 * side, 72), Vector2(52, 38), 28)
		Neon.shape(self, cheek, _c(Neon.fill(MUZZLE, 0.7)), _c(MUZZLE), 2.5)
		for i in 3:
			var start := Vector2(70 * side, 60 + i * 14)
			var droop := sin(_time * 2.0 + i) * 4.0
			var whisker := PackedVector2Array([
				start,
				start + Vector2(90 * side, -14 + i * 10 + droop),
				start + Vector2(175 * side, -26 + i * 22 + droop * 2.0),
			])
			Neon.line(self, Neon.smooth(whisker, 5), _c(Color(0.95, 0.95, 1.0)), 2.0)
		Kit.rivets(self, PackedVector2Array([
			Vector2(30 * side, 70),
			Vector2(48 * side, 84),
			Vector2(30 * side, 92),
		]), _c(FUR_DARK))

	var nose := PackedVector2Array([Vector2(-22, 30), Vector2(22, 30), Vector2(0, 52)])
	Neon.shape(self, nose, _c(NOSE), _c(NOSE), 2.5)
	draw_circle(Vector2(-6, 36), 3.0, _c(Color(1.8, 1.6, 1.7)))


func _draw_mouth() -> void:
	var height := lerpf(10.0, 58.0, mouth_open)
	var top := 104.0
	var mouth := Neon.mirror(PackedVector2Array([
		Vector2(0, top),
		Vector2(55, top - 6),
		Vector2(90, top + 4),
		Vector2(60, top + height),
		Vector2(0, top + height + 8),
	]))
	Neon.shape(self, mouth, _c(MOUTH), _c(FUR), 3.0)

	# Spread-shot cannons inside the mouth.
	if mouth_open > 0.15:
		var charge := 0.6 + 0.4 * sin(_time * 9.0)
		for i in 3:
			var x := (i - 1) * 34.0
			var barrel_top := top + 6.0
			var barrel_bottom := top + height * 0.85
			var barrel := PackedVector2Array([
				Vector2(x - 9, barrel_top),
				Vector2(x + 9, barrel_top),
				Vector2(x + 11 + (i - 1) * 4, barrel_bottom),
				Vector2(x - 11 + (i - 1) * 4, barrel_bottom),
			])
			Neon.shape(self, barrel, _c(METAL), _c(METAL_EDGE), 2.0)
			Neon.glow_dot(
					self,
					Vector2(x + (i - 1) * 4, barrel_bottom),
					5.0 * mouth_open * charge + 2.0,
					_c(CANNON_GLOW),
			)

	# Fangs.
	for side: float in [-1.0, 1.0]:
		var fang := PackedVector2Array([
			Vector2(68 * side, top - 2),
			Vector2(48 * side, top),
			Vector2(60 * side, top + 18 + height * 0.25),
		])
		Neon.shape(self, fang, _c(CLAW), _c(CLAW), 1.5)
