class_name Enemy
extends Node2D
## Base for every Feline Fleet enemy. Handles flying in, holding a formation slot, diving and
## returning, getting hit and dying. Each enemy script overrides the dive and shooting.

enum State {
	WAITING,
	ENTERING,
	SETTLING,
	FORMATION,
	DIVING,
	RETURNING,
	DEAD,
}

const ENTRY_SPEED := 760.0
const RETURN_SPEED := 520.0
const SETTLE_SPEED := 420.0
const SETTLE_DISTANCE := 4.0
const FLASH_SECONDS := 0.07
const BULLET_SPEED := 360.0
## Formation potshots are slower than dive shots, so they're easier to read.
const FORMATION_SHOT_SPEED := 0.8
const OFF_SCREEN_Y := 1180.0
const RETURN_START_Y := -90.0

var data: EnemyData = null
var hp := 1.0
var state := State.WAITING
var slot := Vector2i.ZERO
## Stage difficulty: scales fire rate and bullet speed.
var aggression := 1.0

var _game: Game = null
var _formation: Formation = null
var _path := PackedVector2Array()
var _path_index := 0
var _path_speed := ENTRY_SPEED
var _wait_left := 0.0
var _flash_left := 0.0
var _fire_left := 0.0

@onready var art: Node2D = %Art


func _ready() -> void:
	visible = false


## Called by the stage director before the wave starts.
func setup(
		game: Game,
		enemy_data: EnemyData,
		formation: Formation,
		formation_slot: Vector2i,
		path: PackedVector2Array,
		delay: float,
) -> void:
	_game = game
	data = enemy_data
	_formation = formation
	slot = formation_slot
	_path = path
	_path_index = 0
	_path_speed = ENTRY_SPEED
	_wait_left = delay
	hp = data.hp
	state = State.WAITING
	visible = false
	if not path.is_empty():
		position = path[0]


func _physics_process(delta: float) -> void:
	_flash_left = maxf(_flash_left - delta, 0.0)
	match state:
		State.WAITING:
			_wait_left -= delta
			if _wait_left <= 0.0:
				state = State.ENTERING
				visible = true
		State.ENTERING:
			if _follow_path(delta):
				state = State.SETTLING
		State.SETTLING:
			if _move_to(_formation.slot_position(slot), SETTLE_SPEED, delta):
				state = State.FORMATION
		State.FORMATION:
			position = _formation.slot_position(slot)
			rotation = 0.0
			_formation_update(delta)
		State.DIVING:
			_dive(delta)
		State.RETURNING:
			rotation = lerp_angle(rotation, 0.0, minf(delta * 6.0, 1.0))
			if _move_to(_formation.slot_position(slot), RETURN_SPEED, delta):
				state = State.FORMATION


func _process(_delta: float) -> void:
	art.set(&"flash", 1.0 if _flash_left > 0.0 else 0.0)


## Starts a dive if this enemy is sitting in formation.
func start_dive() -> void:
	if state != State.FORMATION:
		return
	state = State.DIVING
	_fire_left = data.fire_interval * 0.5 / aggression
	_begin_dive()


## A potshot from the formation: one slower bullet aimed at the player.
func formation_shot() -> void:
	if state != State.FORMATION:
		return
	_game.enemy_bullets.fire_at(Enums.Shot.BULLET, position + Vector2(0, 30), _game.player.position,
			BULLET_SPEED * FORMATION_SHOT_SPEED * aggression)
	Audio.play_sfx(&"enemy_shoot", 0.1, 1.15)


func can_dive() -> bool:
	return state == State.FORMATION


func is_diving() -> bool:
	return state == State.DIVING


func is_alive() -> bool:
	return state != State.DEAD


func is_hittable() -> bool:
	return state != State.DEAD and state != State.WAITING and visible


## Applies damage from a hit at [param at]. Returns false if the hit was blocked.
func receive_hit(amount: float, _at: Vector2) -> bool:
	hp -= amount
	_flash_left = FLASH_SECONDS
	if hp <= 0.0:
		die()
	return true


func die() -> void:
	state = State.DEAD
	visible = false


## Points for killing it now.
func points() -> int:
	return data.points * (2 if state == State.DIVING else 1)


func radius() -> float:
	return data.radius


# -- For enemy scripts to override or use ------------------------------------------------------


## Called when a dive starts. Default: a swooping dive through the player.
func _begin_dive() -> void:
	var side := -1.0 if position.x > _game.player.position.x else 1.0
	_path = _formation.dive_path(position, _game.player.position, side)
	_path_index = 0
	_path_speed = data.speed


## Called every physics frame while diving. Default: follow the dive path, shooting at the player,
## then come back in from the top.
func _dive(delta: float) -> void:
	_fire_left -= delta
	if _fire_left <= 0.0 and position.y < _game.player.position.y - 120.0:
		_fire_left = data.fire_interval / aggression
		_shoot()
	if _follow_path(delta):
		_return_from_top()


## Called every physics frame while in formation.
func _formation_update(_delta: float) -> void:
	pass


## Default shot: one bullet aimed at the player.
func _shoot() -> void:
	_game.enemy_bullets.fire_at(Enums.Shot.BULLET, position + Vector2(0, 30), _game.player.position,
			BULLET_SPEED * aggression)
	Audio.play_sfx(&"enemy_shoot", 0.1)


## Re-enters from the top of the screen above its slot and flies home.
func _return_from_top() -> void:
	position = Vector2(_formation.slot_position(slot).x, RETURN_START_Y)
	rotation = 0.0
	state = State.RETURNING


## Moves along the current path. Returns true at the end. Faces the direction of travel.
func _follow_path(delta: float) -> bool:
	var step := _path_speed * delta
	while step > 0.0 and _path_index < _path.size():
		var target := _path[_path_index]
		var to_target := target - position
		var distance := to_target.length()
		if distance <= step:
			position = target
			step -= distance
			_path_index += 1
		else:
			position += to_target / distance * step
			rotation = lerp_angle(rotation, to_target.angle() - PI * 0.5, 0.25)
			step = 0.0
	return _path_index >= _path.size()


func _move_to(target: Vector2, speed: float, delta: float) -> bool:
	position = position.move_toward(target, speed * delta)
	return position.distance_to(target) <= SETTLE_DISTANCE
