@tool
class_name LaserBeamArt
extends Node2D
## The Laser Lynx beam, from the origin straight down. While warning it's a thin flickering dashed
## line so the player knows where it will hit; firing, it's a thick beam with a white core.

const COLOR := Color(1.0, 0.3, 0.45)
const CORE := Color(2.6, 2.3, 2.4)
const WARNING_DASH := 18.0
const BEAM_WIDTH := 26.0

## Length of the beam in pixels.
@export var length := 900.0
@export var is_firing := false
## Fades the beam in and out (0 to 1).
@export_range(0.0, 1.0) var power := 1.0

var _time := 0.0


func _process(delta: float) -> void:
	_time += delta
	queue_redraw()


func _draw() -> void:
	if is_firing:
		_draw_beam()
	else:
		_draw_warning()


func _draw_warning() -> void:
	var blink := 0.5 + 0.5 * sin(_time * 25.0)
	var alpha := (0.35 + 0.5 * blink) * power
	var offset := fmod(_time * 120.0, WARNING_DASH * 2.0)
	var y := -WARNING_DASH * 2.0 + offset
	while y < length:
		var from := Vector2(0, maxf(y, 0.0))
		var to := Vector2(0, minf(y + WARNING_DASH, length))
		if to.y > from.y:
			draw_line(from, to, Neon.edge(Color(COLOR.r, COLOR.g, COLOR.b, alpha), 1.6), 3.5, true)
		y += WARNING_DASH * 2.0


func _draw_beam() -> void:
	var wobble := 1.0 + 0.12 * sin(_time * 50.0)
	var width := BEAM_WIDTH * wobble * power
	var beam := PackedVector2Array([Vector2.ZERO, Vector2(0, length)])
	draw_polyline(beam, Color(COLOR.r, COLOR.g, COLOR.b, 0.25 * power), width * 2.0, true)
	draw_polyline(beam, Neon.edge(Color(COLOR.r, COLOR.g, COLOR.b, power), 1.8), width, true)
	draw_polyline(beam, Color(CORE.r, CORE.g, CORE.b, power), width * 0.35, true)
	Neon.glow_dot(self, Vector2.ZERO, width * 0.6, COLOR)
	for i in 5:
		var t := fmod(_time * 3.0 + i * 0.2, 1.0)
		var spark := Vector2(sin(i * 7.3 + _time * 20.0) * width * 0.6, t * length)
		draw_circle(spark, 2.0 * power, CORE)
