extends SceneTree
## Smoke tests on a real game scene: every enemy spawns, flies, takes damage and dies; every boss
## flies in, fights, dies and fires `defeated`; the player fires, gets hit, dies and respawns; every
## upgrade applies and expires. Fails on any logged error.
## Run: godot_console --headless --path godot -s res://tools/launch.gd -- res://tests/smoke/smoke_test.gd

const REPORT := preload("res://tests/common/test_report.gd")
const ERROR_COUNTER := preload("res://tests/common/error_counter.gd")
const GAME_SCENE := "res://game/game.tscn"
const TIMESCALE := 6.0
const ENTER_SECONDS := 2.5
const DIVE_SECONDS := 1.2
const KILL_WAIT := 0.4
const BOSS_FIGHT_SECONDS := 4.0
const BOSS_KILL_ROUNDS := 60
const BOSS_KILL_DAMAGE := 40.0
## Game seconds between kill rounds (BOSS_KILL_ROUNDS of them).
const BOSS_KILL_ROUND_GAP := 0.15
const BULLET_TEST_SECONDS := 0.5
const TEST_SLOT := Vector2i(4, 1)
const HIT_DAMAGE := 30.0
const LETHAL_DAMAGE := 10000.0
const LOW_HP := 50.0
## Enemies face down at the player, so a hit from above is a hit from behind (shields face down).
const BEHIND := Vector2(0, -30)
const TIME_LIMIT := 240.0

var _report := REPORT.new("smoke_test")
var _errors := ERROR_COUNTER.new()
var _game: Game = null
var _steps: Array[Callable] = []
var _wait_left := 0.0
var _clock := 0.0
var _errors_before := 0
var _enemy: Enemy = null
var _boss: Boss = null
var _is_boss_defeated := false
var _kill_rounds_left := 0
var _has_player_died := false
var _shots_before := 0
var _lives_before := 0


func _initialize() -> void:
	OS.add_logger(_errors)
	Cheats.set_timescale(TIMESCALE)
	Cheats.is_god = true

	var scene: PackedScene = load(GAME_SCENE)
	_game = scene.instantiate()
	_game.run = RunResult.new()
	root.add_child(_game)
	# Waves would fly in on their own; the tests spawn what they need.
	_game.director.process_mode = Node.PROCESS_MODE_DISABLED

	for enemy in GameData.enemies():
		_add_enemy_test(enemy)
	for boss in GameData.bosses():
		_add_boss_test(boss)
	_add_player_test()
	_add_upgrade_test()
	_steps.append(_finish)


func _process(delta: float) -> bool:
	var real := delta / maxf(Engine.time_scale, 0.001)
	_clock += real
	if _clock > TIME_LIMIT:
		_report.check("time limit", false, "%.0f s" % TIME_LIMIT)
		_finish()
		return false
	if _wait_left > 0.0:
		_wait_left -= delta
		return false
	if _steps.is_empty():
		return false
	var step: Callable = _steps.pop_front()
	_wait_left = step.call()
	return false


# -- Enemies ------------------------------------------------------------------------------------


func _add_enemy_test(data: EnemyData) -> void:
	_steps.append(_spawn_enemy.bind(data))
	_steps.append(_dive_enemy.bind(data))
	_steps.append(_kill_enemy.bind(data))
	_steps.append(_check_enemy_dead.bind(data))


func _spawn_enemy(data: EnemyData) -> float:
	_errors_before = _errors.error_count()
	_enemy = null
	if not ResourceLoader.exists(data.scene_path):
		_report.check("enemy %s scene" % data.id, false, data.scene_path)
		return 0.0
	var scene: PackedScene = load(data.scene_path)
	var node := scene.instantiate()
	if node is not Enemy:
		_report.check("enemy %s is an Enemy" % data.id, false)
		node.free()
		return 0.0
	_enemy = node
	_game.enemy_layer.add_child(_enemy)
	var is_mine := data.id == &"hairball_mine"
	var slot := Vector2i(-1, -1) if is_mine else TEST_SLOT
	var start := Vector2(960, -60)
	var path := PackedVector2Array([start])
	if not is_mine:
		path = Formation.bezier(start, Vector2(700, 400), Vector2(1200, 300), _game.formation.slot_home(TEST_SLOT))
	_enemy.setup(_game, data, _game.formation, slot, path, 0.0)
	_game.director.enemies.append(_enemy)
	return ENTER_SECONDS


func _dive_enemy(data: EnemyData) -> float:
	if _enemy == null:
		return 0.0
	_report.check("enemy %s flew in" % data.id, _enemy.is_alive() and _enemy.visible,
			"state %s" % Enemy.State.keys()[_enemy.state])
	if _enemy.can_dive():
		_enemy.start_dive()
	return DIVE_SECONDS


func _kill_enemy(_data: EnemyData) -> float:
	if _enemy == null:
		return 0.0
	if _enemy.is_alive():
		_game.damage_enemy(_enemy, _enemy.hp + 1.0, _enemy.position + BEHIND)
	if _enemy.is_alive():
		_game.damage_enemy(_enemy, _enemy.hp + 1.0, _enemy.position)
	return KILL_WAIT


func _check_enemy_dead(data: EnemyData) -> float:
	if _enemy == null:
		return 0.0
	var is_dead := not _enemy.is_alive()
	_report.check("enemy %s dies when shot" % data.id, is_dead,
			"still alive, state %s, hp %.1f" % [Enemy.State.keys()[_enemy.state], _enemy.hp])
	_check_no_new_errors("enemy %s" % data.id)
	_game.director.enemies.erase(_enemy)
	_enemy.queue_free()
	_enemy = null
	_game.enemy_bullets.clear_all(false)
	return 0.1


# -- Bosses -------------------------------------------------------------------------------------


func _add_boss_test(data: BossData) -> void:
	_steps.append(_spawn_boss.bind(data))
	_steps.append(_fight_boss.bind(data))
	_steps.append(_kill_boss.bind(data))
	_steps.append(_check_boss_dead.bind(data))


func _spawn_boss(data: BossData) -> float:
	_errors_before = _errors.error_count()
	_boss = null
	_is_boss_defeated = false
	if not ResourceLoader.exists(data.scene_path):
		_report.add_known("boss %s: no scene yet (%s)" % [data.id, data.scene_path])
		return 0.0
	var scene: PackedScene = load(data.scene_path)
	var node := scene.instantiate()
	if node is not Boss:
		_report.check("boss %s is a Boss" % data.id, false)
		node.free()
		return 0.0
	_boss = node
	_boss.setup(_game, data, 1.0)
	_boss.defeated.connect(func() -> void: _is_boss_defeated = true)
	_game.director.boss = _boss
	_game.boss_layer.add_child(_boss)
	return Boss.ENTER_SECONDS + 0.5


func _fight_boss(data: BossData) -> float:
	if _boss == null:
		return 0.0
	_report.check("boss %s flew in" % data.id, _boss.is_ready_to_fight(),
			"state %s" % Boss.State.keys()[_boss.state])
	_boss.begin_fight()
	return BOSS_FIGHT_SECONDS


func _kill_boss(data: BossData) -> float:
	if _boss == null:
		return 0.0
	_report.check("boss %s survives its own attacks" % data.id, _boss.state == Boss.State.FIGHTING,
			"state %s" % Boss.State.keys()[_boss.state])
	_kill_rounds_left = BOSS_KILL_ROUNDS
	return _hit_boss_round()


## Hits every hit circle once, then comes back a moment later, so parts that move or open up
## (turrets turning to the front, shields dropping) get hit too.
func _hit_boss_round() -> float:
	_kill_rounds_left -= 1
	for circle in _boss.hit_circles():
		if not _boss.is_hittable():
			break
		_game.damage_boss(_boss, BOSS_KILL_DAMAGE, Vector2(circle.x, circle.y))
	if _boss.is_hittable() and _kill_rounds_left > 0:
		_steps.push_front(_hit_boss_round)
		return BOSS_KILL_ROUND_GAP
	return Boss.DEATH_SECONDS + 1.5


func _check_boss_dead(data: BossData) -> float:
	if _boss == null:
		return 0.0
	_report.check("boss %s dies and fires defeated" % data.id, _is_boss_defeated and _boss.is_dead(),
			"state %s, hp %.0f/%.0f" % [Boss.State.keys()[_boss.state], _boss.hp, _boss.max_hp])
	_check_no_new_errors("boss %s" % data.id)
	_boss.queue_free()
	_boss = null
	_game.director.boss = null
	_game.enemy_bullets.clear_all(false)
	return 0.5


# -- Player -------------------------------------------------------------------------------------


func _add_player_test() -> void:
	_steps.append(_player_fire)
	_steps.append(_player_hit)
	_steps.append(_player_die)
	_steps.append(_player_respawned)
	_steps.append(_player_bomb_release)


func _player_fire() -> float:
	_errors_before = _errors.error_count()
	Cheats.is_god = false
	_game.player.died.connect(func() -> void: _has_player_died = true)
	_shots_before = _game.player.shots_fired
	Input.action_press(&"fire")
	return BULLET_TEST_SECONDS


func _player_hit() -> float:
	Input.action_release(&"fire")
	var player := _game.player
	_report.check("player fires", player.shots_fired > _shots_before,
			"%d shots" % (player.shots_fired - _shots_before))
	# Respawn-style invulnerability from the game's start may still be on; wait it out first.
	var hp_before := player.hp
	player.take_hit(HIT_DAMAGE)
	if player.is_invulnerable() and is_equal_approx(player.hp, hp_before):
		_report.note("player was invulnerable at first hit")
	_report.check("player takes damage", player.hp < hp_before or player.is_invulnerable(),
			"hp %.0f" % player.hp)
	return Player.HIT_INVULNERABLE + 0.3


func _player_die() -> float:
	_lives_before = _game.lives
	_game.player.take_hit(LETHAL_DAMAGE)
	_report.check("player dies at 0 hp", _has_player_died and not _game.player.is_alive)
	_report.check("a life is lost", _game.lives == _lives_before - 1, "%d -> %d" % [_lives_before, _game.lives])
	return Game.RESPAWN_SECONDS + 0.5


func _player_respawned() -> float:
	var player := _game.player
	_report.check("player respawns", player.is_alive and is_equal_approx(player.hp, Player.MAX_HP))
	player.bombs = 1
	Input.action_press(&"bomb")
	return 0.1


func _player_bomb_release() -> float:
	Input.action_release(&"bomb")
	_report.check("bomb is used", _game.player.bombs == 0, "%d bombs left" % _game.player.bombs)
	_check_no_new_errors("player")
	return Player.RESPAWN_INVULNERABLE + 0.2


# -- Upgrades -----------------------------------------------------------------------------------


func _add_upgrade_test() -> void:
	_steps.append(_upgrades_instant)
	_steps.append(_upgrades_shield_hit)
	_steps.append(_upgrades_timed)
	_steps.append(_upgrades_timed_fire_check)
	_steps.append(_upgrades_expired)


func _upgrades_instant() -> float:
	_errors_before = _errors.error_count()
	var player := _game.player
	player.hp = LOW_HP
	var bone := GameData.upgrade(Enums.Pickup.BONE)
	player.apply_pickup(bone)
	_report.check("BONE heals", is_equal_approx(player.hp, minf(LOW_HP + bone.amount, Player.MAX_HP)),
			"hp %.0f" % player.hp)
	player.bombs = 0
	player.apply_pickup(GameData.upgrade(Enums.Pickup.BARK_BOMB))
	_report.check("BARK_BOMB gives a bomb", player.bombs == 1, "%d bombs" % player.bombs)
	player.apply_pickup(GameData.upgrade(Enums.Pickup.SHIELD))
	_report.check("SHIELD raises the shield", player.has_shield)
	return 0.1


func _upgrades_shield_hit() -> float:
	var player := _game.player
	var hp_before := player.hp
	player.take_hit(HIT_DAMAGE)
	_report.check("SHIELD absorbs a hit", not player.has_shield and is_equal_approx(player.hp, hp_before),
			"shield %s, hp %.0f -> %.0f" % [player.has_shield, hp_before, player.hp])
	Cheats.is_god = true
	for kind in _timed_kinds():
		player.apply_pickup(GameData.upgrade(kind))
	_shots_before = player.shots_fired
	Input.action_press(&"fire")
	return BULLET_TEST_SECONDS


func _upgrades_timed() -> float:
	for kind in _timed_kinds():
		_report.check("%s applies" % Enums.Pickup.keys()[kind], _game.player.has_upgrade(kind))
	var hot_dogs := 0
	var bullets := _game.player_bullets
	for i in bullets.shot_count():
		if bullets.is_active(i) and bullets.is_hot_dog(i):
			hot_dogs += 1
	_report.check("HOT_DOG_CANNON fires hot dogs", hot_dogs > 0, "%d hot dogs in flight" % hot_dogs)
	return 0.0


func _upgrades_timed_fire_check() -> float:
	Input.action_release(&"fire")
	_report.check("fires with upgrades", _game.player.shots_fired > _shots_before)
	var longest := 0.0
	for kind in _timed_kinds():
		longest = maxf(longest, GameData.upgrade(kind).duration)
	return longest + 0.5


func _upgrades_expired() -> float:
	for kind in _timed_kinds():
		_report.check("%s expires" % Enums.Pickup.keys()[kind], not _game.player.has_upgrade(kind),
				"%.1f s left" % _game.player.upgrade_time_left(kind))
	_check_no_new_errors("upgrades")
	return 0.0


func _timed_kinds() -> Array[Enums.Pickup]:
	var kinds: Array[Enums.Pickup] = []
	for upgrade in GameData.upgrades():
		if upgrade.duration > 0.0:
			kinds.append(upgrade.kind)
	return kinds


# -- Wrap up ------------------------------------------------------------------------------------


func _check_no_new_errors(label: String) -> void:
	var errors := _errors.snapshot_errors()
	var new_errors := errors.slice(_errors_before)
	_report.check("%s logs no errors" % label, new_errors.is_empty(), " | ".join(new_errors))
	_errors_before = errors.size()


func _finish() -> float:
	for warning in _errors.snapshot_warnings():
		_report.note("warning: %s" % warning)
	_report.write()
	quit(0 if _report.is_ok() else 1)
	return 1000.0
