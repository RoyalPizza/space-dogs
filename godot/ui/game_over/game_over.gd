extends Screen
## Game over: "GAME OVER" slams in, the score counts up while Ace salutes, a high score gets
## arcade initials, then Retry or Main Menu.

enum Step {
	SLAM,
	SCORE,
	INITIALS,
	CHOICE,
}

const ACE := preload("res://art/ace/ace_art.gd")
const STARFIELD := preload("res://art/backgrounds/starfield_art.gd")
const ACE_AT := Vector2(430, 590)
const ACE_SCALE := 0.92
const TITLE_AT := Vector2(1240, 250)
const TITLE_SIZE := 130
const SLAM_SECONDS := 0.4
const SLAM_FROM_SCALE := 3.0
const SLAM_HOLD := 0.7
const COUNT_SECONDS := 1.3
const SHAKE := 18.0
const SHAKE_DECAY := 50.0
const INITIALS_AT := Vector2(1240 - InitialsEntry.SLOT_WIDTH * 1.5, 560)
const BUTTONS_AT := Vector2(1240 - 220, 620)
const STAR_TINT := Color(1.0, 0.7, 0.75)

var _step := Step.SLAM
var _time := 0.0
var _step_time := 0.0
var _shake := 0.0
var _shown_score := 0
var _rank := -1
var _has_slammed := false
var _initials: InitialsEntry = null
var _buttons: VBoxContainer = null


func _ready() -> void:
	var stars: Node2D = STARFIELD.new()
	stars.set(&"speed", 30.0)
	stars.set(&"tint", STAR_TINT)
	add_child(stars)
	var ace: Node2D = ACE.new()
	ace.position = ACE_AT
	ace.scale = Vector2.ONE * ACE_SCALE
	ace.set(&"pose", 1)
	ace.set(&"mood", Enums.Mood.NEUTRAL)
	add_child(ace)

	_rank = Save.high_score_rank(run.score)
	_initials = InitialsEntry.new()
	_initials.position = INITIALS_AT
	_initials.visible = false
	_initials.confirmed.connect(_on_initials_confirmed)
	add_child(_initials)

	_buttons = VBoxContainer.new()
	_buttons.position = BUTTONS_AT
	_buttons.add_theme_constant_override(&"separation", 18)
	_buttons.visible = false
	add_child(_buttons)
	var retry := UiStyle.button(tr("ui.retry"), UiStyle.ORANGE, 440.0)
	retry.pressed.connect(_on_retry)
	_buttons.add_child(retry)
	var menu := UiStyle.button(tr("ui.main_menu"), UiStyle.CYAN, 440.0)
	menu.pressed.connect(_on_menu)
	_buttons.add_child(menu)

	Audio.play_music(&"game_over_jingle", 0.2)


func _process(delta: float) -> void:
	_time += delta
	_step_time += delta
	_shake = move_toward(_shake, 0.0, SHAKE_DECAY * delta)
	match _step:
		Step.SLAM:
			if _step_time >= SLAM_SECONDS and not _has_slammed:
				_has_slammed = true
				_shake = SHAKE
				Audio.play_sfx(&"explosion_big")
			if _step_time >= SLAM_SECONDS + SLAM_HOLD:
				_go(Step.SCORE)
		Step.SCORE:
			_shown_score = int(run.score * minf(_step_time / COUNT_SECONDS, 1.0))
			if _step_time < COUNT_SECONDS and fmod(_step_time, 0.06) < delta:
				Audio.play_sfx(&"score_tick")
			if _step_time >= COUNT_SECONDS + 0.4:
				_after_score()
	position = Vector2(sin(_time * 70.0), cos(_time * 53.0)) * _shake
	queue_redraw()


func _unhandled_input(event: InputEvent) -> void:
	if _step == Step.SCORE and (event.is_action_pressed(&"fire") or event.is_action_pressed(&"ui_accept")):
		get_viewport().set_input_as_handled()
		_shown_score = run.score
		_after_score()


func _draw() -> void:
	var slam := clampf(_step_time / SLAM_SECONDS, 0.0, 1.0) if _step == Step.SLAM else 1.0
	var title_scale := lerpf(SLAM_FROM_SCALE, 1.0, slam * slam)
	var alpha := slam
	draw_set_transform(TITLE_AT, 0.0, Vector2.ONE * title_scale)
	UiStyle.draw_text(self, tr("ui.game_over"), Vector2.ZERO, TITLE_SIZE, Color(Neon.edge(UiStyle.RED, 1.4), alpha), HORIZONTAL_ALIGNMENT_CENTER, 14)
	draw_set_transform(Vector2.ZERO)
	if _step == Step.SLAM:
		return

	UiStyle.draw_text(self, tr("ui.final_score"), Vector2(TITLE_AT.x, 340), 28, UiStyle.DIM)
	UiStyle.draw_text(self, "%08d" % _shown_score, Vector2(TITLE_AT.x, 420), 76, Neon.edge(UiStyle.YELLOW, 1.2), HORIZONTAL_ALIGNMENT_CENTER, 10)
	UiStyle.draw_text(self, tr("ui.stage_reached") % run.stage_reached, Vector2(TITLE_AT.x, 470), 26, UiStyle.TEXT)
	if _step == Step.INITIALS:
		var pulse := Color(Neon.edge(UiStyle.YELLOW, 1.2 + 0.3 * sin(_time * 8.0)))
		UiStyle.draw_text(self, tr("ui.new_high_score"), Vector2(TITLE_AT.x, 540), 40, pulse, HORIZONTAL_ALIGNMENT_CENTER, 8)
		UiStyle.draw_text(self, tr("ui.initials_help"), Vector2(TITLE_AT.x, 830), 22, UiStyle.DIM)


func _after_score() -> void:
	if _rank >= 0:
		_go(Step.INITIALS)
		_initials.activate()
		Audio.play_sfx(&"extra_life")
	else:
		_show_choice()


func _on_initials_confirmed(initials: String) -> void:
	Save.add_high_score(initials, run.score)
	_initials.visible = false
	_show_choice()


func _show_choice() -> void:
	_go(Step.CHOICE)
	_buttons.visible = true
	var retry: Button = _buttons.get_child(0)
	retry.grab_focus()


func _go(step: Step) -> void:
	_step = step
	_step_time = 0.0


func _on_retry() -> void:
	change_requested.emit(Enums.Screen.GAME)


func _on_menu() -> void:
	change_requested.emit(Enums.Screen.MENU)
