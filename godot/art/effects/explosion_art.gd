@tool
class_name ExplosionArt
extends Node2D
## An explosion driven by [member progress], from 0 (just went off) to 1 (gone): a white-hot flash,
## a fireball, an expanding shock ring, flying sparks and a puff of smoke. The game animates
## progress; this script only draws it.

const SPARK_COUNT := 14
const SMOKE_COUNT := 5
## Progress at which the opening flash has faded out.
const FLASH_END := 0.2
const CORE := Color(1.0, 0.95, 0.8)
const SMOKE := Color(0.22, 0.18, 0.22)
const RING_SEGMENTS := 48

@export_range(0.0, 1.0) var progress := 0.0:
	set(value):
		progress = value
		queue_redraw()
## Radius of the fireball at its biggest, in pixels.
@export var size := 60.0:
	set(value):
		size = value
		queue_redraw()
@export var color := Neon.ORANGE:
	set(value):
		color = value
		queue_redraw()
@export var spark_seed := 1:
	set(value):
		spark_seed = value
		_build()

var _spark_directions := PackedVector2Array()
var _spark_speeds := PackedFloat32Array()
var _spark_lengths := PackedFloat32Array()
var _smoke_directions := PackedVector2Array()


func _init() -> void:
	_build()


func _draw() -> void:
	if progress >= 1.0:
		return

	var out := 1.0 - pow(1.0 - progress, 3.0)
	var fade := 1.0 - progress
	_draw_smoke(out, fade)
	_draw_fireball(out, fade)
	_draw_ring(out, fade)
	_draw_sparks(out, fade)
	_draw_flash()


func _draw_smoke(out: float, fade: float) -> void:
	if progress < 0.25:
		return
	var alpha := 0.4 * fade * minf((progress - 0.25) * 4.0, 1.0)
	for direction in _smoke_directions:
		var center := direction * size * 0.6 * out
		var radius := size * (0.25 + 0.35 * out)
		draw_circle(center, radius, Color(SMOKE.r, SMOKE.g, SMOKE.b, alpha))


func _draw_fireball(out: float, fade: float) -> void:
	var heat := clampf(progress * 1.6, 0.0, 1.0)
	var fire := CORE.lerp(color, heat)
	var radius := size * (0.35 + 0.45 * out) * (1.0 - progress * 0.55)
	var outer := Neon.edge(fire, 1.1)
	outer.a = pow(fade, 1.5)
	draw_circle(Vector2.ZERO, radius, outer)
	if progress < 0.5:
		var core := Neon.edge(CORE, 1.4)
		core.a = 1.0 - progress * 2.0
		draw_circle(Vector2.ZERO, radius * 0.55, core)


func _draw_ring(out: float, fade: float) -> void:
	var radius := size * (0.4 + 1.2 * out)
	var width := maxf(8.0 * fade, 1.0)
	var ring := Neon.edge(color, 1.6)
	ring.a = fade
	draw_arc(Vector2.ZERO, radius, 0.0, TAU, RING_SEGMENTS, ring, width, true)
	var halo := Color(color.r, color.g, color.b, 0.15 * fade)
	draw_arc(Vector2.ZERO, radius, 0.0, TAU, RING_SEGMENTS, halo, width * 3.0, true)


func _draw_sparks(out: float, fade: float) -> void:
	var spark := Neon.edge(CORE.lerp(color, progress), 1.8)
	spark.a = fade
	var width := 1.0 + 2.5 * fade
	for i in _spark_directions.size():
		var direction := _spark_directions[i]
		var distance := size * (0.3 + _spark_speeds[i] * 1.6 * out)
		var tail := distance - _spark_lengths[i] * size * 0.4 * fade
		draw_line(direction * tail, direction * distance, spark, width, true)


func _draw_flash() -> void:
	if progress >= FLASH_END:
		return
	var t := progress / FLASH_END
	var flash := Neon.edge(Neon.WHITE, 1.3)
	flash.a = (1.0 - t) * 0.6
	draw_circle(Vector2.ZERO, size * (0.55 + 0.25 * t), flash)


func _build() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = spark_seed
	_spark_directions.clear()
	_spark_speeds.clear()
	_spark_lengths.clear()
	for i in SPARK_COUNT:
		var angle := TAU * i / SPARK_COUNT + rng.randf_range(-0.2, 0.2)
		_spark_directions.append(Vector2.from_angle(angle))
		_spark_speeds.append(rng.randf_range(0.5, 1.0))
		_spark_lengths.append(rng.randf_range(0.5, 1.0))
	_smoke_directions.clear()
	for i in SMOKE_COUNT:
		_smoke_directions.append(Vector2.from_angle(rng.randf() * TAU) * rng.randf_range(0.3, 1.0))
	queue_redraw()
