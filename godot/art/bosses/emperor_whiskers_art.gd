@tool
class_name EmperorWhiskersArt
extends Node2D
## Stage 5 final boss: Emperor Whiskers' flagship. A huge black-and-gold cat-faced battleship with
## enormous white whisker antennae, cape-like rear fins, a throne bridge and a monocle sensor.
## Each phase strips it further: phase 2 cracks the armour, phase 3 exposes the glowing core.
## Faces down at the player.

const Kit := preload("res://art/bosses/boss_art_kit.gd")

const HULL := Color(0.1, 0.09, 0.13)
const HULL_LIGHT := Color(0.24, 0.21, 0.3)
const GOLD := Color(1.0, 0.78, 0.25)
const GOLD_DARK := Color(0.4, 0.27, 0.05)
const CAPE := Color(0.85, 0.1, 0.25)
const CAPE_DARK := Color(0.25, 0.02, 0.08)
const CAPE_LINING := Color(0.55, 0.25, 1.0)
const WHISKER := Color(0.95, 0.97, 1.0)
const EYE_CALM := Color(0.8, 1.0, 0.2)
const EYE_RAGE := Color(1.0, 0.15, 0.1)
const CORE := Color(1.0, 0.25, 0.85)
const CORE_HOT := Color(1.0, 0.85, 1.0)
const LENS := Color(0.4, 0.9, 1.0)
const NOSE := Color(1.0, 0.45, 0.6)
const THRUST := Color(0.75, 0.4, 1.0)
const CORE_CENTER := Vector2(0, 168)
const ARMOUR_RADIUS := 82.0
const CAP_RADIUS := 30.0
const MAX_CRACKS := 18
const PHASE_CRACKS := 8

## Fight phase, 1 to 3. Each phase strips more armour and makes the ship angrier.
@export_range(1, 3) var phase := 1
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
	_draw_cape()
	_draw_ears()
	_draw_hull()
	_draw_throne()
	_draw_core()
	_draw_armour()
	_draw_gun_ports()
	_draw_face()
	_draw_whiskers()
	_draw_main_cannon()
	if phase >= 2:
		var phase_cracks := PHASE_CRACKS * (phase - 1)
		Kit.cracks(self, Vector2(0, 60), Vector2(230, 150), 1.0, phase_cracks, 9.0, _time)
	Kit.cracks(self, Vector2(0, 20), Vector2(240, 160), damage, MAX_CRACKS, 5.0, _time)
	if phase == 3:
		_draw_rage_sparks()


func _c(color: Color) -> Color:
	return Kit.tint(color, flash)


func _trim() -> Color:
	if phase < 3:
		return _c(GOLD)
	var pulse := 0.8 + 0.2 * sin(_time * 9.0)
	return _c(GOLD.lerp(EYE_RAGE, 0.45) * Color(pulse, pulse, pulse, 1.0))


func _eye_color() -> Color:
	match phase:
		1:
			return EYE_CALM
		2:
			return EYE_CALM.lerp(EYE_RAGE, 0.5)
		_:
			return EYE_RAGE


func _draw_thrusters() -> void:
	var boost := 1.0 + (phase - 1) * 0.35
	for x: float in [-150.0, -60.0, 60.0, 150.0]:
		var flicker := 0.85 + 0.15 * sin(_time * 35.0 + x)
		var length := 90.0 * flicker * boost
		var base := Vector2(x, -185 - absf(x) * 0.05)
		var flame := PackedVector2Array([
			base + Vector2(-20, 0),
			base + Vector2(20, 0),
			base + Vector2(0, -length),
		])
		draw_colored_polygon(flame, Neon.edge(THRUST, 1.3))
		var core := PackedVector2Array([
			base + Vector2(-9, 0),
			base + Vector2(9, 0),
			base + Vector2(0, -length * 0.55),
		])
		draw_colored_polygon(core, Neon.edge(Color(1.0, 0.9, 1.0), 2.0))


func _draw_cape() -> void:
	for side: float in [-1.0, 1.0]:
		var top_edge := PackedVector2Array()
		var wave_edge := PackedVector2Array()
		for i in 9:
			var t := float(i) / 8.0
			var flutter := sin(_time * 2.5 + t * 6.0) * 14.0 * t
			var top_x := lerpf(120.0, 440.0, t) * side
			top_edge.append(Vector2(top_x, lerpf(-150.0, -290.0, t) + flutter))
			var droop := sin(t * PI) * 70.0 + sin(t * PI * 4.0) * 18.0
			wave_edge.append(
					Vector2(lerpf(200.0, 460.0, t) * side, lerpf(60.0, -80.0, t) + droop + flutter)
			)
		wave_edge.reverse()
		var cape := top_edge.duplicate()
		cape.append_array(wave_edge)
		Neon.gradient(self, cape, _c(Neon.fill(CAPE, 0.45)), _c(Neon.fill(CAPE, 1.0)))
		Neon.line(self, cape, _c(CAPE), 3.0, true)

		# Purple lining folds.
		for fold in 3:
			var t := 0.3 + fold * 0.22
			var from := top_edge[int(t * 8.0)]
			var to := wave_edge[wave_edge.size() - 1 - int(t * 8.0)]
			draw_polyline(PackedVector2Array([from, to]), _c(Neon.edge(CAPE_LINING, 0.9)), 2.0, true)

		# Gold clasp.
		Neon.circle(self, Vector2(195 * side, -120), 20.0, _c(GOLD_DARK), _trim(), 3.0)
		Neon.glow_dot(self, Vector2(195 * side, -120), 6.0, _c(CAPE_LINING))


func _draw_ears() -> void:
	for side: float in [-1.0, 1.0]:
		var ear := PackedVector2Array([
			Vector2(95 * side, -175),
			Vector2(185 * side, -340),
			Vector2(255 * side, -140),
		])
		Neon.shape(self, ear, _c(HULL), _trim(), 4.0)
		var inner := PackedVector2Array([
			Vector2(130 * side, -170),
			Vector2(185 * side, -285),
			Vector2(225 * side, -155),
		])
		Neon.shape(self, inner, _c(CAPE_DARK), _c(CAPE), 2.0)
		Neon.glow_dot(self, Vector2(185 * side, -342), 7.0, _c(GOLD))


func _hull_points() -> PackedVector2Array:
	return Neon.mirror(PackedVector2Array([
		Vector2(0, -200),
		Vector2(100, -205),
		Vector2(210, -170),
		Vector2(280, -100),
		Vector2(300, -10),
		Vector2(260, 70),
		Vector2(180, 135),
		Vector2(100, 205),
		Vector2(45, 265),
		Vector2(0, 280),
	]))


func _draw_hull() -> void:
	var hull := _hull_points()
	Neon.gradient(self, hull, _c(HULL_LIGHT), _c(HULL))
	Neon.line(self, hull, _trim(), 5.0, true)

	# Armour plating: an inner contour and seams.
	var inner := PackedVector2Array()
	for point in hull:
		inner.append(point * 0.86 + Vector2(0, 8))
	Neon.line(self, inner, _c(GOLD_DARK.lerp(GOLD, 0.35)), 2.0, true)
	var seams := PackedVector2Array([
		Vector2(-250, -110), Vector2(-160, -40),
		Vector2(250, -110), Vector2(160, -40),
		Vector2(-235, 70), Vector2(-150, 15),
		Vector2(235, 70), Vector2(150, 15),
		Vector2(-150, -185), Vector2(-120, -120),
		Vector2(150, -185), Vector2(120, -120),
	])
	draw_multiline(seams, _c(GOLD_DARK.lerp(GOLD, 0.35)), 2.0, true)
	for side: float in [-1.0, 1.0]:
		for i in 4:
			var stud := Vector2((200 - i * 30) * side, -150 + i * 10)
			draw_circle(stud, 3.0, _c(GOLD))

	# Gold trim bands.
	var band := Neon.mirror(PackedVector2Array([
		Vector2(0, 50),
		Vector2(150, 30),
		Vector2(255, -30),
	]))
	var left_band := PackedVector2Array([band[3], band[4], band[0]])
	var right_band := PackedVector2Array([band[0], band[1], band[2]])
	Neon.line(self, left_band, _c(GOLD_DARK.lerp(GOLD, 0.5)), 4.0)
	Neon.line(self, right_band, _c(GOLD_DARK.lerp(GOLD, 0.5)), 4.0)
	var spine := PackedVector2Array([Vector2(0, -200), Vector2(0, -110)])
	Neon.line(self, spine, _c(GOLD_DARK.lerp(GOLD, 0.5)), 3.0)


func _draw_throne() -> void:
	var back := Neon.mirror(PackedVector2Array([
		Vector2(0, -275),
		Vector2(22, -262),
		Vector2(48, -272),
		Vector2(60, -235),
		Vector2(62, -190),
		Vector2(0, -190),
	]))
	Neon.gradient(self, back, _c(CAPE), _c(CAPE_DARK))
	Neon.line(self, back, _trim(), 3.0, true)
	var crown := Neon.mirror(PackedVector2Array([
		Vector2(0, -310),
		Vector2(12, -290),
		Vector2(26, -305),
		Vector2(32, -278),
		Vector2(0, -278),
	]))
	Neon.shape(self, crown, _c(GOLD_DARK), _c(GOLD), 2.5)
	Neon.glow_dot(self, Vector2(0, -312), 5.0, _c(CAPE_LINING))


func _draw_core() -> void:
	var pulse := 0.85 + 0.15 * sin(_time * (4.0 + phase * 2.0))
	var radius := (46.0 + phase * 10.0) * pulse
	Neon.glow_dot(self, CORE_CENTER, radius * 0.55, _c(CORE))
	Neon.circle(self, CORE_CENTER, radius, _c(Neon.fill(CORE, 0.5)), _c(CORE), 3.0)
	Neon.glow_dot(self, CORE_CENTER, radius * 0.35, _c(CORE_HOT))
	for i in 6:
		var angle := _time * 1.5 + i * TAU / 6.0
		var spoke := PackedVector2Array([
			CORE_CENTER + Vector2(cos(angle), sin(angle)) * radius * 0.45,
			CORE_CENTER + Vector2(cos(angle), sin(angle)) * radius * 0.9,
		])
		Neon.line(self, spoke, _c(CORE_HOT), 2.0)


## Four armour plates over the core. Phase 2 loses two, phase 3 loses all.
func _draw_armour() -> void:
	var plates_left := 4 - (phase - 1) * 2
	for i in plates_left:
		var angle := -PI * 0.75 + i * PI * 0.5
		var plate := PackedVector2Array()
		for step in 7:
			var a := angle - PI * 0.22 + step * PI * 0.44 / 6.0
			plate.append(CORE_CENTER + Vector2(cos(a), sin(a)) * CAP_RADIUS)
		for step in 7:
			var a := angle + PI * 0.24 - step * PI * 0.48 / 6.0
			plate.append(CORE_CENTER + Vector2(cos(a), sin(a)) * ARMOUR_RADIUS)
		Neon.gradient(self, plate, _c(HULL_LIGHT), _c(HULL))
		Neon.line(self, plate, _trim(), 3.0, true)
		Kit.rivets(self, PackedVector2Array([
			CORE_CENTER + Vector2(cos(angle), sin(angle)) * 50.0,
			CORE_CENTER + Vector2(cos(angle), sin(angle)) * 68.0,
		]), _c(GOLD))

	# The imperial seal caps the core until phase 3.
	if phase < 3:
		Neon.circle(self, CORE_CENTER, CAP_RADIUS + 4.0, _c(GOLD_DARK), _trim(), 3.0)
		_draw_seal(CORE_CENTER)


## A cat-paw emblem in gold.
func _draw_seal(center: Vector2) -> void:
	Neon.circle(self, center + Vector2(0, 6), 12.0, _c(GOLD), _c(GOLD), 1.5)
	for i in 4:
		var toe := center + Vector2((i - 1.5) * 11.0, -12.0 + absf(i - 1.5) * 4.0)
		draw_circle(toe, 5.0, _c(Neon.edge(GOLD, 1.1)))


func _draw_gun_ports() -> void:
	var ports: Array[Vector2] = [
		Vector2(235, 40),
		Vector2(195, 95),
		Vector2(150, 140),
		Vector2(105, 190),
	]
	for i in ports.size():
		for side: float in [-1.0, 1.0]:
			var at := Vector2(ports[i].x * side, ports[i].y)
			Neon.circle(self, at, 11.0, _c(Color(0.03, 0.02, 0.04)), _trim(), 2.0)
			var charge := 0.5 + 0.5 * sin(_time * 6.0 + i + side)
			Neon.glow_dot(self, at, 3.0 + charge * 2.0 * phase * 0.6, _c(_eye_color()))


func _draw_face() -> void:
	var eye_color := _eye_color()
	var squint := 1.0 - (phase - 1) * 0.25
	for side: float in [-1.0, 1.0]:
		var center := Vector2(95 * side, -55)
		var eye := Neon.place(PackedVector2Array([
			Vector2(-55, 5 * side),
			Vector2(0, -26 * squint),
			Vector2(55, -5 * side),
			Vector2(0, 22 * squint),
		]), center)
		Neon.shape(self, eye, _c(Neon.edge(eye_color, 1.0)), _c(eye_color), 3.0)
		Neon.glow_dot(self, center, 10.0, _c(Color(eye_color.r, eye_color.g, eye_color.b, 0.5)))
		var slit := PackedVector2Array([
			center + Vector2(0, -18 * squint),
			center + Vector2(0, 15 * squint),
		])
		draw_polyline(slit, _c(Color(0.0, 0.0, 0.0)), 6.0, true)

		# Heavy imperial brow.
		var brow := PackedVector2Array([
			Vector2(150 * side, -95),
			Vector2(40 * side, -75 + (phase - 1) * 8.0),
			Vector2(35 * side, -90 + (phase - 1) * 8.0),
			Vector2(145 * side, -115),
		])
		Neon.shape(self, brow, _c(HULL), _trim(), 2.5)

	_draw_monocle(Vector2(95, -55))

	for side: float in [-1.0, 1.0]:
		Neon.circle(self, Vector2(48 * side, 62), 40.0, _c(HULL_LIGHT), _trim(), 3.0)
		for i in 3:
			draw_circle(Vector2((40 + i * 12) * side, 52 + i * 9), 3.0, _c(GOLD_DARK.lerp(GOLD, 0.6)))

	var nose := PackedVector2Array([Vector2(-20, 15), Vector2(20, 15), Vector2(0, 34)])
	Neon.shape(self, nose, _c(NOSE), _c(NOSE), 2.0)
	var mouth := PackedVector2Array([
		Vector2(-30, 96),
		Vector2(-14, 104),
		Vector2(0, 92),
		Vector2(14, 104),
		Vector2(30, 96),
	])
	draw_line(Vector2(0, 34), Vector2(0, 92), _c(GOLD_DARK.lerp(GOLD, 0.6)), 2.0, true)
	Neon.line(self, mouth, _trim(), 3.0)


func _draw_monocle(center: Vector2) -> void:
	var lens := Neon.ellipse(center, Vector2(62, 52), 32)
	Neon.solid(self, lens, _c(Color(LENS.r, LENS.g, LENS.b, 0.18)))
	Neon.line(self, lens, _c(GOLD), 6.0, true)

	var glint := Neon.arc(center, Vector2(46, 38), PI * 1.1, PI * 1.45, 6)
	draw_polyline(glint, _c(Color(2.0, 2.0, 2.0, 0.8)), 3.0, true)

	# Scanning reticle.
	var scan := _time * 2.0
	for i in 4:
		var angle := scan + i * PI * 0.5
		var tick := PackedVector2Array([
			center + Vector2(cos(angle), sin(angle)) * 40.0,
			center + Vector2(cos(angle), sin(angle)) * 50.0,
		])
		Neon.line(self, tick, _c(LENS), 2.0)

	if phase == 3:
		var crack := PackedVector2Array([
			center + Vector2(-30, -35),
			center + Vector2(-8, -6),
			center + Vector2(-18, 12),
			center + Vector2(6, 40),
		])
		Neon.line(self, crack, _c(WHISKER), 2.0)

	# Chain to the cape clasp.
	var chain := Neon.smooth(PackedVector2Array([
		center + Vector2(50, 30),
		center + Vector2(95, 70),
		center + Vector2(140, 40),
		Vector2(195, -100),
	]), 3)
	for i in range(0, chain.size(), 2):
		Neon.circle(self, chain[i], 5.5, _c(GOLD_DARK), _c(GOLD), 2.0)


func _draw_whiskers() -> void:
	for side: float in [-1.0, 1.0]:
		for i in 3:
			var start := Vector2(82 * side, 48 + i * 16)
			var twitch := sin(_time * (1.5 + i * 0.4) + side) * 10.0
			var reach := 1.0
			# In phase 3 the left whiskers are snapped short.
			if phase == 3 and side < 0.0 and i != 1:
				reach = 0.45
			var whisker := Neon.smooth(PackedVector2Array([
				start,
				start + Vector2(140 * side, -30 + i * 12 + twitch * 0.5) * reach,
				start + Vector2(300 * side, -70 + i * 40 + twitch) * reach,
				start + Vector2(400 * side, -60 + i * 70 + twitch * 1.5) * reach,
			]), 6)
			Neon.line(self, whisker, _c(WHISKER), 3.5)
			var tip := whisker[whisker.size() - 1]
			if reach < 1.0:
				Kit.sparks(self, tip, _time * 1.6 + i)
			else:
				Neon.glow_dot(self, tip, 5.0, _c(_eye_color()))


func _draw_main_cannon() -> void:
	var barrel := Neon.mirror(PackedVector2Array([
		Vector2(0, 225),
		Vector2(28, 225),
		Vector2(34, 290),
		Vector2(0, 290),
	]))
	Neon.shape(self, barrel, _c(HULL_LIGHT), _trim(), 3.0)
	var charge := 0.6 + 0.4 * sin(_time * (5.0 + phase * 2.0))
	Neon.glow_dot(self, Vector2(0, 292), 8.0 * charge + 4.0, _c(CORE))


func _draw_rage_sparks() -> void:
	for i in 7:
		var at := Vector2(
				(Kit.hash01(i, 8.0) - 0.5) * 460.0,
				(Kit.hash01(i + 20, 8.0) - 0.5) * 300.0,
		)
		if sin(_time * 9.0 + i * 1.7) > 0.4:
			Kit.sparks(self, at, _time * 2.0 + i)
