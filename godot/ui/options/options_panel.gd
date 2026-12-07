class_name OptionsPanel
extends PanelContainer
## Options: music and sound volume, screen shake, fullscreen. Saves when closed.
## Used by the main menu and the pause menu.

signal closed

const WIDTH := 760.0
const ROW_HEIGHT := 64.0
const SLIDER_STEP := 0.05
const LABEL_WIDTH := 360.0

var _first: Control = null
var _shake_button: Button = null
var _fullscreen_button: Button = null


func _ready() -> void:
	add_theme_stylebox_override(&"panel", UiStyle.panel_style(UiStyle.CYAN))
	custom_minimum_size = Vector2(WIDTH, 0)
	var column := VBoxContainer.new()
	column.add_theme_constant_override(&"separation", 18)
	add_child(column)

	column.add_child(UiStyle.label(tr("ui.options"), 44, UiStyle.CYAN, HORIZONTAL_ALIGNMENT_CENTER))
	var music := _slider_row(column, tr("ui.music_volume"), Save.music_volume)
	music.value_changed.connect(_on_music_changed)
	_first = music
	var sfx := _slider_row(column, tr("ui.sfx_volume"), Save.sfx_volume)
	sfx.value_changed.connect(_on_sfx_changed)
	_shake_button = _toggle_row(column, tr("ui.screen_shake"))
	_shake_button.pressed.connect(_on_shake_pressed)
	_fullscreen_button = _toggle_row(column, tr("ui.fullscreen"))
	_fullscreen_button.pressed.connect(_on_fullscreen_pressed)
	_refresh_toggles()

	var back := UiStyle.button(tr("ui.back"), UiStyle.ORANGE, WIDTH - 56.0)
	back.pressed.connect(close)
	column.add_child(back)


func _unhandled_input(event: InputEvent) -> void:
	if visible and event.is_action_pressed(&"ui_cancel"):
		get_viewport().set_input_as_handled()
		close()


## Shows the panel and focuses its first control.
func open() -> void:
	visible = true
	_first.grab_focus()


func close() -> void:
	Save.save_file()
	visible = false
	closed.emit()


func _slider_row(column: VBoxContainer, text: String, value: float) -> HSlider:
	var row := HBoxContainer.new()
	row.custom_minimum_size = Vector2(0, ROW_HEIGHT)
	column.add_child(row)
	var name_label := UiStyle.label(text, 28, UiStyle.TEXT)
	name_label.custom_minimum_size = Vector2(LABEL_WIDTH, 0)
	name_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	row.add_child(name_label)
	var slider := HSlider.new()
	slider.min_value = 0.0
	slider.max_value = 1.0
	slider.step = SLIDER_STEP
	slider.value = value
	slider.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	slider.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	slider.custom_minimum_size = Vector2(0, 32)
	slider.focus_mode = Control.FOCUS_ALL
	var track := StyleBoxFlat.new()
	track.bg_color = Color(0.1, 0.15, 0.3)
	track.content_margin_top = 6
	track.content_margin_bottom = 6
	track.set_corner_radius_all(6)
	slider.add_theme_stylebox_override(&"slider", track)
	var fill := StyleBoxFlat.new()
	fill.bg_color = Neon.edge(UiStyle.CYAN, 1.2)
	fill.set_corner_radius_all(6)
	slider.add_theme_stylebox_override(&"grabber_area", fill)
	slider.add_theme_stylebox_override(&"grabber_area_highlight", fill)
	slider.mouse_entered.connect(slider.grab_focus)
	slider.focus_entered.connect(Audio.play_sfx.bind(&"menu_move", 0.0, 1.0))
	row.add_child(slider)
	return slider


func _toggle_row(column: VBoxContainer, text: String) -> Button:
	var row := HBoxContainer.new()
	row.custom_minimum_size = Vector2(0, ROW_HEIGHT)
	column.add_child(row)
	var name_label := UiStyle.label(text, 28, UiStyle.TEXT)
	name_label.custom_minimum_size = Vector2(LABEL_WIDTH, 0)
	name_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	row.add_child(name_label)
	var toggle := UiStyle.button("", UiStyle.CYAN, 200.0)
	row.add_child(toggle)
	return toggle


func _refresh_toggles() -> void:
	_shake_button.text = tr("ui.on") if Save.is_screen_shake_on else tr("ui.off")
	_fullscreen_button.text = tr("ui.on") if Save.is_fullscreen else tr("ui.off")


func _on_music_changed(value: float) -> void:
	Save.music_volume = value
	Save.apply_settings()


func _on_sfx_changed(value: float) -> void:
	Save.sfx_volume = value
	Save.apply_settings()
	Audio.play_sfx(&"pickup")


func _on_shake_pressed() -> void:
	Save.is_screen_shake_on = not Save.is_screen_shake_on
	Save.apply_settings()
	_refresh_toggles()


func _on_fullscreen_pressed() -> void:
	Save.is_fullscreen = not Save.is_fullscreen
	Save.apply_settings()
	_refresh_toggles()
