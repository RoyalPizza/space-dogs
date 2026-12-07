extends Screen
## The top 10 table. The best score glows gold; any key goes back to the menu.

const STARFIELD := preload("res://art/backgrounds/starfield_art.gd")
const LIFE_ICON := preload("res://art/hud/life_icon_art.gd")
const TOP := 300.0
const ROW_HEIGHT := 62.0
const RANK_X := 640.0
const NAME_X := 820.0
const SCORE_X := 1280.0
const REVEAL_PER_ROW := 0.07
const TITLE_Y := 190.0

var _time := 0.0


func _ready() -> void:
	var stars: Node2D = STARFIELD.new()
	stars.set(&"speed", 50.0)
	add_child(stars)
	var badge: Node2D = LIFE_ICON.new()
	badge.position = Vector2(960, 95)
	badge.scale = Vector2(1.8, 1.8)
	add_child(badge)
	var back := UiStyle.button(tr("ui.back"), UiStyle.ORANGE, 320.0)
	back.position = Vector2(960 - 160, 960)
	back.pressed.connect(_on_back)
	add_child(back)
	back.grab_focus()
	Audio.play_music(&"title_theme")


func _process(delta: float) -> void:
	_time += delta
	queue_redraw()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed(&"ui_cancel") or event.is_action_pressed(&"pause"):
		_on_back()


func _draw() -> void:
	draw_rect(Rect2(540, 230, 840, 700), Color(0.02, 0.04, 0.1, 0.82))
	draw_rect(Rect2(540, 230, 840, 700), Neon.edge(UiStyle.CYAN, 1.1), false, 2.0)
	UiStyle.draw_text(self, tr("ui.high_scores"), Vector2(960, TITLE_Y), 64, Neon.edge(UiStyle.CYAN, 1.3), HORIZONTAL_ALIGNMENT_CENTER, 10)
	UiStyle.draw_text(self, tr("ui.rank"), Vector2(RANK_X, TOP - 20), 22, UiStyle.DIM, HORIZONTAL_ALIGNMENT_LEFT)
	UiStyle.draw_text(self, tr("ui.name"), Vector2(NAME_X, TOP - 20), 22, UiStyle.DIM, HORIZONTAL_ALIGNMENT_LEFT)
	UiStyle.draw_text(self, tr("ui.score"), Vector2(SCORE_X, TOP - 20), 22, UiStyle.DIM, HORIZONTAL_ALIGNMENT_RIGHT)
	for i in Save.high_scores.size():
		var reveal := clampf((_time - i * REVEAL_PER_ROW) * 5.0, 0.0, 1.0)
		if reveal <= 0.0:
			continue
		var y := TOP + 50.0 + i * ROW_HEIGHT
		var slide := (1.0 - reveal) * 80.0
		var color := UiStyle.YELLOW if i == 0 else (UiStyle.TEXT if i < 3 else UiStyle.DIM.lightened(0.3))
		if i == 0:
			color = Neon.edge(color, 1.1 + 0.15 * sin(_time * 4.0))
		color.a = reveal
		UiStyle.draw_text(self, "%d." % (i + 1), Vector2(RANK_X + slide, y), 36, color, HORIZONTAL_ALIGNMENT_LEFT)
		UiStyle.draw_text(self, Save.high_score_names[i], Vector2(NAME_X + slide, y), 36, color, HORIZONTAL_ALIGNMENT_LEFT)
		UiStyle.draw_text(self, "%08d" % Save.high_scores[i], Vector2(SCORE_X + slide, y), 36, color, HORIZONTAL_ALIGNMENT_RIGHT)


func _on_back() -> void:
	change_requested.emit(Enums.Screen.MENU)
