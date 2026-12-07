class_name ScratchPostFortress
extends Boss
## Stage 3 boss: Sergeant Clawson's Scratch Post Fortress. The tower rotates, carrying four turrets
## around the post; only turrets on the front side can be hit. Destroy all four and the command
## bunker on top opens up and fights back with fans and rings.

enum Stage {
	TURRETS,
	BUNKER,
}

const TURRET_ORBIT := 128.0
const TURRET_HEIGHTS: Array[float] = [-115.0, -35.0, 45.0, 120.0]
const TURRET_RADIUS := 40.0
const TURRET_HP := 50.0
const TURRET_HIT_MARGIN := 20.0
const TURRET_ALIVE_EXPORTS: Array[StringName] = [
	&"is_turret_1_alive", &"is_turret_2_alive", &"is_turret_3_alive", &"is_turret_4_alive",
]
const BUNKER := Vector2(0, -205)
const BUNKER_RADIUS := 105.0
const FIGHT_Y := 330.0
const MOVE_SPEED := 200.0
const SWAY := 260.0
const SWAY_SPEED := 0.35

const SPIN_SPEED := 0.55
const SPIN_SPEED_PER_LOSS := 0.25
const TURRET_FIRE_GAP := 1.5
const TURRET_BULLET_SPEED := 330.0
const FAN_GAP := 1.6
const FAN_COUNT := 7
const FAN_SPREAD := 1.3
const FAN_SPEED := 300.0
const RING_GAP := 2.7
const RING_COUNT := 16
const RING_SPEED := 200.0
const BASE_RING_GAP := 3.6
const BASE_RING_COUNT := 10
const NEAR_DEATH_HEALTH := 0.15

var _stage := Stage.TURRETS
var _turret_hp: Array[float] = [TURRET_HP, TURRET_HP, TURRET_HP, TURRET_HP]
var _turret_fire_left: Array[float] = [0.6, 1.0, 1.4, 1.8]
var _rotation_phase := 0.0
var _fight_time := 0.0
var _fan_left := FAN_GAP
var _ring_left := RING_GAP
var _is_phase_2 := false
var _is_near_death := false


func setup(game: Game, boss_data: BossData, stage_aggression: float) -> void:
	super.setup(game, boss_data, stage_aggression)
	# The health bar covers the turrets and the bunker together.
	max_hp = boss_data.hp + TURRET_HP * TURRET_HEIGHTS.size()
	hp = max_hp


func _fight(delta: float) -> void:
	_fight_time += delta
	var target := Vector2(HOME.x + sin(_fight_time * SWAY_SPEED) * SWAY, FIGHT_Y)
	position = position.move_toward(target, MOVE_SPEED * delta)

	var lost := 4 - _turrets_alive()
	_rotation_phase += (SPIN_SPEED + SPIN_SPEED_PER_LOSS * lost) * delta
	art.set(&"rotation_phase", _rotation_phase)

	match _stage:
		Stage.TURRETS:
			_ring_left -= delta
			if _ring_left <= 0.0:
				_ring_left = BASE_RING_GAP / aggression
				_game.enemy_bullets.ring(Enums.Shot.BULLET, position + Vector2(0, 170), BASE_RING_COUNT,
						RING_SPEED * aggression, _fight_time * 0.7)
			for i in TURRET_HEIGHTS.size():
				if _turret_hp[i] <= 0.0:
					continue
				_turret_fire_left[i] -= delta
				if _turret_fire_left[i] > 0.0:
					continue
				_turret_fire_left[i] = TURRET_FIRE_GAP / aggression
				if not _is_front(i):
					continue
				var from := _turret_position(i)
				_game.enemy_bullets.fire_at(Enums.Shot.BULLET, from, _game.player.position,
						TURRET_BULLET_SPEED * aggression)
				if lost >= 2:
					_game.enemy_bullets.fan(Enums.Shot.BULLET, from, _aim_at_player(from), 3, 0.5,
							TURRET_BULLET_SPEED * aggression * 0.85)
				Audio.play_sfx(&"enemy_shoot", 0.1)
		Stage.BUNKER:
			var from := position + BUNKER + Vector2(0, 60)
			_fan_left -= delta
			if _fan_left <= 0.0:
				_fan_left = FAN_GAP / aggression
				_game.enemy_bullets.fan(Enums.Shot.BULLET, from, _aim_at_player(from), FAN_COUNT,
						FAN_SPREAD, FAN_SPEED * aggression)
				Audio.play_sfx(&"enemy_shoot", 0.1, 0.8)
			_ring_left -= delta
			if _ring_left <= 0.0:
				_ring_left = RING_GAP / aggression
				_game.enemy_bullets.ring(Enums.Shot.HAIRBALL, position + Vector2(0, 120), RING_COUNT,
						RING_SPEED * aggression, _fight_time)


func receive_hit(amount: float, at: Vector2) -> bool:
	if not is_hittable():
		return false
	if _stage == Stage.TURRETS:
		for i in TURRET_HEIGHTS.size():
			if _turret_hp[i] <= 0.0 or not _is_front(i):
				continue
			if at.distance_to(_turret_position(i)) < TURRET_RADIUS + TURRET_HIT_MARGIN:
				_turret_hp[i] -= amount
				hp -= amount
				_flash_left = FLASH_SECONDS
				if _turret_hp[i] <= 0.0:
					_destroy_turret(i)
				return true
		return false
	if at.distance_to(position + BUNKER) < BUNKER_RADIUS + 16.0:
		return super.receive_hit(amount, at)
	return false


func hit_circles() -> PackedVector3Array:
	var circles := PackedVector3Array()
	for i in TURRET_HEIGHTS.size():
		if _turret_hp[i] > 0.0 and _is_front(i):
			var turret := _turret_position(i)
			circles.append(Vector3(turret.x, turret.y, TURRET_RADIUS))
	# Shots pass through the post (front turrets are drawn over it), so only the targets that can
	# take damage stop them: front turrets, then the bunker once it's open.
	if _stage == Stage.BUNKER:
		var bunker := position + BUNKER
		circles.append(Vector3(bunker.x, bunker.y, BUNKER_RADIUS))
	return circles


func _on_damaged() -> void:
	if not _is_near_death and health_ratio() <= NEAR_DEATH_HEALTH:
		_is_near_death = true
		barked.emit("bark.scratch_post_fortress.near_death")


func _destroy_turret(index: int) -> void:
	var at := _turret_position(index)
	art.set(TURRET_ALIVE_EXPORTS[index], false)
	_game.effects.explode(at, 90.0, Neon.ORANGE, 12)
	Audio.play_sfx(&"explosion_big", 0.1, 1.2)
	_game.shake(14.0)
	_game.add_points(800, at)
	var alive := _turrets_alive()
	if alive == 2 and not _is_phase_2:
		_is_phase_2 = true
		barked.emit("bark.scratch_post_fortress.phase_2")
	if alive == 0:
		_stage = Stage.BUNKER
		_fan_left = 1.0
		_ring_left = 2.0
		barked.emit("bark.scratch_post_fortress.phase_3")


func _turrets_alive() -> int:
	var alive := 0
	for value in _turret_hp:
		if value > 0.0:
			alive += 1
	return alive


func _turret_angle(index: int) -> float:
	return _rotation_phase + index * PI * 0.5


func _is_front(index: int) -> bool:
	return cos(_turret_angle(index)) >= 0.0


func _turret_position(index: int) -> Vector2:
	return position + Vector2(sin(_turret_angle(index)) * TURRET_ORBIT, TURRET_HEIGHTS[index])
