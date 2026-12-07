class_name StageDirector
extends Node
## Runs one stage: banner, four waves, the boss warning, the comms talk, the fight and the tally.
## Lives under the Game and calls its API.

signal stage_cleared

enum Step {
	IDLE,
	BANNER,
	WAVE,
	WAVE_GAP,
	WARNING,
	BOSS_ENTER,
	BOSS_TALK,
	BOSS_FIGHT,
	BOSS_DYING,
	BOSS_DEAD,
	TALLY,
	DONE,
}

const STARFIELD_ART := preload("res://art/backgrounds/starfield_art.gd")
const BANNER_SECONDS := 3.2
const WAVE_GAP_SECONDS := 1.6
const WARNING_SECONDS := 3.0
const BOSS_DEAD_SECONDS := 2.2
const TALLY_SECONDS := 5.0
const ENTRY_STAGGER := 0.11
const GROUP_GAP := 0.7
## Enemies fly in in groups of this many, each group on its own path.
const GROUP_SIZE := 8
const MINE_INTERVAL := 2.6
const BOSS_HEAL := 30.0
const BOSS_DROPS := 2
const NO_DAMAGE_BONUS := 10000
const ACCURACY_BONUS := 10000
const BOSS_TIME_BONUS := 8000
const BOSS_PAR_SECONDS := 60.0
const LAYOUT_IDS: Dictionary[String, StringName] = {
	"K": &"kitten_drone",
	"T": &"tabby_striker",
	"Y": &"yarn_bomber",
	"L": &"laser_lynx",
	"S": &"sphynx_guard",
}

var stage: StageData = null
var step := Step.IDLE
var wave_index := 0
## Enemies of the current wave (and its mines). Dead ones stay until the wave ends.
var enemies: Array[Enemy] = []
var boss: Boss = null
## Stage stats for the tally.
var damage_taken := 0.0
var boss_seconds := 0.0
var tally_lines: Array[String] = []
var tally_bonus := 0

var _step_time := 0.0
var _dive_left := 0.0
var _potshot_left := 0.0
var _mines_left := 0
var _mine_left := 0.0
var _waves: Array[Array] = []
var _cutscene: Cutscene = null
var _backdrop: Node2D = null
var _shots_at_start := 0
var _hits := 0

@onready var _game: Game = get_parent()


func _physics_process(delta: float) -> void:
	_step_time += delta
	match step:
		Step.BANNER:
			if _step_time >= BANNER_SECONDS:
				if Cheats.is_boss_skip:
					_start_warning()
				else:
					_start_wave(0)
		Step.WAVE:
			_update_wave(delta)
		Step.WAVE_GAP:
			if _step_time >= WAVE_GAP_SECONDS:
				if wave_index + 1 < _waves.size():
					_start_wave(wave_index + 1)
				else:
					_start_warning()
		Step.WARNING:
			if _step_time >= WARNING_SECONDS:
				_enter_boss()
		Step.BOSS_ENTER:
			if boss.is_ready_to_fight():
				_start_talk()
		Step.BOSS_TALK:
			if _cutscene == null or not _cutscene.is_playing:
				_start_fight()
		Step.BOSS_FIGHT:
			boss_seconds += delta
		Step.BOSS_DEAD:
			if _step_time >= BOSS_DEAD_SECONDS:
				_start_tally()
		Step.TALLY:
			if _step_time >= TALLY_SECONDS:
				_go(Step.DONE)
				stage_cleared.emit()


## Builds and starts [param stage_data].
func start_stage(stage_data: StageData) -> void:
	stage = stage_data
	damage_taken = 0.0
	boss_seconds = 0.0
	_hits = 0
	_shots_at_start = _game.player.shots_fired
	_clear_enemies()
	if boss != null:
		boss.queue_free()
		boss = null

	_build_backdrop()
	_build_waves()
	var boss_data := GameData.boss(stage.boss_id)
	if ResourceLoader.exists(boss_data.scene_path):
		var scene: PackedScene = load(boss_data.scene_path)
		boss = scene.instantiate()
	else:
		YotesLog.warn("No boss scene yet: %s" % boss_data.scene_path, "Director")

	_game.formation.reset()
	Audio.play_music(stage.music)
	_game.hud.show_banner(
			tr("hud.stage") % stage.number,
			tr(stage.name_key),
			tr(stage.intro_key),
			BANNER_SECONDS,
	)
	_go(Step.BANNER)


## Seconds since the current step started.
func step_time() -> float:
	return _step_time


func is_boss_step() -> bool:
	return step in [Step.BOSS_ENTER, Step.BOSS_TALK, Step.BOSS_FIGHT, Step.BOSS_DYING]


func wave_count() -> int:
	return _waves.size()


## The player's bullet hit something this stage (for accuracy).
func count_hit() -> void:
	_hits += 1


func skip_talk() -> void:
	if _cutscene != null and _cutscene.is_playing:
		_cutscene.skip()


func _go(new_step: Step) -> void:
	step = new_step
	_step_time = 0.0


func _start_wave(index: int) -> void:
	wave_index = index
	for enemy in enemies:
		enemy.queue_free()
	enemies.clear()
	var wave_enemies: Array = _waves[index]
	for node: Enemy in wave_enemies:
		node.process_mode = Node.PROCESS_MODE_INHERIT
		enemies.append(node)
	var wave: WaveData = stage.waves[index]
	_mines_left = wave.mines
	_mine_left = MINE_INTERVAL
	_dive_left = stage.dive_interval * 1.5
	_potshot_left = stage.formation_fire_interval * 2.0
	_go(Step.WAVE)


func _update_wave(delta: float) -> void:
	var is_any_alive := false
	var is_entering := false
	for enemy in enemies:
		if enemy.is_alive():
			is_any_alive = true
			if enemy.state <= Enemy.State.SETTLING:
				is_entering = true

	if _mines_left > 0:
		_mine_left -= delta
		if _mine_left <= 0.0:
			_mine_left = MINE_INTERVAL
			_mines_left -= 1
			_spawn_mine()
			is_any_alive = true

	if not is_any_alive and _mines_left <= 0:
		_go(Step.WAVE_GAP)
		return

	if is_entering:
		return
	_potshot_left -= delta
	if _potshot_left <= 0.0 and _game.player.is_alive:
		_potshot_left = stage.formation_fire_interval * Rng.randf_range(0.6, 1.4)
		_send_potshot()
	_dive_left -= delta
	if _dive_left <= 0.0:
		_dive_left = stage.dive_interval * Rng.randf_range(0.7, 1.3)
		_send_diver()
		if Rng.chance(0.3 * stage.aggression):
			_send_diver()


func _send_diver() -> void:
	var count := 0
	for enemy in enemies:
		if enemy.can_dive():
			count += 1
	if count == 0:
		return
	var pick := Rng.randi_range(0, count - 1)
	for enemy in enemies:
		if not enemy.can_dive():
			continue
		if pick == 0:
			enemy.start_dive()
			return
		pick -= 1


## A random enemy in formation (preferring the bottom of its column) takes a shot.
func _send_potshot() -> void:
	var count := 0
	for enemy in enemies:
		if enemy.can_dive():
			count += 1
	if count == 0:
		return
	var pick := Rng.randi_range(0, count - 1)
	for enemy in enemies:
		if not enemy.can_dive():
			continue
		if pick == 0:
			enemy.formation_shot()
			return
		pick -= 1


func _spawn_mine() -> void:
	var data := GameData.enemy(&"hairball_mine")
	if not ResourceLoader.exists(data.scene_path):
		return
	var scene: PackedScene = load(data.scene_path)
	var mine: Enemy = scene.instantiate()
	mine.aggression = stage.aggression
	_game.enemy_layer.add_child(mine)
	var start := Vector2(Rng.randf_range(160.0, 1760.0), -60.0)
	mine.setup(_game, data, _game.formation, Vector2i(-1, -1), PackedVector2Array([start]), 0.0)
	enemies.append(mine)


func _start_warning() -> void:
	Audio.stop_music(0.6)
	Audio.play_sfx(&"boss_warning")
	_go(Step.WARNING)


func _enter_boss() -> void:
	_clear_enemies()
	if boss == null:
		_go(Step.BOSS_DEAD)
		return
	boss.setup(_game, GameData.boss(stage.boss_id), stage.aggression)
	boss.defeated.connect(_on_boss_defeated)
	_game.boss_layer.add_child(boss)
	_game.comms_layer.add_child(BarkPanel.create(boss))
	_go(Step.BOSS_ENTER)


func _start_talk() -> void:
	var boss_data := GameData.boss(stage.boss_id)
	_game.player.is_controllable = false
	_game.enemy_bullets.clear_all(false)
	if ResourceLoader.exists(boss_data.intro_path):
		var script: GDScript = load(boss_data.intro_path)
		_cutscene = script.new()
		_game.comms_layer.add_child(_cutscene)
		_cutscene.play()
	else:
		_cutscene = null
	_go(Step.BOSS_TALK)


func _start_fight() -> void:
	if _cutscene != null:
		_cutscene.queue_free()
		_cutscene = null
	_game.player.is_controllable = true
	Audio.play_music(&"boss_theme", 0.2)
	boss.begin_fight()
	_go(Step.BOSS_FIGHT)


## Called by the game when the boss's health hits zero.
func on_boss_dying() -> void:
	_go(Step.BOSS_DYING)


func _on_boss_defeated() -> void:
	_game.add_points(boss.data.points, boss.position)
	_game.player.heal(BOSS_HEAL)
	for i in BOSS_DROPS:
		_game.drop_pickup(boss.position + Vector2((i - 0.5) * 160.0, 0))
	_game.enemy_bullets.clear_all(true)
	Audio.play_music(&"stage_clear_jingle", 0.3)
	_go(Step.BOSS_DEAD)


func _start_tally() -> void:
	var shots := maxi(_game.player.shots_fired - _shots_at_start, 1)
	var accuracy := clampf(float(_hits) / shots, 0.0, 1.0)
	var accuracy_points := int(ACCURACY_BONUS * accuracy) / 10 * 10
	var no_damage := NO_DAMAGE_BONUS if damage_taken <= 0.0 else 0
	var time_points := int(BOSS_TIME_BONUS * clampf(1.0 - boss_seconds / BOSS_PAR_SECONDS, 0.0, 1.0)) / 10 * 10
	tally_bonus = accuracy_points + no_damage + time_points
	tally_lines = [
		"ACCURACY %d%%" % int(accuracy * 100.0),
		"BOSS TIME %ds" % int(boss_seconds),
		"NO DAMAGE" if no_damage > 0 else "",
	]
	_game.hud.show_tally(stage.number, accuracy_points, time_points, no_damage, TALLY_SECONDS)
	_game.add_points(tally_bonus, Vector2(960, 540), false)
	_go(Step.TALLY)


func _build_backdrop() -> void:
	if _backdrop != null:
		_backdrop.queue_free()
	_backdrop = Node2D.new()
	var stars: Node2D = STARFIELD_ART.new()
	_backdrop.add_child(stars)
	if ResourceLoader.exists(stage.backdrop_path):
		var script: GDScript = load(stage.backdrop_path)
		var art: Node2D = script.new()
		_backdrop.add_child(art)
	_game.backdrop_layer.add_child(_backdrop)


## Builds every wave's enemies up front, so nothing is created mid-fight.
func _build_waves() -> void:
	_waves.clear()
	for wave in stage.waves:
		var nodes: Array = []
		var index := 0
		for row in wave.layout.size():
			var line := wave.layout[row]
			for column in line.length():
				var char := line[column]
				if not LAYOUT_IDS.has(char):
					continue
				var data := GameData.enemy(LAYOUT_IDS[char])
				if not ResourceLoader.exists(data.scene_path):
					YotesLog.warn("No enemy scene yet: %s" % data.scene_path, "Director")
					continue
				var scene: PackedScene = load(data.scene_path)
				var enemy: Enemy = scene.instantiate()
				enemy.aggression = stage.aggression
				enemy.process_mode = Node.PROCESS_MODE_DISABLED
				_game.enemy_layer.add_child(enemy)
				var slot := Vector2i(column, row)
				var group := index / GROUP_SIZE
				var path := _game.formation.entry_path(wave.entry, slot, group)
				var delay := group * (GROUP_SIZE * ENTRY_STAGGER + GROUP_GAP) + (index % GROUP_SIZE) * ENTRY_STAGGER
				enemy.setup(_game, data, _game.formation, slot, path, delay)
				nodes.append(enemy)
				index += 1
		_waves.append(nodes)


func _clear_enemies() -> void:
	for enemy in enemies:
		enemy.queue_free()
	enemies.clear()
	for wave_nodes in _waves:
		# Untyped: some of these were already freed with their wave.
		for node: Variant in wave_nodes:
			if is_instance_valid(node):
				var enemy: Node = node
				if not enemy.is_queued_for_deletion():
					enemy.queue_free()
	_waves.clear()
