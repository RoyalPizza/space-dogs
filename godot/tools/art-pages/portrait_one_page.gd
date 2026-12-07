extends Node2D
## Art review page: one cat pilot portrait in every mood, plus dimmed and half size.
## Pick the portrait with the PORTRAIT environment variable (a res:// script path).

const MOODS: Array[Enums.Mood] = [
	Enums.Mood.NEUTRAL,
	Enums.Mood.TALKING,
	Enums.Mood.GRIN,
	Enums.Mood.WINCE,
	Enums.Mood.SHOUT,
	Enums.Mood.ANGRY,
	Enums.Mood.DEFEATED,
]
const SPACING := 268.0
const SCALE := 0.86


func _ready() -> void:
	var path := OS.get_environment("PORTRAIT")
	var script: Script = load(path)
	for i in MOODS.size():
		_add(script, Vector2(150 + i * SPACING, 250), SCALE, MOODS[i], false)

	var speaking := _add(script, Vector2(300, 720), 1.2, Enums.Mood.TALKING, false)
	# Only Pix and Purr have a speaker: Pix talks, Purr looks at her.
	speaking.set("speaker", 1)
	_add(script, Vector2(720, 720), 1.2, Enums.Mood.NEUTRAL, true)
	_add(script, Vector2(1050, 720), 0.5, Enums.Mood.NEUTRAL, false)
	_add(script, Vector2(1250, 720), 0.5, Enums.Mood.ANGRY, false)
	_add(script, Vector2(1450, 720), 0.5, Enums.Mood.TALKING, false)
	_add(script, Vector2(1650, 720), 0.5, Enums.Mood.DEFEATED, false)


func _add(script: Script, at: Vector2, size: float, mood: Enums.Mood, is_dimmed: bool) -> Node2D:
	var portrait: Node2D = script.new()
	portrait.set("mood", mood)
	portrait.set("is_dimmed", is_dimmed)
	portrait.position = at
	portrait.scale = Vector2(size, size)
	add_child(portrait)
	return portrait
