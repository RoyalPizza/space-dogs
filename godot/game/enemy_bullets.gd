class_name EnemyBullets
extends Node2D
## Every enemy projectile: bullets, yarn balls (burst into a ring) and hairballs. Pooled.

const BULLET_ART := preload("res://art/bullets/enemy_bullet_art.gd")
const YARN_BALL_ART := preload("res://art/bullets/yarn_ball_art.gd")
const HAIRBALL_ART := preload("res://art/bullets/hairball_art.gd")

const BULLET_POOL := 420
const YARN_POOL := 24
const HAIRBALL_POOL := 60
const RADII: Dictionary[Enums.Shot, float] = {
	Enums.Shot.BULLET: 9.0,
	Enums.Shot.YARN_BALL: 18.0,
	Enums.Shot.HAIRBALL: 13.0,
}
const DAMAGE := 12.0
const YARN_FUSE := 1.1
const YARN_BURST_COUNT := 6
const YARN_BURST_SPEED := 300.0
const BOUNDS := Rect2(-80, -200, 2080, 1360)

@export var effects: Effects

var _nodes: Array[Node2D] = []
var _kinds: Array[Enums.Shot] = []
var _velocities := PackedVector2Array()
var _fuses := PackedFloat32Array()
var _is_active := PackedByteArray()
var _ranges: Dictionary[Enums.Shot, Vector2i] = {}


func _ready() -> void:
	_add_pool(Enums.Shot.BULLET, BULLET_ART, BULLET_POOL)
	_add_pool(Enums.Shot.YARN_BALL, YARN_BALL_ART, YARN_POOL)
	_add_pool(Enums.Shot.HAIRBALL, HAIRBALL_ART, HAIRBALL_POOL)


func _physics_process(delta: float) -> void:
	for i in _nodes.size():
		if _is_active[i] == 0:
			continue
		var node := _nodes[i]
		node.position += _velocities[i] * delta
		if _kinds[i] == Enums.Shot.YARN_BALL:
			_fuses[i] -= delta
			if _fuses[i] <= 0.0:
				var at := node.position
				_release(i)
				ring(Enums.Shot.BULLET, at, YARN_BURST_COUNT, YARN_BURST_SPEED, Rng.randf() * TAU)
				continue
		if not BOUNDS.has_point(node.position):
			_release(i)


func fire(kind: Enums.Shot, at: Vector2, velocity: Vector2) -> void:
	var range_of: Vector2i = _ranges[kind]
	for i in range(range_of.x, range_of.y):
		if _is_active[i] == 1:
			continue
		_is_active[i] = 1
		_nodes[i].visible = true
		_nodes[i].process_mode = Node.PROCESS_MODE_INHERIT
		_nodes[i].position = at
		_velocities[i] = velocity
		_fuses[i] = YARN_FUSE
		return


func fire_at(kind: Enums.Shot, at: Vector2, target: Vector2, speed: float) -> void:
	fire(kind, at, (target - at).normalized() * speed)


## [param count] bullets evenly around a circle, starting at [param angle].
func ring(kind: Enums.Shot, at: Vector2, count: int, speed: float, angle: float = 0.0) -> void:
	for i in count:
		fire(kind, at, Vector2.from_angle(angle + TAU * i / count) * speed)


## A fan of [param count] bullets centred on [param direction], [param spread] radians wide.
func fan(kind: Enums.Shot, at: Vector2, direction: Vector2, count: int, spread: float, speed: float) -> void:
	for i in count:
		var t := 0.0 if count == 1 else float(i) / (count - 1) - 0.5
		fire(kind, at, direction.rotated(t * spread).normalized() * speed)


## If a bullet touches the circle, removes it and returns its damage; otherwise 0.
func hit_circle(center: Vector2, radius: float) -> float:
	for i in _nodes.size():
		if _is_active[i] == 0:
			continue
		var reach := radius + RADII[_kinds[i]]
		if _nodes[i].position.distance_squared_to(center) < reach * reach:
			_release(i)
			return DAMAGE
	return 0.0


## Removes every bullet (Bark Bomb, player respawn), with a little spark on each.
func clear_all(with_sparks: bool) -> void:
	for i in _nodes.size():
		if _is_active[i] == 1:
			if with_sparks:
				effects.spark(_nodes[i].position, Neon.MAGENTA)
			_release(i)


func _add_pool(kind: Enums.Shot, art: GDScript, count: int) -> void:
	var first := _nodes.size()
	for i in count:
		var node: Node2D = art.new()
		node.visible = false
		node.process_mode = Node.PROCESS_MODE_DISABLED
		add_child(node)
		_nodes.append(node)
		_kinds.append(kind)
		_velocities.append(Vector2.ZERO)
		_fuses.append(0.0)
		_is_active.append(0)
	_ranges[kind] = Vector2i(first, _nodes.size())


func _release(i: int) -> void:
	_is_active[i] = 0
	_nodes[i].visible = false
	_nodes[i].process_mode = Node.PROCESS_MODE_DISABLED
