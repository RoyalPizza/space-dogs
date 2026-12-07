extends SceneTree
## Writes the game's input map into project.godot. Re-run after changing it:
##   godot_console --headless --path godot -s res://tools/launch.gd -- res://tools/setup_input.gd

const DEADZONE := 0.25

## Action -> keys, joypad buttons, joypad axes ([axis, direction]).
const ACTIONS: Dictionary[String, Dictionary] = {
	"move_left": {"keys": [KEY_A, KEY_LEFT], "buttons": [JOY_BUTTON_DPAD_LEFT], "axes": [[JOY_AXIS_LEFT_X, -1.0]]},
	"move_right": {"keys": [KEY_D, KEY_RIGHT], "buttons": [JOY_BUTTON_DPAD_RIGHT], "axes": [[JOY_AXIS_LEFT_X, 1.0]]},
	"move_up": {"keys": [KEY_W, KEY_UP], "buttons": [JOY_BUTTON_DPAD_UP], "axes": [[JOY_AXIS_LEFT_Y, -1.0]]},
	"move_down": {"keys": [KEY_S, KEY_DOWN], "buttons": [JOY_BUTTON_DPAD_DOWN], "axes": [[JOY_AXIS_LEFT_Y, 1.0]]},
	"fire": {"keys": [KEY_SPACE, KEY_J], "buttons": [JOY_BUTTON_A], "axes": [[JOY_AXIS_TRIGGER_RIGHT, 1.0]]},
	"bomb": {"keys": [KEY_SHIFT, KEY_K], "buttons": [JOY_BUTTON_B], "axes": [[JOY_AXIS_TRIGGER_LEFT, 1.0]]},
	"pause": {"keys": [KEY_ESCAPE, KEY_P], "buttons": [JOY_BUTTON_START], "axes": []},
}


func _initialize() -> void:
	for action: String in ACTIONS:
		var spec: Dictionary = ACTIONS[action]
		var events: Array[InputEvent] = []
		for key: Key in spec["keys"]:
			var event := InputEventKey.new()
			event.physical_keycode = key
			events.append(event)
		for button: JoyButton in spec["buttons"]:
			var event := InputEventJoypadButton.new()
			event.button_index = button
			events.append(event)
		for axis_spec: Array in spec["axes"]:
			var event := InputEventJoypadMotion.new()
			event.axis = axis_spec[0]
			event.axis_value = axis_spec[1]
			events.append(event)
		ProjectSettings.set_setting("input/" + action, {"deadzone": DEADZONE, "events": events})

	var error := ProjectSettings.save()
	if error != OK:
		YotesLog.error("Couldn't save project settings: %s" % error_string(error), "Input")
		quit(1)
		return
	YotesLog.info("Input map saved (%d actions)" % ACTIONS.size(), "Input")
	quit(0)
