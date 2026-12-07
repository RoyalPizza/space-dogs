class_name SphynxGuard
extends Enemy
## Sphynx Guard: carries a front energy shield that blocks shots from below. The shield flickers
## a warning and drops for a couple of seconds on a cycle; shots from the side always get through.
## Dives slowly and fires fans of bullets.

enum Shield {
	UP,
	FLICKER,
	DOWN,
}

const UP_SECONDS := 3.4
const FLICKER_SECONDS := 0.7
const DOWN_SECONDS := 2.0
## How wide the shield covers, from straight ahead (radians either side).
const COVER_ANGLE := 1.0
const SHIELD_FLARE_DECAY := 4.0
const FAN_COUNT := 5
const FAN_SPREAD := 0.9
const FAN_SPEED := 300.0
const STOP_HEIGHT := 470.0

var _shield := Shield.UP
var _shield_left := UP_SECONDS
var _shield_flare := 0.0


func _ready() -> void:
	super._ready()
	_shield_left = Rng.randf_range(0.5, UP_SECONDS)


func _physics_process(delta: float) -> void:
	super._physics_process(delta)
	_shield_flare = maxf(_shield_flare - SHIELD_FLARE_DECAY * delta, 0.0)
	_shield_left -= delta
	if _shield_left <= 0.0:
		match _shield:
			Shield.UP:
				_shield = Shield.FLICKER
				_shield_left = FLICKER_SECONDS
			Shield.FLICKER:
				_shield = Shield.DOWN
				_shield_left = DOWN_SECONDS
			Shield.DOWN:
				_shield = Shield.UP
				_shield_left = UP_SECONDS


func _process(delta: float) -> void:
	super._process(delta)
	var is_visible_up := _shield == Shield.UP or (_shield == Shield.FLICKER and fmod(_shield_left, 0.16) > 0.08)
	art.set(&"is_shield_up", is_visible_up)
	art.set(&"shield_hit", _shield_flare)


func receive_hit(amount: float, at: Vector2) -> bool:
	if _shield != Shield.DOWN:
		# The shield faces the ship's "down" (its front).
		var front := Vector2.DOWN.rotated(rotation)
		var from := (at - position).normalized()
		if from.angle_to(front) > -COVER_ANGLE and from.angle_to(front) < COVER_ANGLE:
			_shield_flare = 1.0
			return false
	return super.receive_hit(amount, at)


func _begin_dive() -> void:
	var target := _game.player.position
	var stop := Vector2(clampf(lerpf(position.x, target.x, 0.5), 200.0, 1720.0), STOP_HEIGHT)
	_path = Formation.bezier(position, position + Vector2(0, 120), stop + Vector2(0, -160), stop)
	var exit := Formation.bezier(stop, stop + Vector2(0, 140), Vector2(target.x, target.y - 80), Vector2(target.x, 1220))
	_path.append_array(exit.slice(1))
	_path_index = 0
	_path_speed = data.speed
	_fire_left = 0.4


func _dive(delta: float) -> void:
	_fire_left -= delta
	if _fire_left <= 0.0 and position.y < _game.player.position.y - 200.0:
		_fire_left = data.fire_interval / aggression
		var direction := (_game.player.position - position).normalized()
		_game.enemy_bullets.fan(Enums.Shot.BULLET, position + Vector2(0, 30), direction, FAN_COUNT,
				FAN_SPREAD, FAN_SPEED * aggression)
		Audio.play_sfx(&"enemy_shoot", 0.1, 0.85)
	if _follow_path(delta):
		_return_from_top()
