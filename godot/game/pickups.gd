class_name Pickups
extends Node2D
## Dropped upgrade pickups: they drift down and bob until the player flies into them. Pooled.

const PICKUP_ART := preload("res://art/pickups/pickup_art.gd")
const POOL := 16
const FALL_SPEED := 110.0
const SWAY := 30.0
const RADIUS := 30.0
const BOTTOM := 1140.0

var _nodes: Array[Node2D] = []
var _kinds: Array[Enums.Pickup] = []
var _is_active := PackedByteArray()
var _ages := PackedFloat32Array()
var _origins := PackedFloat32Array()


func _ready() -> void:
	for i in POOL:
		var node: Node2D = PICKUP_ART.new()
		node.visible = false
		node.process_mode = Node.PROCESS_MODE_DISABLED
		add_child(node)
		_nodes.append(node)
		_kinds.append(Enums.Pickup.BONE)
		_is_active.append(0)
		_ages.append(0.0)
		_origins.append(0.0)


func _physics_process(delta: float) -> void:
	for i in POOL:
		if _is_active[i] == 0:
			continue
		_ages[i] += delta
		var node := _nodes[i]
		node.position.y += FALL_SPEED * delta
		node.position.x = _origins[i] + sin(_ages[i] * 2.2) * SWAY
		if node.position.y > BOTTOM:
			_release(i)


func drop(at: Vector2, kind: Enums.Pickup) -> void:
	for i in POOL:
		if _is_active[i] == 1:
			continue
		_is_active[i] = 1
		_kinds[i] = kind
		_ages[i] = 0.0
		_origins[i] = clampf(at.x, 80.0, 1840.0)
		var node := _nodes[i]
		node.set(&"kind", kind)
		node.position = at
		node.visible = true
		node.process_mode = Node.PROCESS_MODE_INHERIT
		return


## Collects a pickup touching the circle and returns its kind, or -1 if none.
func collect_at(center: Vector2, radius: float) -> int:
	for i in POOL:
		if _is_active[i] == 0:
			continue
		var reach := radius + RADIUS
		if _nodes[i].position.distance_squared_to(center) < reach * reach:
			_release(i)
			return _kinds[i]
	return -1


func clear_all() -> void:
	for i in POOL:
		if _is_active[i] == 1:
			_release(i)


func _release(i: int) -> void:
	_is_active[i] = 0
	_nodes[i].visible = false
	_nodes[i].process_mode = Node.PROCESS_MODE_DISABLED
