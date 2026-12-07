class_name EmperorWhiskers
extends Boss
## Stage 5 final boss: Emperor Whiskers' flagship. Three phases at health thirds:
## 1) gun-port volleys and main-cannon bursts; 2) adds a tracking laser and core spirals;
## 3) armour gone, core exposed (double damage), everything faster and the ship roams.

enum Attack {
	VOLLEY,
	CANNON,
	BEAM,
	SPIRAL,
	REST,
}

enum Beam {
	AIM,
	FIRE,
}

const GUN_PORTS: Array[Vector2] = [
	Vector2(235, 40), Vector2(195, 95), Vector2(150, 140), Vector2(105, 190),
]
const MUZZLE := Vector2(0, 292)
const CORE := Vector2(0, 168)
const CORE_RADIUS := 62.0
const BODY := Vector2(0, 70)
const BODY_RADIUS := 235.0
const FIGHT_Y := 300.0
const MOVE_SPEED := 160.0
const ROAM := 380.0

const VOLLEY_SECONDS := 3.0
const VOLLEY_GAP := 0.16
const VOLLEY_SPEED := 340.0
const CANNON_BURSTS := 3
const CANNON_GAP := 0.6
const CANNON_COUNT := 3
const CANNON_SPREAD := 0.28
const CANNON_SPEED := 400.0
const SPIRAL_SECONDS := 3.5
const SPIRAL_GAP := 0.1
const SPIRAL_TURN := 0.21
const SPIRAL_SPEED := 240.0
const REST_SECONDS := 1.0

const BEAM_AIM_SECONDS := 1.1
const BEAM_FIRE_SECONDS := 1.5
const BEAM_TURN_SPEED := 0.35
const BEAM_LENGTH := 1100.0
const BEAM_HALF_WIDTH := 30.0
const BEAM_DAMAGE := 20.0

const PHASE_2_HEALTH := 0.66
const PHASE_3_HEALTH := 0.33
const NEAR_DEATH_HEALTH := 0.1
const PHASE_3_SPEED := 1.35
const CORE_DAMAGE_FACTOR := 2.0

var _phase := 1
var _attack := Attack.REST
var _beam_step := Beam.AIM
var _attack_time := 0.0
var _fire_left := 0.0
var _shots_left := 0
var _port := 0
var _spiral_angle := 0.0
var _beam_angle := 0.0
var _fight_time := 0.0
var _cycle := 0
var _is_near_death := false

@onready var _beam: Node2D = %Beam


func _begin_fight() -> void:
	_beam.visible = false
	_start(Attack.VOLLEY)


func _fight(delta: float) -> void:
	var speed := PHASE_3_SPEED if _phase >= 3 else 1.0
	_fight_time += delta
	var roam := ROAM if _phase >= 3 else ROAM * 0.4
	var target := Vector2(HOME.x + sin(_fight_time * 0.4 * speed) * roam, FIGHT_Y)
	if _attack != Attack.BEAM:
		position = position.move_toward(target, MOVE_SPEED * speed * delta)

	_attack_time += delta * speed
	_fire_left -= delta * speed
	match _attack:
		Attack.VOLLEY:
			if _fire_left <= 0.0:
				_fire_left = VOLLEY_GAP / aggression
				# Ports fire top to bottom, alternating sides.
				var side := -1.0 if _port % 2 == 0 else 1.0
				var port := GUN_PORTS[(_port / 2) % GUN_PORTS.size()]
				var from := position + Vector2(port.x * side, port.y)
				_game.enemy_bullets.fire_at(Enums.Shot.BULLET, from, _game.player.position, VOLLEY_SPEED * aggression)
				_port += 1
				Audio.play_sfx(&"enemy_shoot", 0.1)
			if _attack_time >= VOLLEY_SECONDS:
				_start(Attack.REST)
		Attack.CANNON:
			if _fire_left <= 0.0 and _shots_left > 0:
				_shots_left -= 1
				_fire_left = CANNON_GAP / aggression
				var from := position + MUZZLE
				_game.enemy_bullets.fan(Enums.Shot.HAIRBALL, from, _aim_at_player(from), CANNON_COUNT + _phase - 1,
						CANNON_SPREAD * _phase, CANNON_SPEED * aggression)
				Audio.play_sfx(&"enemy_shoot", 0.1, 0.6)
			if _shots_left <= 0 and _fire_left <= 0.0:
				_start(Attack.REST)
		Attack.SPIRAL:
			if _fire_left <= 0.0:
				_fire_left = SPIRAL_GAP / aggression
				_spiral_angle += SPIRAL_TURN
				var arms := 2 + _phase
				_game.enemy_bullets.ring(Enums.Shot.BULLET, position + CORE, arms, SPIRAL_SPEED * aggression, _spiral_angle)
				if _phase >= 3:
					_game.enemy_bullets.ring(Enums.Shot.BULLET, position + CORE, arms, SPIRAL_SPEED * 0.8 * aggression, -_spiral_angle)
			if _attack_time >= SPIRAL_SECONDS:
				_start(Attack.REST)
		Attack.BEAM:
			_update_beam(delta)
		Attack.REST:
			if _attack_time >= REST_SECONDS:
				_start(_next_attack())


func receive_hit(amount: float, at: Vector2) -> bool:
	# With the armour gone, the exposed core takes double damage.
	if _phase >= 3 and at.distance_to(position + CORE) < CORE_RADIUS + 14.0:
		return super.receive_hit(amount * CORE_DAMAGE_FACTOR, at)
	return super.receive_hit(amount, at)


func hit_circles() -> PackedVector3Array:
	var body := position + BODY
	return PackedVector3Array([Vector3(body.x, body.y, BODY_RADIUS)])


func _on_damaged() -> void:
	var health := health_ratio()
	if _phase < 2 and health <= PHASE_2_HEALTH:
		_set_phase(2)
	if _phase < 3 and health <= PHASE_3_HEALTH:
		_set_phase(3)
	if not _is_near_death and health <= NEAR_DEATH_HEALTH:
		_is_near_death = true
		barked.emit("bark.emperor_whiskers.near_death")


func _set_phase(phase: int) -> void:
	_phase = phase
	art.set(&"phase", phase)
	_game.effects.explode(position + CORE, 160.0, Neon.ORANGE, 20)
	Audio.play_sfx(&"explosion_big")
	_game.shake(20.0)
	_game.enemy_bullets.clear_all(true)
	barked.emit("bark.emperor_whiskers.phase_%d" % phase)
	_start(Attack.REST)


func _next_attack() -> Attack:
	_cycle += 1
	match _phase:
		1:
			return [Attack.VOLLEY, Attack.CANNON][_cycle % 2]
		2:
			return [Attack.VOLLEY, Attack.BEAM, Attack.SPIRAL, Attack.CANNON][_cycle % 4]
	return [Attack.SPIRAL, Attack.BEAM, Attack.VOLLEY, Attack.CANNON][_cycle % 4]


func _start(attack: Attack) -> void:
	_attack = attack
	_attack_time = 0.0
	_fire_left = 0.25
	match attack:
		Attack.CANNON:
			_shots_left = CANNON_BURSTS + (1 if _phase >= 3 else 0)
		Attack.BEAM:
			_beam_step = Beam.AIM
			_beam.visible = true
			_beam.set(&"is_firing", false)
			_beam.set(&"length", BEAM_LENGTH)
			_beam_angle = _angle_to_player()
			Audio.play_sfx(&"laser_charge")
		Attack.REST:
			_beam.visible = false


func _update_beam(delta: float) -> void:
	match _beam_step:
		Beam.AIM:
			# The warning line tracks the player, then locks.
			if _attack_time < BEAM_AIM_SECONDS * 0.7:
				_beam_angle = _angle_to_player()
			if _attack_time >= BEAM_AIM_SECONDS:
				_beam_step = Beam.FIRE
				_attack_time = 0.0
				_beam.set(&"is_firing", true)
				Audio.play_sfx(&"laser_fire")
				_game.shake(10.0)
		Beam.FIRE:
			# Sweeps slowly toward the player: keep moving to stay clear.
			var wanted := _angle_to_player()
			_beam_angle = move_toward(_beam_angle, wanted, BEAM_TURN_SPEED * delta)
			_beam.set(&"power", clampf(1.0 - _attack_time / BEAM_FIRE_SECONDS, 0.3, 1.0))
			if _is_player_in_beam():
				_game.hurt_player(BEAM_DAMAGE)
			if _attack_time >= BEAM_FIRE_SECONDS:
				_beam.set(&"is_firing", false)
				_start(Attack.REST)
	_beam.rotation = _beam_angle


## Beam angle from straight down toward the player.
func _angle_to_player() -> float:
	var to_player := _game.player.position - (position + MUZZLE)
	return Vector2.DOWN.angle_to(to_player)


func _is_player_in_beam() -> bool:
	var from := position + MUZZLE
	var direction := Vector2.DOWN.rotated(_beam_angle)
	var to_player := _game.player.position - from
	var along := to_player.dot(direction)
	if along < 0.0 or along > BEAM_LENGTH:
		return false
	return absf(to_player.cross(direction)) < BEAM_HALF_WIDTH + Player.RADIUS
