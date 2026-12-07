extends Node2D
## Art review page: Ace's portrait in every expression, plus small sizes.

const ACE_PORTRAIT := preload("res://art/ace/ace_portrait_art.gd")
const HEAD := preload("res://art/ace/ace_head.gd")


func _ready() -> void:
	var moods: Array[Enums.Mood] = [
		Enums.Mood.NEUTRAL,
		Enums.Mood.TALKING,
		Enums.Mood.GRIN,
		Enums.Mood.WINCE,
		Enums.Mood.SHOUT,
	]
	for i in moods.size():
		var portrait: Node2D = ACE_PORTRAIT.new()
		portrait.set(&"mood", moods[i])
		portrait.position = Vector2(200 + i * 380, 280)
		add_child(portrait)

	var dimmed: Node2D = ACE_PORTRAIT.new()
	dimmed.set(&"is_dimmed", true)
	dimmed.position = Vector2(200, 760)
	add_child(dimmed)

	var small: Node2D = ACE_PORTRAIT.new()
	small.scale = Vector2(0.5, 0.5)
	small.position = Vector2(520, 760)
	add_child(small)

	var tiny: Node2D = ACE_PORTRAIT.new()
	tiny.scale = Vector2(0.25, 0.25)
	tiny.position = Vector2(700, 760)
	add_child(tiny)
