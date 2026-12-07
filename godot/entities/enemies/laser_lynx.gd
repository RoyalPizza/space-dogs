class_name LaserLynx
extends Enemy
## Laser Lynx: leaves the formation, parks above the player, shows a warning line while it charges,
## then fires a beam straight down. The beam only hurts if the player stays in the marked lane.

enum Attack {
	MOVING,
	CHARGING,
	FIRING,
	COOLING,
}

const PARK_HEIGHT := 330.0
const MOVE_SPEED := 520.0
const CHARGE_SECONDS := 1.05
const FIRE_SECONDS := 0.8
const COOL_SECONDS := 0.35
const MUZZLE := Vector2(0, 52)
const BEAM_DAMAGE := 22.0
## Extra reach either side of the drawn beam, so near misses feel fair.
const BEAM_MARGIN := -4.0

var _attack := Attack.MOVING
var _attack_left := 0.0
var _park := Vector2.ZERO

@onready var _beam: Node2D = %Beam


func _ready() -> void:
	super._ready()
	_beam.visible = false


func _begin_dive() -> void:
	_attack = Attack.MOVING
	_park = Vector2(clampf(_game.player.position.x, 120.0, 1800.0), PARK_HEIGHT + Rng.randf_range(-40.0, 40.0))


func _dive(delta: float) -> void:
	match _attack:
		Attack.MOVING:
			rotation = lerp_angle(rotation, 0.0, minf(delta * 8.0, 1.0))
			if _move_to(_park, MOVE_SPEED, delta):
				rotation = 0.0
				_attack = Attack.CHARGING
				_attack_left = CHARGE_SECONDS / sqrt(aggression)
				_beam.visible = true
				_beam.set(&"is_firing", false)
				_beam.set(&"length", 1140.0 - position.y)
				Audio.play_sfx(&"laser_charge")
		Attack.CHARGING:
			_attack_left -= delta
			if _attack_left <= 0.0:
				_attack = Attack.FIRING
				_attack_left = FIRE_SECONDS
				_beam.set(&"is_firing", true)
				Audio.play_sfx(&"laser_fire")
		Attack.FIRING:
			_attack_left -= delta
			var player := _game.player
			var reach := LaserBeamArt.BEAM_WIDTH * 0.5 + Player.RADIUS + BEAM_MARGIN
			if player.is_alive and absf(player.position.x - position.x) < reach and player.position.y > position.y:
				_game.hurt_player(BEAM_DAMAGE)
			if _attack_left <= 0.0:
				_attack = Attack.COOLING
				_attack_left = COOL_SECONDS
				_beam.visible = false
		Attack.COOLING:
			_attack_left -= delta
			if _attack_left <= 0.0:
				state = State.RETURNING


func _process(delta: float) -> void:
	super._process(delta)
	var charge := 0.0
	if state == State.DIVING:
		match _attack:
			Attack.CHARGING:
				charge = 1.0 - _attack_left / (CHARGE_SECONDS / sqrt(aggression))
			Attack.FIRING:
				charge = 1.0
	art.set(&"charge", charge)
	if state != State.DIVING:
		_beam.visible = false


func die() -> void:
	_beam.visible = false
	super.die()
