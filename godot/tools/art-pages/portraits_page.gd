extends Node2D
## Art review page: all five cat pilot portraits. Top row talking, bottom row angry and defeated
## at half size, plus one dimmed.

const PORTRAITS: Array[Script] = [
	preload("res://art/portraits/big_tom_portrait_art.gd"),
	preload("res://art/portraits/purrcilla_portrait_art.gd"),
	preload("res://art/portraits/clawson_portrait_art.gd"),
	preload("res://art/portraits/pix_and_purr_portrait_art.gd"),
	preload("res://art/portraits/emperor_whiskers_portrait_art.gd"),
]
const SPACING := 360.0


func _ready() -> void:
	for i in PORTRAITS.size():
		var x := 240.0 + i * SPACING
		_add(PORTRAITS[i], Vector2(x, 220), 1.0, Enums.Mood.TALKING, false)
		_add(PORTRAITS[i], Vector2(x - 80, 560), 0.5, Enums.Mood.ANGRY, false)
		_add(PORTRAITS[i], Vector2(x + 80, 560), 0.5, Enums.Mood.DEFEATED, false)
		_add(PORTRAITS[i], Vector2(x - 80, 780), 0.5, Enums.Mood.GRIN, false)
		_add(PORTRAITS[i], Vector2(x + 80, 780), 0.5, Enums.Mood.NEUTRAL, true)
		_add(PORTRAITS[i], Vector2(x, 980), 0.4, Enums.Mood.SHOUT, false)


func _add(script: Script, at: Vector2, size: float, mood: Enums.Mood, is_dimmed: bool) -> void:
	var portrait: Node2D = script.new()
	portrait.set("mood", mood)
	portrait.set("is_dimmed", is_dimmed)
	portrait.position = at
	portrait.scale = Vector2(size, size)
	add_child(portrait)
