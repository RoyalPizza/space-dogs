extends Screen
## Opening logo: the neon title flickers on like a sign, a tagline fades in, then the main menu.
## Any key skips.

const LOGO := preload("res://art/logo/logo_art.gd")
const STARFIELD := preload("res://art/backgrounds/starfield_art.gd")
const SECONDS := 3.4
const IGNITE_SECONDS := 0.9
const TAGLINE_AT := 1.4
const FLICKERS: Array[float] = [0.1, 0.18, 0.3, 0.36, 0.55, 0.62]
const LOGO_AT := Vector2(960, 470)

var _time := 0.0
var _is_leaving := false
var _logo: Node2D = null
var _tagline: Label = null


func _ready() -> void:
	var stars: Node2D = STARFIELD.new()
	stars.set(&"speed", 40.0)
	add_child(stars)
	_logo = LOGO.new()
	_logo.position = LOGO_AT
	_logo.modulate.a = 0.0
	add_child(_logo)
	_tagline = UiStyle.label(tr("ui.tagline"), 34, UiStyle.DIM, HORIZONTAL_ALIGNMENT_CENTER)
	_tagline.position = Vector2(0, 760)
	_tagline.size = Vector2(1920, 50)
	_tagline.modulate.a = 0.0
	add_child(_tagline)


func _process(delta: float) -> void:
	_time += delta
	_logo.modulate.a = _ignite_alpha()
	_logo.scale = Vector2.ONE * (1.0 + 0.04 * maxf(1.0 - _time / IGNITE_SECONDS, 0.0))
	_tagline.modulate.a = clampf((_time - TAGLINE_AT) * 2.0, 0.0, 1.0)
	if _time >= SECONDS:
		_leave()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_pressed() and not event.is_echo() and (event is InputEventKey or event is InputEventJoypadButton or event is InputEventMouseButton):
		_leave()


## Off, then a few flickers, then fully lit: like a neon sign switching on.
func _ignite_alpha() -> float:
	if _time >= IGNITE_SECONDS:
		return 1.0
	var t := _time / IGNITE_SECONDS
	var is_on := false
	for i in range(0, FLICKERS.size(), 2):
		if t >= FLICKERS[i] and t < FLICKERS[i + 1]:
			is_on = true
	return 1.0 if is_on or t > 0.7 else 0.08


func _leave() -> void:
	if _is_leaving:
		return
	_is_leaving = true
	change_requested.emit(Enums.Screen.MENU)
