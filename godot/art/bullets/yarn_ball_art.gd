@tool
class_name YarnBallArt
extends Node2D
## The Yarn Bomber's bomb: a tumbling red yarn ball with a loose strand. Bursts into 6 bullets.

const YARN := Color(1.0, 0.3, 0.35)
const YARN_DARK := Color(0.45, 0.06, 0.1)
const RADIUS := 13.0

var _time := 0.0


func _process(delta: float) -> void:
	_time += delta
	queue_redraw()


func _draw() -> void:
	var strand := PackedVector2Array()
	for i in 10:
		var t := i / 9.0
		strand.append(Vector2(sin(_time * 6.0 + t * 5.0) * 4.0 * t, -RADIUS - t * 22.0))
	draw_polyline(strand, Neon.edge(YARN, 1.2), 2.0, true)

	Neon.circle(self, Vector2.ZERO, RADIUS, YARN_DARK, YARN, 2.5)
	var spin := _time * 2.5
	for i in 4:
		var angle := spin + i * PI / 4.0
		var wrap := Neon.arc(Vector2.ZERO, Vector2(RADIUS * 0.85, RADIUS * 0.4), 0.0, PI, 12)
		var turned := PackedVector2Array()
		for point in wrap:
			turned.append(point.rotated(angle))
		draw_polyline(turned, Neon.edge(YARN, 1.15), 1.5, true)
