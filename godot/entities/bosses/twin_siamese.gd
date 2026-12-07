class_name TwinSiamese
extends Boss
## Stage 4 boss: Pix and Purr, two mirrored Siamese ships flying as one boss. They trade crossfire
## and sweeping streams. Destroy one and the other goes berserk; the boss falls when both do.

enum Attack {
	CROSSFIRE,
	SWEEP,
	REST,
}

const SHIP_COUNT := 2
## Sits a little lower than the default so the ear fins stay on screen.
const FIGHT_Y := 300.0
const SPREAD_X := 330.0
const SPREAD_SWING := 150.0
const BOB := 70.0
const ORBIT_SPEED := 0.8
const BERSERK_SPEED := 1.6
const BERSERK_CHASE := 0.6
const SHIP_RADIUS := 125.0
const CANNON := Vector2(19, 192)

const CROSSFIRE_SECONDS := 4.0
const CROSSFIRE_GAP := 0.9
const CROSSFIRE_COUNT := 3
const CROSSFIRE_SPREAD := 0.35
const SWEEP_SECONDS := 3.2
const SWEEP_GAP := 0.09
const SWEEP_ANGLE := 0.95
const REST_SECONDS := 1.0
const BULLET_SPEED_SCALE := 1.0
const BERSERK_FIRE_FACTOR := 0.55
const BERSERK_RING_GAP := 2.2
const BERSERK_RING_COUNT := 12
const NEAR_DEATH_HEALTH := 0.15

var _ship_hp: Array[float] = [0.0, 0.0]
var _ship_flash: Array[float] = [0.0, 0.0]
var _ship_offsets: Array[Vector2] = [Vector2(-SPREAD_X, 0), Vector2(SPREAD_X, 0)]
var _attack := Attack.REST
var _attack_time := 0.0
var _fire_left := 0.0
var _ring_left := BERSERK_RING_GAP
var _orbit := 0.0
var _chase_x := 0.0
var _is_berserk := false
var _is_near_death := false
var _last_was_crossfire := false

@onready var _ships: Array[Node2D] = [%Art, %Purr]


func setup(game: Game, boss_data: BossData, stage_aggression: float) -> void:
	super.setup(game, boss_data, stage_aggression)
	for i in SHIP_COUNT:
		_ship_hp[i] = boss_data.hp * 0.5


func _process(delta: float) -> void:
	for i in SHIP_COUNT:
		_ship_flash[i] = maxf(_ship_flash[i] - delta, 0.0)
		var ship := _ships[i]
		ship.position = _ship_offsets[i]
		ship.set(&"flash", 1.0 if _ship_flash[i] > 0.0 else 0.0)
		ship.set(&"damage", 1.0 - _ship_hp[i] / (data.hp * 0.5))
		ship.set(&"is_berserk", _is_berserk and _ship_hp[i] > 0.0)


func _fight(delta: float) -> void:
	position.y = move_toward(position.y, FIGHT_Y, 120.0 * delta)
	var speed := BERSERK_SPEED if _is_berserk else 1.0
	_orbit += delta * ORBIT_SPEED * speed
	for i in SHIP_COUNT:
		var side := -1.0 if i == 0 else 1.0
		_ship_offsets[i] = Vector2(side * (SPREAD_X + sin(_orbit) * SPREAD_SWING), sin(_orbit * 2.0) * BOB)
	if _is_berserk:
		# The survivor drifts toward the player's side of the screen.
		var survivor := _survivor()
		var wanted := (_game.player.position.x - HOME.x) * BERSERK_CHASE - _ship_offsets[survivor].x * 0.5
		_chase_x = move_toward(_chase_x, wanted, 260.0 * delta)
		position.x = HOME.x + _chase_x

	var fire_factor := BERSERK_FIRE_FACTOR if _is_berserk else 1.0
	_attack_time += delta
	match _attack:
		Attack.CROSSFIRE:
			_fire_left -= delta
			if _fire_left <= 0.0:
				_fire_left = CROSSFIRE_GAP * fire_factor / aggression
				for i in SHIP_COUNT:
					if _ship_hp[i] > 0.0:
						var from := _cannon(i)
						_game.enemy_bullets.fan(Enums.Shot.BULLET, from, _aim_at_player(from),
								CROSSFIRE_COUNT, CROSSFIRE_SPREAD, BULLET_SPEED * aggression)
				Audio.play_sfx(&"enemy_shoot", 0.1)
			if _attack_time >= CROSSFIRE_SECONDS:
				_start(Attack.REST)
		Attack.SWEEP:
			_fire_left -= delta
			if _fire_left <= 0.0:
				_fire_left = SWEEP_GAP * fire_factor / aggression
				var t := _attack_time / SWEEP_SECONDS
				for i in SHIP_COUNT:
					if _ship_hp[i] <= 0.0:
						continue
					# Mirrored streams that start outward and cross in the middle.
					var side := -1.0 if i == 0 else 1.0
					var angle := lerpf(SWEEP_ANGLE, -SWEEP_ANGLE, t) * -side
					_game.enemy_bullets.fire(Enums.Shot.BULLET, _cannon(i),
							Vector2.DOWN.rotated(angle) * BULLET_SPEED * 1.1 * aggression)
			if _attack_time >= SWEEP_SECONDS:
				_start(Attack.REST)
		Attack.REST:
			if _attack_time >= REST_SECONDS * fire_factor:
				_start(Attack.SWEEP if _last_was_crossfire else Attack.CROSSFIRE)

	if _is_berserk:
		_ring_left -= delta
		if _ring_left <= 0.0:
			_ring_left = BERSERK_RING_GAP / aggression
			var at := position + _ship_offsets[_survivor()] + Vector2(0, 60)
			_game.enemy_bullets.ring(Enums.Shot.BULLET, at, BERSERK_RING_COUNT, BULLET_SPEED * 0.75 * aggression, _orbit)


func _start(attack: Attack) -> void:
	if attack == Attack.CROSSFIRE:
		_last_was_crossfire = true
	elif attack == Attack.SWEEP:
		_last_was_crossfire = false
	_attack = attack
	_attack_time = 0.0
	_fire_left = 0.3


func receive_hit(amount: float, at: Vector2) -> bool:
	if not is_hittable():
		return false
	var ship := _ship_at(at)
	if ship < 0:
		return false
	_ship_hp[ship] -= amount
	_ship_flash[ship] = FLASH_SECONDS
	if _ship_hp[ship] <= 0.0:
		_destroy_ship(ship)
	return super.receive_hit(amount, at)


func hit_circles() -> PackedVector3Array:
	var circles := PackedVector3Array()
	for i in SHIP_COUNT:
		if _ship_hp[i] > 0.0:
			var center := position + _ship_offsets[i] + Vector2(0, 10)
			circles.append(Vector3(center.x, center.y, SHIP_RADIUS))
	return circles


func _on_damaged() -> void:
	if not _is_near_death and health_ratio() <= NEAR_DEATH_HEALTH:
		_is_near_death = true
		barked.emit("bark.twin_siamese.near_death")


func _destroy_ship(index: int) -> void:
	_ship_hp[index] = 0.0
	var at := position + _ship_offsets[index]
	_ships[index].visible = false
	_game.effects.explode(at, 180.0, Neon.ORANGE, 18)
	_game.effects.explode(at, 120.0, Neon.WHITE, 0)
	Audio.play_sfx(&"explosion_big")
	_game.shake(24.0)
	if not _is_berserk and _ship_hp[1 - index] > 0.0:
		_is_berserk = true
		_ring_left = 1.0
		barked.emit("bark.twin_siamese.phase_2")


func _ship_at(at: Vector2) -> int:
	var best := -1
	var best_distance := INF
	for i in SHIP_COUNT:
		if _ship_hp[i] <= 0.0:
			continue
		var distance := at.distance_to(position + _ship_offsets[i] + Vector2(0, 10))
		if distance < SHIP_RADIUS + 20.0 and distance < best_distance:
			best = i
			best_distance = distance
	return best


func _survivor() -> int:
	return 0 if _ship_hp[0] > 0.0 else 1


func _cannon(index: int) -> Vector2:
	var side := 1.0 if index == 0 else -1.0
	return position + _ship_offsets[index] + Vector2(CANNON.x * side, CANNON.y)
