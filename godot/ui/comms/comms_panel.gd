class_name CommsPanel
extends Control
## The pre-fight comms panel: Ace on the left, the boss pilot on the right, typewriter text with
## voice blips, scan lines and static. A cutscene opens it, calls [method say] for each line and
## waits until [method is_ready]. Fire finishes the line being typed, then moves on.

const FONT: Font = preload("res://ui/fonts/main_font.tres")
const ACE_PORTRAIT := preload("res://art/ace/ace_portrait_art.gd")

const PANEL_RECT := Rect2(150, 790, 1620, 260)
const LEFT_FRAME := Rect2(175, 810, 220, 220)
const RIGHT_FRAME := Rect2(1525, 810, 220, 220)
const NAME_AT := Vector2(430, 812)
const TEXT_RECT := Rect2(430, 862, 1070, 160)
const HEADER_AT := Vector2(150, 770)
const PORTRAIT_SCALE := 0.72
const SLIDE_DISTANCE := 360.0
const SLIDE_SECONDS := 0.35
const CHARS_PER_SECOND := 44.0
## A voice blip every this many letters.
const BLIP_EVERY := 2
## A finished line moves on by itself after this long, so nothing waits forever.
const AUTO_ADVANCE_SECONDS := 3.2
## Hologram look: faint scan lines and a soft refresh band, on the portraits only (never the text).
const SCAN_LINE_GAP := 6.0
const SCAN_LINE_ALPHA := 0.1
const REFRESH_SPEED := 150.0
const REFRESH_HEIGHT := 46.0
const REFRESH_ALPHA := 0.16
## A brief "tuning in" glitch on the portraits when the panel opens or the speaker changes.
const TUNE_JITTER := 7.0
const CORNER_LENGTH := 26.0
const BACKGROUND_TOP := Color(0.04, 0.08, 0.18, 1.0)
const NAME_SIZE := 30
const TEXT_SIZE := 36
const HEADER_SIZE := 22
const ACE_COLOR := Color(0.3, 0.95, 1.0)
const BOSS_COLOR := Color(1.0, 0.3, 0.35)
const BACKGROUND := Color(0.015, 0.03, 0.08, 1.0)
const TEXT_COLOR := Color(0.92, 0.96, 1.0)
const ACE_PITCH := 1.0
const CAT_PITCH := 1.15
const PITCH_WOBBLE := 0.12

var _open := 0.0
var _open_target := 0.0
var _speaker := Enums.Speaker.ACE
var _line_mood := Enums.Mood.NEUTRAL
var _shown_chars := 0.0
var _line_length := 0
var _is_line_active := false
var _wait_left := 0.0
var _last_blip := 0
var _time := 0.0
var _static_left := 0.0
var _clips: Array[Control] = []
var _has_spoken := false
var _ace_portrait: Node2D = null
var _boss_portrait: Node2D = null
var _name_label := Label.new()
var _text_label := Label.new()
var _overlay := Control.new()
## Static flicker is cosmetic, so it doesn't use the game RNG.
var _noise := RandomNumberGenerator.new()


func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_name_label.position = NAME_AT
	_name_label.add_theme_font_override(&"font", FONT)
	_name_label.add_theme_font_size_override(&"font_size", NAME_SIZE)
	_name_label.add_theme_constant_override(&"outline_size", 6)
	_name_label.add_theme_color_override(&"font_outline_color", Color.BLACK)
	add_child(_name_label)

	_text_label.position = TEXT_RECT.position
	_text_label.size = TEXT_RECT.size
	_text_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_text_label.add_theme_font_override(&"font", FONT)
	_text_label.add_theme_font_size_override(&"font_size", TEXT_SIZE)
	_text_label.add_theme_color_override(&"font_color", TEXT_COLOR)
	_text_label.add_theme_constant_override(&"outline_size", 6)
	_text_label.add_theme_color_override(&"font_outline_color", Color.BLACK)
	add_child(_text_label)

	_overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	_overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_overlay.draw.connect(_draw_overlay)
	add_child(_overlay)
	position.y = SLIDE_DISTANCE


## Builds the two portraits. [param boss] gives the cat pilot's portrait.
func setup(boss: BossData) -> void:
	_ace_portrait = _add_portrait(LEFT_FRAME, ACE_PORTRAIT.new())
	var boss_art: Node2D = null
	if ResourceLoader.exists(boss.portrait_path):
		var script: GDScript = load(boss.portrait_path)
		boss_art = script.new()
	else:
		YotesLog.warn("No portrait at %s" % boss.portrait_path, "Comms")
		boss_art = Node2D.new()
	_boss_portrait = _add_portrait(RIGHT_FRAME, boss_art)
	_ace_portrait.set(&"is_dimmed", true)
	_boss_portrait.set(&"is_dimmed", true)
	move_child(_overlay, get_child_count() - 1)


func open() -> void:
	_open_target = 1.0
	_static_left = 0.25


func close() -> void:
	_open_target = 0.0
	_is_line_active = false


## Starts typing a line. [param twin] picks which Siamese twin talks (0 = both).
func say(speaker: Enums.Speaker, name_key: String, line_key: String, mood: Enums.Mood, twin: int = 0) -> void:
	if speaker != _speaker or not _has_spoken:
		_static_left = 0.14
	_has_spoken = true
	_speaker = speaker
	_line_mood = mood
	_name_label.text = tr(name_key)
	_name_label.add_theme_color_override(&"font_color", ACE_COLOR if speaker == Enums.Speaker.ACE else BOSS_COLOR)
	_text_label.text = tr(line_key)
	_line_length = _text_label.text.length()
	_shown_chars = 0.0
	_last_blip = 0
	_text_label.visible_characters = 0
	_is_line_active = true
	_wait_left = AUTO_ADVANCE_SECONDS

	var talker := _ace_portrait if speaker == Enums.Speaker.ACE else _boss_portrait
	var listener := _boss_portrait if speaker == Enums.Speaker.ACE else _ace_portrait
	talker.set(&"is_dimmed", false)
	talker.set(&"mood", Enums.Mood.TALKING)
	listener.set(&"is_dimmed", true)
	if speaker == Enums.Speaker.BOSS and &"speaker" in _boss_portrait:
		_boss_portrait.set(&"speaker", twin)


## True when the panel has finished sliding and the current line is done and confirmed.
func is_ready() -> bool:
	return not _is_line_active and is_equal_approx(_open, _open_target)


func _process(delta: float) -> void:
	_time += delta
	_static_left = maxf(_static_left - delta, 0.0)
	_open = move_toward(_open, _open_target, delta / SLIDE_SECONDS)
	var eased := 1.0 - pow(1.0 - _open, 3.0)
	position.y = (1.0 - eased) * SLIDE_DISTANCE
	modulate.a = clampf(_open * 2.0, 0.0, 1.0)

	for i in _clips.size():
		var frame := LEFT_FRAME if i == 0 else RIGHT_FRAME
		var jitter := _noise.randf_range(-TUNE_JITTER, TUNE_JITTER) if _static_left > 0.0 else 0.0
		_clips[i].position = frame.position + Vector2(jitter, 0)

	if _is_line_active and is_equal_approx(_open, 1.0):
		_update_line(delta)
	queue_redraw()
	_overlay.queue_redraw()


func _update_line(delta: float) -> void:
	var is_pressed := Input.is_action_just_pressed(&"fire") or Input.is_action_just_pressed(&"ui_accept")
	if _shown_chars < _line_length:
		_shown_chars = minf(_shown_chars + CHARS_PER_SECOND * delta, _line_length)
		if is_pressed:
			_shown_chars = _line_length
		_text_label.visible_characters = int(_shown_chars)
		var shown := int(_shown_chars)
		if shown - _last_blip >= BLIP_EVERY:
			_last_blip = shown
			if _text_label.text[shown - 1] != " ":
				_blip()
		if _shown_chars >= _line_length:
			_on_line_typed()
		return

	_wait_left -= delta
	if is_pressed or _wait_left <= 0.0:
		_is_line_active = false


func _on_line_typed() -> void:
	var talker := _ace_portrait if _speaker == Enums.Speaker.ACE else _boss_portrait
	talker.set(&"mood", _line_mood)


func _blip() -> void:
	var is_ace := _speaker == Enums.Speaker.ACE
	Audio.play_sfx(&"voice_ace" if is_ace else &"voice_cat", PITCH_WOBBLE, ACE_PITCH if is_ace else CAT_PITCH)


func _add_portrait(frame: Rect2, art: Node2D) -> Node2D:
	var clip := Control.new()
	clip.position = frame.position
	clip.size = frame.size
	clip.clip_contents = true
	clip.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(clip)
	_clips.append(clip)
	art.position = frame.size * 0.5 + Vector2(0, 12)
	art.scale = Vector2(PORTRAIT_SCALE, PORTRAIT_SCALE)
	clip.add_child(art)
	return art


func _draw() -> void:
	var top := PANEL_RECT.position
	var bottom := PANEL_RECT.end
	draw_polygon(
			PackedVector2Array([top, Vector2(bottom.x, top.y), bottom, Vector2(top.x, bottom.y)]),
			PackedColorArray([BACKGROUND_TOP, BACKGROUND_TOP, BACKGROUND, BACKGROUND]),
	)
	var accent := ACE_COLOR if _speaker == Enums.Speaker.ACE else BOSS_COLOR
	draw_rect(PANEL_RECT, Color(accent, 0.35), false, 1.5)
	_draw_corners(PANEL_RECT, Neon.edge(accent, 1.3))
	# Divider under the speaker's name.
	draw_line(NAME_AT + Vector2(0, 40), NAME_AT + Vector2(TEXT_RECT.size.x, 40), Color(accent, 0.3), 1.5)
	draw_rect(LEFT_FRAME.grow(4), Color(0, 0, 0, 0.8))
	draw_rect(RIGHT_FRAME.grow(4), Color(0, 0, 0, 0.8))

	var blink := fmod(_time, 1.0) < 0.6
	if blink:
		draw_circle(HEADER_AT + Vector2(10, -8), 7.0, Neon.edge(BOSS_COLOR, 1.6))
	draw_string_outline(FONT, HEADER_AT + Vector2(26, 0), tr("comms.incoming"), HORIZONTAL_ALIGNMENT_LEFT,
			-1, HEADER_SIZE, 6, Color.BLACK)
	draw_string(FONT, HEADER_AT + Vector2(26, 0), tr("comms.incoming"), HORIZONTAL_ALIGNMENT_LEFT,
			-1, HEADER_SIZE, Neon.edge(BOSS_COLOR, 1.2))
	var hint := tr("comms.skip")
	var hint_width := FONT.get_string_size(hint, HORIZONTAL_ALIGNMENT_LEFT, -1, 18).x
	draw_string(FONT, Vector2(PANEL_RECT.end.x - hint_width, HEADER_AT.y), hint, HORIZONTAL_ALIGNMENT_LEFT,
			-1, 18, Color(TEXT_COLOR, 0.55))

	# "More" arrow once a line is fully typed.
	if _is_line_active and _shown_chars >= _line_length and fmod(_time, 0.6) < 0.4:
		var tip := Vector2(TEXT_RECT.end.x, TEXT_RECT.end.y - 8)
		draw_colored_polygon(PackedVector2Array([tip, tip + Vector2(-16, -14), tip + Vector2(16, -14)]),
				Neon.edge(ACE_COLOR if _speaker == Enums.Speaker.ACE else BOSS_COLOR, 1.3))


func _draw_overlay() -> void:
	var frame_glow := 0.8 + 0.2 * sin(_time * 5.0)
	var ace_lit := _speaker == Enums.Speaker.ACE and _is_line_active
	var boss_lit := _speaker == Enums.Speaker.BOSS and _is_line_active
	_draw_hologram(LEFT_FRAME, ACE_COLOR, 0.0)
	_draw_hologram(RIGHT_FRAME, BOSS_COLOR, 0.5)
	_overlay.draw_rect(LEFT_FRAME, Neon.edge(Color(ACE_COLOR, frame_glow if ace_lit else 0.4), 1.3), false, 3.0)
	_overlay.draw_rect(RIGHT_FRAME, Neon.edge(Color(BOSS_COLOR, frame_glow if boss_lit else 0.4), 1.3), false, 3.0)


## Faint fixed scan lines, a soft refresh band rolling down, and a tint while tuning in.
func _draw_hologram(frame: Rect2, color: Color, phase: float) -> void:
	var y := frame.position.y
	while y < frame.end.y:
		_overlay.draw_line(Vector2(frame.position.x, y), Vector2(frame.end.x, y), Color(0, 0, 0, SCAN_LINE_ALPHA), 1.0)
		y += SCAN_LINE_GAP

	var travel := frame.size.y + REFRESH_HEIGHT * 2.0
	var band_y := frame.position.y - REFRESH_HEIGHT + fmod(_time * REFRESH_SPEED + phase * travel, travel)
	var band_top := maxf(band_y, frame.position.y)
	var band_mid := clampf(band_y + REFRESH_HEIGHT * 0.5, frame.position.y, frame.end.y)
	var band_bottom := minf(band_y + REFRESH_HEIGHT, frame.end.y)
	var clear := Color(color, 0.0)
	var lit := Color(color, REFRESH_ALPHA)
	if band_mid > band_top:
		_band(frame.position.x, frame.end.x, band_top, band_mid, clear, lit)
	if band_bottom > band_mid:
		_band(frame.position.x, frame.end.x, band_mid, band_bottom, lit, clear)

	if _static_left > 0.0:
		_overlay.draw_rect(frame, Color(color, 0.22))
		for i in 3:
			var line_y := _noise.randf_range(frame.position.y, frame.end.y)
			_overlay.draw_rect(Rect2(frame.position.x, line_y, frame.size.x, 2.0), Color(1, 1, 1, 0.35))


func _band(left: float, right: float, top: float, bottom: float, top_color: Color, bottom_color: Color) -> void:
	_overlay.draw_polygon(
			PackedVector2Array([Vector2(left, top), Vector2(right, top), Vector2(right, bottom), Vector2(left, bottom)]),
			PackedColorArray([top_color, top_color, bottom_color, bottom_color]),
	)


## Bright L-shaped brackets on the corners of [param rect], like a targeting display.
func _draw_corners(rect: Rect2, color: Color) -> void:
	var corners: Array[Vector2] = [rect.position, Vector2(rect.end.x, rect.position.y), rect.end, Vector2(rect.position.x, rect.end.y)]
	var directions: Array[Vector2] = [Vector2(1, 1), Vector2(-1, 1), Vector2(-1, -1), Vector2(1, -1)]
	for i in corners.size():
		var corner := corners[i]
		var direction := directions[i]
		draw_line(corner, corner + Vector2(direction.x * CORNER_LENGTH, 0), color, 3.0)
		draw_line(corner, corner + Vector2(0, direction.y * CORNER_LENGTH), color, 3.0)
