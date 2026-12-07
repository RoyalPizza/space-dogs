class_name YarnQueen
extends Boss
## Stage 2 boss: Queen Purrcilla's Yarn Queen. Her spinning core spits yarn spirals while her two
## spool arms lob yarn balls that burst into rings. Each arm can be shot off; losing one makes the
## spiral angrier. The core takes the damage that ends the fight.

const SHOULDER_X := 165.0
const SHOULDER_Y := 20.0
const SPOOL_OFFSET := Vector2(150, 55)
const ARM_RADIUS := 62.0
const ARM_HP := 55.0
const CORE := Vector2(0, 110)
const BODY_RADIUS := 175.0
const SWAY := 300.0
const SWAY_SPEED := 0.4
## She sits lower than the default so her crown stays on screen.
const FIGHT_Y := 310.0
const MOVE_SPEED := 260.0

const SPIRAL_SECONDS := 3.2
const SPIRAL_REST := 1.6
const SPIRAL_GAP := 0.11
const SPIRAL_TURN := 0.24
const SPIRAL_SPEED := 230.0
const BASE_SPIRAL_ARMS := 2
const YARN_GAP := 2.4
const YARN_SPEED := 260.0
const SPIN_RATE_CALM := 1.0
const SPIN_RATE_ANGRY := 3.0

const PHASE_2_HEALTH := 0.6
const PHASE_3_HEALTH := 0.3
const NEAR_DEATH_HEALTH := 0.12

var _arm_hp: Array[float] = [ARM_HP, ARM_HP]
var _fight_time := 0.0
var _spiral_time := 0.0
var _spiral_left := 0.0
var _spiral_angle := 0.0
var _spiral_direction := 1.0
var _yarn_left: Array[float] = [1.2, 2.4]
var _phase := 1
var _is_near_death := false


func _begin_fight() -> void:
	_spiral_time = 0.0


func _fight(delta: float) -> void:
	_fight_time += delta
	var target := Vector2(HOME.x + sin(_fight_time * SWAY_SPEED) * SWAY, FIGHT_Y + sin(_fight_time * 0.9) * 20.0)
	position = position.move_toward(target, MOVE_SPEED * delta)

	# Core spiral: bursts of spinning arms with rests between, so there are gaps to slip through.
	_spiral_time += delta
	var cycle := SPIRAL_SECONDS + SPIRAL_REST
	var is_firing := fmod(_spiral_time, cycle) < SPIRAL_SECONDS
	var anger := _arms_lost() + (1 if _phase >= 3 else 0)
	art.set(&"spin_rate", lerpf(SPIN_RATE_CALM, SPIN_RATE_ANGRY, anger / 3.0) * (1.0 if is_firing else 0.5))
	if is_firing:
		_spiral_left -= delta
		if _spiral_left <= 0.0:
			_spiral_left = SPIRAL_GAP / aggression
			_spiral_angle += SPIRAL_TURN * _spiral_direction
			var arms := BASE_SPIRAL_ARMS + anger
			_game.enemy_bullets.ring(Enums.Shot.BULLET, position + CORE, arms,
					SPIRAL_SPEED * aggression, _spiral_angle)
	elif _phase >= 3 and fmod(_spiral_time, cycle) < SPIRAL_SECONDS + delta:
		_spiral_direction = -_spiral_direction

	# Each spool arm lobs a yarn ball at the player.
	for side in 2:
		if _arm_hp[side] <= 0.0:
			continue
		_yarn_left[side] -= delta
		if _yarn_left[side] <= 0.0:
			_yarn_left[side] = YARN_GAP / aggression
			var from := _spool_position(side)
			_game.enemy_bullets.fire_at(Enums.Shot.YARN_BALL, from, _game.player.position, YARN_SPEED * aggression)
			Audio.play_sfx(&"enemy_shoot", 0.1, 0.6)


func receive_hit(amount: float, at: Vector2) -> bool:
	if not is_hittable():
		return false
	for side in 2:
		if _arm_hp[side] > 0.0 and at.distance_to(_spool_position(side)) < ARM_RADIUS + 12.0:
			_arm_hp[side] -= amount
			_flash_left = FLASH_SECONDS
			if _arm_hp[side] <= 0.0:
				_lose_arm(side)
			return true
	return super.receive_hit(amount, at)


func hit_circles() -> PackedVector3Array:
	var circles := PackedVector3Array()
	for side in 2:
		if _arm_hp[side] > 0.0:
			var spool := _spool_position(side)
			circles.append(Vector3(spool.x, spool.y, ARM_RADIUS))
	circles.append(Vector3(position.x, position.y + 20.0, BODY_RADIUS))
	return circles


func _on_damaged() -> void:
	var health := health_ratio()
	if _phase < 2 and health <= PHASE_2_HEALTH:
		_phase = 2
		barked.emit("bark.yarn_queen.phase_2")
	if _phase < 3 and health <= PHASE_3_HEALTH:
		_phase = 3
		barked.emit("bark.yarn_queen.phase_3")
	if not _is_near_death and health <= NEAR_DEATH_HEALTH:
		_is_near_death = true
		barked.emit("bark.yarn_queen.near_death")


func _lose_arm(side: int) -> void:
	var at := _spool_position(side)
	art.set(&"has_left_arm" if side == 0 else &"has_right_arm", false)
	_game.effects.explode(at, 110.0, Neon.MAGENTA, 14)
	Audio.play_sfx(&"explosion_big", 0.1)
	_game.shake(18.0)
	_game.add_points(1000, at)
	# Losing an arm hurts her pride and her hull.
	hp = maxf(hp - max_hp * 0.08, 1.0)


func _arms_lost() -> int:
	var lost := 0
	for side in 2:
		if _arm_hp[side] <= 0.0:
			lost += 1
	return lost


## Spool position for arm 0 (left) or 1 (right), in global space.
func _spool_position(side: int) -> Vector2:
	var direction := -1.0 if side == 0 else 1.0
	var shoulder := Vector2(SHOULDER_X * direction, SHOULDER_Y)
	return position + shoulder + Vector2(SPOOL_OFFSET.x * direction, SPOOL_OFFSET.y)
