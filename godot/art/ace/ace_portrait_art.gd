@tool
class_name AcePortraitArt
extends Node2D
## Commander Ace Barkley, head and shoulders, for comms panels and the HUD. Fits a 300x300 box
## centered on the origin. No frame; the UI draws that.

const SUIT := Color(0.12, 0.17, 0.34)
const SUIT_LIGHT := Color(0.24, 0.32, 0.55)
const ARMOUR := Color(0.72, 0.78, 0.88)
const ARMOUR_DARK := Color(0.32, 0.36, 0.46)
const SEAM := Neon.CYAN
const SCARF := Color(0.9, 0.12, 0.16)
const SCARF_DARK := Color(0.5, 0.04, 0.08)
const OUTLINE := Color(0.05, 0.04, 0.08)
const BACKDROP := Color(0.08, 0.16, 0.3)
const HEAD_SIZE := 0.82
const HEAD_CENTER := Vector2(0, -36)
## Moves the shoulders down under the bigger head.
const BODY_OFFSET := Vector2(0, 28)
const DIM := Color(0.42, 0.42, 0.5)
const BLINK_PERIOD := 3.7
const BLINK_SECONDS := 0.14
const TALK_SPEED := 15.0
const TWITCH_PERIOD := 5.3

@export var mood := Enums.Mood.NEUTRAL
## The other speaker is talking: drawn darker.
@export var is_dimmed := false

var _time := 0.0


func _process(delta: float) -> void:
	_time += delta
	modulate = DIM if is_dimmed else Color.WHITE
	queue_redraw()


func _draw() -> void:
	var bob := 0.0
	if mood == Enums.Mood.TALKING or mood == Enums.Mood.SHOUT:
		bob = absf(sin(_time * TALK_SPEED * 0.5)) * -3.0

	var backdrop := Neon.ellipse(Vector2(0, -10), Vector2(140, 140), 48)
	Neon.solid(self, backdrop, BACKDROP)

	draw_set_transform(BODY_OFFSET)
	_draw_shoulders()
	_draw_neck()
	_draw_scarf()
	draw_set_transform(Vector2.ZERO)
	AceHead.draw(
			self,
			HEAD_CENTER + Vector2(0, bob),
			HEAD_SIZE,
			mood,
			_time,
			_blink(),
			_twitch(),
			absf(sin(_time * TALK_SPEED)),
	)


func _draw_shoulders() -> void:
	var suit := Neon.mirror(PackedVector2Array([
		Vector2(0, 40),
		Vector2(46, 44),
		Vector2(110, 70),
		Vector2(140, 110),
		Vector2(146, 150),
		Vector2(0, 150),
	]))
	Neon.gradient(self, suit, SUIT_LIGHT, SUIT)
	draw_polyline(_closed(suit), OUTLINE, 3.0, true)

	for side: float in [-1.0, 1.0]:
		var pad := PackedVector2Array([
			Vector2(70 * side, 58),
			Vector2(118 * side, 74),
			Vector2(144 * side, 112),
			Vector2(138 * side, 130),
			Vector2(96 * side, 106),
			Vector2(66 * side, 86),
		])
		Neon.gradient(self, pad, ARMOUR, ARMOUR_DARK)
		draw_polyline(_closed(pad), OUTLINE, 3.0, true)
		var seam := PackedVector2Array([Vector2(76 * side, 76), Vector2(116 * side, 90), Vector2(136 * side, 118)])
		Neon.line(self, seam, SEAM, 2.0)

	# High collar.
	var collar := Neon.mirror(PackedVector2Array([
		Vector2(0, 52),
		Vector2(40, 40),
		Vector2(62, 24),
		Vector2(66, 50),
		Vector2(40, 68),
		Vector2(0, 74),
	]))
	Neon.gradient(self, collar, ARMOUR, ARMOUR_DARK)
	draw_polyline(_closed(collar), OUTLINE, 3.0, true)
	Neon.line(self, PackedVector2Array([Vector2(-60, 34), Vector2(-38, 50), Vector2(0, 58), Vector2(38, 50), Vector2(60, 34)]), SEAM, 2.0)

	# Bone emblem on the chest.
	_draw_bone(Vector2(-62, 126), 1.2)


func _draw_neck() -> void:
	var neck := PackedVector2Array([
		Vector2(-58, -40),
		Vector2(58, -40),
		Vector2(62, 46),
		Vector2(-62, 46),
	])
	Neon.gradient(self, neck, AceHead.TAN_DARK, AceHead.TAN)

	# Cream chest ruff, fluffing out of the collar.
	var ruff := PackedVector2Array([
		Vector2(-44, 0),
		Vector2(-30, 20),
		Vector2(-18, 8),
		Vector2(-6, 30),
		Vector2(6, 12),
		Vector2(18, 32),
		Vector2(30, 14),
		Vector2(44, 30),
		Vector2(40, 52),
		Vector2(-40, 52),
	])
	Neon.gradient(self, ruff, AceHead.TAN_LIGHT, AceHead.TAN)


func _draw_scarf() -> void:
	var wave := sin(_time * 4.0) * 5.0
	var wrap := PackedVector2Array([
		Vector2(-58, 30),
		Vector2(-20, 44),
		Vector2(20, 44),
		Vector2(58, 30),
		Vector2(60, 46),
		Vector2(20, 60),
		Vector2(-20, 60),
		Vector2(-60, 46),
	])
	Neon.gradient(self, wrap, SCARF, SCARF_DARK)
	draw_polyline(_closed(wrap), OUTLINE, 2.5, true)

	for i in 2:
		var spread := float(i) * 14.0
		var tail := Neon.smooth(PackedVector2Array([
			Vector2(40, 52),
			Vector2(58 + spread, 78 + wave),
			Vector2(74 + spread * 1.5, 116 + wave * 1.5),
			Vector2(92 + spread * 2.0, 140 + wave),
			Vector2(76 + spread * 1.5, 138 + wave),
			Vector2(54 + spread, 96 + wave * 0.5),
			Vector2(30, 60),
		]), 3, true)
		Neon.gradient(self, tail, SCARF if i == 0 else SCARF_DARK, SCARF_DARK)
		draw_polyline(_closed(tail), OUTLINE, 2.5, true)

	var knot := Neon.ellipse(Vector2(38, 54), Vector2(15, 12), 16)
	Neon.gradient(self, knot, SCARF, SCARF_DARK)
	draw_polyline(_closed(knot), OUTLINE, 2.5, true)


func _draw_bone(center: Vector2, size: float) -> void:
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
	var phase := fmod(_time, TWITCH_PERIOD)
	if phase > 0.3:
		return 0.0
	return sin(phase / 0.3 * TAU * 2.0)


func _closed(points: PackedVector2Array) -> PackedVector2Array:
	var closed := points.duplicate()
	closed.append(points[0])
	return closed
