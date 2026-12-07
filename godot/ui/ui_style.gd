class_name UiStyle
## Shared look for menus: neon buttons, labels and panels, plus menu sounds.

const FONT: Font = preload("res://ui/fonts/main_font.tres")
const CYAN := Color(0.3, 0.95, 1.0)
const ORANGE := Color(1.0, 0.6, 0.2)
const YELLOW := Color(1.0, 0.88, 0.25)
const RED := Color(1.0, 0.3, 0.35)
const TEXT := Color(0.9, 0.94, 1.0)
const DIM := Color(0.55, 0.62, 0.8)
const PANEL := Color(0.03, 0.05, 0.12, 0.88)
const BUTTON_HEIGHT := 60.0
const BUTTON_FONT_SIZE := 30


## A neon menu button. Plays the menu sounds on focus and press.
static func button(text: String, color: Color = CYAN, width: float = 420.0) -> Button:
	var node := Button.new()
	node.text = text
	node.custom_minimum_size = Vector2(width, BUTTON_HEIGHT)
	node.focus_mode = Control.FOCUS_ALL
	node.add_theme_font_override(&"font", FONT)
	node.add_theme_font_size_override(&"font_size", BUTTON_FONT_SIZE)
	node.add_theme_color_override(&"font_color", color)
	for state: StringName in [&"font_hover_color", &"font_focus_color", &"font_pressed_color", &"font_hover_pressed_color"]:
		node.add_theme_color_override(state, Color.WHITE)
	for state: StringName in [&"normal", &"hover", &"pressed", &"focus"]:
		var style := StyleBoxFlat.new()
		var is_lit := state != &"normal"
		style.bg_color = Color(color.r * 0.3, color.g * 0.3, color.b * 0.35, 0.95) if is_lit \
				else Color(color.r * 0.08, color.g * 0.08, color.b * 0.14, 0.9)
		style.border_color = Neon.edge(color, 1.3) if is_lit else Color(color, 0.45)
		style.set_border_width_all(3 if is_lit else 2)
		style.set_corner_radius_all(12)
		style.content_margin_left = 20
		style.content_margin_right = 20
		if is_lit:
			style.shadow_color = Color(color, 0.35)
			style.shadow_size = 10
		node.add_theme_stylebox_override(state, style)
	node.mouse_entered.connect(node.grab_focus)
	node.focus_entered.connect(Audio.play_sfx.bind(&"menu_move", 0.0, 1.0))
	node.pressed.connect(Audio.play_sfx.bind(&"menu_confirm", 0.0, 1.0))
	return node


static func label(text: String, size: int, color: Color = TEXT, align: HorizontalAlignment = HORIZONTAL_ALIGNMENT_LEFT) -> Label:
	var node := Label.new()
	node.text = text
	node.horizontal_alignment = align
	node.add_theme_font_override(&"font", FONT)
	node.add_theme_font_size_override(&"font_size", size)
	node.add_theme_color_override(&"font_color", color)
	node.add_theme_color_override(&"font_outline_color", Color(0, 0, 0, 0.85))
	node.add_theme_constant_override(&"outline_size", maxi(size / 6, 4))
	node.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return node


static func panel_style(color: Color) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = PANEL
	style.border_color = Neon.edge(color, 1.1)
	style.set_border_width_all(2)
	style.set_corner_radius_all(16)
	style.set_content_margin_all(28)
	style.shadow_color = Color(color, 0.25)
	style.shadow_size = 18
	return style


## Draws [param text] on [param canvas] with an outline. Used by screens that draw themselves.
static func draw_text(
		canvas: CanvasItem,
		text: String,
		at: Vector2,
		size: int,
		color: Color,
		align: HorizontalAlignment = HORIZONTAL_ALIGNMENT_CENTER,
		outline: int = 8,
) -> void:
	var width := FONT.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x
	var x := at.x
	if align == HORIZONTAL_ALIGNMENT_CENTER:
		x -= width * 0.5
	elif align == HORIZONTAL_ALIGNMENT_RIGHT:
		x -= width
	canvas.draw_string_outline(FONT, Vector2(x, at.y), text, HORIZONTAL_ALIGNMENT_LEFT, -1, size, outline, Color(0, 0, 0, color.a * 0.85))
	canvas.draw_string(FONT, Vector2(x, at.y), text, HORIZONTAL_ALIGNMENT_LEFT, -1, size, color)
