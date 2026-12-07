extends CanvasLayer
## Pause menu: Resume, Options, Quit to Menu. The game shows it by pausing; it keeps running while
## the tree is paused, and unpauses with the pause button or Resume.

const PANEL_WIDTH := 520.0
const DIM := Color(0.0, 0.0, 0.06, 0.62)

@export var game: Game

var _panel: PanelContainer = null
var _buttons: VBoxContainer = null
var _options: OptionsPanel = null


func _ready() -> void:
	var dim := ColorRect.new()
	dim.color = DIM
	dim.size = Vector2(1920, 1080)
	dim.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(dim)

	_panel = PanelContainer.new()
	_panel.add_theme_stylebox_override(&"panel", UiStyle.panel_style(UiStyle.CYAN))
	_panel.position = Vector2(960 - PANEL_WIDTH * 0.5, 330)
	_panel.custom_minimum_size = Vector2(PANEL_WIDTH, 0)
	add_child(_panel)
	_buttons = VBoxContainer.new()
	_buttons.add_theme_constant_override(&"separation", 18)
	_panel.add_child(_buttons)
	_buttons.add_child(UiStyle.label(tr("ui.paused"), 60, Neon.edge(UiStyle.CYAN, 1.2), HORIZONTAL_ALIGNMENT_CENTER))
	_add_button(tr("ui.resume"), UiStyle.ORANGE, _on_resume)
	_add_button(tr("ui.options"), UiStyle.CYAN, _on_options)
	_add_button(tr("ui.quit_to_menu"), UiStyle.DIM, _on_quit)

	_options = OptionsPanel.new()
	_options.visible = false
	_options.position = Vector2(960 - OptionsPanel.WIDTH * 0.5, 230)
	_options.closed.connect(_on_options_closed)
	add_child(_options)

	visibility_changed.connect(_on_visibility_changed)


func _unhandled_input(event: InputEvent) -> void:
	if not visible or _options.visible:
		return
	if event.is_action_pressed(&"pause") or event.is_action_pressed(&"ui_cancel"):
		get_viewport().set_input_as_handled()
		_on_resume()


func _add_button(text: String, color: Color, action: Callable) -> void:
	var button := UiStyle.button(text, color, PANEL_WIDTH - 56.0)
	button.pressed.connect(action)
	_buttons.add_child(button)


func _on_visibility_changed() -> void:
	if not visible:
		return
	_options.visible = false
	_panel.visible = true
	var resume: Button = _buttons.get_child(1)
	resume.grab_focus()


func _on_resume() -> void:
	game.set_paused(false)


func _on_options() -> void:
	_panel.visible = false
	_options.open()


func _on_options_closed() -> void:
	_panel.visible = true
	var options_button: Button = _buttons.get_child(2)
	options_button.grab_focus()


func _on_quit() -> void:
	game.set_paused(false)
	game.change_requested.emit(Enums.Screen.MENU)
