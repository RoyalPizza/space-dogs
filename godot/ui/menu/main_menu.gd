extends Screen
## Main menu: Commander Ace stands beside the title, his ship waits on the launch pad, and cats
## dive about in the distance. Start Game, High Scores, Options, Quit.

const ACE := preload("res://art/ace/ace_art.gd")
const LOGO := preload("res://art/logo/logo_art.gd")
const STARFIELD := preload("res://art/backgrounds/starfield_art.gd")
const SHIP := preload("res://art/player/good_boy_art.gd")
const DEMO_ENEMIES: Array[GDScript] = [
	preload("res://art/enemies/kitten_drone_art.gd"),
	preload("res://art/enemies/tabby_striker_art.gd"),
	preload("res://art/enemies/kitten_drone_art.gd"),
	preload("res://art/enemies/laser_lynx_art.gd"),
]

const ACE_AT := Vector2(420, 560)
const LOGO_AT := Vector2(1250, 270)
const LOGO_SCALE := 0.8
const MENU_AT := Vector2(1030, 560)
const MENU_WIDTH := 440.0
const PAD_AT := Vector2(1700, 930)
const SHIP_SCALE := 1.25
const DEMO_SCALE := 0.7
const DEMO_ALPHA := 0.5
## Each demo enemy loops on a figure-eight: centre, size and speed.
const DEMO_CENTER := Vector2(1250, 360)
const DEMO_SIZE := Vector2(1300, 560)
const DEMO_SPEED := 0.32
const PAD_LIGHTS := 6

var _time := 0.0
var _menu: VBoxContainer = null
var _options: OptionsPanel = null
var _demo: Array[Node2D] = []
var _ship: Node2D = null


func _ready() -> void:
	var stars: Node2D = STARFIELD.new()
	stars.set(&"speed", 60.0)
	add_child(stars)

	for i in DEMO_ENEMIES.size():
		var enemy: Node2D = DEMO_ENEMIES[i].new()
		enemy.scale = Vector2.ONE * DEMO_SCALE
		enemy.modulate = Color(1, 1, 1, DEMO_ALPHA)
		add_child(enemy)
		_demo.append(enemy)

	var ace: Node2D = ACE.new()
	ace.position = ACE_AT
	ace.set(&"pose", 0)
	ace.set(&"mood", Enums.Mood.GRIN)
	add_child(ace)

	var logo: Node2D = LOGO.new()
	logo.position = LOGO_AT
	logo.scale = Vector2.ONE * LOGO_SCALE
	add_child(logo)

	_ship = SHIP.new()
	_ship.position = PAD_AT + Vector2(0, -60)
	_ship.scale = Vector2.ONE * SHIP_SCALE
	_ship.set(&"thrust", 0.15)
	add_child(_ship)

	_menu = VBoxContainer.new()
	_menu.position = MENU_AT
	_menu.add_theme_constant_override(&"separation", 18)
	add_child(_menu)
	_add_button(tr("ui.start"), UiStyle.ORANGE, _on_start)
	_add_button(tr("ui.high_scores"), UiStyle.CYAN, _on_high_scores)
	_add_button(tr("ui.options"), UiStyle.CYAN, _on_options)
	_add_button(tr("ui.quit"), UiStyle.DIM, _on_quit)

	var hint := UiStyle.label(tr("ui.controls"), 22, UiStyle.DIM, HORIZONTAL_ALIGNMENT_CENTER)
	hint.position = Vector2(0, 1030)
	hint.size = Vector2(1920, 30)
	add_child(hint)

	var overlay := CanvasLayer.new()
	overlay.layer = 5
	add_child(overlay)
	_options = OptionsPanel.new()
	_options.visible = false
	_options.position = Vector2(960 - OptionsPanel.WIDTH * 0.5, 230)
	_options.closed.connect(_on_options_closed)
	overlay.add_child(_options)

	Audio.play_music(&"title_theme")
	var first: Button = _menu.get_child(0)
	first.grab_focus()


func _process(delta: float) -> void:
	_time += delta
	for i in _demo.size():
		var t := _time * DEMO_SPEED + i * TAU / _demo.size()
		var at := DEMO_CENTER + Vector2(sin(t) * DEMO_SIZE.x * 0.5, sin(t * 2.0) * DEMO_SIZE.y * 0.5)
		var ahead := DEMO_CENTER + Vector2(sin(t + 0.05) * DEMO_SIZE.x * 0.5, sin((t + 0.05) * 2.0) * DEMO_SIZE.y * 0.5)
		_demo[i].position = at
		_demo[i].rotation = (ahead - at).angle() - PI * 0.5
	_ship.position.y = PAD_AT.y - 60.0 + sin(_time * 1.6) * 4.0
	queue_redraw()


func _draw() -> void:
	# Launch pad under the parked ship.
	var glow := 0.6 + 0.4 * sin(_time * 2.0)
	Neon.shape(self, Neon.ellipse(PAD_AT, Vector2(150, 34), 40), Color(0.05, 0.08, 0.16), UiStyle.CYAN, 3.0)
	Neon.line(self, Neon.ellipse(PAD_AT, Vector2(110, 22), 40), Color(UiStyle.CYAN, 0.5 * glow), 2.0, true)
	for i in PAD_LIGHTS:
		var angle := TAU * i / PAD_LIGHTS + _time * 0.8
		var at := PAD_AT + Vector2(cos(angle) * 150.0, sin(angle) * 34.0)
		var is_lit := fmod(_time * 3.0 + i, PAD_LIGHTS) < 1.0
		Neon.glow_dot(self, at, 4.0 if is_lit else 2.5, UiStyle.ORANGE if is_lit else UiStyle.DIM)
	var beam := PackedVector2Array([
		PAD_AT + Vector2(-60, 0), PAD_AT + Vector2(60, 0), PAD_AT + Vector2(30, -140), PAD_AT + Vector2(-30, -140),
	])
	draw_colored_polygon(beam, Color(0.3, 0.9, 1.0, 0.05 * glow))


func _add_button(text: String, color: Color, action: Callable) -> void:
	var button := UiStyle.button(text, color, MENU_WIDTH)
	button.pressed.connect(action)
	_menu.add_child(button)


func _on_start() -> void:
	run.start_stage = 1
	change_requested.emit(Enums.Screen.GAME)


func _on_high_scores() -> void:
	change_requested.emit(Enums.Screen.HIGH_SCORES)


func _on_options() -> void:
	_menu.visible = false
	_options.open()


func _on_options_closed() -> void:
	_menu.visible = true
	var options_button: Button = _menu.get_child(2)
	options_button.grab_focus()


func _on_quit() -> void:
	change_requested.emit(Enums.Screen.QUIT)
