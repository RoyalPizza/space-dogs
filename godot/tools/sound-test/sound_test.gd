extends Control
## Sound test: a button for every music track and sound effect. Music loops until stopped.
## Run: godot --path godot res://tools/sound-test/sound_test.tscn

const MUSIC_FOLDER := "res://audio/music/"
const SFX_FOLDER := "res://audio/sfx/"
const ENVIRONMENT: Environment = preload("res://art/neon_environment.tres")
const STARFIELD := preload("res://art/backgrounds/starfield_art.gd")
const LOGO := preload("res://art/logo/logo_art.gd")
const FONT_NAMES: PackedStringArray = ["Bahnschrift", "Segoe UI", "Arial"]
const CYAN := Color(0.3, 0.95, 1.0)
const ORANGE := Color(1.0, 0.6, 0.2)
const PANEL := Color(0.04, 0.06, 0.14, 0.85)
const SFX_COLUMNS := 3
const SFX_VOICES := 8

var _music_player := AudioStreamPlayer.new()
var _sfx_player := AudioStreamPlayer.new()
var _now_playing := Label.new()
var _font := SystemFont.new()


func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	_font.font_names = FONT_NAMES

	var world := WorldEnvironment.new()
	world.environment = ENVIRONMENT
	add_child(world)
	var stars: Node2D = STARFIELD.new()
	add_child(stars)

	add_child(_music_player)
	_sfx_player.max_polyphony = SFX_VOICES
	add_child(_sfx_player)

	var logo: Node2D = LOGO.new()
	logo.position = Vector2(960, 150)
	logo.scale = Vector2(0.42, 0.42)
	add_child(logo)

	var title := _label("SOUND TEST", 40, CYAN)
	title.position = Vector2(0, 270)
	title.size = Vector2(1920, 50)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	add_child(title)

	var music_box := _panel(Vector2(150, 340), Vector2(560, 600), "MUSIC", ORANGE)
	var music_list := VBoxContainer.new()
	music_list.add_theme_constant_override(&"separation", 10)
	music_box.add_child(music_list)
	for file in _wav_files(MUSIC_FOLDER):
		var button := _button(_pretty(file), ORANGE)
		button.pressed.connect(_play_music.bind(MUSIC_FOLDER + file))
		music_list.add_child(button)

	var sfx_box := _panel(Vector2(760, 340), Vector2(1010, 600), "SOUND EFFECTS", CYAN)
	var sfx_grid := GridContainer.new()
	sfx_grid.columns = SFX_COLUMNS
	sfx_grid.add_theme_constant_override(&"h_separation", 10)
	sfx_grid.add_theme_constant_override(&"v_separation", 10)
	sfx_box.add_child(sfx_grid)
	for file in _wav_files(SFX_FOLDER):
		var button := _button(_pretty(file), CYAN)
		button.custom_minimum_size = Vector2(316, 52)
		button.pressed.connect(_play_sfx.bind(SFX_FOLDER + file))
		sfx_grid.add_child(button)

	_now_playing = _label("Pick a track or a sound effect", 26, Color(0.85, 0.85, 1.0))
	_now_playing.position = Vector2(150, 965)
	_now_playing.size = Vector2(1100, 40)
	add_child(_now_playing)

	var stop := _button("STOP MUSIC", Color(1.0, 0.35, 0.4))
	stop.position = Vector2(1300, 958)
	stop.size = Vector2(240, 56)
	stop.pressed.connect(_stop_music)
	add_child(stop)

	var quit_button := _button("QUIT", Color(0.7, 0.7, 0.8))
	quit_button.position = Vector2(1560, 958)
	quit_button.size = Vector2(210, 56)
	quit_button.pressed.connect(get_tree().quit)
	add_child(quit_button)

	if music_list.get_child_count() > 0:
		var first: Button = music_list.get_child(0)
		first.grab_focus()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed(&"ui_cancel"):
		get_tree().quit()


func _play_music(path: String) -> void:
	var stream: AudioStream = load(path)
	if stream is AudioStreamWAV:
		var wav: AudioStreamWAV = stream
		wav.loop_mode = AudioStreamWAV.LOOP_FORWARD
		wav.loop_begin = 0
		wav.loop_end = int(wav.get_length() * wav.mix_rate)
	_music_player.stream = stream
	_music_player.play()
	_now_playing.text = "Now playing: %s (loops)" % _pretty(path.get_file())
	YotesLog.info("Music: %s" % path, "SoundTest")


func _play_sfx(path: String) -> void:
	var stream: AudioStream = load(path)
	_sfx_player.stream = stream
	_sfx_player.play()
	_now_playing.text = "Sound effect: %s" % _pretty(path.get_file())


func _stop_music() -> void:
	_music_player.stop()
	_now_playing.text = "Music stopped"


func _wav_files(folder: String) -> PackedStringArray:
	var files := PackedStringArray()
	for file in ResourceLoader.list_directory(folder):
		if file.ends_with(".wav"):
			files.append(file)
	files.sort()
	return files


func _pretty(file: String) -> String:
	return file.get_basename().replace("_", " ").capitalize()


func _panel(at: Vector2, size: Vector2, heading: String, color: Color) -> VBoxContainer:
	var panel := PanelContainer.new()
	panel.position = at
	panel.size = size
	var style := StyleBoxFlat.new()
	style.bg_color = PANEL
	style.border_color = color
	style.set_border_width_all(2)
	style.set_corner_radius_all(14)
	style.set_content_margin_all(22)
	panel.add_theme_stylebox_override(&"panel", style)
	add_child(panel)

	var column := VBoxContainer.new()
	column.add_theme_constant_override(&"separation", 16)
	panel.add_child(column)
	column.add_child(_label(heading, 30, color))
	return column


func _label(text: String, font_size: int, color: Color) -> Label:
	var label := Label.new()
	label.text = text
	label.add_theme_font_override(&"font", _font)
	label.add_theme_font_size_override(&"font_size", font_size)
	label.add_theme_color_override(&"font_color", color)
	return label


func _button(text: String, color: Color) -> Button:
	var button := Button.new()
	button.text = text
	button.custom_minimum_size = Vector2(0, 52)
	button.add_theme_font_override(&"font", _font)
	button.add_theme_font_size_override(&"font_size", 24)
	button.add_theme_color_override(&"font_color", color)
	button.add_theme_color_override(&"font_hover_color", Color.WHITE)
	button.add_theme_color_override(&"font_focus_color", Color.WHITE)
	button.add_theme_color_override(&"font_pressed_color", Color.WHITE)
	for state: StringName in [&"normal", &"hover", &"pressed", &"focus"]:
		var style := StyleBoxFlat.new()
		style.bg_color = Color(color.r * 0.12, color.g * 0.12, color.b * 0.18, 0.95)
		if state != &"normal":
			style.bg_color = Color(color.r * 0.35, color.g * 0.35, color.b * 0.4, 0.95)
		style.border_color = color if state != &"normal" else Color(color, 0.5)
		style.set_border_width_all(2)
		style.set_corner_radius_all(10)
		style.content_margin_left = 16
		style.content_margin_right = 16
		button.add_theme_stylebox_override(state, style)
	return button
