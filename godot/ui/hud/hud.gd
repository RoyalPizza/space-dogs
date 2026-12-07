class_name Hud
extends CanvasLayer
## In-game HUD: score, multiplier, health, lives, bombs, upgrades, boss bar, banners and the stage
## tally. Reads the game it belongs to every frame and draws in the neon style.

const FONT: Font = preload("res://ui/fonts/main_font.tres")
const LIFE_ICON_ART := preload("res://art/hud/life_icon_art.gd")
const BOMB_ICON_ART := preload("res://art/hud/bomb_icon_art.gd")
const ACE_PORTRAIT_ART := preload("res://art/ace/ace_portrait_art.gd")

const MARGIN := 36.0
const HEALTH_SIZE := Vector2(380, 22)
## Bottom-left cluster: framed portrait, then lives and bombs above the health bar.
const CLUSTER_X := MARGIN + 160.0
const HEALTH_AT := Vector2(CLUSTER_X + 46, 1080 - MARGIN - 22)
const ICON_ROW_Y := 1080 - MARGIN - 62.0
const LIFE_SPACING := 44.0
const BOMB_SPACING := 40.0
const BOMB_GAP := 30.0
const PORTRAIT_RING := 66.0
const LOW_HEALTH := 0.3
const BOSS_BAR_SIZE := Vector2(900, 20)
const UPGRADE_ICON_SIZE := 30.0
const PORTRAIT_SCALE := 0.42
const PORTRAIT_AT := Vector2(MARGIN + 70, 1080 - MARGIN - 66)
const MOOD_SECONDS := 1.4
const LOW_HEALTH_BEEP_SECONDS := 1.2
const MESSAGE_SECONDS := 1.6
const HOT_DOG_FLASH_SECONDS := 0.35
## How fast the HUD fades out for the boss comms talk and back in for the fight.
const TALK_FADE_SPEED := 4.0
const TIMED_UPGRADES: Array[Enums.Pickup] = [
	Enums.Pickup.HOT_DOG_CANNON,
	Enums.Pickup.SPREAD_SHOT,
	Enums.Pickup.RAPID_FIRE,
	Enums.Pickup.PUP_WINGMAN,
]
const CYAN := Neon.CYAN
const TEXT := Color(0.9, 0.95, 1.0)
const DIM := Color(0.55, 0.62, 0.8)
const RED := Color(1.0, 0.25, 0.3)

@export var game: Game

var _shown_health := 1.0
var _banner_left := 0.0
var _banner_seconds := 1.0
var _banner_title := ""
var _banner_name := ""
var _banner_line := ""
var _tally_left := 0.0
var _tally_seconds := 1.0
var _tally_stage := 1
var _tally_values: Array[int] = []
var _message := ""
var _message_left := 0.0
var _mood_left := 0.0
var _beep_left := 0.0
var _hot_dog_left := 0.0
var _time := 0.0
var _life_icons: Array[Node2D] = []
var _bomb_icons: Array[Node2D] = []
var _portrait: Node2D = null

@onready var _canvas: Control = %Canvas


func _ready() -> void:
	_canvas.draw.connect(_draw_hud)
	for i in Game.MAX_LIVES:
		var icon: Node2D = LIFE_ICON_ART.new()
		icon.position = Vector2(CLUSTER_X + 20 + i * LIFE_SPACING, ICON_ROW_Y)
		icon.scale = Vector2(0.8, 0.8)
		_canvas.add_child(icon)
		_life_icons.append(icon)
	for i in Player.MAX_BOMBS:
		var icon: Node2D = BOMB_ICON_ART.new()
		icon.position = Vector2(CLUSTER_X + 20 + Game.MAX_LIVES * LIFE_SPACING + BOMB_GAP + i * BOMB_SPACING, ICON_ROW_Y)
		icon.scale = Vector2(0.75, 0.75)
		_canvas.add_child(icon)
		_bomb_icons.append(icon)
	_portrait = ACE_PORTRAIT_ART.new()
	_portrait.position = PORTRAIT_AT
	_portrait.scale = Vector2(PORTRAIT_SCALE, PORTRAIT_SCALE)
	_canvas.add_child(_portrait)


func _process(delta: float) -> void:
	_time += delta
	_banner_left = maxf(_banner_left - delta, 0.0)
	_tally_left = maxf(_tally_left - delta, 0.0)
	_message_left = maxf(_message_left - delta, 0.0)
	_mood_left = maxf(_mood_left - delta, 0.0)
	_hot_dog_left = maxf(_hot_dog_left - delta, 0.0)

	var player := game.player
	var health := player.hp / Player.MAX_HP
	_shown_health = move_toward(_shown_health, health, delta * 0.8)
	if player.is_alive and health <= LOW_HEALTH:
		_beep_left -= delta
		if _beep_left <= 0.0:
			_beep_left = LOW_HEALTH_BEEP_SECONDS
			Audio.play_sfx(&"low_health_beep")

	for i in _life_icons.size():
		_life_icons[i].visible = i < maxi(game.lives, Game.START_LIVES)
		_life_icons[i].set(&"is_spent", i >= game.lives)
	for i in _bomb_icons.size():
		_bomb_icons[i].set(&"is_spent", i >= player.bombs)

	if _mood_left <= 0.0:
		var is_warning := game.director.step == StageDirector.Step.WARNING
		_portrait.set(&"mood", Enums.Mood.SHOUT if is_warning else Enums.Mood.NEUTRAL)
	var is_talking := game.director.step == StageDirector.Step.BOSS_TALK
	_canvas.modulate.a = move_toward(_canvas.modulate.a, 0.0 if is_talking else 1.0, TALK_FADE_SPEED * delta)
	_canvas.queue_redraw()


func show_banner(title: String, stage_name: String, line: String, seconds: float) -> void:
	_banner_title = title
	_banner_name = stage_name
	_banner_line = line
	_banner_seconds = seconds
	_banner_left = seconds
	_set_mood(Enums.Mood.TALKING, seconds * 0.8)


func show_tally(stage: int, accuracy: int, boss_time: int, no_damage: int, seconds: float) -> void:
	_tally_stage = stage
	_tally_values = [accuracy, boss_time, no_damage]
	_tally_seconds = seconds
	_tally_left = seconds
	_set_mood(Enums.Mood.GRIN, seconds)


func flash_message(text: String) -> void:
	_message = text
	_message_left = MESSAGE_SECONDS


func on_pickup(kind: Enums.Pickup) -> void:
	_set_mood(Enums.Mood.GRIN, MOOD_SECONDS * (2.0 if kind == Enums.Pickup.HOT_DOG_CANNON else 1.0))


func on_player_hit() -> void:
	_set_mood(Enums.Mood.WINCE, MOOD_SECONDS)


func on_life_lost() -> void:
	_set_mood(Enums.Mood.SHOUT, MOOD_SECONDS * 1.5)


## A boss got hit by a hot dog: flashes the boss bar mustard yellow. (The comms panel shows the
## boss's outraged line.)
func boss_hot_dog_hit() -> void:
	_hot_dog_left = HOT_DOG_FLASH_SECONDS


func _set_mood(mood: Enums.Mood, seconds: float) -> void:
	_portrait.set(&"mood", mood)
	_mood_left = seconds


func _draw_hud() -> void:
	var player := game.player
	var director := game.director

	# Score and multiplier, top left.
	_text(tr("ui.score_label"), Vector2(MARGIN, MARGIN + 18), 20, DIM)
	_text("%08d" % game.score, Vector2(MARGIN, MARGIN + 62), 46, TEXT, true)
	var multiplier := game.multiplier()
	if multiplier > 1:
		var pulse := 1.0 + 0.08 * sin(_time * 10.0)
		_text("x%d" % multiplier, Vector2(MARGIN + 290, MARGIN + 62), int(40 * pulse), Neon.YELLOW, true)

	# High score, top right.
	var best := maxi(Save.high_scores[0], game.score)
	_text(tr("ui.hi_score"), Vector2(1920 - MARGIN, MARGIN + 18), 20, DIM, false, HORIZONTAL_ALIGNMENT_RIGHT)
	_text("%08d" % best, Vector2(1920 - MARGIN, MARGIN + 62), 36, TEXT, false, HORIZONTAL_ALIGNMENT_RIGHT)

	# Stage and wave, top centre.
	if director.stage != null:
		var where := "STAGE %d" % director.stage.number
		if director.step == StageDirector.Step.WAVE or director.step == StageDirector.Step.WAVE_GAP:
			where += "   ·   WAVE %d/%d" % [director.wave_index + 1, director.wave_count()]
		elif director.is_boss_step():
			where += "   ·   BOSS"
		_text(where, Vector2(960, MARGIN + 18), 22, DIM, false, HORIZONTAL_ALIGNMENT_CENTER)

	_draw_portrait_frame()
	_draw_health(player)
	_draw_upgrades(player)
	_draw_boss_bar(director)
	_draw_warning(director)
	_draw_banner()
	_draw_tally()
	if _message_left > 0.0:
		var alpha := minf(_message_left * 2.0, 1.0)
		_text(_message, Vector2(960, 700), 48, Color(Neon.YELLOW, alpha), true, HORIZONTAL_ALIGNMENT_CENTER)


func _draw_portrait_frame() -> void:
	var mood_color := CYAN
	if _mood_left > 0.0:
		var mood: Enums.Mood = _portrait.get(&"mood")
		if mood == Enums.Mood.WINCE or mood == Enums.Mood.SHOUT:
			mood_color = RED
		elif mood == Enums.Mood.GRIN:
			mood_color = Neon.YELLOW
	_canvas.draw_circle(PORTRAIT_AT, PORTRAIT_RING + 4, Color(0, 0, 0, 0.55))
	_canvas.draw_arc(PORTRAIT_AT, PORTRAIT_RING, 0.0, TAU, 64, Neon.edge(mood_color, 1.2), 3.0, true)


func _draw_health(player: Player) -> void:
	var rect := Rect2(HEALTH_AT, HEALTH_SIZE)
	_canvas.draw_rect(rect.grow(4), Color(0, 0, 0, 0.6))
	var health := player.hp / Player.MAX_HP
	var color := CYAN if health > LOW_HEALTH else RED
	if health <= LOW_HEALTH and sin(_time * 12.0) > 0.0:
		color = Color(1.0, 0.7, 0.7)
	if _shown_health > health:
		_canvas.draw_rect(Rect2(rect.position, Vector2(rect.size.x * _shown_health, rect.size.y)), Color(1, 1, 1, 0.5))
	_canvas.draw_rect(Rect2(rect.position, Vector2(rect.size.x * health, rect.size.y)), Neon.edge(color, 1.2))
	_canvas.draw_rect(rect.grow(4), Neon.edge(color, 1.1), false, 2.0)
	_text(tr("ui.hp"), Vector2(CLUSTER_X, HEALTH_AT.y + HEALTH_SIZE.y), 24, color, true)
	if player.has_shield:
		_text(tr("ui.shield"), HEALTH_AT + Vector2(HEALTH_SIZE.x + 16, HEALTH_SIZE.y), 22, CYAN)


func _draw_upgrades(player: Player) -> void:
	var x := 1920.0 - MARGIN - UPGRADE_ICON_SIZE
	for kind in TIMED_UPGRADES:
		if not player.has_upgrade(kind):
			continue
		var at := Vector2(x, 1080 - MARGIN - UPGRADE_ICON_SIZE)
		var duration := GameData.upgrade(kind).duration
		var left := player.upgrade_time_left(kind) / maxf(duration, 0.01)
		var color := PickupIcons.color_of(kind)
		_canvas.draw_circle(at, UPGRADE_ICON_SIZE + 4, Color(0, 0, 0, 0.6))
		_canvas.draw_arc(at, UPGRADE_ICON_SIZE, -PI * 0.5, -PI * 0.5 + TAU * left, 40, Neon.edge(color, 1.3), 4.0, true)
		var is_fading := left < 0.2 and sin(_time * 14.0) < 0.0
		if not is_fading:
			PickupIcons.draw_icon(_canvas, kind, at, 0.9)
		x -= UPGRADE_ICON_SIZE * 2.6


func _draw_boss_bar(director: StageDirector) -> void:
	var boss := director.boss
	if boss == null or not boss.is_inside_tree() or boss.is_dead():
		return
	if not (director.step == StageDirector.Step.BOSS_FIGHT or director.step == StageDirector.Step.BOSS_TALK):
		return
	var at := Vector2(960 - BOSS_BAR_SIZE.x * 0.5, MARGIN + 64)
	var rect := Rect2(at, BOSS_BAR_SIZE)
	_canvas.draw_rect(rect.grow(4), Color(0, 0, 0, 0.6))
	_canvas.draw_rect(Rect2(at, Vector2(BOSS_BAR_SIZE.x * boss.health_ratio(), BOSS_BAR_SIZE.y)), Neon.edge(Neon.MAGENTA, 1.2))
	_canvas.draw_rect(rect.grow(4), Neon.edge(Neon.MAGENTA, 1.1), false, 2.0)
	_text(tr(boss.data.name_key), at + Vector2(0, -10), 22, Neon.MAGENTA)
	if _hot_dog_left > 0.0:
		_canvas.draw_rect(rect.grow(4), Color(Neon.edge(Neon.YELLOW, 1.4), _hot_dog_left / HOT_DOG_FLASH_SECONDS), false, 4.0)


func _draw_warning(director: StageDirector) -> void:
	if director.step != StageDirector.Step.WARNING:
		return
	var on := fmod(director.step_time(), 0.5) < 0.32
	var band := Rect2(0, 470, 1920, 140)
	_canvas.draw_rect(band, Color(0.5, 0.0, 0.05, 0.55))
	for i in 24:
		var x := fmod(i * 120.0 + _time * 200.0, 2040.0) - 120.0
		_canvas.draw_colored_polygon(PackedVector2Array([
			Vector2(x, 470), Vector2(x + 40, 470), Vector2(x - 20, 490), Vector2(x - 60, 490),
		]), Color(1, 0.8, 0.1, 0.8))
		_canvas.draw_colored_polygon(PackedVector2Array([
			Vector2(x, 590), Vector2(x + 40, 590), Vector2(x - 20, 610), Vector2(x - 60, 610),
		]), Color(1, 0.8, 0.1, 0.8))
	if on:
		_text("WARNING", Vector2(960, 560), 84, Neon.edge(RED, 1.5), true, HORIZONTAL_ALIGNMENT_CENTER)
	_text("BOSS APPROACHING", Vector2(960, 640), 26, TEXT, false, HORIZONTAL_ALIGNMENT_CENTER)


func _draw_banner() -> void:
	if _banner_left <= 0.0:
		return
	var t := 1.0 - _banner_left / _banner_seconds
	var alpha := minf(minf(t * 6.0, 1.0), minf(_banner_left * 3.0, 1.0))
	var slide := (1.0 - minf(t * 5.0, 1.0)) * 300.0
	_canvas.draw_rect(Rect2(0, 400, 1920, 220), Color(0, 0.02, 0.08, 0.55 * alpha))
	_text(_banner_title, Vector2(960 - slide, 470), 34, Color(CYAN, alpha), false, HORIZONTAL_ALIGNMENT_CENTER)
	_text(_banner_name, Vector2(960 + slide, 545), 72, Color(Neon.edge(Neon.ORANGE, 1.3), alpha), true, HORIZONTAL_ALIGNMENT_CENTER)
	_text("ACE: \"%s\"" % _banner_line, Vector2(960, 600), 24, Color(TEXT, alpha), false, HORIZONTAL_ALIGNMENT_CENTER)


func _draw_tally() -> void:
	if _tally_left <= 0.0:
		return
	var t := 1.0 - _tally_left / _tally_seconds
	var alpha := minf(minf(t * 6.0, 1.0), minf(_tally_left * 3.0, 1.0))
	_canvas.draw_rect(Rect2(560, 300, 800, 440), Color(0, 0.02, 0.08, 0.75 * alpha))
	_canvas.draw_rect(Rect2(560, 300, 800, 440), Color(Neon.edge(CYAN, 1.2), alpha), false, 2.0)
	_text("STAGE %d CLEAR" % _tally_stage, Vector2(960, 380), 60, Color(Neon.edge(Neon.YELLOW, 1.3), alpha), true, HORIZONTAL_ALIGNMENT_CENTER)
	var labels: Array[String] = ["ACCURACY BONUS", "BOSS TIME BONUS", "NO DAMAGE BONUS"]
	var total := 0
	for i in labels.size():
		var reveal := clampf((t - 0.12 - i * 0.12) * 4.0, 0.0, 1.0)
		var value := int(_tally_values[i] * reveal)
		total += value
		var y := 470.0 + i * 60.0
		_text(labels[i], Vector2(620, y), 28, Color(DIM, alpha * minf(reveal * 3.0, 1.0)))
		_text(str(value), Vector2(1300, y), 32, Color(TEXT, alpha * minf(reveal * 3.0, 1.0)), false, HORIZONTAL_ALIGNMENT_RIGHT)
	_text("TOTAL", Vector2(620, 690), 32, Color(Neon.YELLOW, alpha))
	_text(str(total), Vector2(1300, 690), 40, Color(Neon.edge(Neon.YELLOW, 1.2), alpha), true, HORIZONTAL_ALIGNMENT_RIGHT)


func _text(
		text: String,
		at: Vector2,
		size: int,
		color: Color,
		is_bold: bool = false,
		align: HorizontalAlignment = HORIZONTAL_ALIGNMENT_LEFT,
) -> void:
	var width := FONT.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x
	var x := at.x
	if align == HORIZONTAL_ALIGNMENT_CENTER:
		x -= width * 0.5
	elif align == HORIZONTAL_ALIGNMENT_RIGHT:
		x -= width
	var outline := 8 if is_bold else 5
	_canvas.draw_string_outline(FONT, Vector2(x, at.y), text, HORIZONTAL_ALIGNMENT_LEFT, -1, size, outline, Color(0, 0, 0, color.a * 0.85))
	_canvas.draw_string(FONT, Vector2(x, at.y), text, HORIZONTAL_ALIGNMENT_LEFT, -1, size, color)
