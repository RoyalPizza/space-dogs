class_name Boss
extends Node2D
## Base for the five bosses. Flies in, waits through the comms talk, fights, and dies in a chain of
## explosions. Each boss script overrides [method _fight] and its hit areas.

signal defeated
## A short mid-fight line for the comms panel (translation key).
signal barked(key: String)

enum State {
	ENTERING,
	HOLDING,
	FIGHTING,
	DYING,
	DEAD,
}

const HOME := Vector2(960, 250)
const ENTER_FROM := Vector2(960, -420)
const ENTER_SECONDS := 2.6
const FLASH_SECONDS := 0.06
const DEATH_SECONDS := 2.8
const DEATH_BLAST_INTERVAL := 0.12
const BULLET_SPEED := 340.0

var data: BossData = null
var hp := 1.0
var max_hp := 1.0
var state := State.ENTERING
var aggression := 1.0

var _game: Game = null
var _time_in_state := 0.0
var _flash_left := 0.0
var _blast_left := 0.0

@onready var art: Node2D = %Art


func setup(game: Game, boss_data: BossData, stage_aggression: float) -> void:
	_game = game
	data = boss_data
	hp = data.hp
	max_hp = data.hp
	aggression = stage_aggression
	position = ENTER_FROM
	state = State.ENTERING


func _physics_process(delta: float) -> void:
	_time_in_state += delta
	_flash_left = maxf(_flash_left - delta, 0.0)
	match state:
		State.ENTERING:
			var t := minf(_time_in_state / ENTER_SECONDS, 1.0)
			position = ENTER_FROM.lerp(HOME, 1.0 - pow(1.0 - t, 3.0))
			if t >= 1.0:
				_set_state(State.HOLDING)
		State.HOLDING:
			position = HOME + Vector2(0, sin(_time_in_state * 1.5) * 8.0)
		State.FIGHTING:
			_fight(delta)
		State.DYING:
			_dying(delta)


func _process(_delta: float) -> void:
	art.set(&"flash", 1.0 if _flash_left > 0.0 else 0.0)
	art.set(&"damage", 1.0 - health_ratio())


## Has it finished flying in and is it waiting for the fight to start?
func is_ready_to_fight() -> bool:
	return state == State.HOLDING


func begin_fight() -> void:
	_set_state(State.FIGHTING)
	_begin_fight()


func is_hittable() -> bool:
	return state == State.FIGHTING


func health_ratio() -> float:
	return clampf(hp / max_hp, 0.0, 1.0)


func is_dead() -> bool:
	return state == State.DEAD


## Applies damage from a hit at [param at]. Returns false if blocked (armour, a shield).
func receive_hit(amount: float, _at: Vector2) -> bool:
	if not is_hittable():
		return false
	hp -= amount
	_flash_left = FLASH_SECONDS
	_on_damaged()
	if hp <= 0.0:
		hp = 0.0
		_set_state(State.DYING)
		_game.on_boss_dying(self)
	return true


## Hit circles in global space: x, y, radius. Override per boss.
func hit_circles() -> PackedVector3Array:
	return PackedVector3Array([Vector3(position.x, position.y, 160.0)])


# -- For boss scripts to override or use -------------------------------------------------------


func _begin_fight() -> void:
	pass


## Called every physics frame during the fight.
func _fight(_delta: float) -> void:
	pass


## Called after every hit that did damage (phase changes, barks).
func _on_damaged() -> void:
	pass


func _dying(delta: float) -> void:
	_blast_left -= delta
	position += Vector2(sin(_time_in_state * 40.0) * 3.0, 14.0 * delta)
	if _blast_left <= 0.0:
		_blast_left = DEATH_BLAST_INTERVAL
		var spread := Vector2(Rng.randf_range(-220, 220), Rng.randf_range(-140, 140))
		_game.effects.explode(position + spread, Rng.randf_range(50, 110), Neon.ORANGE, 5)
		Audio.play_sfx(&"explosion_small", 0.15)
		_game.shake(10.0)
	if _time_in_state >= DEATH_SECONDS:
		_game.effects.explode(position, 260.0, Neon.WHITE, 24)
		_game.effects.explode(position, 180.0, Neon.ORANGE, 0)
		Audio.play_sfx(&"explosion_big")
		_game.shake(40.0)
		visible = false
		_set_state(State.DEAD)
		defeated.emit()


func _set_state(new_state: State) -> void:
	state = new_state
	_time_in_state = 0.0


func _aim_at_player(from: Vector2) -> Vector2:
	return (_game.player.position - from).normalized()
