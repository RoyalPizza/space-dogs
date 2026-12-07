@tool
class_name CatnipStormArt
extends Node2D
## Stage 4 backdrop: dark magenta storm clouds rushing down, charged motes streaking past, and
## lightning that strikes every few seconds and lights up the clouds. Draw it above the starfield.

const SOFT_DISC := preload("res://art/backgrounds/soft_disc.gd")

const SIZE := Vector2(1920.0, 1080.0)
const HAZE_TOP := Color(0.14, 0.02, 0.13, 0.5)
const HAZE_BOTTOM := Color(0.06, 0.01, 0.1, 0.45)

const CLOUD_COUNT := 16
## Each cloud is a few soft discs bunched together so it looks lumpy, not round.
const PUFFS_PER_CLOUD := 4
const CLOUD_MARGIN := 460.0
const CLOUD_ALPHA := 0.24
const CLOUD_COLORS := [
	Color(0.45, 0.08, 0.4),
	Color(0.3, 0.06, 0.38),
	Color(0.55, 0.12, 0.35),
]
const CLOUD_LIT := Color(0.95, 0.6, 1.0)

const MOTE_COUNT := 34
const MOTE := Color(1.0, 0.55, 0.95)
const MOTE_TRAIL := Color(0.8, 0.3, 1.0, 0.35)
## Length of a mote's streak, as seconds of its fall.
const MOTE_TRAIL_SECONDS := 0.12

const BOLT_CORE := Color(1.0, 0.85, 1.0)
const BOLT_HALO := Color(0.85, 0.4, 1.0, 0.25)
const FLASH := Color(0.85, 0.5, 1.0)
const FLASH_ALPHA := 0.08
## How long a strike stays visible, in seconds.
const STRIKE_TIME := 0.45
const MIN_STRIKE_GAP := 2.5
const MAX_STRIKE_GAP := 5.5
const BOLT_STEP := 38.0
const BOLT_JITTER := 34.0

## Scroll speed of the nearest clouds in pixels per second.
@export var scroll_speed := 110.0
@export var art_seed := 13:
	set(value):
		art_seed = value
		_build()

var _time := 0.0
var _rng := RandomNumberGenerator.new()
var _haze := PackedVector2Array()
var _disc: ArrayMesh = null
var _cloud_centers := PackedVector2Array()
var _cloud_speeds := PackedFloat32Array()
var _puff_offsets := PackedVector2Array()
var _puff_radii := PackedVector2Array()
var _puff_colors := PackedColorArray()
var _mote_positions := PackedVector2Array()
var _mote_speeds := PackedFloat32Array()
var _mote_phases := PackedFloat32Array()
var _mote_sizes := PackedFloat32Array()
var _next_strike_left := 1.5
var _strike_left := 0.0
var _bolt := PackedVector2Array()
var _branches: Array[PackedVector2Array] = []


func _init() -> void:
	_disc = SOFT_DISC.build()
	_build()


func _process(delta: float) -> void:
	_time += delta
	_strike_left = maxf(_strike_left - delta, 0.0)
	_next_strike_left -= delta
	if _next_strike_left <= 0.0:
		strike()
	queue_redraw()


func _draw() -> void:
	var flash := _flash_amount()
	Neon.gradient(self, _haze, HAZE_TOP, HAZE_BOTTOM)
	if flash > 0.0:
		draw_rect(Rect2(Vector2.ZERO, SIZE), Color(FLASH.r, FLASH.g, FLASH.b, FLASH_ALPHA * flash))
	_draw_clouds(flash)
	_draw_bolt(flash)
	_draw_motes(flash)


## Strikes lightning now and schedules the next strike.
func strike() -> void:
	_strike_left = STRIKE_TIME
	_next_strike_left = _rng.randf_range(MIN_STRIKE_GAP, MAX_STRIKE_GAP)
	var start := Vector2(_rng.randf_range(200.0, SIZE.x - 200.0), _rng.randf_range(-20.0, 120.0))
	var length := _rng.randf_range(420.0, 760.0)
	_bolt = _make_bolt(start, length, Vector2.DOWN)
	_branches.clear()
	for i in _rng.randi_range(1, 3):
		var from := _bolt[_rng.randi_range(2, _bolt.size() - 3)]
		var direction := Vector2.DOWN.rotated(_rng.randf_range(-0.9, 0.9))
		_branches.append(_make_bolt(from, length * _rng.randf_range(0.25, 0.45), direction))


func _flash_amount() -> float:
	if _strike_left <= 0.0:
		return 0.0
	var t := 1.0 - _strike_left / STRIKE_TIME
	# A double flicker: bright, dip, bright again, then fade.
	var flicker := 1.0 if t < 0.12 or (t > 0.22 and t < 0.34) else 0.45
	return flicker * (1.0 - t)


func _draw_clouds(flash: float) -> void:
	var height := SIZE.y + CLOUD_MARGIN * 2.0
	for i in _cloud_centers.size():
		var center := _cloud_centers[i]
		center.y = fposmod(center.y + _time * scroll_speed * _cloud_speeds[i], height) - CLOUD_MARGIN
		for p in PUFFS_PER_CLOUD:
			var puff := i * PUFFS_PER_CLOUD + p
			var color := _puff_colors[puff]
			var lit := color.lerp(CLOUD_LIT, flash * 0.25)
			lit.a = color.a * (1.0 + flash * 0.25)
			var puff_transform := Transform2D(0.0, _puff_radii[puff], 0.0, center + _puff_offsets[puff])
			draw_mesh(_disc, null, puff_transform, lit)


func _draw_bolt(flash: float) -> void:
	if flash <= 0.0 or _bolt.is_empty():
		return
	var halo := Color(BOLT_HALO.r, BOLT_HALO.g, BOLT_HALO.b, BOLT_HALO.a * flash)
	var core := Neon.edge(BOLT_CORE, 1.6)
	core.a = flash
	draw_polyline(_bolt, halo, 16.0, true)
	draw_polyline(_bolt, core, 3.5, true)
	for branch in _branches:
		draw_polyline(branch, halo, 10.0, true)
		draw_polyline(branch, core, 2.0, true)


## Charged motes: glowing specks that streak down with the storm and flare when lightning hits.
func _draw_motes(flash: float) -> void:
	var height := SIZE.y + 60.0
	for i in _mote_positions.size():
		var speed := scroll_speed * _mote_speeds[i]
		var point := _mote_positions[i]
		point.y = fposmod(point.y + _time * speed, height) - 30.0
		point.x += sin(_time * 1.7 + _mote_phases[i]) * 10.0
		var twinkle := 0.6 + 0.4 * sin(_time * 9.0 + _mote_phases[i] * 3.0)
		var brightness := clampf(twinkle + flash, 0.0, 1.6)
		var trail := Color(MOTE_TRAIL, MOTE_TRAIL.a * brightness)
		draw_line(point - Vector2(0.0, speed * MOTE_TRAIL_SECONDS), point, trail, _mote_sizes[i], true)
		draw_circle(point, _mote_sizes[i] * 0.7, Color(MOTE * brightness, 0.9))


func _make_bolt(start: Vector2, length: float, direction: Vector2) -> PackedVector2Array:
	var points := PackedVector2Array([start])
	var side := direction.orthogonal()
	var steps := int(length / BOLT_STEP)
	var point := start
	for i in steps:
		point += direction * BOLT_STEP
		points.append(point + side * _rng.randf_range(-BOLT_JITTER, BOLT_JITTER))
	return points


func _build() -> void:
	_rng.seed = art_seed
	_haze = PackedVector2Array([Vector2.ZERO, Vector2(SIZE.x, 0.0), SIZE, Vector2(0.0, SIZE.y)])

	_cloud_centers.clear()
	_cloud_speeds.clear()
	_puff_offsets.clear()
	_puff_radii.clear()
	_puff_colors.clear()
	for i in CLOUD_COUNT:
		_cloud_centers.append(Vector2(_rng.randf() * SIZE.x, _rng.randf() * (SIZE.y + CLOUD_MARGIN * 2.0)))
		_cloud_speeds.append(_rng.randf_range(0.4, 1.0))
		var base: Color = CLOUD_COLORS[i % CLOUD_COLORS.size()]
		for p in PUFFS_PER_CLOUD:
			_puff_offsets.append(Vector2(_rng.randf_range(-240.0, 240.0), _rng.randf_range(-70.0, 70.0)))
			_puff_radii.append(Vector2(_rng.randf_range(180.0, 360.0), _rng.randf_range(90.0, 170.0)))
			var shade := base.lerp(Color(0.12, 0.02, 0.18), _rng.randf_range(0.0, 0.5))
			_puff_colors.append(Color(shade.r, shade.g, shade.b, CLOUD_ALPHA * _rng.randf_range(0.6, 1.1)))

	_mote_positions.clear()
	_mote_speeds.clear()
	_mote_phases.clear()
	_mote_sizes.clear()
	for i in MOTE_COUNT:
		_mote_positions.append(Vector2(_rng.randf() * SIZE.x, _rng.randf() * SIZE.y))
		_mote_speeds.append(_rng.randf_range(1.6, 3.0))
		_mote_phases.append(_rng.randf() * TAU)
		_mote_sizes.append(_rng.randf_range(1.5, 3.0))
