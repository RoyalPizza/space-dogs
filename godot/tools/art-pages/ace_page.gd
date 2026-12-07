extends Node2D
## Art review page: Ace's full figure in each pose.

const ACE := preload("res://art/ace/ace_art.gd")


func _ready() -> void:
	var stand: Node2D = ACE.new()
	stand.position = Vector2(420, 560)
	stand.scale = Vector2(1.05, 1.05)
	add_child(stand)

	var poses: Array[int] = [1, 2]
	for i in poses.size():
		var ace: Node2D = ACE.new()
		ace.set(&"pose", poses[i])
		ace.position = Vector2(1100 + i * 520, 600)
		ace.scale = Vector2(0.75, 0.75)
		add_child(ace)
