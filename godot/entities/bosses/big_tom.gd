class_name BigTom
extends Boss
## Stage 1 boss: Big Tom's cat-head warship. Drifts side to side firing spread shots from its
## mouth, and lunges down to swipe its paws across the player. Below half health it adds bullet
## rings between attacks.

enum Attack {
	SPREAD,
	SWIPE,
	BARRAGE,
}

enum Swipe {
	AIM,
	WIND_UP,
	LUNGE,
	RECOVER,
}

const DRIFT := 430.0
const DRIFT_SPEED := 0.55
const MOUTH := Vector2(0, 150)
const SPREAD_VOLLEYS := 3
const SPREAD_GAP := 0.5
const SPREAD_COUNT := 5
const SPREAD_ANGLE := 0.9
const SPREAD_SPEED := 330.0
const ATTACK_PAUSE := 1.1
const RING_COUNT := 14
const RINGS := 3
const RING_GAP := 0.55
const RING_SPEED := 230.0

const SHOULDER := Vector2(225, 70)
const ARM_LENGTH := 210.0
const ARM_REST_ANGLE := deg_to_rad(48.0)
const PAW_RADIUS := 62.0
const PAW_DAMAGE := 25.0
const AIM_SECONDS := 0.7
const WIND_UP_SECONDS := 0.8
const LUNGE_SECONDS := 0.55
const RECOVER_SECONDS := 1.1
const LUNGE_Y := 570.0
const WIND_UP_SWING := -0.9
const SWIPE_SWING := 1.3
const AIM_SPEED := 900.0
const MIN_X := 340.0
const MAX_X := 1580.0

const PHASE_2_HEALTH := 0.5
const NEAR_DEATH_HEALTH := 0.15
const HEAD_CENTER := Vector2(0, 40)
const HEAD_RADIUS := 200.0

var _attack := Attack.SPREAD
var _swipe := Swipe.AIM
var _attack_time := 0.0
var _shots_left := 0
var _shot_left := 0.0
var _pause_left := 0.0
var _fight_time := 0.0
var _drift_center := HOME.x
var _swipe_from := Vector2.ZERO
var _swipe_target_x := HOME.x
var _swing := 0.0
var _is_phase_2 := false
var _is_near_death := false
var _has_paw_hit := false


func _begin_fight() -> void:
	_start_attack(Attack.SPREAD)


func _fight(delta: float) -> void:
	_fight_time += delta
	_attack_time += delta
	if _pause_left > 0.0:
		_pause_left -= delta
		_drift(delta)
		_set_mouth(0.25, delta)
		_set_paws(0.0, delta)
		if _pause_left <= 0.0:
			_start_attack(_next_attack())
		return

	match _attack:
		Attack.SPREAD:
			_drift(delta)
			_set_mouth(0.9, delta)
			_set_paws(0.0, delta)
			_shot_left -= delta
			if _shot_left <= 0.0 and _shots_left > 0:
				_shots_left -= 1
				_shot_left = SPREAD_GAP / aggression
				var from := position + MOUTH
				_game.enemy_bullets.fan(Enums.Shot.BULLET, from, _aim_at_player(from), SPREAD_COUNT,
						SPREAD_ANGLE, SPREAD_SPEED * aggression)
				Audio.play_sfx(&"enemy_shoot", 0.1, 0.8)
			if _shots_left <= 0 and _shot_left <= 0.0:
				_pause_left = ATTACK_PAUSE
		Attack.BARRAGE:
			_drift(delta)
			_set_mouth(1.0, delta)
			_shot_left -= delta
			if _shot_left <= 0.0 and _shots_left > 0:
				_shots_left -= 1
				_shot_left = RING_GAP / aggression
				var offset := _shots_left * PI / RING_COUNT
				_game.enemy_bullets.ring(Enums.Shot.BULLET, position + MOUTH, RING_COUNT,
						RING_SPEED * aggression, offset)
				Audio.play_sfx(&"enemy_shoot", 0.1, 0.7)
			if _shots_left <= 0 and _shot_left <= 0.0:
				_pause_left = ATTACK_PAUSE
		Attack.SWIPE:
			_update_swipe(delta)


func _on_damaged() -> void:
	var health := health_ratio()
	if not _is_phase_2 and health <= PHASE_2_HEALTH:
		_is_phase_2 = true
		barked.emit("bark.big_tom.phase_2")
	if not _is_near_death and health <= NEAR_DEATH_HEALTH:
		_is_near_death = true
		barked.emit("bark.big_tom.near_death")


func hit_circles() -> PackedVector3Array:
	var head := position + HEAD_CENTER
	return PackedVector3Array([Vector3(head.x, head.y, HEAD_RADIUS)])


func _next_attack() -> Attack:
	match _attack:
		Attack.SPREAD:
			return Attack.SWIPE
		Attack.SWIPE:
			return Attack.BARRAGE if _is_phase_2 else Attack.SPREAD
	return Attack.SPREAD


func _start_attack(attack: Attack) -> void:
	_attack = attack
	_attack_time = 0.0
	match attack:
		Attack.SPREAD:
			_shots_left = SPREAD_VOLLEYS + (1 if _is_phase_2 else 0)
			_shot_left = 0.4
		Attack.BARRAGE:
			_shots_left = RINGS
			_shot_left = 0.3
		Attack.SWIPE:
			_swipe = Swipe.AIM
			_swipe_from = position
			_has_paw_hit = false


func _update_swipe(delta: float) -> void:
	match _swipe:
		Swipe.AIM:
			# Slide over the player and roar.
			_swipe_target_x = clampf(_game.player.position.x, MIN_X, MAX_X)
			position.x = move_toward(position.x, _swipe_target_x, AIM_SPEED * delta)
			position.y = move_toward(position.y, HOME.y, AIM_SPEED * delta)
			_set_mouth(0.6, delta)
			if _attack_time >= AIM_SECONDS:
				_swipe = Swipe.WIND_UP
				_attack_time = 0.0
				_swipe_from = position
		Swipe.WIND_UP:
			# Paws rise high and shake: the telegraph.
			var t := minf(_attack_time / WIND_UP_SECONDS, 1.0)
			_swing = lerpf(0.0, WIND_UP_SWING, t)
			position = _swipe_from + Vector2(sin(_attack_time * 50.0) * 4.0, -40.0 * t)
			_set_mouth(1.0, delta)
			if t >= 1.0:
				_swipe = Swipe.LUNGE
				_attack_time = 0.0
				_swipe_from = position
				Audio.play_sfx(&"laser_fire", 0.05, 1.6)
		Swipe.LUNGE:
			var t := minf(_attack_time / LUNGE_SECONDS, 1.0)
			var eased := 1.0 - pow(1.0 - t, 3.0)
			position.y = lerpf(_swipe_from.y, LUNGE_Y, eased)
			_swing = lerpf(WIND_UP_SWING, SWIPE_SWING, eased)
			_check_paws()
			if t >= 1.0:
				_swipe = Swipe.RECOVER
				_attack_time = 0.0
				_swipe_from = position
				_game.shake(12.0)
		Swipe.RECOVER:
			var t := minf(_attack_time / RECOVER_SECONDS, 1.0)
			position.y = lerpf(_swipe_from.y, HOME.y, t * t * (3.0 - 2.0 * t))
			_swing = lerpf(SWIPE_SWING, 0.0, t)
			_set_mouth(0.3, delta)
			if t < 0.4:
				_check_paws()
			if t >= 1.0:
				_drift_center = position.x - sin(_fight_time * DRIFT_SPEED) * DRIFT
				_pause_left = ATTACK_PAUSE
	_apply_swing()


func _check_paws() -> void:
	if _has_paw_hit:
		return
	for side: float in [-1.0, 1.0]:
		var paw := _paw_position(side)
		if paw.distance_to(_game.player.position) < PAW_RADIUS + Player.RADIUS:
			_game.hurt_player(PAW_DAMAGE)
			_has_paw_hit = true
			return


func _paw_position(side: float) -> Vector2:
	var shoulder := Vector2(SHOULDER.x * side, SHOULDER.y)
	var angle := (ARM_REST_ANGLE - _swing) * side
	return position + shoulder + Vector2(sin(angle), cos(angle)) * ARM_LENGTH


func _drift(delta: float) -> void:
	var target := Vector2(clampf(_drift_center + sin(_fight_time * DRIFT_SPEED) * DRIFT, MIN_X, MAX_X), HOME.y)
	position = position.move_toward(target, 400.0 * delta)


func _set_mouth(target: float, delta: float) -> void:
	var mouth: float = art.get(&"mouth_open")
	art.set(&"mouth_open", move_toward(mouth, target, delta * 3.0))


func _set_paws(target: float, delta: float) -> void:
	_swing = move_toward(_swing, target, delta * 2.0)
	_apply_swing()


func _apply_swing() -> void:
	art.set(&"left_paw_angle", _swing)
	art.set(&"right_paw_angle", _swing)
