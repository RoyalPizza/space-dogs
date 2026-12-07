class_name YarnBomber
extends Enemy
## Yarn Bomber: drops to bombing height, cruises slowly across the screen dropping yarn balls that
## burst into rings of bullets, then flies back to the formation.

const BOMB_HEIGHT := 380.0
const CRUISE_MARGIN := 180.0
const CRUISE_POINTS := 40
const DROP_INTERVAL := 1.3
const RELOAD_SPEED := 1.2
const YARN_SPEED := 170.0

var _drop_left := 0.0
var _load := 1.0


func _begin_dive() -> void:
	var side := -1.0 if position.x > 960.0 else 1.0
	var start := Vector2(960.0 - side * (960.0 - CRUISE_MARGIN), BOMB_HEIGHT)
	var end := Vector2(960.0 + side * (960.0 - CRUISE_MARGIN), BOMB_HEIGHT)
	_path = Formation.bezier(position, position + Vector2(0, 160), start + Vector2(0, -200), start)
	for i in range(1, CRUISE_POINTS + 1):
		var t := float(i) / CRUISE_POINTS
		_path.append(start.lerp(end, t) + Vector2(0, sin(t * TAU) * 40.0))
	_path_index = 0
	_path_speed = data.speed
	_drop_left = DROP_INTERVAL * 0.6 / aggression


func _dive(delta: float) -> void:
	_load = minf(_load + RELOAD_SPEED * delta, 1.0)
	if position.y >= BOMB_HEIGHT - 20.0:
		_drop_left -= delta
		if _drop_left <= 0.0:
			_drop_left = DROP_INTERVAL / aggression
			_load = 0.0
			_game.enemy_bullets.fire(Enums.Shot.YARN_BALL, position + Vector2(0, 40), Vector2(0, YARN_SPEED * aggression))
			Audio.play_sfx(&"enemy_shoot", 0.1, 0.7)
	if _follow_path(delta):
		state = State.RETURNING


func _process(delta: float) -> void:
	super._process(delta)
	art.set(&"load_amount", _load)
