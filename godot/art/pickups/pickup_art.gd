@tool
class_name PickupArt
extends Node2D
## An upgrade pickup: a glowing badge with the upgrade's icon, gently bobbing with a sweeping shine.

const Icons := preload("res://art/pickups/pickup_icons.gd")
const RADIUS := 22.0
const BOB_HEIGHT := 3.0
const BOB_SPEED := 3.0
const BADGE_FILL := Color(0.04, 0.04, 0.08)

@export var kind := Enums.Pickup.HOT_DOG_CANNON

var _time := 0.0


func _process(delta: float) -> void:
	_time += delta
	queue_redraw()


func _draw() -> void:
	var color := Icons.color_of(kind)
	var center := Vector2(0, sin(_time * BOB_SPEED) * BOB_HEIGHT)
	var pulse := 0.5 + 0.5 * sin(_time * 5.0)

	draw_circle(center, RADIUS * 1.7, Color(color.r, color.g, color.b, 0.08 + 0.06 * pulse))
	Neon.circle(self, center, RADIUS, BADGE_FILL, color, 2.5)
	var inner := Neon.ellipse(center, Vector2(RADIUS - 5.0, RADIUS - 5.0), 32)
	inner.append(inner[0])
	draw_polyline(inner, Color(color.r, color.g, color.b, 0.35), 1.2, true)

	var sweep := fmod(_time * 1.2, TAU)
	var shine := Neon.arc(center, Vector2(RADIUS, RADIUS), sweep, sweep + 0.7, 8)
	draw_polyline(shine, Color(2.5, 2.5, 2.5, 0.8), 2.5, true)

	Icons.draw_icon(self, kind, center, 1.0)
