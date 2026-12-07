@tool
class_name PupWingmanArt
extends Node2D
## The Pup Wingman: a small drone pup that flies beside the player. Round cyan pod with floppy tan
## ears, a puppy face behind its dome and a little engine. Points up.

const HULL := Neon.CYAN
const HULL_FILL := Color(0.05, 0.18, 0.24)
const HULL_FILL_LIGHT := Color(0.12, 0.38, 0.48)
const EAR := Color(0.85, 0.55, 0.28)
const FACE := Color(0.95, 0.75, 0.48)
const NOSE := Color(0.08, 0.05, 0.04)
const FLAME := Color(1.0, 0.7, 0.3)
const EAR_FLAP_SPEED := 6.0

var _time := 0.0


func _process(delta: float) -> void:
	_time += delta
	queue_redraw()


func _draw() -> void:
	var flicker := 0.8 + 0.2 * sin(_time * 40.0)
	var flame := PackedVector2Array([Vector2(-4, 14), Vector2(4, 14), Vector2(0, 14 + 14.0 * flicker)])
	draw_colored_polygon(flame, Neon.edge(FLAME, 1.6))

	var flap := sin(_time * EAR_FLAP_SPEED) * 2.0
	var ear := Neon.smooth(PackedVector2Array([
		Vector2(10, -8),
		Vector2(19, -6),
		Vector2(22, 4 + flap),
		Vector2(17, 10 + flap),
		Vector2(12, 2),
	]), 3, true)
	Neon.shape(self, ear, Neon.fill(EAR, 0.8), EAR, 1.8)
	Neon.shape(self, Neon.flip_x(ear), Neon.fill(EAR, 0.8), EAR, 1.8)

	var pod := Neon.ellipse(Vector2(0, 0), Vector2(13, 15), 28)
	Neon.gradient(self, pod, HULL_FILL_LIGHT, HULL_FILL)
	Neon.line(self, pod, HULL, 2.2, true)

	var face := Neon.ellipse(Vector2(0, -2), Vector2(8, 8), 20)
	Neon.solid(self, face, FACE)
	for side: float in [-1.0, 1.0]:
		draw_circle(Vector2(3.2 * side, -4), 1.4, NOSE)
	draw_circle(Vector2(0, 0), 1.6, NOSE)
	var tongue := Neon.ellipse(Vector2(0, 3.5), Vector2(1.6, 2.0), 10)
	draw_colored_polygon(tongue, Color(1.0, 0.45, 0.55))

	var glass := Neon.arc(Vector2(0, -2), Vector2(10, 10), PI, TAU, 14)
	draw_polyline(glass, Neon.edge(HULL, 1.2), 1.4, true)
	var glint := Neon.arc(Vector2(0, -2), Vector2(7.5, 7.5), PI * 1.15, PI * 1.4, 5)
	draw_polyline(glint, Color(2.0, 2.0, 2.0, 0.85), 1.5, true)

	Neon.glow_dot(self, Vector2(0, -15), 1.8, HULL)
