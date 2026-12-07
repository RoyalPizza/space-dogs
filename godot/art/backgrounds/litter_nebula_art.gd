@tool
class_name LitterNebulaArt
extends Node2D
## Stage 3 backdrop: soft green and teal nebula clouds drifting down, a few bright gas knots, and
## clumps of space litter tumbling past. Draw it above the starfield.

const SOFT_DISC := preload("res://art/backgrounds/soft_disc.gd")

const SIZE := Vector2(1920.0, 1080.0)
const HAZE_TOP := Color(0.0, 0.1, 0.1, 0.4)
const HAZE_BOTTOM := Color(0.02, 0.16, 0.1, 0.45)

const CLOUD_COUNT := 14
## Each cloud is a few soft discs bunched together so it looks lumpy, not round.
const PUFFS_PER_CLOUD := 4
const CLOUD_MARGIN := 560.0
const CLOUD_ALPHA := 0.22
const CLOUD_COLORS := [
	Color(0.1, 0.55, 0.45),
	Color(0.15, 0.6, 0.3),
	Color(0.05, 0.42, 0.55),
	Color(0.3, 0.65, 0.35),
]
const WOBBLE_SPEED := 0.35
const WOBBLE_AMOUNT := 0.06

const KNOT_COUNT := 5
const KNOT := Color(0.55, 1.0, 0.85)
const KNOT_GLOW_RADIUS := 70.0
const KNOT_GLOW_ALPHA := 0.35

const LITTER_COUNT := 46
const LITTER := Color(0.5, 0.56, 0.46, 0.8)
const LITTER_EDGE := Color(0.72, 0.82, 0.68, 0.6)

## Scroll speed of the nearest layer in pixels per second.
@export var scroll_speed := 55.0
@export var art_seed := 11:
	set(value):
		art_seed = value
		_build()

var _time := 0.0
var _haze := PackedVector2Array()
var _disc: ArrayMesh = null
var _cloud_centers := PackedVector2Array()
var _cloud_speeds := PackedFloat32Array()
var _cloud_phases := PackedFloat32Array()
var _puff_offsets := PackedVector2Array()
var _puff_radii := PackedVector2Array()
var _puff_angles := PackedFloat32Array()
var _puff_colors := PackedColorArray()
var _knots := PackedVector2Array()
var _knot_phases := PackedFloat32Array()
var _litter_shapes: Array[PackedVector2Array] = []
var _litter_outlines: Array[PackedVector2Array] = []
var _litter_positions := PackedVector2Array()
var _litter_speeds := PackedFloat32Array()
var _litter_spins := PackedFloat32Array()
var _litter_sizes := PackedFloat32Array()


func _init() -> void:
	_disc = SOFT_DISC.build()
	_build()


func _process(delta: float) -> void:
	_time += delta
	queue_redraw()


func _draw() -> void:
	Neon.gradient(self, _haze, HAZE_TOP, HAZE_BOTTOM)
	_draw_clouds()
	_draw_knots()
	_draw_litter()
	draw_set_transform(Vector2.ZERO)


func _draw_clouds() -> void:
	var height := SIZE.y + CLOUD_MARGIN * 2.0
	for i in _cloud_centers.size():
		var center := _cloud_centers[i]
		center.y = fposmod(center.y + _time * scroll_speed * _cloud_speeds[i], height) - CLOUD_MARGIN
		var wobble := 1.0 + WOBBLE_AMOUNT * sin(_time * WOBBLE_SPEED + _cloud_phases[i])
		for p in PUFFS_PER_CLOUD:
			var puff := i * PUFFS_PER_CLOUD + p
			var puff_transform := Transform2D(
					_puff_angles[puff],
					_puff_radii[puff] * wobble,
					0.0,
					center + _puff_offsets[puff],
			)
			draw_mesh(_disc, null, puff_transform, _puff_colors[puff])


func _draw_knots() -> void:
	for i in _knots.size():
		var point := _knots[i]
		point.y = fposmod(point.y + _time * scroll_speed * 0.3, SIZE.y)
		var pulse := 0.8 + 0.2 * sin(_time * 1.5 + _knot_phases[i])
		var radius := KNOT_GLOW_RADIUS * pulse
		var glow := Color(KNOT.r, KNOT.g, KNOT.b, KNOT_GLOW_ALPHA)
		draw_mesh(_disc, null, Transform2D(0.0, Vector2(radius, radius), 0.0, point), glow)
		draw_circle(point, 2.5, Color(KNOT.r, KNOT.g, KNOT.b, 0.95))


func _draw_litter() -> void:
	var height := SIZE.y + 40.0
	for i in _litter_shapes.size():
		var point := _litter_positions[i]
		point.y = fposmod(point.y + _time * scroll_speed * _litter_speeds[i], height) - 20.0
		var size := _litter_sizes[i]
		draw_set_transform(point, _time * _litter_spins[i], Vector2(size, size))
		draw_colored_polygon(_litter_shapes[i], LITTER)
		draw_polyline(_litter_outlines[i], LITTER_EDGE, 1.2 / size, true)


func _build() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = art_seed

	_haze = PackedVector2Array([Vector2.ZERO, Vector2(SIZE.x, 0.0), SIZE, Vector2(0.0, SIZE.y)])

	_cloud_centers.clear()
	_cloud_speeds.clear()
	_cloud_phases.clear()
	_puff_offsets.clear()
	_puff_radii.clear()
	_puff_angles.clear()
	_puff_colors.clear()
	for i in CLOUD_COUNT:
		_cloud_centers.append(Vector2(rng.randf() * SIZE.x, rng.randf() * (SIZE.y + CLOUD_MARGIN * 2.0)))
		_cloud_speeds.append(rng.randf_range(0.25, 0.5))
		_cloud_phases.append(rng.randf() * TAU)
		var base: Color = CLOUD_COLORS[i % CLOUD_COLORS.size()]
		var tilt := rng.randf_range(-0.5, 0.5)
		for p in PUFFS_PER_CLOUD:
			var spread := Vector2(rng.randf_range(-260.0, 260.0), rng.randf_range(-90.0, 90.0))
			_puff_offsets.append(spread.rotated(tilt))
			_puff_radii.append(Vector2(rng.randf_range(220.0, 420.0), rng.randf_range(110.0, 220.0)))
			_puff_angles.append(tilt + rng.randf_range(-0.3, 0.3))
			var shade := base.lerp(Color(0.05, 0.3, 0.3), rng.randf_range(0.0, 0.4))
			_puff_colors.append(Color(shade.r, shade.g, shade.b, CLOUD_ALPHA * rng.randf_range(0.6, 1.1)))

	_knots.clear()
	_knot_phases.clear()
	for i in KNOT_COUNT:
		_knots.append(Vector2(rng.randf() * SIZE.x, rng.randf() * SIZE.y))
		_knot_phases.append(rng.randf() * TAU)

	_litter_shapes.clear()
	_litter_outlines.clear()
	_litter_positions.clear()
	_litter_speeds.clear()
	_litter_spins.clear()
	_litter_sizes.clear()
	for i in LITTER_COUNT:
		# Litter grains: lumpy rounded chunks.
		var points := PackedVector2Array()
		var corners := rng.randi_range(5, 7)
		for p in corners:
			var angle := TAU * p / corners
			points.append(Vector2.from_angle(angle) * rng.randf_range(0.7, 1.0))
		var shape := Neon.smooth(points, 3, true)
		_litter_shapes.append(shape)
		var outline := shape.duplicate()
		outline.append(shape[0])
		_litter_outlines.append(outline)
		_litter_positions.append(Vector2(rng.randf() * SIZE.x, rng.randf() * SIZE.y))
		_litter_speeds.append(rng.randf_range(0.8, 1.6))
		_litter_spins.append(rng.randf_range(-1.5, 1.5))
		_litter_sizes.append(rng.randf_range(3.0, 8.0))
