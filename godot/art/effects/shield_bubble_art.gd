@tool
class_name ShieldBubbleArt
extends Node2D
## The player's shield: a glowing bubble with a honeycomb shimmer sweeping across it.
## [member strength] 1 is a fresh shield; near 0 it dims and flickers as it's about to pop.

const SOFT_DISC := preload("res://art/backgrounds/soft_disc.gd")

const HEX_SIZE := 11.0
const SHIMMER_SPEED := 3.0
const SHIMMER_SHARPNESS := 6.0
const FLICKER_BELOW := 0.3
const FLICKER_SPEED := 30.0
const HIGHLIGHT := Color(1.0, 1.0, 1.0, 0.7)

@export var radius := 72.0:
	set(value):
		radius = value
		_build()
@export_range(0.0, 1.0) var strength := 1.0
@export var color := Neon.CYAN

var _time := 0.0
var _disc: ArrayMesh = null
var _hex := PackedVector2Array()
var _hex_centers := PackedVector2Array()
var _hex_phases := PackedFloat32Array()


func _init() -> void:
	_disc = SOFT_DISC.build()
	_build()


func _process(delta: float) -> void:
	_time += delta
	queue_redraw()


func _draw() -> void:
	if strength <= 0.0:
		return

	var power := strength
	if strength < FLICKER_BELOW:
		power *= 0.55 + 0.45 * signf(sin(_time * FLICKER_SPEED))

	var glow := Color(color.r, color.g, color.b, 0.18 * power)
	draw_mesh(_disc, null, Transform2D(0.0, Vector2(radius, radius) * 1.1, 0.0, Vector2.ZERO), glow)

	for i in _hex_centers.size():
		var wave := sin(_time * SHIMMER_SPEED - _hex_phases[i])
		var lit := pow(maxf(wave, 0.0), SHIMMER_SHARPNESS)
		var alpha := power * (0.08 + 0.6 * lit)
		var hex_color := Neon.edge(color, 1.0 + 0.6 * lit)
		hex_color.a = alpha
		draw_set_transform(_hex_centers[i])
		draw_polyline(_hex, hex_color, 1.2, true)
	draw_set_transform(Vector2.ZERO)

	var rim := Neon.edge(color, 1.6)
	rim.a = power
	draw_arc(Vector2.ZERO, radius, 0.0, TAU, 64, Color(color.r, color.g, color.b, 0.2 * power), 10.0, true)
	draw_arc(Vector2.ZERO, radius, 0.0, TAU, 64, rim, 2.5, true)
	var shine := Color(HIGHLIGHT.r, HIGHLIGHT.g, HIGHLIGHT.b, HIGHLIGHT.a * power)
	draw_arc(Vector2.ZERO, radius * 0.82, PI * 1.12, PI * 1.38, 12, shine, 3.0, true)


func _build() -> void:
	_hex = PackedVector2Array()
	for i in 7:
		_hex.append(Vector2.from_angle(TAU * i / 6.0 + PI / 6.0) * HEX_SIZE * 0.9)

	_hex_centers.clear()
	_hex_phases.clear()
	var rows := int(radius / (HEX_SIZE * 1.5)) + 1
	var columns := int(radius / (HEX_SIZE * sqrt(3.0))) + 2
	for row in range(-rows, rows + 1):
		for column in range(-columns, columns + 1):
			var center := Vector2(HEX_SIZE * sqrt(3.0) * (column + 0.5 * (row & 1)), HEX_SIZE * 1.5 * row)
			if center.length() + HEX_SIZE > radius * 0.96:
				continue
			_hex_centers.append(center)
			# The shimmer sweeps diagonally across the bubble.
			_hex_phases.append((center.x + center.y) * 0.05)
	queue_redraw()
