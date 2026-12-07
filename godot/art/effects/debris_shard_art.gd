@tool
class_name DebrisShardArt
extends Node2D
## A small broken-hull shard thrown out of an explosion. Spin it with the node's rotation and fade it
## out with [member fade].

@export var color := Neon.ORANGE:
	set(value):
		color = value
		queue_redraw()
## Longest side of the shard in pixels.
@export var size := 12.0:
	set(value):
		size = value
		_build()
## 0 is solid, 1 is gone.
@export_range(0.0, 1.0) var fade := 0.0:
	set(value):
		fade = value
		queue_redraw()
@export var shard_seed := 1:
	set(value):
		shard_seed = value
		_build()

var _shape := PackedVector2Array()


func _init() -> void:
	_build()


func _draw() -> void:
	if fade >= 1.0:
		return
	var alpha := 1.0 - fade
	var edge_color := Color(color.r, color.g, color.b, alpha)
	var fill_color := Neon.fill(color, 0.35)
	fill_color.a = alpha
	Neon.shape(self, _shape, fill_color, edge_color, 1.5)


func _build() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = shard_seed
	var corners := rng.randi_range(3, 4)
	_shape = PackedVector2Array()
	for i in corners:
		var angle := TAU * i / corners + rng.randf_range(-0.35, 0.35)
		var reach := size * 0.5 * rng.randf_range(0.45, 1.0)
		_shape.append(Vector2.from_angle(angle) * Vector2(reach, reach * 0.6))
	queue_redraw()
