extends Node2D
## Art review page: one big Ace portrait for detail work.

const ACE_PORTRAIT := preload("res://art/ace/ace_portrait_art.gd")


func _ready() -> void:
	var moods: Array[Enums.Mood] = [Enums.Mood.NEUTRAL, Enums.Mood.GRIN]
	for i in moods.size():
		var portrait: Node2D = ACE_PORTRAIT.new()
		portrait.set(&"mood", moods[i])
		portrait.scale = Vector2(2.2, 2.2)
		portrait.position = Vector2(500 + i * 900, 560)
		add_child(portrait)
