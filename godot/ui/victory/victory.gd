extends Screen
## Victory: the Feline Fleet flees, bones rain down, Ace holds up the Golden Bone and the credits
## roll. Then the final score, initials for a high score, and back to the menu.

enum Step {
	CELEBRATE,
	CREDITS,
	SCORE,
	INITIALS,
	DONE,
}

const ACE := preload("res://art/ace/ace_art.gd")
const STARFIELD := preload("res://art/backgrounds/starfield_art.gd")
const FLEEING: Array[GDScript] = [
	preload("res://art/enemies/kitten_drone_art.gd"),
	preload("res://art/enemies/tabby_striker_art.gd"),
	preload("res://art/enemies/yarn_bomber_art.gd"),
	preload("res://art/enemies/sphynx_guard_art.gd"),
	preload("res://art/enemies/laser_lynx_art.gd"),
	preload("res://art/enemies/kitten_drone_art.gd"),
	preload("res://art/enemies/tabby_striker_art.gd"),
	preload("res://art/enemies/kitten_drone_art.gd"),
]
const ACE_AT := Vector2(420, 610)
const ACE_SCALE := 0.88
const RIGHT_X := 1280.0
const CELEBRATE_SECONDS := 4.0
const CREDITS_SPEED := 70.0
const CREDITS_START_Y := 1120.0
const CREDIT_GAP := 70.0
const SECTION_GAP := 130.0
const COUNT_SECONDS := 1.4
const FLEE_ACCELERATION := 900.0
const FLEE_STAGGER := 0.35
const BONE_COUNT := 34
const BONE_COLOR := Color(1.0, 0.92, 0.7, 0.4)
const BONE_SIZE := 1.7
const BACKING := Color(0.01, 0.02, 0.06, 0.6)
const GOLD := Color(1.0, 0.8, 0.3)
## Credits lines: [translation key, size]. Headings are small.
const CREDITS: Array[Array] = [
	["ui.credits_title", 72],
	["", 0],
	["ui.credits_1", 26],
	["ui.credits_2", 42],
	["ui.credits_3", 42],
	["", 0],
	["ui.credits_4", 26],
	["ui.credits_5", 30],
	["ui.credits_6", 30],
	["", 0],
	["ui.credits_7", 34],
	["ui.credits_8", 30],
	["", 0],
	["ui.credits_9", 48],
]

var _step := Step.CELEBRATE
var _time := 0.0
var _step_time := 0.0
var _shown_score := 0
var _rank := -1
var _cats: Array[Node2D] = []
var _cat_speeds := PackedFloat32Array()
var _bones := PackedVector3Array()
var _bone_speeds := PackedFloat32Array()
var _credits_end := 0.0
var _initials: InitialsEntry = null
## Draws the text above the fleeing cats.
var _overlay: Node2D = null
var _random := RandomNumberGenerator.new()


func _ready() -> void:
	var stars: Node2D = STARFIELD.new()
	stars.set(&"speed", 160.0)
	add_child(stars)

	for i in FLEEING.size():
		var cat: Node2D = FLEEING[i].new()
		cat.position = Vector2(RIGHT_X - 520 + (i % 4) * 300.0 + _random.randf_range(-40, 40), 240 + (i / 4) * 140.0)
		cat.rotation = PI
		add_child(cat)
		_cats.append(cat)
		_cat_speeds.append(0.0)

	var ace: Node2D = ACE.new()
	ace.position = ACE_AT
	ace.scale = Vector2.ONE * ACE_SCALE
	ace.set(&"pose", 2)
	ace.set(&"mood", Enums.Mood.GRIN)
	add_child(ace)

	for i in BONE_COUNT:
		_bones.append(Vector3(_random.randf_range(0, 1920), _random.randf_range(-1400, -40), _random.randf() * TAU))
		_bone_speeds.append(_random.randf_range(140, 320))

	var y := 0.0
	for line in CREDITS:
		y += CREDIT_GAP if line[1] > 0 else SECTION_GAP - CREDIT_GAP
	_credits_end = y

	_rank = Save.high_score_rank(run.score)
	_initials = InitialsEntry.new()
	_initials.position = Vector2(RIGHT_X - InitialsEntry.SLOT_WIDTH * 1.5, 560)
	_initials.visible = false
	_initials.confirmed.connect(_on_initials_confirmed)
	add_child(_initials)

	_overlay = Node2D.new()
	_overlay.draw.connect(_draw_overlay)
	add_child(_overlay)
	move_child(_initials, -1)

	Audio.play_music(&"victory_theme", 0.5)


func _process(delta: float) -> void:
	_time += delta
	_step_time += delta

	for i in _cats.size():
		if _time < 1.0 + i * FLEE_STAGGER:
			_cats[i].position.x += sin(_time * 20.0 + i) * 1.5
			continue
		_cat_speeds[i] += FLEE_ACCELERATION * delta
		_cats[i].position.y -= _cat_speeds[i] * delta
		_cats[i].rotation = lerp_angle(_cats[i].rotation, 0.0, minf(delta * 4.0, 1.0))

	for i in _bones.size():
		var bone := _bones[i]
		bone.y += _bone_speeds[i] * delta
		bone.z += delta * 2.0
		if bone.y > 1160.0:
			bone.y = -60.0
			bone.x = _random.randf_range(0, 1920)
		_bones[i] = bone

	match _step:
		Step.CELEBRATE:
			if _step_time >= CELEBRATE_SECONDS:
				_go(Step.CREDITS)
		Step.CREDITS:
			if CREDITS_START_Y - _step_time * CREDITS_SPEED + _credits_end < 0.0:
				_go(Step.SCORE)
		Step.SCORE:
			_shown_score = int(run.score * minf(_step_time / COUNT_SECONDS, 1.0))
			if _step_time < COUNT_SECONDS and fmod(_step_time, 0.06) < delta:
				Audio.play_sfx(&"score_tick")
			if _step_time >= COUNT_SECONDS + 0.5:
				_after_score()
	queue_redraw()
	_overlay.queue_redraw()


func _unhandled_input(event: InputEvent) -> void:
	var is_confirm := event.is_action_pressed(&"fire") or event.is_action_pressed(&"ui_accept")
	if not is_confirm:
		return
	match _step:
		Step.CELEBRATE, Step.CREDITS:
			_go(Step.SCORE)
		Step.SCORE:
			_shown_score = run.score
			_after_score()
		Step.DONE:
			Audio.play_sfx(&"menu_confirm")
			change_requested.emit(Enums.Screen.MENU)
		_:
			return
	get_viewport().set_input_as_handled()


func _draw() -> void:
	for bone in _bones:
		draw_set_transform(Vector2(bone.x, bone.y), bone.z, Vector2.ONE)
		PickupIcons.draw_bone(self, Vector2.ZERO, BONE_SIZE, BONE_COLOR)
	draw_set_transform(Vector2.ZERO)
	draw_rect(Rect2(RIGHT_X - 480, 0, 960, 1080), BACKING)


func _draw_overlay() -> void:
	var title_glow := 1.2 + 0.2 * sin(_time * 5.0)
	UiStyle.draw_text(_overlay, tr("ui.victory"), Vector2(RIGHT_X, 150), 110, Neon.edge(GOLD, title_glow), HORIZONTAL_ALIGNMENT_CENTER, 14)
	UiStyle.draw_text(_overlay, tr("ui.bones_home"), Vector2(RIGHT_X, 215), 32, UiStyle.TEXT)
	UiStyle.draw_text(_overlay, "ACE: \"%s\"" % tr("ui.ace_line"), Vector2(ACE_AT.x, 1060), 24, UiStyle.CYAN)

	match _step:
		Step.CREDITS:
			_draw_credits()
		Step.SCORE, Step.INITIALS, Step.DONE:
			_draw_score()


func _draw_credits() -> void:
	var y := CREDITS_START_Y - _step_time * CREDITS_SPEED
	for line in CREDITS:
		var key: String = line[0]
		var size: int = line[1]
		if size == 0:
			y += SECTION_GAP - CREDIT_GAP
			continue
		if y > 270.0 and y < 1100.0:
			var fade := clampf(minf((y - 270.0) / 120.0, (1100.0 - y) / 120.0), 0.0, 1.0)
			var color := UiStyle.DIM if size < 30 else (GOLD if key == "ui.credits_title" else UiStyle.TEXT)
			UiStyle.draw_text(_overlay, tr(key), Vector2(RIGHT_X, y), size, Color(color, fade))
		y += CREDIT_GAP


func _draw_score() -> void:
	UiStyle.draw_text(_overlay, tr("ui.final_score"), Vector2(RIGHT_X, 360), 28, UiStyle.DIM)
	UiStyle.draw_text(_overlay, "%08d" % _shown_score, Vector2(RIGHT_X, 450), 84, Neon.edge(UiStyle.YELLOW, 1.2), HORIZONTAL_ALIGNMENT_CENTER, 10)
	if _step == Step.INITIALS:
		var pulse := Neon.edge(UiStyle.YELLOW, 1.2 + 0.3 * sin(_time * 8.0))
		UiStyle.draw_text(_overlay, tr("ui.new_high_score"), Vector2(RIGHT_X, 530), 40, pulse)
		UiStyle.draw_text(_overlay, tr("ui.initials_help"), Vector2(RIGHT_X, 840), 22, UiStyle.DIM)
	elif _step == Step.DONE and sin(_time * 4.0) > -0.3:
		UiStyle.draw_text(_overlay, tr("ui.continue"), Vector2(RIGHT_X, 640), 34, UiStyle.CYAN)


func _after_score() -> void:
	if _rank >= 0:
		_go(Step.INITIALS)
		_initials.activate()
		Audio.play_sfx(&"extra_life")
	else:
		_go(Step.DONE)


func _on_initials_confirmed(initials: String) -> void:
	Save.add_high_score(initials, run.score)
	_initials.visible = false
	_go(Step.DONE)


func _go(step: Step) -> void:
	_step = step
	_step_time = 0.0
