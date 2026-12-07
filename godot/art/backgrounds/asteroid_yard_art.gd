@tool
class_name AsteroidYardArt
extends Node2D
## Stage 2 backdrop: purple and orange haze, a ringed planet, and asteroids drifting down at three
## depths, each lit by an orange rim from a distant sun. Draw it above the starfield.

const SIZE := Vector2(1920.0, 1080.0)
const HAZE_TOP := Color(0.16, 0.05, 0.26, 0.45)
const HAZE_BOTTOM := Color(0.3, 0.12, 0.05, 0.4)

const PLANET_CENTER := Vector2(330.0, 250.0)
const PLANET_RADIUS := 130.0
const PLANET_TOP := Color(0.5, 0.28, 0.42)
const PLANET_BOTTOM := Color(0.16, 0.06, 0.2)
const PLANET_BAND := Color(0.6, 0.35, 0.3, 0.35)
const RING_RADII := Vector2(290.0, 56.0)
const RING_TILT := -0.28
const RING_OUTER := Color(0.85, 0.55, 0.35, 0.55)
const RING_INNER := Color(0.6, 0.35, 0.55, 0.45)

const ROCK_COUNT := 34
const ROCK_POINTS := 10
const ROCK_MARGIN := 140.0
## Direction the rim light comes from (bottom left, an orange sun).
const LIGHT_DIRECTION := Vector2(-0.6, 0.8)
const RIM_WIDTH := 4.0
const ROCK_NEAR := Color(0.2, 0.1, 0.24)
const ROCK_FAR := Color(0.07, 0.035, 0.1)
const RIM_NEAR := Color(0.95, 0.5, 0.18)
const RIM_FAR := Color(0.26, 0.12, 0.14)
const CRATER := Color(0.0, 0.0, 0.0, 0.3)
const DUST_COUNT := 90
const DUST := Color(1.0, 0.65, 0.4, 0.35)

## Scroll speed of the nearest rocks in pixels per second.
@export var scroll_speed := 70.0
@export var art_seed := 5:
	set(value):
		art_seed = value
		_build()

var _time := 0.0
var _haze := PackedVector2Array()
var _planet := PackedVector2Array()
var _ring_back := PackedVector2Array()
var _ring_front := PackedVector2Array()
var _ring_back_inner := PackedVector2Array()
var _ring_front_inner := PackedVector2Array()
var _bands: Array[PackedVector2Array] = []
var _rock_shapes: Array[PackedVector2Array] = []
var _rock_x := PackedFloat32Array()
var _rock_y := PackedFloat32Array()
var _rock_depth := PackedFloat32Array()
var _rock_size := PackedFloat32Array()
var _rock_spin := PackedFloat32Array()
var _rock_angle := PackedFloat32Array()
var _rock_craters: Array[PackedVector3Array] = []
var _dust := PackedVector2Array()
var _dust_speed := PackedFloat32Array()


func _init() -> void:
	_build()


func _process(delta: float) -> void:
	_time += delta
	queue_redraw()


func _draw() -> void:
	Neon.gradient(self, _haze, HAZE_TOP, HAZE_BOTTOM)
	_draw_planet()
	_draw_dust()
	_draw_rocks()


func _draw_planet() -> void:
	draw_polyline(_ring_back, RING_OUTER, 10.0, true)
	draw_polyline(_ring_back_inner, RING_INNER, 6.0, true)
	Neon.gradient(self, _planet, PLANET_TOP, PLANET_BOTTOM)
	for band in _bands:
		draw_polyline(band, PLANET_BAND, 5.0, true)
	var rim := Neon.arc(PLANET_CENTER, Vector2(PLANET_RADIUS, PLANET_RADIUS), PI * 0.55, PI * 1.05, 18)
	draw_polyline(rim, Color(1.0, 0.6, 0.35, 0.6), 2.5, true)
	draw_polyline(_ring_front, RING_OUTER, 10.0, true)
	draw_polyline(_ring_front_inner, RING_INNER, 6.0, true)


func _draw_dust() -> void:
	for i in _dust.size():
		var point := _dust[i]
		point.y = fposmod(point.y + _time * scroll_speed * _dust_speed[i], SIZE.y)
		draw_circle(point, 1.3, DUST)


func _draw_rocks() -> void:
	var height := SIZE.y + ROCK_MARGIN * 2.0
	for i in _rock_shapes.size():
		var depth := _rock_depth[i]
		var y := fposmod(_rock_y[i] + _time * scroll_speed * depth, height) - ROCK_MARGIN
		var center := Vector2(_rock_x[i], y)
		var angle := _rock_angle[i] + _time * _rock_spin[i]
		var size := _rock_size[i]
		var shape := _rock_shapes[i]

		draw_set_transform(center + LIGHT_DIRECTION * RIM_WIDTH * depth, angle, Vector2(size, size))
		draw_colored_polygon(shape, RIM_FAR.lerp(RIM_NEAR, depth))
		draw_set_transform(center, angle, Vector2(size, size))
		draw_colored_polygon(shape, ROCK_FAR.lerp(ROCK_NEAR, depth))
		for crater in _rock_craters[i]:
			draw_circle(Vector2(crater.x, crater.y), crater.z, CRATER)
	draw_set_transform(Vector2.ZERO)


func _build() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = art_seed

	_haze = PackedVector2Array([Vector2.ZERO, Vector2(SIZE.x, 0.0), SIZE, Vector2(0.0, SIZE.y)])
	_planet = Neon.ellipse(PLANET_CENTER, Vector2(PLANET_RADIUS, PLANET_RADIUS), 56)
	_ring_back = _ring_arc(RING_RADII, PI, TAU)
	_ring_front = _ring_arc(RING_RADII, 0.0, PI)
	_ring_back_inner = _ring_arc(RING_RADII * 0.86, PI, TAU)
	_ring_front_inner = _ring_arc(RING_RADII * 0.86, 0.0, PI)

	_bands.clear()
	for band_y: float in [-60.0, -15.0, 40.0]:
		var half := sqrt(PLANET_RADIUS * PLANET_RADIUS - band_y * band_y) - 6.0
		var band := PackedVector2Array()
		for step in 13:
			var t := float(step) / 12.0
			var x := lerpf(-half, half, t)
			band.append(PLANET_CENTER + Vector2(x, band_y + sin(t * PI * 2.0) * 4.0))
		_bands.append(band)

	_rock_shapes.clear()
	_rock_craters.clear()
	_rock_x.clear()
	_rock_y.clear()
	_rock_depth.clear()
	_rock_size.clear()
	_rock_spin.clear()
	_rock_angle.clear()
	for i in ROCK_COUNT:
		# Generated far to near so near rocks draw on top.
		var depth := lerpf(0.25, 1.0, float(i) / (ROCK_COUNT - 1))
		var points := PackedVector2Array()
		for p in ROCK_POINTS:
			var angle := TAU * p / ROCK_POINTS + rng.randf_range(-0.2, 0.2)
			points.append(Vector2.from_angle(angle) * rng.randf_range(0.72, 1.08))
		_rock_shapes.append(Neon.smooth(points, 3, true))

		var craters := PackedVector3Array()
		for _c in rng.randi_range(1, 3):
			var spot := Vector2.from_angle(rng.randf() * TAU) * rng.randf_range(0.0, 0.5)
			craters.append(Vector3(spot.x, spot.y, rng.randf_range(0.1, 0.2)))
		_rock_craters.append(craters)

		_rock_x.append(rng.randf() * SIZE.x)
		_rock_y.append(rng.randf() * (SIZE.y + ROCK_MARGIN * 2.0))
		_rock_depth.append(depth)
		_rock_size.append(lerpf(9.0, 50.0, depth * depth) * rng.randf_range(0.7, 1.3))
		_rock_spin.append(rng.randf_range(-0.6, 0.6))
		_rock_angle.append(rng.randf() * TAU)

	_dust.clear()
	_dust_speed.clear()
	for i in DUST_COUNT:
		_dust.append(Vector2(rng.randf() * SIZE.x, rng.randf() * SIZE.y))
		_dust_speed.append(rng.randf_range(1.2, 2.2))


func _ring_arc(radii: Vector2, from_angle: float, to_angle: float) -> PackedVector2Array:
	var points := PackedVector2Array()
	var steps := 40
	for i in steps + 1:
		var angle := lerpf(from_angle, to_angle, float(i) / steps)
		var point := Vector2(cos(angle) * radii.x, sin(angle) * radii.y).rotated(RING_TILT)
		points.append(PLANET_CENTER + point)
	return points
