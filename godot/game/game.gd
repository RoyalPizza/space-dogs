class_name Game
extends Screen
## The game screen: owns the player, the bullets, scoring, lives and collisions, and runs stages
## through the StageDirector. Enemies and bosses reach it through the API below.

const START_LIVES := 3
const MAX_LIVES := 5
const EXTRA_LIFE_SCORES: Array[int] = [50000, 150000]
const RAM_DAMAGE := 25.0
const BOMB_ENEMY_DAMAGE := 8.0
const BOMB_BOSS_DAMAGE := 30.0
const COMBO_SECONDS := 2.0
const KILLS_PER_MULTIPLIER := 5
const MAX_MULTIPLIER := 8
const RESPAWN_SECONDS := 1.6
const GAME_OVER_SECONDS := 2.6
const SHAKE_DECAY := 60.0
const MAX_SHAKE := 40.0
const HIT_STOP_SCALE := 0.05
const SLOW_SCALE := 0.3
const PLAYER_HIT_RADIUS := 14.0
const SPLASH_RADIUS := 90.0
const SPLASH_DAMAGE := 2.0

var score := 0
var lives := START_LIVES
var stage_number := 1
var combo := 0

var _combo_left := 0.0
var _next_extra_life := 0
var _respawn_left := 0.0
var _game_over_left := 0.0
var _is_ending := false
var _shake := 0.0
var _hit_stop_left := 0.0
var _slow_left := 0.0
var _last_ticks := 0
var _real_delta := 0.0
var _drop_weights := 0.0

@onready var player: Player = %Player
@onready var player_bullets: PlayerBullets = %PlayerBullets
@onready var enemy_bullets: EnemyBullets = %EnemyBullets
@onready var effects: Effects = %Effects
@onready var pickups: Pickups = %Pickups
@onready var formation: Formation = %Formation
@onready var director: StageDirector = %Director
@onready var hud: Hud = %Hud
@onready var backdrop_layer: Node2D = %Backdrop
@onready var enemy_layer: Node2D = %Enemies
@onready var boss_layer: Node2D = %BossSlot
@onready var comms_layer: CanvasLayer = %Comms
@onready var _camera: Camera2D = %Camera
@onready var _pause_layer: CanvasLayer = %Pause


func _ready() -> void:
	player.died.connect(_on_player_died)
	player.bomb_used.connect(_on_bomb_used)
	player.hit_taken.connect(_on_player_hit)
	director.stage_cleared.connect(_on_stage_cleared)
	_pause_layer.visible = false
	for upgrade in GameData.upgrades():
		_drop_weights += upgrade.drop_weight
	for kind in Cheats.give:
		player.apply_pickup(GameData.upgrade(kind))

	if run == null:
		run = RunResult.new()
	stage_number = clampi(run.start_stage, 1, GameData.stage_count())
	run.stage_reached = stage_number
	_last_ticks = Time.get_ticks_usec()
	director.start_stage(GameData.stage(stage_number))


func _process(_delta: float) -> void:
	var now := Time.get_ticks_usec()
	_real_delta = minf((now - _last_ticks) / 1000000.0, 0.1)
	_last_ticks = now
	_update_time_scale()
	_shake = move_toward(_shake, 0.0, SHAKE_DECAY * _real_delta)
	var ticks := Time.get_ticks_msec()
	_camera.offset = Vector2(sin(ticks * 0.09), sin(ticks * 0.13 + 1.0)) * _shake


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed(&"pause"):
		if director.step == StageDirector.Step.BOSS_TALK:
			director.skip_talk()
		else:
			set_paused(not get_tree().paused)
		get_viewport().set_input_as_handled()


func _physics_process(delta: float) -> void:
	_combo_left = maxf(_combo_left - delta, 0.0)
	if _combo_left <= 0.0:
		combo = 0

	if _respawn_left > 0.0:
		_respawn_left -= delta
		if _respawn_left <= 0.0:
			player.respawn()
			enemy_bullets.clear_all(true)
	if _game_over_left > 0.0:
		_game_over_left -= delta
		if _game_over_left <= 0.0:
			_end_run(false)
		return

	_check_player_bullets()
	if player.is_alive:
		_check_player_contact()


func set_paused(is_paused: bool) -> void:
	get_tree().paused = is_paused
	_pause_layer.visible = is_paused


## Score multiplier from the current kill combo.
func multiplier() -> int:
	return mini(1 + combo / KILLS_PER_MULTIPLIER, MAX_MULTIPLIER)


## Adds points (times the multiplier unless [param is_multiplied] is false) and pops them up.
func add_points(points: int, at: Vector2, is_multiplied: bool = true) -> void:
	var total := points * (multiplier() if is_multiplied else 1)
	score += total
	run.score = score
	effects.popup(at, str(total), Neon.YELLOW)
	while _next_extra_life < EXTRA_LIFE_SCORES.size() and score >= EXTRA_LIFE_SCORES[_next_extra_life]:
		_next_extra_life += 1
		if lives < MAX_LIVES:
			lives += 1
			Audio.play_sfx(&"extra_life")
			hud.flash_message("EXTRA LIFE!")


## Hurts the player (lasers, boss attacks). Use for anything that isn't a pooled bullet.
func hurt_player(damage: float) -> void:
	player.take_hit(damage)


func damage_enemy(enemy: Enemy, amount: float, at: Vector2) -> void:
	if not enemy.is_hittable():
		return
	if not enemy.receive_hit(amount, at):
		effects.spark(at, Neon.WHITE)
		return
	effects.spark(at, Neon.CYAN)
	if enemy.is_alive():
		Audio.play_sfx(&"hit", 0.1)
		return
	_on_enemy_killed(enemy)


func damage_boss(boss: Boss, amount: float, at: Vector2) -> void:
	if not boss.receive_hit(amount, at):
		effects.spark(at, Neon.WHITE)
		return
	effects.spark(at, Neon.ORANGE)
	Audio.play_sfx(&"hit", 0.1, 0.8)


## Drops a random upgrade at [param at].
func drop_pickup(at: Vector2) -> void:
	var roll := Rng.randf() * _drop_weights
	for upgrade in GameData.upgrades():
		roll -= upgrade.drop_weight
		if roll <= 0.0:
			pickups.drop(at, upgrade.kind)
			return


func shake(amount: float) -> void:
	if Save.is_screen_shake_on:
		_shake = minf(_shake + amount, MAX_SHAKE)


## Freezes the action for a moment, to sell a big hit.
func hit_stop(seconds: float) -> void:
	_hit_stop_left = maxf(_hit_stop_left, seconds)


func slow_motion(seconds: float) -> void:
	_slow_left = maxf(_slow_left, seconds)


## Called by a boss when its health hits zero.
func on_boss_dying(_boss: Boss) -> void:
	director.on_boss_dying()
	slow_motion(1.6)
	hit_stop(0.12)
	Audio.duck(2.0)
	shake(25.0)


func _on_enemy_killed(enemy: Enemy) -> void:
	combo += 1
	_combo_left = COMBO_SECONDS
	add_points(enemy.points(), enemy.position)
	var size := enemy.radius() * 1.6
	effects.explode(enemy.position, size, Neon.ORANGE, 6)
	Audio.play_sfx(&"explosion_small", 0.15)
	shake(3.0)
	if Rng.chance(enemy.data.drop_chance):
		drop_pickup(enemy.position)


func _check_player_bullets() -> void:
	var boss := director.boss
	var is_boss_hittable := boss != null and boss.is_inside_tree() and boss.is_hittable()
	var boss_circles := boss.hit_circles() if is_boss_hittable else PackedVector3Array()
	for i in player_bullets.shot_count():
		if not player_bullets.is_active(i):
			continue
		var at := player_bullets.shot_position(i)
		var radius := player_bullets.shot_radius(i)
		var is_done := false
		for enemy in director.enemies:
			if not enemy.is_hittable():
				continue
			var reach := radius + enemy.radius()
			if at.distance_squared_to(enemy.position) > reach * reach:
				continue
			var id := enemy.get_instance_id()
			if not player_bullets.can_hit(i, id):
				continue
			var damage := player_bullets.shot_damage(i)
			var is_hot_dog := player_bullets.is_hot_dog(i)
			is_done = player_bullets.on_hit(i, id, false)
			director.count_hit()
			damage_enemy(enemy, damage, at)
			if is_hot_dog and is_done:
				_mustard_splash(at)
			if is_done:
				break
		if is_done or not is_boss_hittable:
			continue
		for circle in boss_circles:
			var reach := radius + circle.z
			if at.distance_squared_to(Vector2(circle.x, circle.y)) > reach * reach:
				continue
			var damage := player_bullets.shot_damage(i)
			var is_hot_dog := player_bullets.is_hot_dog(i)
			player_bullets.on_hit(i, boss.get_instance_id(), true)
			director.count_hit()
			damage_boss(boss, damage, at)
			if is_hot_dog:
				_mustard_splash(at)
				hud.boss_hot_dog_hit()
				boss.barked.emit("bark.%s.hot_dog" % boss.data.id)
			break


func _mustard_splash(at: Vector2) -> void:
	effects.splash(at)
	Audio.play_sfx(&"mustard_splat", 0.1)
	for enemy in director.enemies:
		if enemy.is_hittable() and enemy.position.distance_to(at) < SPLASH_RADIUS + enemy.radius():
			damage_enemy(enemy, SPLASH_DAMAGE, enemy.position)


func _check_player_contact() -> void:
	var at := player.position
	var damage := enemy_bullets.hit_circle(at, PLAYER_HIT_RADIUS)
	if damage > 0.0:
		player.take_hit(damage)

	for enemy in director.enemies:
		if not enemy.is_hittable() or not enemy.is_diving():
			continue
		var reach := Player.RADIUS + enemy.radius() * 0.8
		if at.distance_squared_to(enemy.position) < reach * reach:
			if player.take_hit(RAM_DAMAGE):
				damage_enemy(enemy, enemy.hp, enemy.position)

	var kind := pickups.collect_at(at, Player.RADIUS)
	if kind >= 0:
		var upgrade := GameData.upgrade(kind)
		player.apply_pickup(upgrade)
		Audio.play_sfx(&"power_up" if upgrade.duration > 0.0 else &"pickup")
		effects.popup(at + Vector2(0, -60), _pickup_name(upgrade.kind), Neon.CYAN)
		hud.on_pickup(upgrade.kind)


func _on_player_hit() -> void:
	director.damage_taken += 1.0
	combo = 0
	shake(14.0)
	hit_stop(0.05)
	Audio.play_sfx(&"player_hit")
	hud.on_player_hit()


func _on_player_died() -> void:
	lives -= 1
	effects.explode(player.position, 120.0, Neon.CYAN, 16)
	Audio.play_sfx(&"explosion_big")
	shake(30.0)
	slow_motion(1.0)
	hud.on_life_lost()
	if director.is_boss_step() and director.boss != null:
		director.boss.barked.emit("bark.ace.down")
	if lives > 0:
		_respawn_left = RESPAWN_SECONDS
	else:
		_game_over_left = GAME_OVER_SECONDS
		Audio.stop_music(1.5)


func _on_bomb_used() -> void:
	Audio.play_sfx(&"bomb")
	Audio.duck(1.5)
	effects.shockwave(player.position)
	enemy_bullets.clear_all(true)
	shake(30.0)
	hit_stop(0.08)
	for enemy in director.enemies:
		damage_enemy(enemy, BOMB_ENEMY_DAMAGE, enemy.position)
	var boss := director.boss
	if boss != null and boss.is_inside_tree() and boss.is_hittable():
		damage_boss(boss, BOMB_BOSS_DAMAGE, boss.position)


func _on_stage_cleared() -> void:
	if stage_number >= GameData.stage_count():
		_end_run(true)
		return
	stage_number += 1
	run.stage_reached = stage_number
	director.start_stage(GameData.stage(stage_number))


func _end_run(is_victory: bool) -> void:
	if _is_ending:
		return
	_is_ending = true
	run.score = score
	run.is_victory = is_victory
	Engine.time_scale = Cheats.timescale
	change_requested.emit(Enums.Screen.VICTORY if is_victory else Enums.Screen.GAME_OVER)


func _pickup_name(kind: Enums.Pickup) -> String:
	return Enums.Pickup.keys()[kind].replace("_", " ")


func _update_time_scale() -> void:
	_hit_stop_left = maxf(_hit_stop_left - _real_delta, 0.0)
	_slow_left = maxf(_slow_left - _real_delta, 0.0)
	var scale := Cheats.timescale
	if _hit_stop_left > 0.0:
		scale *= HIT_STOP_SCALE
	elif _slow_left > 0.0:
		scale *= SLOW_SCALE
	Engine.time_scale = scale
