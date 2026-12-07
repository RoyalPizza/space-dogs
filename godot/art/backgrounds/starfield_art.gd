@tool
class_name StarfieldArt
extends Node2D
## Three parallax star layers scrolling down, so the ship looks like it flies up.
## Covers 1920x1080 and loops seamlessly. Star placement is fixed by [member star_seed].

const SIZE := Vector2(1920.0, 1080.0)
const LAYER_COUNTS := [260, 120, 45]
const LAYER_SPEEDS := [0.2, 0.5, 1.0]
const LAYER_RADII := [0.9, 1.4, 2.2]
const LAYER_ALPHAS := [0.35, 0.6, 0.95]
const MIN_STAR_SIZE := 0.6
const MAX_STAR_SIZE := 1.4
const TWINKLE_SPEED := 2.5
const TWINKLE_AMOUNT := 0.35
## Above this layer speed (px/s) stars stretch into streaks.
const STREAK_START := 500.0
const STREAK_LENGTH_PER_SPEED := 0.06
## The near layer gets a small halo and blooms a little.
const NEAR_HALO_RADIUS := 2.6
const NEAR_HALO_ALPHA := 0.14
const NEAR_BOOST := 1.15

## Base scroll speed in pixels per second. Each layer moves at a fraction of it.
@export var speed := 80.0
@export var tint := Color(0.85, 0.92, 1.0)
@export var star_seed := 7:
	set(value):
		star_seed = value
		_build()

var _time := 0.0
var _positions: Array[PackedVector2Array] = []
var _phases: Array[PackedFloat32Array] = []
var _sizes: Array[PackedFloat32Array] = []


func _init() -> void:
	_build()


func _process(delta: float) -> void:
	_time += delta
	queue_redraw()


func _draw() -> void:
	var near_layer := _positions.size() - 1
	for layer in _positions.size():
		var layer_speed: float = speed * LAYER_SPEEDS[layer]
		var base_radius: float = LAYER_RADII[layer]
		var base_alpha: float = LAYER_ALPHAS[layer]
		var offset := fposmod(_time * layer_speed, SIZE.y)
		var streak := maxf(layer_speed - STREAK_START, 0.0) * STREAK_LENGTH_PER_SPEED
		var positions := _positions[layer]
		var phases := _phases[layer]
		var sizes := _sizes[layer]
		for i in positions.size():
			var point := positions[i]
			point.y = fposmod(point.y + offset, SIZE.y)
			var wave := 0.5 + 0.5 * sin(_time * TWINKLE_SPEED + phases[i])
			var alpha := base_alpha * (1.0 - TWINKLE_AMOUNT * wave)
			var radius := base_radius * sizes[i]
			var color := Color(tint.r, tint.g, tint.b, alpha)
			if layer == near_layer:
				var halo := Color(tint.r, tint.g, tint.b, alpha * NEAR_HALO_ALPHA)
				draw_circle(point, radius * NEAR_HALO_RADIUS, halo)
				color = Color(tint.r * NEAR_BOOST, tint.g * NEAR_BOOST, tint.b * NEAR_BOOST, alpha)

			if streak > 0.0:
				draw_line(point - Vector2(0.0, streak), point, color, radius * 1.2, true)

			draw_circle(point, radius, color)


func _build() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = star_seed
	_positions.clear()
	_phases.clear()
	_sizes.clear()
	for layer in LAYER_COUNTS.size():
		var count: int = LAYER_COUNTS[layer]
		var positions := PackedVector2Array()
		var phases := PackedFloat32Array()
		var sizes := PackedFloat32Array()
		for i in count:
			positions.append(Vector2(rng.randf() * SIZE.x, rng.randf() * SIZE.y))
			phases.append(rng.randf() * TAU)
			sizes.append(rng.randf_range(MIN_STAR_SIZE, MAX_STAR_SIZE))
		_positions.append(positions)
		_phases.append(phases)
		_sizes.append(sizes)
