@tool
class_name LifeIconArt
extends Node2D
## A life on the HUD: a little front-facing German Shepherd head like Commander Ace. About 32 px.

const TAN := Color(0.9, 0.62, 0.32)
const SADDLE := Color(0.2, 0.13, 0.1)
const MUZZLE := Color(1.0, 0.86, 0.66)
const EAR_INNER := Color(0.6, 0.35, 0.25)
const NOSE := Color(0.04, 0.03, 0.03)
const EYE := Color(0.18, 0.1, 0.05)
const GLINT := Color(1.0, 1.0, 1.0)
const OUTLINE := Color(1.0, 0.72, 0.38)
const SPENT_DIM := 0.25

## Dims the icon for a lost life.
@export var is_spent := false


func _draw() -> void:
	var dim := SPENT_DIM if is_spent else 1.0

	for side: float in [-1.0, 1.0]:
		var ear := PackedVector2Array([
			Vector2(4.0 * side, -8),
			Vector2(9.5 * side, -18),
			Vector2(12.5 * side, -16),
			Vector2(13.0 * side, -4),
		])
		var inner := PackedVector2Array([
			Vector2(6.5 * side, -8),
			Vector2(9.8 * side, -14.5),
			Vector2(11.0 * side, -6),
		])
		Neon.solid(self, ear, _dim(SADDLE, dim))
		Neon.solid(self, inner, _dim(EAR_INNER, dim))
		var rim := ear.duplicate()
		rim.append(ear[0])
		draw_polyline(rim, _dim(OUTLINE, dim * 0.8), 1.2, true)

	var head := Neon.mirror(PackedVector2Array([
		Vector2(0, -11),
		Vector2(8, -9),
		Vector2(13, -2),
		Vector2(11, 5),
		Vector2(6, 10),
		Vector2(3, 15),
		Vector2(0, 15.5),
	]))
	Neon.solid(self, head, _dim(TAN, dim))
	var saddle := Neon.mirror(PackedVector2Array([
		Vector2(0, -11),
		Vector2(8, -9),
		Vector2(11, -4),
		Vector2(6, -5),
		Vector2(3, -1),
		Vector2(0, 2),
	]))
	Neon.solid(self, saddle, _dim(SADDLE, dim))
	var muzzle := Neon.mirror(PackedVector2Array([
		Vector2(0, 2),
		Vector2(4, 4),
		Vector2(6, 9),
		Vector2(3, 14.5),
		Vector2(0, 15),
	]))
	Neon.solid(self, muzzle, _dim(MUZZLE, dim))
	Neon.line(self, head, _dim(OUTLINE, dim), 1.4, true)

	var nose := Neon.ellipse(Vector2(0, 6.5), Vector2(3.2, 2.3), 12)
	Neon.solid(self, nose, _dim(NOSE, dim))
	draw_line(Vector2(0, 8.5), Vector2(0, 11.5), _dim(NOSE, dim), 1.0, true)
	for side: float in [-1.0, 1.0]:
		var eye := Vector2(5.0 * side, -1.5)
		draw_circle(eye, 2.0, _dim(EYE, dim))
		draw_circle(eye + Vector2(-0.6, -0.7), 0.7, _dim(GLINT, dim))

	# Ace's red scarf.
	var scarf := PackedVector2Array([Vector2(-8, 13), Vector2(8, 13), Vector2(5, 17), Vector2(-5, 17)])
	Neon.solid(self, scarf, Neon.edge(_dim(Neon.RED, dim), 1.1))


func _dim(color: Color, amount: float) -> Color:
	return Color(color.r * amount, color.g * amount, color.b * amount, color.a)
