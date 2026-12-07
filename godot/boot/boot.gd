extends Node
## Master scene. The game always starts here: it holds the glow environment, shows one screen at a
## time, and fades between screens when one asks to change.

const SCREENS: Dictionary[Enums.Screen, String] = {
	Enums.Screen.SPLASH: "res://ui/splash/splash.tscn",
	Enums.Screen.MENU: "res://ui/menu/main_menu.tscn",
	Enums.Screen.GAME: "res://game/game.tscn",
	Enums.Screen.HIGH_SCORES: "res://ui/high_scores/high_scores.tscn",
	Enums.Screen.GAME_OVER: "res://ui/game_over/game_over.tscn",
	Enums.Screen.VICTORY: "res://ui/victory/victory.tscn",
}
const FADE_SECONDS := 0.3

var _run := RunResult.new()
var _screen: Screen = null
var _next := Enums.Screen.SPLASH
var _fade := 1.0
var _is_fading_out := false

@onready var _holder: Node = %Screens
@onready var _fader: ColorRect = %Fader


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	if Cheats.is_skip_menu:
		_run.start_stage = Cheats.start_stage
		_show(Enums.Screen.GAME)
	else:
		_show(Enums.Screen.SPLASH)


func _process(delta: float) -> void:
	var real_delta := delta / maxf(Engine.time_scale, 0.001)
	if _is_fading_out:
		_fade = minf(_fade + real_delta / FADE_SECONDS, 1.0)
		if _fade >= 1.0:
			_is_fading_out = false
			_show(_next)
	else:
		_fade = maxf(_fade - real_delta / FADE_SECONDS, 0.0)
	_fader.color.a = _fade
	_fader.visible = _fade > 0.0


func _on_change_requested(screen: Enums.Screen) -> void:
	if screen == Enums.Screen.QUIT:
		get_tree().quit()
		return
	if screen == Enums.Screen.GAME and _screen is not Game:
		var start := _run.start_stage
		_run = RunResult.new()
		_run.start_stage = start
	_next = screen
	_is_fading_out = true


func _show(screen: Enums.Screen) -> void:
	get_tree().paused = false
	Engine.time_scale = Cheats.timescale
	if _screen != null:
		_screen.queue_free()
		_screen = null

	var path: String = SCREENS.get(screen, "")
	if path.is_empty() or not ResourceLoader.exists(path):
		YotesLog.error("No scene for screen %s (%s)" % [Enums.Screen.keys()[screen], path], "Boot")
		if screen != Enums.Screen.MENU:
			_show(Enums.Screen.MENU)
		return

	var scene: PackedScene = load(path)
	_screen = scene.instantiate()
	_screen.run = _run
	_screen.change_requested.connect(_on_change_requested)
	_holder.add_child(_screen)
