class_name KittenDrone
extends Enemy
## Kitten Drone: the basic grunt. Swoops down through the player and fires one aimed shot.

## The shot comes once the drone is this far down the screen.
const SHOT_HEIGHT := 360.0

var _has_shot := false


func _begin_dive() -> void:
	super._begin_dive()
	_has_shot = false


func _dive(delta: float) -> void:
	var player_y := _game.player.position.y
	if not _has_shot and position.y > SHOT_HEIGHT and position.y < player_y - 160.0:
		_has_shot = true
		_shoot()
	if _follow_path(delta):
		_return_from_top()
