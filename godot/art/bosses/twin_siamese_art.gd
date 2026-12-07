@tool
class_name TwinSiameseArt
extends Node2D
## Stage 4 boss: one of the Twin Siamese ships (Pix and Purr). Sleek cream hull with dark brown
## "points" on the ear fins, wing tip, face mask and tail, and blue eye lights. Two of these fly
## as a mirrored pair: Pix unmirrored on the left, Purr mirrored on the right. When one dies the
## other goes berserk. Faces down at the player.

const Kit := preload("res://art/bosses/boss_art_kit.gd")

const CREAM := Color(1.0, 0.92, 0.78)
const CREAM_SHADE := Color(0.55, 0.45, 0.35)
const POINT := Color(0.42, 0.24, 0.13)
const POINT_EDGE := Color(0.95, 0.62, 0.35)
const EYE := Color(0.3, 0.7, 1.0)
const BERSERK := Color(1.0, 0.15, 0.1)
const PIX_GEM := Color(1.0, 0.3, 0.75)
const PURR_GEM := Color(0.2, 0.9, 1.0)
const METAL := Color(0.25, 0.2, 0.18)
const METAL_EDGE := Color(0.9, 0.8, 0.7)
const THRUST := Color(0.5, 0.8, 1.0)
const BERSERK_THRUST := Color(1.0, 0.4, 0.15)
const BERSERK_SHAKE := 3.0
const MAX_CRACKS := 9

## Flip left to right. Pix flies unmirrored on the left, Purr mirrored on the right.
@export var is_mirrored := false
## Red overdrive once the twin is destroyed: red glow, red eyes, sparks, bigger engines.
@export var is_berserk := false
## Hit flash toward white.
@export_range(0.0, 1.0) var flash := 0.0
## Battle damage: cracks and sparks grow as health drops.
@export_range(0.0, 1.0) var damage := 0.0

var _time := 0.0


func _process(delta: float) -> void:
	_time += delta
	queue_redraw()


func _draw() -> void:
	var shake := Vector2.ZERO
	if is_berserk:
		shake = Vector2(sin(_time * 53.0), cos(_time * 47.0)) * BERSERK_SHAKE
	var flip := -1.0 if is_mirrored else 1.0
	draw_set_transform(shake, 0.0, Vector2(flip, 1.0))

	if is_berserk:
		_draw_overdrive_aura()
	_draw_thrusters()
	_draw_tail()
	_draw_ears()
	_draw_hull()
	_draw_wing_point()
	_draw_cannons()
	_draw_face()
	Kit.cracks(self, Vector2(-20, -20), Vector2(90, 110), damage, MAX_CRACKS, 4.0, _time)
	if is_berserk:
		_draw_overdrive_sparks()
	draw_set_transform(Vector2.ZERO)


func _c(color: Color) -> Color:
	return Kit.tint(color, flash)


func _trim() -> Color:
	if not is_berserk:
		return _c(POINT_EDGE)
	var pulse := 0.75 + 0.25 * sin(_time * 12.0)
	return _c(Neon.fill(BERSERK, pulse * 1.3))


func _hull_points() -> PackedVector2Array:
	return PackedVector2Array([
		Vector2(22, 205),
		Vector2(52, 125),
		Vector2(70, 40),
		Vector2(66, -70),
		Vector2(42, -150),
		Vector2(0, -160),
		Vector2(-40, -140),
		Vector2(-58, -70),
		Vector2(-215, -25),
		Vector2(-228, 12),
		Vector2(-130, 42),
		Vector2(-55, 75),
		Vector2(-12, 140),
	])


func _draw_overdrive_aura() -> void:
	var pulse := 1.0 + 0.06 * sin(_time * 14.0)
	var aura := PackedVector2Array()
	for point in _hull_points():
		aura.append(point * 1.12 * pulse)
	Neon.line(self, aura, Color(BERSERK.r, BERSERK.g, BERSERK.b, 0.5), 6.0, true)


func _draw_thrusters() -> void:
	var color := BERSERK_THRUST if is_berserk else THRUST
	var boost := 1.6 if is_berserk else 1.0
	for x: float in [-30.0, 30.0]:
		var flicker := 0.85 + 0.15 * sin(_time * 41.0 + x)
		var length := 70.0 * flicker * boost
		var base := Vector2(x * 0.8 + 2.0, -152)
		var flame := PackedVector2Array([
			base + Vector2(-13, 0),
			base + Vector2(13, 0),
			base + Vector2(0, -length),
		])
		draw_colored_polygon(flame, Neon.edge(color, 1.3))
		var core := PackedVector2Array([
			base + Vector2(-6, 0),
			base + Vector2(6, 0),
			base + Vector2(0, -length * 0.55),
		])
		draw_colored_polygon(core, Neon.edge(Color(0.9, 0.97, 1.0), 2.0))


func _draw_tail() -> void:
	var swish := sin(_time * 2.4) * 18.0
	var tail := Neon.smooth(PackedVector2Array([
		Vector2(-40, -110),
		Vector2(-95, -165),
		Vector2(-150, -175 + swish * 0.5),
		Vector2(-190, -150 + swish),
		Vector2(-195, -110 + swish),
	]), 6)
	draw_polyline(tail, _c(POINT), 18.0, true)
	Neon.line(self, tail, _trim(), 3.0)
	Neon.glow_dot(self, tail[tail.size() - 1], 6.0, _c(_eye_color()))


func _draw_ears() -> void:
	var ears: Array[PackedVector2Array] = [
		PackedVector2Array([Vector2(-50, -110), Vector2(-95, -215), Vector2(-10, -150)]),
		PackedVector2Array([Vector2(18, -155), Vector2(55, -235), Vector2(66, -95)]),
	]
	for ear in ears:
		Neon.shape(self, ear, _c(Neon.fill(POINT, 1.2)), _trim(), 3.0)
		var inner := PackedVector2Array([
			ear[0].lerp(ear[1], 0.2) + Vector2(6, 4),
			ear[1].lerp(ear[2], 0.15) + Vector2(0, 14),
			ear[2].lerp(ear[1], 0.2) + Vector2(-4, 4),
		])
		Neon.solid(self, inner, _c(Neon.fill(PIX_GEM, 0.4)))


func _draw_hull() -> void:
	var hull := _hull_points()
	Neon.gradient(self, hull, _c(Neon.fill(CREAM, 1.0)), _c(CREAM_SHADE))
	Neon.line(self, hull, _trim(), 3.5, true)

	# Panel lines.
	var seam := PackedVector2Array([
		Vector2(-55, -60),
		Vector2(-30, -110),
		Vector2(40, -130),
	])
	draw_polyline(seam, _c(Neon.fill(POINT, 1.4)), 2.0, true)
	var keel := PackedVector2Array([Vector2(10, 180), Vector2(10, 110)])
	draw_polyline(keel, _c(Neon.fill(POINT, 1.4)), 2.0, true)

	# Jewelled collar: Pix wears pink, Purr wears blue.
	var collar := PackedVector2Array([
		Vector2(-50, -30),
		Vector2(10, -40),
		Vector2(66, -36),
	])
	Neon.line(self, collar, _c(POINT_EDGE), 5.0)
	var gem := PURR_GEM if is_mirrored else PIX_GEM
	Neon.circle(self, Vector2(10, -26), 10.0, _c(Neon.fill(gem, 0.7)), _c(gem), 2.0)

	# Cockpit glass behind the collar.
	var glass := Neon.ellipse(Vector2(8, -95), Vector2(22, 34), 20)
	Neon.gradient(self, glass, _c(Color(0.5, 0.85, 1.0)), _c(Color(0.05, 0.15, 0.35)))
	Neon.line(self, glass, _c(EYE), 2.0, true)


func _draw_wing_point() -> void:
	var tip := PackedVector2Array([
		Vector2(-150, -42),
		Vector2(-215, -25),
		Vector2(-228, 12),
		Vector2(-160, 32),
	])
	Neon.shape(self, tip, _c(Neon.fill(POINT, 1.2)), _trim(), 3.0)
	for i in 3:
		var stripe := PackedVector2Array([
			Vector2(-75 - i * 22, -55 + i * 6),
			Vector2(-95 - i * 22, 45 - i * 3),
		])
		draw_polyline(stripe, _c(Neon.fill(POINT, 1.4)), 3.0, true)
	Neon.glow_dot(self, Vector2(-212, 0), 5.0, _c(_eye_color()))

	# Inner fin.
	var fin := PackedVector2Array([
		Vector2(66, -40),
		Vector2(108, 20),
		Vector2(100, 40),
		Vector2(68, 30),
	])
	Neon.shape(self, fin, _c(Neon.fill(POINT, 1.2)), _trim(), 2.5)

	var gun := PackedVector2Array([
		Vector2(-175, 22),
		Vector2(-160, 26),
		Vector2(-164, 78),
		Vector2(-175, 78),
	])
	Neon.shape(self, gun, _c(METAL), _c(METAL_EDGE), 2.0)


func _draw_cannons() -> void:
	for x: float in [-2.0, 40.0]:
		var barrel := PackedVector2Array([
			Vector2(x - 7, 130),
			Vector2(x + 7, 130),
			Vector2(x + 5, 190),
			Vector2(x - 5, 190),
		])
		Neon.shape(self, barrel, _c(METAL), _c(METAL_EDGE), 2.0)
		var charge := 0.6 + 0.4 * sin(_time * 8.0 + x)
		Neon.glow_dot(self, Vector2(x, 192), 4.0 * charge + 1.5, _c(_eye_color()))


func _eye_color() -> Color:
	return BERSERK if is_berserk else EYE


func _draw_face() -> void:
	var mask := Neon.smooth(PackedVector2Array([
		Vector2(-40, 10),
		Vector2(10, -5),
		Vector2(62, 10),
		Vector2(55, 70),
		Vector2(14, 115),
		Vector2(-28, 70),
	]), 4, true)
	Neon.shape(self, mask, _c(Neon.fill(POINT, 1.2)), _trim(), 2.5)

	var eye_color := _eye_color()
	var eyes: Array[Vector2] = [Vector2(-10, 38), Vector2(38, 38)]
	var squint := 0.5 if is_berserk else 1.0
	for center in eyes:
		var eye := Neon.mirror(PackedVector2Array([
			Vector2(0, -9 * squint),
			Vector2(22, 0),
			Vector2(0, 9 * squint),
		]))
		eye = Neon.place(eye, center)
		Neon.shape(self, eye, _c(Neon.edge(eye_color, 0.9)), _c(eye_color), 2.0)
		var slit := PackedVector2Array([
			center + Vector2(0, -8 * squint),
			center + Vector2(0, 8 * squint),
		])
		draw_polyline(slit, _c(Color(0.0, 0.02, 0.06)), 3.0, true)
		Neon.glow_dot(self, center, 3.0, _c(eye_color))

	var nose := PackedVector2Array([Vector2(6, 70), Vector2(22, 70), Vector2(14, 80)])
	Neon.solid(self, nose, _c(PIX_GEM))
	for i in 2:
		var start := Vector2(32, 82 + i * 8)
		var whisker := PackedVector2Array([start, start + Vector2(80, 4 + i * 12)])
		Neon.line(self, whisker, _c(CREAM), 1.5)
		var other := PackedVector2Array([Vector2(-4, 82 + i * 8), Vector2(-80, 90 + i * 14)])
		Neon.line(self, other, _c(CREAM), 1.5)


func _draw_overdrive_sparks() -> void:
	for i in 5:
		var angle := _time * 1.7 + i * TAU / 5.0
		var at := Vector2(cos(angle) * 110.0, sin(angle) * 140.0) * (0.7 + 0.3 * Kit.hash01(i, 6.0))
		if sin(_time * 11.0 + i * 2.1) > 0.0:
			Kit.sparks(self, at, _time * 2.0 + i)

	# Steam venting from the hull.
	for i in 3:
		var rise := fposmod(_time * 90.0 + i * 25.0, 75.0)
		var vent := Vector2(-20 + i * 35, -100)
		var alpha := (1.0 - rise / 75.0) * 0.5
		var puff := vent + Vector2(sin(_time * 3.0 + i) * 6.0, -rise)
		draw_circle(puff, 8.0 + rise * 0.2, Color(1.0, 0.5, 0.4, alpha))
