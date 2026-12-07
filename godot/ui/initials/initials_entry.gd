class_name InitialsEntry
extends Control
## Arcade-style 3-letter name entry. Up/down changes the letter, left/right moves, fire confirms.

signal confirmed(initials: String)

const LETTERS := "ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789 "
const LENGTH := 3
const SLOT_WIDTH := 110.0
const LETTER_SIZE := 96
const BLINK_SPEED := 8.0
const ARROW_SIZE := 16.0

var _indices: Array[int] = [0, 0, 0]
var _cursor := 0
var _time := 0.0
var _is_active := false


func _ready() -> void:
	custom_minimum_size = Vector2(SLOT_WIDTH * LENGTH, 220)
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func _process(delta: float) -> void:
	_time += delta
	queue_redraw()


func activate() -> void:
	_is_active = true
	visible = true
	_cursor = 0


func _unhandled_input(event: InputEvent) -> void:
	if not _is_active:
		return
	var is_handled := true
	if event.is_action_pressed(&"ui_up") or event.is_action_pressed(&"move_up"):
		_step_letter(1)
	elif event.is_action_pressed(&"ui_down") or event.is_action_pressed(&"move_down"):
		_step_letter(-1)
	elif event.is_action_pressed(&"ui_left") or event.is_action_pressed(&"move_left"):
		_cursor = maxi(_cursor - 1, 0)
		Audio.play_sfx(&"menu_move")
	elif event.is_action_pressed(&"ui_right") or event.is_action_pressed(&"move_right"):
		_cursor = mini(_cursor + 1, LENGTH - 1)
		Audio.play_sfx(&"menu_move")
	elif event.is_action_pressed(&"fire") or event.is_action_pressed(&"ui_accept"):
		Audio.play_sfx(&"menu_confirm")
		if _cursor < LENGTH - 1:
			_cursor += 1
		else:
			_is_active = false
			confirmed.emit(initials())
	else:
		is_handled = false
	if is_handled:
		get_viewport().set_input_as_handled()


func initials() -> String:
	var text := ""
	for index in _indices:
		text += LETTERS[index]
	return text.strip_edges() if not text.strip_edges().is_empty() else "DOG"


func _step_letter(direction: int) -> void:
	_indices[_cursor] = posmod(_indices[_cursor] + direction, LETTERS.length())
	Audio.play_sfx(&"menu_move", 0.0, 1.2)


func _draw() -> void:
	for i in LENGTH:
		var center := Vector2(SLOT_WIDTH * (i + 0.5), 110)
		var is_current := i == _cursor and _is_active
		var color := UiStyle.YELLOW if is_current else UiStyle.TEXT
		if is_current and sin(_time * BLINK_SPEED) < -0.4:
			color = Color(color, 0.45)
		UiStyle.draw_text(self, LETTERS[_indices[i]], center + Vector2(0, 34), LETTER_SIZE, Neon.edge(color, 1.15))
		draw_line(center + Vector2(-40, 56), center + Vector2(40, 56), Neon.edge(color, 1.2), 5.0, true)
		if is_current:
			var up := center + Vector2(0, -78)
			var down := center + Vector2(0, 84)
			draw_colored_polygon(PackedVector2Array([up + Vector2(-ARROW_SIZE, 10), up + Vector2(ARROW_SIZE, 10), up + Vector2(0, -10)]), Neon.edge(UiStyle.CYAN, 1.3))
			draw_colored_polygon(PackedVector2Array([down + Vector2(-ARROW_SIZE, -10), down + Vector2(ARROW_SIZE, -10), down + Vector2(0, 10)]), Neon.edge(UiStyle.CYAN, 1.3))
