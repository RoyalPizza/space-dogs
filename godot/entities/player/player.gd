class_name Player
extends Node2D
## The Good Boy, Ace's ship. Flies, shoots, bombs, and carries the upgrades.

## The player lost all health (the game decides whether a life remains).
signal died
signal bomb_used
signal hit_taken

const MAX_HP := 100.0
const SPEED := 640.0
const ACCELERATION := 5200.0
const AREA := Rect2(70, 600, 1780, 430)
const SPAWN := Vector2(960, 960)
const RADIUS := 22.0
const HIT_INVULNERABLE := 1.0
const RESPAWN_INVULNERABLE := 3.0
const BLINK_SPEED := 18.0

const FIRE_INTERVAL := 1.0 / 6.0
const HOT_DOG_INTERVAL := 0.2
const RAPID_FIRE_FACTOR := 0.5
const SHOT_SPEED := 1500.0
const HOT_DOG_SPEED := 1000.0
const CANNON_OFFSET := Vector2(30, -12)
const NOSE_OFFSET := Vector2(0, -56)
const SPREAD_ANGLES: Array[float] = [-0.32, -0.16, 0.0, 0.16, 0.32]
const WINGMAN_OFFSET := Vector2(-90, 26)
const WINGMAN_FOLLOW := 10.0

const START_BOMBS := 1
const MAX_BOMBS := 3

@export var bullets: PlayerBullets

var hp := MAX_HP
var bombs := START_BOMBS
var is_alive := true
var has_shield := false
var velocity := Vector2.ZERO
## Can the player act? False during cutscenes and stage transitions.
var is_controllable := true
var shots_fired := 0

## Seconds left on each timed upgrade.
var _upgrade_left: Dictionary[Enums.Pickup, float] = {}
var _invulnerable_left := 0.0
var _fire_cooldown := 0.0
var _time := 0.0

@onready var _art: GoodBoyArt = %Art
@onready var _shield: Node2D = %Shield
@onready var _wingman: Node2D = %Wingman


func _ready() -> void:
	position = SPAWN
	_shield.visible = false
	_wingman.visible = false
	_wingman.top_level = true
	_wingman.global_position = global_position + WINGMAN_OFFSET


func _physics_process(delta: float) -> void:
	_time += delta
	_invulnerable_left = maxf(_invulnerable_left - delta, 0.0)
	_fire_cooldown = maxf(_fire_cooldown - delta, 0.0)
	for kind: Enums.Pickup in _upgrade_left:
		_upgrade_left[kind] = maxf(_upgrade_left[kind] - delta, 0.0)

	if not is_alive:
		return

	var input := Vector2.ZERO
	if is_controllable:
		input = Input.get_vector(&"move_left", &"move_right", &"move_up", &"move_down")
	velocity = velocity.move_toward(input * SPEED, ACCELERATION * delta)
	position += velocity * delta
	position = position.clamp(AREA.position, AREA.end)

	if is_controllable and Input.is_action_pressed(&"fire") and _fire_cooldown <= 0.0:
		_fire()
	if is_controllable and Input.is_action_just_pressed(&"bomb") and bombs > 0:
		bombs -= 1
		bomb_used.emit()

	var wingman_target := global_position + WINGMAN_OFFSET
	_wingman.global_position = _wingman.global_position.lerp(wingman_target, minf(WINGMAN_FOLLOW * delta, 1.0))


func _process(_delta: float) -> void:
	_art.tilt = clampf(velocity.x / SPEED, -1.0, 1.0)
	_art.thrust = 0.6 - clampf(velocity.y / SPEED, -1.0, 1.0) * 0.4
	var is_blinking := _invulnerable_left > 0.0 and is_alive
	_art.visible = is_alive and (not is_blinking or sin(_time * BLINK_SPEED) > -0.3)
	_shield.visible = is_alive and has_shield
	_wingman.visible = is_alive and has_upgrade(Enums.Pickup.PUP_WINGMAN)


## Takes a hit. Returns true if it hurt (not blocked by a shield, invulnerability or god mode).
func take_hit(damage: float) -> bool:
	if not is_alive or _invulnerable_left > 0.0 or Cheats.is_god:
		return false
	if has_shield:
		has_shield = false
		_invulnerable_left = HIT_INVULNERABLE
		Audio.play_sfx(&"shield_break")
		return false

	hp = maxf(hp - damage, 0.0)
	_invulnerable_left = HIT_INVULNERABLE
	hit_taken.emit()
	if hp <= 0.0:
		is_alive = false
		velocity = Vector2.ZERO
		died.emit()
	return true


func respawn() -> void:
	hp = MAX_HP
	is_alive = true
	position = SPAWN
	velocity = Vector2.ZERO
	_invulnerable_left = RESPAWN_INVULNERABLE
	_wingman.global_position = global_position + WINGMAN_OFFSET


func heal(amount: float) -> void:
	hp = minf(hp + amount, MAX_HP)


func apply_pickup(upgrade: UpgradeData) -> void:
	match upgrade.kind:
		Enums.Pickup.BONE:
			heal(upgrade.amount)
		Enums.Pickup.BARK_BOMB:
			bombs = mini(bombs + int(upgrade.amount), MAX_BOMBS)
		Enums.Pickup.SHIELD:
			has_shield = true
			Audio.play_sfx(&"shield_up")
		_:
			_upgrade_left[upgrade.kind] = upgrade.duration


func has_upgrade(kind: Enums.Pickup) -> bool:
	return _upgrade_left.get(kind, 0.0) > 0.0


func upgrade_time_left(kind: Enums.Pickup) -> float:
	return _upgrade_left.get(kind, 0.0)


func is_invulnerable() -> bool:
	return _invulnerable_left > 0.0


func _fire() -> void:
	var is_hot_dog := has_upgrade(Enums.Pickup.HOT_DOG_CANNON)
	var interval := HOT_DOG_INTERVAL if is_hot_dog else FIRE_INTERVAL
	if has_upgrade(Enums.Pickup.RAPID_FIRE):
		interval *= RAPID_FIRE_FACTOR
	_fire_cooldown = interval
	shots_fired += 1

	if has_upgrade(Enums.Pickup.SPREAD_SHOT):
		for angle in SPREAD_ANGLES:
			_launch(position + NOSE_OFFSET, angle, is_hot_dog)
	else:
		_launch(position + Vector2(-CANNON_OFFSET.x, CANNON_OFFSET.y), 0.0, is_hot_dog)
		_launch(position + CANNON_OFFSET, 0.0, is_hot_dog)

	if has_upgrade(Enums.Pickup.PUP_WINGMAN):
		_launch(_wingman.global_position + Vector2(0, -20), 0.0, is_hot_dog)

	if is_hot_dog:
		Audio.play_sfx(&"hot_dog_launch", 0.08)
	else:
		Audio.play_sfx(&"shoot", 0.05)


func _launch(at: Vector2, angle: float, is_hot_dog: bool) -> void:
	var direction := Vector2.UP.rotated(angle)
	if is_hot_dog:
		bullets.fire_hot_dog(at, direction * HOT_DOG_SPEED)
	else:
		bullets.fire_shot(at, direction * SHOT_SPEED)
