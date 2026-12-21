extends Node
## Debug cheats and launch options. Debug builds only; release builds ignore all of this.
## Launch options (after --): --stage <n> --boss --seed <n> --god --give <pickup>
##   --timescale <x> --skip-menu --mute-music --scenario <file> --shot <seconds> <file.png> (screenshot, then quit)

const AUTOPILOT_PATH := "res://tests/autopilot/autopilot.gd"

## Stage to start on, 0 = normal flow from the menu.
var start_stage := 0
var is_boss_skip := false
var is_god := false
var is_skip_menu := false
var give: Array[Enums.Pickup] = []
var scenario_path := ""
var timescale := 1.0
var _shot_left := -1.0
var _shot_path := ""


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	if not OS.is_debug_build():
		return
	var args := OS.get_cmdline_user_args()
	var i := 0
	while i < args.size():
		var arg := args[i]
		var value := args[i + 1] if i + 1 < args.size() else ""
		match arg:
			"--stage":
				start_stage = value.to_int()
				is_skip_menu = true
				i += 1
			"--boss":
				is_boss_skip = true
				is_skip_menu = true
			"--seed":
				Rng.reseed(value.to_int())
				i += 1
			"--god":
				is_god = true
			"--give":
				var key := value.to_upper()
				if Enums.Pickup.has(key):
					give.append(Enums.Pickup[key])
				else:
					YotesLog.error("--give: no pickup %s" % value, "Cheats")
				i += 1
			"--timescale":
				set_timescale(value.to_float())
				i += 1
			"--skip-menu":
				is_skip_menu = true
			"--mute-music":
				# For trailer and video capture: sound effects only.
				AudioServer.set_bus_mute(AudioServer.get_bus_index(&"Music"), true)
			"--hold":
				# Holds an input action down for the whole run, like a player would.
				Input.action_press(StringName(value))
				i += 1
			"--shot":
				_shot_left = value.to_float()
				_shot_path = args[i + 2] if i + 2 < args.size() else "user://shot.png"
				i += 2
			"--scenario":
				scenario_path = value
				is_skip_menu = true
				i += 1
			"--autopilot":
				# The test autopilot plays the game through real input. See tests/autopilot/.
				is_skip_menu = true
				if ResourceLoader.exists(AUTOPILOT_PATH):
					var autopilot: Node = load(AUTOPILOT_PATH).new()
					get_tree().root.add_child.call_deferred(autopilot)
		i += 1
	if is_skip_menu and start_stage == 0:
		start_stage = 1


func _process(delta: float) -> void:
	if _shot_left < 0.0:
		return
	_shot_left -= delta / maxf(Engine.time_scale, 0.001)
	if _shot_left < 0.0:
		_save_shot()
		get_tree().quit(0)


## Speeds the whole game up or down. Physics ticks scale too, so each step is the same.
func set_timescale(scale: float) -> void:
	timescale = maxf(scale, 0.01)
	Engine.time_scale = timescale
	Engine.physics_ticks_per_second = int(60.0 * maxf(timescale, 1.0))
	Engine.max_physics_steps_per_frame = maxi(8, int(8.0 * timescale))


func _save_shot() -> void:
	# With HDR 2D the viewport holds linear colour; convert at float precision so it matches the screen.
	var image := get_viewport().get_texture().get_image()
	image.convert(Image.FORMAT_RGBAF)
	for y in image.get_height():
		for x in image.get_width():
			image.set_pixel(x, y, image.get_pixel(x, y).clamp().linear_to_srgb())
	image.convert(Image.FORMAT_RGBA8)
	var error := image.save_png(_shot_path)
	if error != OK:
		YotesLog.error("Couldn't save shot %s" % _shot_path, "Cheats")
	else:
		YotesLog.info("Saved shot %s" % _shot_path, "Cheats")
