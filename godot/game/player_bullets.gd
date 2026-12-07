class_name PlayerBullets
extends Node2D
## Every player projectile: blaster shots and hot dogs. Pooled; nothing is created during play.
## The game checks hits through [method shot_count], [method shot_position] and [method on_hit].

const PLAYER_SHOT_ART := preload("res://art/bullets/player_shot_art.gd")
const HOT_DOG_ART := preload("res://art/bullets/hot_dog_art.gd")

const SHOT_POOL := 120
const HOT_DOG_POOL := 40
const SHOT_RADIUS := 10.0
const HOT_DOG_RADIUS := 26.0
const SHOT_DAMAGE := 1.0
## Hot dogs hit three times as hard and pierce this many enemies, then burst into mustard.
const HOT_DOG_DAMAGE := 3.0
const HOT_DOG_PIERCE := 3
const BOUNDS := Rect2(-100, -120, 2120, 1320)

## All bullets, shots first then hot dogs. Index = bullet id.
var _nodes: Array[Node2D] = []
var _velocities := PackedVector2Array()
var _is_active := PackedByteArray()
var _hits_left := PackedInt32Array()
## Instance ids each hot dog already hit, so it doesn't hit the same enemy twice.
var _already_hit: Array[PackedInt64Array] = []


func _ready() -> void:
	for i in SHOT_POOL + HOT_DOG_POOL:
		var node: Node2D = PLAYER_SHOT_ART.new() if i < SHOT_POOL else HOT_DOG_ART.new()
		node.visible = false
		node.process_mode = Node.PROCESS_MODE_DISABLED
		add_child(node)
		_nodes.append(node)
		_velocities.append(Vector2.ZERO)
		_is_active.append(0)
		_hits_left.append(0)
		_already_hit.append(PackedInt64Array())


func _physics_process(delta: float) -> void:
	for i in _nodes.size():
		if _is_active[i] == 0:
			continue
		var node := _nodes[i]
		node.position += _velocities[i] * delta
		if not BOUNDS.has_point(node.position):
			_release(i)


func fire_shot(at: Vector2, velocity: Vector2) -> void:
	var i := _take(0, SHOT_POOL)
	if i < 0:
		return
	_nodes[i].position = at
	_nodes[i].rotation = velocity.angle() + PI * 0.5
	_velocities[i] = velocity
	_hits_left[i] = 1


func fire_hot_dog(at: Vector2, velocity: Vector2) -> void:
	var i := _take(SHOT_POOL, SHOT_POOL + HOT_DOG_POOL)
	if i < 0:
		return
	_nodes[i].position = at
	_velocities[i] = velocity
	_hits_left[i] = HOT_DOG_PIERCE
	_already_hit[i].clear()


func shot_count() -> int:
	return _nodes.size()


func is_active(i: int) -> bool:
	return _is_active[i] == 1


func shot_position(i: int) -> Vector2:
	return _nodes[i].position


func shot_radius(i: int) -> float:
	return HOT_DOG_RADIUS if is_hot_dog(i) else SHOT_RADIUS


func shot_damage(i: int) -> float:
	return HOT_DOG_DAMAGE if is_hot_dog(i) else SHOT_DAMAGE


func is_hot_dog(i: int) -> bool:
	return i >= SHOT_POOL


## True if bullet [param i] may hit the target with [param target_id] (hot dogs hit each once).
func can_hit(i: int, target_id: int) -> bool:
	return not _already_hit[i].has(target_id)


## Records a hit. Returns true when the bullet is used up (for a hot dog: time to splash).
## [param is_big] targets (bosses) stop a hot dog at once.
func on_hit(i: int, target_id: int, is_big: bool) -> bool:
	_hits_left[i] -= 1
	if is_hot_dog(i):
		_already_hit[i].append(target_id)
	if _hits_left[i] <= 0 or is_big:
		_release(i)
		return true
	return false


func clear_all() -> void:
	for i in _nodes.size():
		if _is_active[i] == 1:
			_release(i)


func _take(from: int, to: int) -> int:
	for i in range(from, to):
		if _is_active[i] == 0:
			_is_active[i] = 1
			_nodes[i].visible = true
			_nodes[i].process_mode = Node.PROCESS_MODE_INHERIT
			return i
	return -1


func _release(i: int) -> void:
	_is_active[i] = 0
	_nodes[i].visible = false
	_nodes[i].process_mode = Node.PROCESS_MODE_DISABLED
