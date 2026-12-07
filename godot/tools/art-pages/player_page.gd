extends Node2D
## Art review page: the player ship at several tilts and sizes.


func _ready() -> void:
	var tilts: Array[float] = [-1.0, -0.5, 0.0, 0.5, 1.0]
	for i in tilts.size():
		var ship := GoodBoyArt.new()
		ship.tilt = tilts[i]
		ship.position = Vector2(260 + i * 340, 360)
		ship.scale = Vector2(2.5, 2.5)
		add_child(ship)

	var small := GoodBoyArt.new()
	small.position = Vector2(960, 860)
	add_child(small)
