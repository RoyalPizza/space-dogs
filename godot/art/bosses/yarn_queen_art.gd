@tool
class_name YarnQueenArt
extends Node2D
## Stage 2 boss: The Yarn Queen, Queen Purrcilla's royal warship. A fluffy white Persian-faced ship
## with a jewelled crown, a spinning yarn core that spits spirals, and two spool-cannon arms that
## can be shot off. Faces down at the player.

const Kit := preload("res://art/bosses/boss_art_kit.gd")

const FUR := Color(0.95, 0.9, 1.0)
const FUR_SHADE := Color(0.42, 0.34, 0.55)
const PINK := Color(1.0, 0.45, 0.8)
const PURPLE := Color(0.62, 0.35, 1.0)
const GOLD := Color(1.0, 0.78, 0.25)
const GOLD_DARK := Color(0.35, 0.22, 0.04)
const JEWELS: Array[Color] = [
	Color(0.2, 0.9, 1.0),
	Color(1.0, 0.2, 0.5),
	Color(0.35, 1.0, 0.45),
]
const EYE := Color(0.35, 0.75, 1.0)
const NOSE := Color(1.0, 0.5, 0.7)
const METAL := Color(0.18, 0.14, 0.24)
const METAL_EDGE := Color(0.85, 0.7, 1.0)
const YARN_COLORS: Array[Color] = [
	Color(1.0, 0.35, 0.7),
	Color(0.4, 0.85, 1.0),
	Color(1.0, 0.8, 0.3),
]
const BODY_RADIUS := 175.0
const FLUFF_BUMPS := 18
const FLUFF_DEPTH := 14.0
const SHOULDER_X := 165.0
const SPOOL_OFFSET := Vector2(150, 55)
const CORE_CENTER := Vector2(0, 110)
const SPIN_SPEED := 2.4
const MAX_CRACKS := 12

## Set false once the left arm is shot off.
@export var has_left_arm := true
## Set false once the right arm is shot off.
@export var has_right_arm := true
## How fast the yarn core spins, as a multiple of normal.
@export_range(0.0, 4.0) var spin_rate := 1.0
## Hit flash toward white.
@export_range(0.0, 1.0) var flash := 0.0
## Battle damage: cracks and sparks grow as health drops.
@export_range(0.0, 1.0) var damage := 0.0

var _time := 0.0
var _spin := 0.0


func _process(delta: float) -> void:
	_time += delta
	_spin += delta * SPIN_SPEED * spin_rate
	queue_redraw()


func _draw() -> void:
	_draw_train()
	_draw_arm(-1.0, has_left_arm)
	_draw_arm(1.0, has_right_arm)
	_draw_ears()
	_draw_body()
	_draw_collar()
	_draw_crown()
	_draw_face()
	_draw_core()
	Kit.cracks(self, Vector2(0, -10), Vector2(150, 120), damage, MAX_CRACKS, 2.0, _time)


func _c(color: Color) -> Color:
	return Kit.tint(color, flash)


## A royal cape of ribbons fanning out behind (up the screen).
func _draw_train() -> void:
	for i in 5:
		var fan := (i - 2) * 0.38
		var sway := sin(_time * 1.6 + i) * 0.06
		var direction := Vector2(0, -1).rotated(fan + sway)
		var base := Vector2((i - 2) * 30.0, -110)
		var normal := direction.orthogonal()
		var ribbon := PackedVector2Array()
		var other_side := PackedVector2Array()
		for step in 7:
			var t := float(step) / 6.0
			var wave := sin(t * 5.0 + _time * 3.0 + i) * 10.0 * t
			var width := lerpf(20.0, 8.0, t)
			var center := base + direction * t * 190.0 + normal * wave
			ribbon.append(center + normal * width)
			other_side.append(center - normal * width)
		other_side.reverse()
		ribbon.append_array(other_side)
		var color := PURPLE if i % 2 == 0 else PINK
		Neon.shape(self, ribbon, _c(Neon.fill(color, 0.35)), _c(color), 2.0)


func _draw_arm(side: float, is_attached: bool) -> void:
	var shoulder := Vector2(SHOULDER_X * side, 20)
	if not is_attached:
		_draw_stump(shoulder, side)
		return

	var bob := sin(_time * 2.0 + side) * 8.0
	var spool := shoulder + Vector2(SPOOL_OFFSET.x * side, SPOOL_OFFSET.y + bob)
	var direction := (spool - shoulder).normalized()
	var normal := direction.orthogonal()
	var arm := PackedVector2Array([
		shoulder + normal * 24.0,
		spool + normal * 16.0,
		spool - normal * 16.0,
		shoulder - normal * 24.0,
	])
	Neon.shape(self, arm, _c(METAL), _c(METAL_EDGE), 2.5)
	for t: float in [0.3, 0.6]:
		Neon.circle(self, shoulder.lerp(spool, t), 9.0, _c(GOLD_DARK), _c(GOLD), 2.0)

	_draw_spool(spool, side)


func _draw_spool(center: Vector2, side: float) -> void:
	# Knitting needles crossed behind the spool.
	for angle: float in [-0.5, 0.5]:
		var needle_dir := Vector2(0, 1).rotated(angle * side)
		var needle := PackedVector2Array([center - needle_dir * 85.0, center + needle_dir * 85.0])
		Neon.line(self, needle, _c(GOLD), 4.0)
		Neon.glow_dot(self, center - needle_dir * 88.0, 5.0, _c(PINK))

	var flange_top := PackedVector2Array([
		center + Vector2(-58, -48),
		center + Vector2(58, -48),
		center + Vector2(58, -34),
		center + Vector2(-58, -34),
	])
	var flange_bottom := Neon.place(flange_top, Vector2(0, 82))
	var wound := Neon.mirror(PackedVector2Array([
		Vector2(0, -36),
		Vector2(44, -36),
		Vector2(50, 0),
		Vector2(44, 36),
		Vector2(0, 36),
	]))
	var yarn: Color = YARN_COLORS[0] if side < 0.0 else YARN_COLORS[1]
	Neon.shape(self, Neon.place(wound, center), _c(Neon.fill(yarn, 0.5)), _c(yarn), 2.5)
	for i in 6:
		var y := -30.0 + i * 12.0
		var wrap := PackedVector2Array([
			center + Vector2(-44, y + 4),
			center + Vector2(0, y - 4),
			center + Vector2(44, y + 4),
		])
		draw_polyline(wrap, _c(Neon.edge(yarn, 1.1)), 2.0, true)
	Neon.shape(self, flange_top, _c(GOLD_DARK), _c(GOLD), 2.5)
	Neon.shape(self, flange_bottom, _c(GOLD_DARK), _c(GOLD), 2.5)

	# The cannon mouth at the bottom of the spool.
	var muzzle := center + Vector2(0, 56)
	Neon.circle(self, muzzle, 14.0, _c(METAL), _c(METAL_EDGE), 2.5)
	Neon.glow_dot(self, muzzle, 5.0 + sin(_time * 8.0 + side) * 1.5, _c(yarn))


func _draw_stump(shoulder: Vector2, side: float) -> void:
	var stump := PackedVector2Array([
		shoulder + Vector2(0, -24),
		shoulder + Vector2(38 * side, -20),
		shoulder + Vector2(30 * side, -6),
		shoulder + Vector2(46 * side, 4),
		shoulder + Vector2(32 * side, 14),
		shoulder + Vector2(40 * side, 24),
		shoulder + Vector2(0, 24),
	])
	if side < 0.0:
		stump.reverse()
	Neon.shape(self, stump, _c(METAL), _c(Kit.CRACK_HOT), 2.5)
	for i in 3:
		var wire := PackedVector2Array([
			shoulder + Vector2(36 * side, -10 + i * 10),
			shoulder + Vector2((52 + i * 6) * side, -4 + i * 14 + sin(_time * 6.0 + i) * 4.0),
		])
		draw_polyline(wire, _c(Neon.edge(JEWELS[i], 1.2)), 2.0, true)
	Kit.sparks(self, shoulder + Vector2(46 * side, 4), _time * 1.7 + side)
	if sin(_time * 9.0 + side) > 0.3:
		Kit.sparks(self, shoulder + Vector2(40 * side, 22), _time * 2.3)


func _body_points() -> PackedVector2Array:
	var points := PackedVector2Array()
	var count := FLUFF_BUMPS * 4
	for i in count:
		var angle := TAU * i / count
		var bump := absf(sin(angle * FLUFF_BUMPS * 0.5)) * FLUFF_DEPTH
		var radius := BODY_RADIUS + bump
		points.append(Vector2(cos(angle) * radius * 1.05, sin(angle) * radius * 0.88))
	return points


func _draw_body() -> void:
	var body := _body_points()
	Neon.gradient(self, body, _c(Neon.fill(FUR, 0.95)), _c(Neon.fill(FUR_SHADE, 1.1)))
	Neon.line(self, body, _c(PINK), 4.0, true)

	# Inner fluff rings.
	for ring: float in [0.82, 0.64]:
		var inner := PackedVector2Array()
		for point in body:
			inner.append(point * ring)
		Neon.line(self, inner, _c(Neon.fill(FUR, 0.7)), 1.5, true)


func _draw_ears() -> void:
	for side: float in [-1.0, 1.0]:
		var ear := PackedVector2Array([
			Vector2(95 * side, -125),
			Vector2(150 * side, -190),
			Vector2(170 * side, -100),
		])
		Neon.shape(self, Neon.smooth(ear, 3, true), _c(Neon.fill(FUR, 0.95)), _c(PINK), 3.0)
		var inner := PackedVector2Array([
			Vector2(118 * side, -125),
			Vector2(148 * side, -168),
			Vector2(158 * side, -115),
		])
		Neon.shape(self, inner, _c(Neon.fill(PINK, 0.5)), _c(PINK), 1.5)


func _draw_collar() -> void:
	var collar := Neon.arc(Vector2(0, 30), Vector2(150, 70), deg_to_rad(15), deg_to_rad(165), 24)
	Neon.line(self, collar, _c(GOLD), 6.0)
	for i in 5:
		var point := collar[4 + i * 4]
		var jewel := JEWELS[i % JEWELS.size()]
		Neon.circle(self, point, 8.0, _c(Neon.fill(jewel, 0.6)), _c(jewel), 2.0)


func _draw_crown() -> void:
	var base_y := -125.0
	var crown := Neon.mirror(PackedVector2Array([
		Vector2(0, base_y - 95),
		Vector2(18, base_y - 50),
		Vector2(45, base_y - 85),
		Vector2(62, base_y - 40),
		Vector2(95, base_y - 70),
		Vector2(92, base_y + 10),
		Vector2(0, base_y + 10),
	]))
	Neon.gradient(self, crown, _c(GOLD), _c(GOLD_DARK))
	Neon.line(self, crown, _c(GOLD), 3.5, true)

	var band := PackedVector2Array([
		Vector2(-90, base_y - 14),
		Vector2(90, base_y - 14),
		Vector2(90, base_y + 8),
		Vector2(-90, base_y + 8),
	])
	Neon.shape(self, band, _c(GOLD_DARK), _c(GOLD), 2.5)

	var tips: Array[Vector2] = [
		Vector2(0, base_y - 95),
		Vector2(-45, base_y - 85),
		Vector2(45, base_y - 85),
		Vector2(-95, base_y - 70),
		Vector2(95, base_y - 70),
	]
	for i in tips.size():
		var twinkle := 0.7 + 0.3 * sin(_time * 4.0 + i * 1.7)
		Neon.glow_dot(self, tips[i], 7.0 * twinkle, _c(JEWELS[i % JEWELS.size()]))

	for i in 3:
		var x := (i - 1) * 48.0
		var gem := Neon.ellipse(Vector2(x, base_y - 3), Vector2(10, 7), 12)
		var jewel := JEWELS[(i + 1) % JEWELS.size()]
		Neon.shape(self, gem, _c(Neon.fill(jewel, 0.8)), _c(jewel), 2.0)


func _draw_face() -> void:
	var face_y := -45.0
	# Haughty half-closed eyes with lashes.
	for side: float in [-1.0, 1.0]:
		var center := Vector2(58 * side, face_y)
		var eye := Neon.mirror(PackedVector2Array([
			Vector2(0, -6),
			Vector2(30, -2),
			Vector2(26, 8),
			Vector2(0, 16),
		]))
		eye = Neon.place(eye, center)
		Neon.shape(self, eye, _c(Neon.edge(EYE, 0.8)), _c(EYE), 2.5)
		draw_circle(center + Vector2(4 * side, 6), 7.0, _c(Color(0.02, 0.05, 0.12)))
		draw_circle(center + Vector2(1 * side, 3), 2.5, _c(Color(2.0, 2.0, 2.0)))

		# Heavy royal eyelid.
		var lid := Neon.place(PackedVector2Array([
			Vector2(-36, 2),
			Vector2(-20, -14),
			Vector2(0, -18),
			Vector2(20, -14),
			Vector2(36, 2),
			Vector2(18, 0),
			Vector2(0, 0),
			Vector2(-18, 0),
		]), center)
		Neon.solid(self, lid, _c(Neon.fill(PURPLE, 0.8)))
		var lid_edge := PackedVector2Array([lid[0], lid[1], lid[2], lid[3], lid[4]])
		Neon.line(self, lid_edge, _c(PURPLE), 3.0)
		for i in 3:
			var start := center + Vector2((14 + i * 9) * side, -8 + i * 2)
			var lash := PackedVector2Array([start, start + Vector2((8 + i * 3) * side, -12 + i * 2)])
			Neon.line(self, lash, _c(PURPLE), 2.0)

	var nose := PackedVector2Array([
		Vector2(-11, face_y + 30),
		Vector2(11, face_y + 30),
		Vector2(0, face_y + 40),
	])
	Neon.shape(self, nose, _c(NOSE), _c(NOSE), 2.0)
	var mouth := PackedVector2Array([
		Vector2(-16, face_y + 50),
		Vector2(-6, face_y + 46),
		Vector2(0, face_y + 41),
		Vector2(6, face_y + 46),
		Vector2(16, face_y + 50),
	])
	Neon.line(self, mouth, _c(PINK), 2.0)

	for side: float in [-1.0, 1.0]:
		for i in 2:
			var start := Vector2(30 * side, face_y + 36 + i * 9)
			var whisker := PackedVector2Array([
				start,
				start + Vector2(60 * side, -8 + i * 6),
				start + Vector2(110 * side, -4 + i * 16),
			])
			Neon.line(self, Neon.smooth(whisker, 4), _c(FUR), 1.5)


func _draw_core() -> void:
	# Housing.
	Neon.circle(self, CORE_CENTER, 62.0, _c(METAL), _c(METAL_EDGE), 3.0)

	# Yarn strands spiralling out of the core.
	for i in 3:
		var strand := PackedVector2Array()
		var start_angle := _spin + TAU * i / 3.0
		for step in 14:
			var t := float(step) / 13.0
			var radius := 30.0 + t * 70.0
			var angle := start_angle + t * 2.2
			strand.append(CORE_CENTER + Vector2(cos(angle), sin(angle)) * radius)
		var yarn := YARN_COLORS[i]
		Neon.line(self, strand, _c(Color(yarn.r, yarn.g, yarn.b, 0.7)), 3.0)

	# Spinning wheel with six nozzles.
	var wheel := Neon.ellipse(CORE_CENTER, Vector2(42, 42), 6, _spin)
	Neon.shape(self, wheel, _c(Neon.fill(PINK, 0.4)), _c(PINK), 3.0)
	for point in wheel:
		Neon.circle(self, point, 8.0, _c(METAL), _c(GOLD), 2.0)
		Neon.glow_dot(self, point, 3.0, _c(PINK))

	# Glowing yarn ball at the center.
	var ball_radius := 22.0 + sin(_time * 5.0) * 2.0
	var ball_yarn := YARN_COLORS[0]
	Neon.circle(self, CORE_CENTER, ball_radius, _c(Neon.fill(ball_yarn, 0.8)), _c(ball_yarn), 2.5)
	for i in 3:
		var wrap := Neon.arc(
				CORE_CENTER,
				Vector2(ball_radius * 0.8, ball_radius * 0.35),
				0.0,
				PI,
				8,
		)
		var turned := PackedVector2Array()
		for point in wrap:
			turned.append(CORE_CENTER + (point - CORE_CENTER).rotated(-_spin * 0.5 + i * 1.05))
		draw_polyline(turned, _c(Neon.edge(Color(1.0, 0.8, 0.9), 1.3)), 2.0, true)
