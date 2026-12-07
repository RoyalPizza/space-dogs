extends Node
## Test autopilot: plays Space Dogs through real input actions only (the game doesn't know it's
## here). Dodges enemy bullets and divers, lines up under targets, holds fire, bombs when swarmed,
## and advances boss comms by tapping fire. Debug only; added by Cheats with --autopilot.
##
## Pass: the run reaches the victory screen. Fail: game over, a logged error, a soft-lock (no
## progress for SOFT_LOCK_SECONDS of game time) or the time limit. Writes
## build/test_results/<stamp>/autopilot.md + .json and quits with exit code 0 or 1.
##   godot_console --headless --path godot -- --stage 1 --god --autopilot --timescale 6

const REPORT := preload("res://tests/common/test_report.gd")
const ERROR_COUNTER := preload("res://tests/common/error_counter.gd")

const SOFT_LOCK_SECONDS := 60.0
## Whole-run limit in game seconds.
const TIME_LIMIT := 1800.0
const SAFE_Y := 960.0
const BULLET_DANGER := 210.0
const DIVER_DANGER := 260.0
const BULLET_WEIGHT := 2.4
const DIVER_WEIGHT := 3.2
const STEER_DISTANCE := 140.0
const DEAD_ZONE := 0.12
const STRENGTH_STEPS := 4.0
const BOMB_THREATS := 7
const FIRE_TAP_SECONDS := 0.12
const TALK_SKIP_SECONDS := 20.0
const HEALTH_BUCKETS := 20.0
const MOVE_ACTIONS: Array[StringName] = [&"move_left", &"move_right", &"move_up", &"move_down"]

var _report := REPORT.new("autopilot")
var _errors := ERROR_COUNTER.new()
var _game: Game = null
var _bullet_nodes: Array[Node2D] = []
var _game_time := 0.0
var _progress := ""
var _since_progress := 0.0
var _stage := 0
var _stage_started := 0.0
var _stage_seconds: Dictionary[int, float] = {}
var _strengths: Dictionary[StringName, float] = {}
var _is_fire_down := false
var _fire_tap_left := 0.0
var _is_bomb_down := false
var _bombs_used := 0
var _has_skipped_talk := false
var _is_done := false


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	OS.add_logger(_errors)
	for action in MOVE_ACTIONS:
		_strengths[action] = 0.0
	_report.note("seed %d, timescale %.1f, god %s" % [Rng.seed_value, Cheats.timescale, Cheats.is_god])


func _physics_process(delta: float) -> void:
	if _is_done:
		return
	_game_time += delta
	if _game_time > TIME_LIMIT:
		_end(false, "time limit %.0f s reached" % TIME_LIMIT)
		return
	if _errors.error_count() > 0:
		_end(false, "error logged: %s" % _errors.snapshot_errors()[0])
		return

	if _game == null or not is_instance_valid(_game) or not _game.is_inside_tree():
		_game = _find_game(get_tree().root)
		if _game == null:
			return
		_game.change_requested.connect(_on_change_requested)
		_bullet_nodes.clear()
		for child in _game.enemy_bullets.get_children():
			if child is Node2D:
				_bullet_nodes.append(child)

	_track_progress(delta)
	if _is_done:
		return
	_steer()
	_fire(delta)


func _track_progress(delta: float) -> void:
	var director := _game.director
	if _game.stage_number != _stage:
		if _stage > 0:
			_stage_seconds[_stage] = _game_time - _stage_started
		_stage = _game.stage_number
		_stage_started = _game_time
		_has_skipped_talk = false

	var alive := 0
	for enemy in director.enemies:
		if enemy.is_alive():
			alive += 1
	var boss_health := 0
	if director.boss != null and is_instance_valid(director.boss):
		boss_health = int(director.boss.health_ratio() * HEALTH_BUCKETS)
	var progress := "%d:%s:%d:%d:%d" % [_stage, StageDirector.Step.keys()[director.step],
			director.wave_index, alive, boss_health]
	if progress != _progress:
		_progress = progress
		_since_progress = 0.0
	else:
		_since_progress += delta
		if _since_progress > SOFT_LOCK_SECONDS:
			_end(false, "soft-lock: no progress for %.0f s at %s" % [SOFT_LOCK_SECONDS, progress])


func _steer() -> void:
	var player := _game.player
	if not player.is_alive:
		_set_move(Vector2.ZERO)
		return

	var at := player.position
	var desired := Vector2((_target_x() - at.x) / STEER_DISTANCE, (SAFE_Y - at.y) / STEER_DISTANCE)
	var threats := 0
	for node in _bullet_nodes:
		if not node.visible or node.position.y > at.y + 40.0:
			continue
		var away := at - node.position
		var distance := away.length()
		if distance < BULLET_DANGER:
			threats += 1
			desired += away / maxf(distance, 1.0) * (1.0 - distance / BULLET_DANGER) * BULLET_WEIGHT
	for enemy in _game.director.enemies:
		if not enemy.is_hittable() or not (enemy.is_diving() or enemy.position.y > at.y - 400.0):
			continue
		var away := at - enemy.position
		var distance := away.length()
		if distance < DIVER_DANGER:
			threats += 1
			desired += away / maxf(distance, 1.0) * (1.0 - distance / DIVER_DANGER) * DIVER_WEIGHT
	_set_move(desired.limit_length(1.0))

	if _is_bomb_down:
		_send(&"bomb", false, 1.0)
		_is_bomb_down = false
	elif threats >= BOMB_THREATS and player.bombs > 0:
		_send(&"bomb", true, 1.0)
		_is_bomb_down = true
		_bombs_used += 1


## Holds fire during play; taps it during the boss talk (to advance lines), and skips a talk that
## runs too long with pause.
func _fire(delta: float) -> void:
	var director := _game.director
	if director.step == StageDirector.Step.BOSS_TALK:
		_fire_tap_left -= delta
		if _fire_tap_left <= 0.0:
			_fire_tap_left = FIRE_TAP_SECONDS
			_set_fire(not _is_fire_down)
		if director.step_time() > TALK_SKIP_SECONDS and not _has_skipped_talk:
			_has_skipped_talk = true
			_report.note("stage %d: talk skipped after %.0f s" % [_stage, TALK_SKIP_SECONDS])
			_send(&"pause", true, 1.0)
			_send(&"pause", false, 1.0)
		return
	_set_fire(true)


## Lowest enemy still up (closest to the player), else the boss's first hit circle (bosses list
## their weak points first), else the middle.
func _target_x() -> float:
	var best_y := -INF
	var best_x := 960.0
	for enemy in _game.director.enemies:
		if enemy.is_hittable() and not enemy.is_diving() and enemy.position.y > best_y:
			best_y = enemy.position.y
			best_x = enemy.position.x
	if best_y > -INF:
		return best_x
	var boss := _game.director.boss
	if boss != null and is_instance_valid(boss) and boss.is_inside_tree() and boss.is_hittable():
		var circles := boss.hit_circles()
		if not circles.is_empty():
			return circles[0].x
	return 960.0


func _set_move(direction: Vector2) -> void:
	_set_axis(&"move_left", &"move_right", direction.x)
	_set_axis(&"move_up", &"move_down", direction.y)


func _set_axis(negative: StringName, positive: StringName, value: float) -> void:
	var amount := snappedf(absf(value), 1.0 / STRENGTH_STEPS) if absf(value) > DEAD_ZONE else 0.0
	_set_strength(negative, amount if value < 0.0 else 0.0)
	_set_strength(positive, amount if value > 0.0 else 0.0)


func _set_strength(action: StringName, strength: float) -> void:
	if is_equal_approx(_strengths[action], strength):
		return
	_strengths[action] = strength
	_send(action, strength > 0.0, maxf(strength, 0.0))


func _set_fire(is_down: bool) -> void:
	if is_down == _is_fire_down:
		return
	_is_fire_down = is_down
	_send(&"fire", is_down, 1.0)


## Sends a real input event, so both polling and event handlers see it.
func _send(action: StringName, is_pressed: bool, strength: float) -> void:
	var event := InputEventAction.new()
	event.action = action
	event.pressed = is_pressed
	event.strength = strength
	Input.parse_input_event(event)


func _on_change_requested(screen: Enums.Screen) -> void:
	match screen:
		Enums.Screen.VICTORY:
			_end(true, "victory")
		Enums.Screen.GAME_OVER:
			_end(false, "game over on stage %d" % _stage)
		_:
			_end(false, "left the game for screen %s" % Enums.Screen.keys()[screen])


func _end(is_victory: bool, reason: String) -> void:
	if _is_done:
		return
	_is_done = true
	if _stage > 0 and not _stage_seconds.has(_stage):
		_stage_seconds[_stage] = _game_time - _stage_started
	for action in MOVE_ACTIONS:
		_send(action, false, 0.0)
	_send(&"fire", false, 0.0)

	_report.check("run ends in victory", is_victory, reason)
	_report.check("no errors logged", _errors.error_count() == 0, " | ".join(_errors.snapshot_errors()))
	for stage: int in _stage_seconds:
		_report.note("stage %d: %.0f s game time" % [stage, _stage_seconds[stage]])
	_report.note("total %.0f s game time, score %d, bombs used %d" % [
		_game_time, _game.score if _game != null and is_instance_valid(_game) else 0, _bombs_used,
	])
	_report.note("repro: godot --path godot -- --stage %d --seed %d --timescale %.1f%s --autopilot" % [
		maxi(Cheats.start_stage, 1), Rng.seed_value, Cheats.timescale, " --god" if Cheats.is_god else "",
	])
	for warning in _errors.snapshot_warnings():
		_report.note("warning: %s" % warning)
	_report.write({"game_seconds": _game_time, "reason": reason})
	get_tree().quit(0 if _report.is_ok() else 1)


func _find_game(node: Node) -> Game:
	if node is Game:
		return node
	for child in node.get_children():
		var found := _find_game(child)
		if found != null:
			return found
	return null
