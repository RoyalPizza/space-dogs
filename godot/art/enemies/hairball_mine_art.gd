@tool
class_name HairballMineArt
extends Node2D
## Hairball Mine: a drifting fuzzy spiked ball with a blinking core. [member swell] puffs it up and
## turns it red just before it pops into a ring of bullets.

const FUR := Color(0.78, 0.85, 0.3)
const FUR_FILL := Color(0.2, 0.22, 0.06)
const FUR_FILL_LIGHT := Color(0.36, 0.38, 0.1)
const DANGER := Color(1.0, 0.25, 0.15)
const CORE := Color(1.0, 0.55, 0.15)
const RADIUS := 20.0
const SPIKE_LENGTH := 9.0
const SPIKES := 22
const EYE := Color(1.0, 0.9, 0.3)
const SWELL_GROWTH := 0.3

## 0 normal, 1 fully white. The hit flash.
@export_range(0.0, 1.0) var flash := 0.0
## 0 calm, 1 about to pop. It puffs up, shakes and turns red.
@export_range(0.0, 1.0) var swell := 0.0

var _time := 0.0


func _process(delta: float) -> void:
	_time += delta
	queue_redraw()


func _draw() -> void:
	var shake := Vector2(sin(_time * 61.0), cos(_time * 53.0)) * 2.0 * swell
	var radius := RADIUS * (1.0 + SWELL_GROWTH * swell)
	var fur := FUR.lerp(DANGER, swell)
	var spin := _time * 0.6

	# Tufts of fur: every spike has its own length and a little curl, so it reads as fuzz.
	var outline := PackedVector2Array()
	for i in SPIKES * 2:
		var angle := spin + TAU * i / (SPIKES * 2)
		var reach := radius
		if i % 2 == 0:
			var length := SPIKE_LENGTH * (0.55 + 0.45 * absf(sin(i * 2.3)))
			reach += length + sin(_time * 4.0 + i * 1.7) * 1.5
			angle += 0.07 * sin(_time * 2.0 + i)
		outline.append(shake + Vector2(cos(angle), sin(angle)) * reach)
	Neon.gradient(self, outline, _c(FUR_FILL_LIGHT), _c(FUR_FILL))
	Neon.line(self, outline, _c(fur), 1.6, true)

	for i in 10:
		var angle := -spin * 1.3 + TAU * i / 10.0
		var curl := Neon.arc(
				shake + Vector2(cos(angle), sin(angle)) * radius * 0.5,
				Vector2(radius * 0.32, radius * 0.32),
				angle,
				angle + 2.0,
				6,
		)
		draw_polyline(curl, _c(Neon.fill(fur, 0.6)), 1.4, true)

	# Two grumpy eyes that squeeze shut as it swells.
	var squint := 1.0 - swell
	for side: float in [-1.0, 1.0]:
		var eye := shake + Vector2(8.0 * side, -6.0)
		var lid := PackedVector2Array([eye + Vector2(-4, -1.5 * side), eye + Vector2(4, 1.5 * side)])
		draw_polyline(lid, _c(fur), 2.0, true)
		if squint > 0.1:
			draw_circle(eye + Vector2(0, 2.5), 2.6 * squint, Neon.edge(_c(EYE), 1.4))

	var blink_speed := lerpf(3.0, 18.0, swell)
	var blink := 0.5 + 0.5 * sin(_time * blink_speed)
	var core := CORE.lerp(DANGER, swell)
	Neon.glow_dot(self, shake + Vector2(0, 7), (2.5 + 3.0 * swell) * (0.6 + 0.4 * blink), _c(core))


func _c(color: Color) -> Color:
	return color.lerp(Neon.WHITE, flash)
