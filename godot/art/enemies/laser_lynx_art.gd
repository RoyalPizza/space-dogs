@tool
class_name LaserLynxArt
extends Node2D
## Laser Lynx: a narrow crimson gunship with tufted lynx ears, a spiky cheek ruff and a big beam
## cannon in its nose. Faces down. [member charge] lights the cannon up before it fires.

const BODY := Color(1.0, 0.25, 0.35)
const BODY_FILL := Color(0.3, 0.04, 0.08)
const BODY_FILL_LIGHT := Color(0.55, 0.1, 0.16)
const GOLD := Color(1.0, 0.78, 0.3)
const EYE := Color(1.0, 0.95, 0.4)
const PUPIL := Color(0.05, 0.02, 0.02)
const CHARGE := Color(1.0, 0.35, 0.5)
const FLAME := Color(1.0, 0.4, 0.35)
const MUZZLE := Vector2(0, 52)

## 0 normal, 1 fully white. The hit flash.
@export_range(0.0, 1.0) var flash := 0.0
## 0 idle, 1 about to fire. The muzzle glows and energy streams into it.
@export_range(0.0, 1.0) var charge := 0.0

var _time := 0.0


func _process(delta: float) -> void:
	_time += delta
	queue_redraw()


func _draw() -> void:
	_draw_flame()
	_draw_ears()
	_draw_ruff()
	_draw_hull()
	_draw_cannon()
	_draw_eyes()
	_draw_charge()


func _c(color: Color) -> Color:
	return color.lerp(Neon.WHITE, flash)


func _draw_flame() -> void:
	for side: float in [-1.0, 1.0]:
		var flicker := 0.8 + 0.2 * sin(_time * 39.0 + side)
		var base := Vector2(28.0 * side, -12)
		var flame := PackedVector2Array([
			base + Vector2(-3, 0),
			base + Vector2(3, 0),
			base + Vector2(0, -14.0 * flicker),
		])
		draw_colored_polygon(flame, Neon.edge(_c(FLAME), 1.4))


func _draw_ears() -> void:
	var ear := PackedVector2Array([Vector2(4, -30), Vector2(18, -60), Vector2(17, -26)])
	var inner := PackedVector2Array([Vector2(8, -30), Vector2(17, -51), Vector2(15, -29)])
	for side: float in [-1.0, 1.0]:
		var points := ear if side > 0.0 else Neon.flip_x(ear)
		var inner_points := inner if side > 0.0 else Neon.flip_x(inner)
		Neon.shape(self, points, _c(BODY_FILL), _c(BODY), 2.0)
		Neon.solid(self, inner_points, _c(Neon.fill(GOLD, 0.45)))
		var tuft := PackedVector2Array([Vector2(18.0 * side, -60), Vector2(20.0 * side, -72)])
		Neon.line(self, tuft, _c(GOLD), 2.0)
		Neon.glow_dot(self, Vector2(20.0 * side, -72), 1.8, _c(GOLD))


func _draw_ruff() -> void:
	var ruff := PackedVector2Array([
		Vector2(12, -18),
		Vector2(36, -10),
		Vector2(20, -6),
		Vector2(40, 4),
		Vector2(20, 6),
		Vector2(32, 18),
		Vector2(12, 14),
	])
	Neon.shape(self, ruff, _c(BODY_FILL), _c(GOLD), 2.0)
	Neon.shape(self, Neon.flip_x(ruff), _c(BODY_FILL), _c(GOLD), 2.0)


func _draw_hull() -> void:
	var hull := Neon.mirror(PackedVector2Array([
		Vector2(0, -40),
		Vector2(10, -34),
		Vector2(16, -14),
		Vector2(15, 10),
		Vector2(9, 26),
		Vector2(0, 30),
	]))
	Neon.gradient(self, hull, _c(BODY_FILL_LIGHT), _c(BODY_FILL))
	Neon.line(self, hull, _c(BODY), 2.5, true)
	var spine := PackedVector2Array([Vector2(0, -34), Vector2(0, -22)])
	Neon.line(self, spine, _c(GOLD), 2.0)


func _draw_cannon() -> void:
	var barrel := PackedVector2Array([
		Vector2(-6, 20),
		Vector2(6, 20),
		Vector2(5, 48),
		Vector2(8, 50),
		Vector2(-8, 50),
		Vector2(-5, 48),
	])
	Neon.shape(self, barrel, _c(BODY_FILL), _c(GOLD), 2.0)
	for i in 3:
		var y := 28.0 + i * 6.0
		draw_line(Vector2(-5, y), Vector2(5, y), _c(Neon.fill(GOLD, 0.8)), 1.5, true)


func _draw_eyes() -> void:
	for side: float in [-1.0, 1.0]:
		var center := Vector2(7.0 * side, -8)
		var eye := PackedVector2Array([
			center + Vector2(-5.0 * side, -2),
			center + Vector2(4.0 * side, -3),
			center + Vector2(5.0 * side, 1),
			center + Vector2(-3.0 * side, 2.5),
		])
		Neon.solid(self, eye, Neon.edge(_c(EYE), 1.3))
		draw_line(center + Vector2(0, -2.5), center + Vector2(0, 2.0), _c(PUPIL), 1.3, true)


func _draw_charge() -> void:
	var pulse := 0.85 + 0.15 * sin(_time * 30.0)
	var idle := 1.2 + 0.4 * sin(_time * 5.0)
	var radius := lerpf(idle, 11.0, charge) * pulse
	Neon.glow_dot(self, MUZZLE, radius, _c(CHARGE).lerp(Neon.WHITE, charge * 0.5))
	if charge <= 0.05:
		return

	for i in 6:
		var angle := _time * 3.0 + TAU * i / 6.0
		var reach := 34.0 * (1.0 - fmod(_time * 2.5 + i * 0.17, 1.0))
		var from := MUZZLE + Vector2(cos(angle), sin(angle)) * (reach + 6.0)
		var to := MUZZLE + Vector2(cos(angle), sin(angle)) * reach
		var spark := Color(CHARGE.r, CHARGE.g, CHARGE.b, charge)
		draw_line(from, to, Neon.edge(_c(spark), 2.0), 2.0, true)
