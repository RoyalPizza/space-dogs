@tool
class_name BombIconArt
extends Node2D
## A Bark Bomb on the HUD. The same bomb as the pickup icon, without the badge.

const Icons := preload("res://art/pickups/pickup_icons.gd")
const SPENT_TINT := Color(0.3, 0.3, 0.3, 0.6)

## Dims the icon for an empty bomb slot.
@export var is_spent := false:
	set(value):
		is_spent = value
		modulate = SPENT_TINT if is_spent else Color.WHITE


func _draw() -> void:
	Icons.draw_bomb(self, Vector2.ZERO, 1.0)
