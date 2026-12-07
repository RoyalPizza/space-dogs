class_name BarkPanel
extends Control
## A small comms window for mid-fight one-liners: one portrait and one line, slides in, hides
## itself after a few seconds. Never pauses the fight. One per boss fight; frees itself with its boss.

const FONT: Font = preload("res://ui/fonts/main_font.tres")
const ACE_PORTRAIT := preload("res://art/ace/ace_portrait_art.gd")

const PANEL_RECT := Rect2(1360, 150, 520, 130)
const FRAME := Rect2(1372, 160, 110, 110)
const NAME_AT := Vector2(1498, 186)
const TEXT_RECT := Rect2(1498, 194, 370, 80)
const PORTRAIT_SCALE := 0.36
const SLIDE_DISTANCE := 600.0
const SLIDE_SECONDS := 0.25
const SHOW_SECONDS := 2.6
## The same line won't repeat sooner than this.
const REPEAT_SECONDS := 6.0
const ACE_PREFIX := "bark.ace."
const NAME_SIZE := 20
const TEXT_SIZE := 24
const ACE_COLOR := Color(0.3, 0.95, 1.0)
const BOSS_COLOR := Color(1.0, 0.3, 0.35)
const BACKGROUND := Color(0.02, 0.04, 0.1, 0.88)

var _boss: Boss = null
var _show_left := 0.0
var _open := 0.0
var _is_ace := false
var _time := 0.0
var _last_shown: Dictionary[String, float] = {}
var _ace_portrait: Node2D = null
var _boss_portrait: Node2D = null
var _name_label := Label.new()
var _text_label := Label.new()


## Makes a bark panel for [param boss]: add the result to the comms layer.
static func create(boss: Boss) -> BarkPanel:
	var panel := BarkPanel.new()
	panel._boss = boss
	return panel


func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	var clip := Control.new()
	clip.position = FRAME.position
	clip.size = FRAME.size
	clip.clip_contents = true
	clip.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(clip)

	_ace_portrait = ACE_PORTRAIT.new()
	_boss_portrait = Node2D.new()
	if ResourceLoader.exists(_boss.data.portrait_path):
		var script: GDScript = load(_boss.data.portrait_path)
		_boss_portrait = script.new()
	for portrait: Node2D in [_ace_portrait, _boss_portrait]:
		portrait.position = FRAME.size * 0.5 + Vector2(0, 8)
		portrait.scale = Vector2(PORTRAIT_SCALE, PORTRAIT_SCALE)
		portrait.set(&"mood", Enums.Mood.TALKING)
		clip.add_child(portrait)

	_name_label.position = NAME_AT - Vector2(0, NAME_SIZE)
	_name_label.add_theme_font_override(&"font", FONT)
	_name_label.add_theme_font_size_override(&"font_size", NAME_SIZE)
	add_child(_name_label)
	_text_label.position = TEXT_RECT.position
	_text_label.size = TEXT_RECT.size
	_text_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_text_label.add_theme_font_override(&"font", FONT)
	_text_label.add_theme_font_size_override(&"font_size", TEXT_SIZE)
	_text_label.add_theme_constant_override(&"outline_size", 5)
	_text_label.add_theme_color_override(&"font_outline_color", Color.BLACK)
	add_child(_text_label)

	_boss.barked.connect(_on_barked)
	_boss.tree_exited.connect(queue_free)
	position.x = SLIDE_DISTANCE


func _process(delta: float) -> void:
	_time += delta
	_show_left = maxf(_show_left - delta, 0.0)
	_open = move_toward(_open, 1.0 if _show_left > 0.0 else 0.0, delta / SLIDE_SECONDS)
	position.x = (1.0 - _open) * SLIDE_DISTANCE
	visible = _open > 0.0
	queue_redraw()


func _on_barked(key: String) -> void:
	var last: float = _last_shown.get(key, -REPEAT_SECONDS)
	if _time - last < REPEAT_SECONDS:
		return
	_last_shown[key] = _time
	_is_ace = key.begins_with(ACE_PREFIX)
	_ace_portrait.visible = _is_ace
	_boss_portrait.visible = not _is_ace
	_name_label.text = tr("name.ace") if _is_ace else tr(_boss.data.pilot_key)
	_name_label.add_theme_color_override(&"font_color", ACE_COLOR if _is_ace else BOSS_COLOR)
	_text_label.text = tr(key)
	_show_left = SHOW_SECONDS
	Audio.play_sfx(&"voice_ace" if _is_ace else &"voice_cat", 0.1)


func _draw() -> void:
	var color := ACE_COLOR if _is_ace else BOSS_COLOR
	draw_rect(PANEL_RECT, BACKGROUND)
	draw_rect(PANEL_RECT, Neon.edge(color, 1.1), false, 2.0)
	draw_rect(FRAME, Neon.edge(color, 1.2), false, 3.0)
	var y := PANEL_RECT.position.y + fmod(_time * 30.0, 4.0)
	while y < PANEL_RECT.end.y:
		draw_line(Vector2(PANEL_RECT.position.x, y), Vector2(PANEL_RECT.end.x, y), Color(0, 0, 0, 0.15), 1.0)
		y += 4.0
