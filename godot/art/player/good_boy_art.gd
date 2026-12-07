@tool
class_name GoodBoyArt
extends Node2D
## The player ship, the Good Boy: a sleek fighter with floppy-ear wing fins. Points up.

const HULL := Color(0.78, 0.86, 0.95)
const HULL_DARK := Color(0.16, 0.2, 0.3)
const TRIM := Neon.CYAN
const EAR := Color(0.85, 0.55, 0.28)
const ACCENT := Neon.RED
const FLAME_HOT := Color(1.0, 0.95, 0.6)
const FLAME_COOL := Color(1.0, 0.45, 0.1)
const MAX_BANK_SQUASH := 0.22
const FLAME_LENGTH := 34.0

## -1 banking left, 1 banking right.
@export_range(-1.0, 1.0) var tilt := 0.0
## 0 idle, 1 full thrust. Lengthens the engine flame.
@export_range(0.0, 1.0) var thrust := 0.6
@export var is_flame_visible := true

var _time := 0.0


func _process(delta: float) -> void:
	_time += delta
	queue_redraw()


func _draw() -> void:
	var squash := 1.0 - absf(tilt) * MAX_BANK_SQUASH
	draw_set_transform(Vector2(tilt * 4.0, 0.0), 0.0, Vector2(squash, 1.0))

	if is_flame_visible:
		_draw_flame(Vector2(-11, 42))
		_draw_flame(Vector2(11, 42))

	_draw_ears()
	_draw_wings()
	_draw_hull()
	_draw_cannons()
	_draw_cockpit()
	_draw_bone(Vector2(0, 16), 0.9)
	draw_set_transform(Vector2.ZERO)


func _draw_flame(base: Vector2) -> void:
	var flicker := 0.85 + 0.15 * sin(_time * 40.0 + base.x) + 0.08 * sin(_time * 23.0)
	var length := FLAME_LENGTH * (0.5 + thrust) * flicker
	var outer := PackedVector2Array([
		base + Vector2(-7, 0),
		base + Vector2(7, 0),
		base + Vector2(2, length * 0.7),
		base + Vector2(0, length),
		base + Vector2(-2, length * 0.7),
	])
	var inner := PackedVector2Array([
		base + Vector2(-3.5, 0),
		base + Vector2(3.5, 0),
		base + Vector2(0, length * 0.6),
	])
	draw_colored_polygon(outer, Neon.edge(FLAME_COOL, 1.4))
	draw_colored_polygon(inner, Neon.edge(FLAME_HOT, 2.2))


func _draw_ears() -> void:
	var flap := sin(_time * 3.0) * 1.5
	var ear := PackedVector2Array([
		Vector2(40, 12),
		Vector2(52, 14),
		Vector2(60, 26),
		Vector2(62, 40 + flap),
		Vector2(57, 50 + flap),
		Vector2(50, 48 + flap),
		Vector2(46, 36),
		Vector2(42, 24),
	])
	ear = Neon.smooth(ear, 4, true)
	Neon.shape(self, ear, Neon.fill(EAR, 0.8), EAR, 2.5)
	Neon.shape(self, Neon.flip_x(ear), Neon.fill(EAR, 0.8), EAR, 2.5)

	var inner := PackedVector2Array([Vector2(50, 22), Vector2(56, 34), Vector2(54, 44)])
	Neon.line(self, inner, Neon.fill(EAR, 0.45), 2.5)
	Neon.line(self, Neon.flip_x(inner), Neon.fill(EAR, 0.45), 2.5)


func _draw_wings() -> void:
	var wing := PackedVector2Array([
		Vector2(14, -4),
		Vector2(46, 12),
		Vector2(56, 22),
		Vector2(50, 30),
		Vector2(24, 30),
		Vector2(14, 34),
	])
	Neon.shape(self, wing, HULL_DARK, TRIM, 2.5)
	Neon.shape(self, Neon.flip_x(wing), HULL_DARK, TRIM, 2.5)

	var stripe := PackedVector2Array([Vector2(22, 8), Vector2(46, 20), Vector2(44, 25), Vector2(22, 16)])
	Neon.solid(self, stripe, Neon.edge(ACCENT, 1.2))
	Neon.solid(self, Neon.flip_x(stripe), Neon.edge(ACCENT, 1.2))


func _draw_hull() -> void:
	var half := PackedVector2Array([
		Vector2(0, -58),
		Vector2(5, -48),
		Vector2(10, -30),
		Vector2(14, -8),
		Vector2(17, 12),
		Vector2(18, 34),
		Vector2(14, 44),
		Vector2(0, 40),
	])
	var hull := Neon.mirror(half)
	Neon.gradient(self, hull, HULL, Color(0.35, 0.42, 0.55))
	Neon.line(self, hull, TRIM, 3.0, true)

	var spine := PackedVector2Array([Vector2(0, -2), Vector2(0, 36)])
	draw_polyline(spine, Color(0.3, 0.36, 0.48), 2.0, true)

	for side: float in [-1.0, 1.0]:
		var engine := PackedVector2Array([
			Vector2(5 * side, 34),
			Vector2(17 * side, 34),
			Vector2(16 * side, 44),
			Vector2(6 * side, 44),
		])
		Neon.shape(self, engine, HULL_DARK, TRIM, 2.0)


func _draw_cannons() -> void:
	for side: float in [-1.0, 1.0]:
		var x: float = 30.0 * side
		var barrel := PackedVector2Array([
			Vector2(x - 3, -8),
			Vector2(x + 3, -8),
			Vector2(x + 4, 22),
			Vector2(x - 4, 22),
		])
		Neon.shape(self, barrel, HULL_DARK, TRIM, 2.0)
		var pulse := 0.6 + 0.4 * sin(_time * 6.0)
		Neon.glow_dot(self, Vector2(x, -9), 2.5 * pulse + 1.0, TRIM)


func _draw_cockpit() -> void:
	var glass := Neon.ellipse(Vector2(0, -20), Vector2(7.5, 15), 24)
	Neon.gradient(self, glass, Color(0.55, 0.95, 1.0), Color(0.05, 0.2, 0.4))
	Neon.line(self, glass, TRIM, 2.0, true)

	var glint := Neon.arc(Vector2(0, -20), Vector2(4.5, 11), PI * 1.15, PI * 1.45, 6)
	draw_polyline(glint, Color(2.0, 2.0, 2.0, 0.9), 2.0, true)

	# Little pointed ears on the pilot's helmet show through the glass.
	var ear := PackedVector2Array([Vector2(1, -22), Vector2(4, -29), Vector2(5, -20)])
	draw_colored_polygon(ear, Color(0.05, 0.1, 0.2, 0.8))
	draw_colored_polygon(Neon.flip_x(ear), Color(0.05, 0.1, 0.2, 0.8))


func _draw_bone(center: Vector2, size: float) -> void:
	var bone_color := Color(1.0, 0.97, 0.88)
	var shaft := PackedVector2Array([
		center + Vector2(-6, -2) * size,
		center + Vector2(6, -2) * size,
		center + Vector2(6, 2) * size,
		center + Vector2(-6, 2) * size,
	])
	draw_colored_polygon(shaft, bone_color)
	for x: float in [-7.0, 7.0]:
		for y: float in [-2.5, 2.5]:
			draw_circle(center + Vector2(x, y) * size, 3.0 * size, bone_color)
