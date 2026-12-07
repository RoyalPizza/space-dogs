@tool
class_name ScratchPostFortressArt
extends Node2D
## Stage 3 boss: Scratch Post Fortress, Sergeant Clawson's tower. A tall sisal-rope scratching post
## in military olive with a cat-head command bunker on top and four turrets that orbit the post as
## it rotates. Turrets are destroyed one by one. Faces down at the player.

const Kit := preload("res://art/bosses/boss_art_kit.gd")

const OLIVE := Color(0.5, 0.62, 0.25)
const OLIVE_DARK := Color(0.2, 0.26, 0.1)
const GREY := Color(0.6, 0.66, 0.66)
const GREY_DARK := Color(0.24, 0.27, 0.28)
const ROPE := Color(0.9, 0.72, 0.45)
const ROPE_DARK := Color(0.42, 0.3, 0.16)
const CHEVRON := Color(1.0, 0.85, 0.2)
const VISOR := Color(1.0, 0.18, 0.15)
const HAZARD := Color(1.0, 0.75, 0.1)
const THRUST := Color(1.0, 0.6, 0.2)
const POST_HALF_WIDTH := 78.0
const POST_TOP := -170.0
const POST_BOTTOM := 150.0
const ROPE_SPACING := 22.0
const ROPE_SLANT := 26.0
## How far the rope pattern scrolls per radian of rotation.
const ROPE_SCROLL := 45.0
const TURRET_ORBIT := 128.0
const TURRET_HEIGHTS: Array[float] = [-115.0, -35.0, 45.0, 120.0]
const TURRET_RADIUS := 38.0
const MAX_CRACKS := 12

## Current rotation of the post in radians. Turrets orbit and the rope scrolls with it.
@export var rotation_phase := 0.0
@export var is_turret_1_alive := true
@export var is_turret_2_alive := true
@export var is_turret_3_alive := true
@export var is_turret_4_alive := true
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
	_draw_turrets(false)
	_draw_base()
	_draw_post()
	_draw_bunker()
	_draw_turrets(true)
	Kit.cracks(self, Vector2(0, -20), Vector2(70, 160), damage, MAX_CRACKS, 3.0, _time)


func _c(color: Color) -> Color:
	return Kit.tint(color, flash)


func _is_turret_alive(index: int) -> bool:
	match index:
		0:
			return is_turret_1_alive
		1:
			return is_turret_2_alive
		2:
			return is_turret_3_alive
		_:
			return is_turret_4_alive


func _draw_thrusters() -> void:
	for x: float in [-120.0, 120.0]:
		var flicker := 0.85 + 0.15 * sin(_time * 33.0 + x)
		var base := Vector2(x, 222)
		var length := 60.0 * flicker
		var flame := PackedVector2Array([
			base + Vector2(-14, 0),
			base + Vector2(14, 0),
			base + Vector2(0, length),
		])
		draw_colored_polygon(flame, Neon.edge(THRUST, 1.3))
		var core := PackedVector2Array([
			base + Vector2(-6, 0),
			base + Vector2(6, 0),
			base + Vector2(0, length * 0.55),
		])
		draw_colored_polygon(core, Neon.edge(Color(1.0, 0.95, 0.7), 2.0))


func _draw_base() -> void:
	var base := Neon.mirror(PackedVector2Array([
		Vector2(0, 140),
		Vector2(150, 140),
		Vector2(185, 175),
		Vector2(170, 215),
		Vector2(0, 225),
	]))
	Neon.gradient(self, base, _c(Neon.fill(OLIVE, 1.0)), _c(OLIVE_DARK))
	Neon.line(self, base, _c(OLIVE), 3.5, true)

	# Hazard stripes along the front lip.
	for i in 12:
		var x := -165.0 + i * 28.0
		var stripe := PackedVector2Array([
			Vector2(x, 192),
			Vector2(x + 12, 192),
			Vector2(x + 2, 210),
			Vector2(x - 10, 210),
		])
		Neon.solid(self, stripe, _c(Neon.fill(HAZARD, 0.9)))

	for x: float in [-120.0, 120.0]:
		var nozzle := PackedVector2Array([
			Vector2(x - 20, 210),
			Vector2(x + 20, 210),
			Vector2(x + 14, 225),
			Vector2(x - 14, 225),
		])
		Neon.shape(self, nozzle, _c(GREY_DARK), _c(GREY), 2.0)

	Kit.rivets(self, PackedVector2Array([
		Vector2(-140, 155),
		Vector2(-70, 158),
		Vector2(70, 158),
		Vector2(140, 155),
	]), _c(GREY))


func _draw_post() -> void:
	var post := PackedVector2Array([
		Vector2(-POST_HALF_WIDTH, POST_TOP),
		Vector2(POST_HALF_WIDTH, POST_TOP),
		Vector2(POST_HALF_WIDTH, POST_BOTTOM),
		Vector2(-POST_HALF_WIDTH, POST_BOTTOM),
	])
	Neon.solid(self, post, _c(Neon.fill(ROPE, 1.0)))

	# Sisal rope wraps, scrolling as the post turns.
	var scroll := fposmod(rotation_phase * ROPE_SCROLL, ROPE_SPACING)
	var y := POST_TOP - ROPE_SLANT + scroll
	while y < POST_BOTTOM:
		var left := Vector2(-POST_HALF_WIDTH, y)
		var right := Vector2(POST_HALF_WIDTH, y + ROPE_SLANT)
		var clipped := _clip_to_post(left, right)
		if clipped.size() == 2:
			draw_polyline(clipped, _c(ROPE_DARK), 6.0, true)
			draw_polyline(clipped, _c(Neon.fill(ROPE, 1.1)), 2.0, true)
		y += ROPE_SPACING

	# Shading at the edges makes it read as round.
	for side: float in [-1.0, 1.0]:
		var shade := PackedVector2Array([
			Vector2(POST_HALF_WIDTH * side, POST_TOP),
			Vector2(POST_HALF_WIDTH * 0.55 * side, POST_TOP),
			Vector2(POST_HALF_WIDTH * 0.55 * side, POST_BOTTOM),
			Vector2(POST_HALF_WIDTH * side, POST_BOTTOM),
		])
		Neon.solid(self, shade, _c(Color(0.0, 0.0, 0.0, 0.35)))

	Neon.line(self, post, _c(ROPE), 3.0, true)

	# Armour bands.
	for band_y: float in [-80.0, 5.0, 90.0]:
		var band := PackedVector2Array([
			Vector2(-POST_HALF_WIDTH - 8, band_y - 10),
			Vector2(POST_HALF_WIDTH + 8, band_y - 10),
			Vector2(POST_HALF_WIDTH + 8, band_y + 10),
			Vector2(-POST_HALF_WIDTH - 8, band_y + 10),
		])
		Neon.shape(self, band, _c(OLIVE_DARK), _c(OLIVE), 2.5)
		var bolt_shift := fposmod(rotation_phase * ROPE_SCROLL, 40.0)
		for i in 4:
			var x := -60.0 + i * 40.0 + bolt_shift
			if absf(x) < POST_HALF_WIDTH:
				draw_circle(Vector2(x, band_y), 3.0, _c(GREY))


func _clip_to_post(from: Vector2, to: Vector2) -> PackedVector2Array:
	var start := from
	var end := to
	if start.y < POST_TOP:
		start = start.lerp(end, (POST_TOP - start.y) / (end.y - start.y))
	if end.y > POST_BOTTOM:
		end = start.lerp(end, (POST_BOTTOM - start.y) / (end.y - start.y))
	if start.y >= end.y:
		return PackedVector2Array()
	return PackedVector2Array([start, end])


func _draw_bunker() -> void:
	var top := POST_TOP
	for side: float in [-1.0, 1.0]:
		var ear := PackedVector2Array([
			Vector2(60 * side, top - 60),
			Vector2(105 * side, top - 125),
			Vector2(118 * side, top - 45),
		])
		Neon.shape(self, ear, _c(Neon.fill(OLIVE, 0.6)), _c(OLIVE), 3.0)

	var bunker := Neon.mirror(PackedVector2Array([
		Vector2(0, top - 90),
		Vector2(90, top - 80),
		Vector2(125, top - 30),
		Vector2(115, top + 20),
		Vector2(0, top + 30),
	]))
	Neon.gradient(self, bunker, _c(Neon.fill(OLIVE, 1.1)), _c(OLIVE_DARK))
	Neon.line(self, bunker, _c(OLIVE), 3.5, true)

	# Visor slit with a scanning red eye.
	var visor := PackedVector2Array([
		Vector2(-80, top - 30),
		Vector2(80, top - 30),
		Vector2(70, top - 10),
		Vector2(-70, top - 10),
	])
	Neon.shape(self, visor, _c(Color(0.05, 0.0, 0.0)), _c(GREY), 2.5)
	var scan := sin(_time * 2.2) * 55.0
	Neon.glow_dot(self, Vector2(scan, top - 20), 7.0, _c(VISOR))
	draw_line(
			Vector2(-70, top - 20),
			Vector2(70, top - 20),
			_c(Neon.edge(Color(VISOR.r, VISOR.g, VISOR.b, 0.35), 1.0)),
			2.0,
	)

	# Sergeant chevrons.
	for i in 3:
		var y := top - 75 + i * 13.0
		var chevron := PackedVector2Array([
			Vector2(-28, y),
			Vector2(0, y + 10),
			Vector2(28, y),
		])
		Neon.line(self, chevron, _c(CHEVRON), 4.0)

	# Antenna with a blinking tip.
	var antenna := PackedVector2Array([Vector2(70, top - 82), Vector2(92, top - 160)])
	Neon.line(self, antenna, _c(GREY), 2.5)
	var wave := sin(_time * 5.0) * 5.0
	var flag := PackedVector2Array([
		Vector2(88, top - 150),
		Vector2(128, top - 146 + wave),
		Vector2(124, top - 128 + wave),
		Vector2(84, top - 132),
	])
	Neon.shape(self, flag, _c(Neon.fill(OLIVE, 0.9)), _c(CHEVRON), 2.0)
	var fish := PackedVector2Array([
		Vector2(96, top - 140),
		Vector2(116, top - 138 + wave),
	])
	Neon.line(self, fish, _c(CHEVRON), 2.0)
	if fposmod(_time, 1.0) < 0.5:
		Neon.glow_dot(self, Vector2(92, top - 162), 5.0, _c(VISOR))

	# Whisker cannons on the bunker's cheeks.
	for side: float in [-1.0, 1.0]:
		for i in 2:
			var start := Vector2(110 * side, top + i * 14.0)
			var barrel := PackedVector2Array([start, start + Vector2(48 * side, 12 + i * 10)])
			draw_polyline(barrel, _c(GREY_DARK), 8.0, true)
			Neon.line(self, barrel, _c(GREY), 2.0)


func _draw_turrets(is_front: bool) -> void:
	for i in TURRET_HEIGHTS.size():
		var angle := rotation_phase + i * PI * 0.5
		var depth := cos(angle)
		if (depth >= 0.0) != is_front:
			continue
		var x := sin(angle) * TURRET_ORBIT
		var center := Vector2(x, TURRET_HEIGHTS[i])
		var size := 0.8 + 0.2 * depth
		var shade := 0.55 + 0.45 * maxf(depth, 0.0)
		if _is_turret_alive(i):
			_draw_turret(center, size, shade, i)
		elif is_front:
			_draw_wreck(center, size, i)


func _draw_turret(center: Vector2, size: float, shade: float, index: int) -> void:
	var mount := Vector2(clampf(center.x, -POST_HALF_WIDTH, POST_HALF_WIDTH), center.y)
	var bracket := PackedVector2Array([
		mount + Vector2(0, -10),
		center + Vector2(0, -8),
		center + Vector2(0, 8),
		mount + Vector2(0, 10),
	])
	if absf(center.x - mount.x) > 1.0:
		Neon.shape(self, bracket, _c(GREY_DARK), _c(Neon.fill(GREY, shade)), 2.0)

	var barrel := PackedVector2Array([
		center + Vector2(-10, 0) * size,
		center + Vector2(10, 0) * size,
		center + Vector2(8, 62) * size,
		center + Vector2(-8, 62) * size,
	])
	Neon.shape(self, barrel, _c(GREY_DARK), _c(Neon.fill(GREY, shade)), 2.0)
	for side: float in [-1.0, 1.0]:
		var ear := PackedVector2Array([
			center + Vector2(14 * side, -30) * size,
			center + Vector2(32 * side, -52) * size,
			center + Vector2(36 * side, -16) * size,
		])
		Neon.shape(self, ear, _c(Neon.fill(OLIVE, 0.7 * shade)), _c(Neon.fill(OLIVE, shade)), 2.0)
	var pod_fill := _c(Neon.fill(OLIVE, 0.9 * shade))
	Neon.circle(self, center, TURRET_RADIUS * size, pod_fill, _c(Neon.fill(OLIVE, shade)), 3.0)
	var hub_edge := _c(Neon.fill(GREY, shade))
	Neon.circle(self, center, TURRET_RADIUS * 0.5 * size, _c(OLIVE_DARK), hub_edge, 2.0)
	var charge := 0.6 + 0.4 * sin(_time * 7.0 + index)
	Neon.glow_dot(self, center + Vector2(0, 64) * size, 4.0 * charge * size + 1.5, _c(VISOR))
	Neon.glow_dot(self, center, 4.0 * size, _c(Neon.fill(VISOR, shade)))


func _draw_wreck(center: Vector2, size: float, index: int) -> void:
	var hole := PackedVector2Array()
	for i in 10:
		var angle := TAU * i / 10.0
		var radius := TURRET_RADIUS * size * (0.6 + 0.45 * Kit.hash01(i + index * 10, 4.0))
		hole.append(center + Vector2(cos(angle), sin(angle)) * radius)
	Neon.shape(self, hole, _c(Color(0.03, 0.02, 0.02)), _c(Kit.CRACK_HOT), 2.5)

	# Smoke puffs drifting up the screen (backwards, behind the boss as it flies).
	for i in 3:
		var rise := fposmod(_time * 30.0 + i * 20.0, 60.0)
		var puff_center := center + Vector2(sin(_time * 2.0 + i) * 8.0, -rise)
		var alpha := (1.0 - rise / 60.0) * 0.6
		draw_circle(puff_center, 14.0 + rise * 0.35, Color(0.4, 0.4, 0.43, alpha))

	if sin(_time * 8.0 + index * 1.9) > 0.2:
		Kit.sparks(self, center + Vector2(6, 4), _time * 1.3 + index)
