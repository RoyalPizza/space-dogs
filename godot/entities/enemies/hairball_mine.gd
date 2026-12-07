class_name HairballMine
extends Enemy
## Hairball Mine: drifts down with a lazy sway and never joins the formation. After a few seconds
## it swells up and pops into a ring of bullets; shooting it early pops it too. If it drifts off the
## bottom it just goes away.

const FUSE_SECONDS := 4.0
## Starts swelling this long before it pops.
const SWELL_SECONDS := 1.3
const SWAY := 60.0
const SWAY_SPEED := 1.4
const RING_COUNT := 12
const RING_SPEED := 230.0
const BOTTOM := 1140.0

var _age := 0.0
var _origin_x := 0.0
var _phase := 0.0


func _physics_process(delta: float) -> void:
	_flash_left = maxf(_flash_left - delta, 0.0)
	match state:
		State.WAITING:
			state = State.DIVING
			visible = true
			_origin_x = position.x
			_phase = Rng.randf() * TAU
		State.DIVING:
			_age += delta
			position.y += data.speed * aggression * delta
			position.x = _origin_x + sin(_age * SWAY_SPEED + _phase) * SWAY
			rotation += delta * 0.8
			if _age >= FUSE_SECONDS:
				_pop()
				_game.effects.explode(position, 50.0, Neon.YELLOW, 4)
				Audio.play_sfx(&"explosion_small", 0.1, 1.3)
				super.die()
			elif position.y > BOTTOM:
				retire()


func _process(delta: float) -> void:
	super._process(delta)
	art.set(&"swell", clampf((_age - (FUSE_SECONDS - SWELL_SECONDS)) / SWELL_SECONDS, 0.0, 1.0))


func start_dive() -> void:
	pass


func can_dive() -> bool:
	return false


func die() -> void:
	_pop()
	super.die()


## Leaves quietly: no points, no explosion.
func retire() -> void:
	state = State.DEAD
	visible = false


func _pop() -> void:
	_game.enemy_bullets.ring(Enums.Shot.HAIRBALL, position, RING_COUNT, RING_SPEED * aggression, Rng.randf() * TAU)
