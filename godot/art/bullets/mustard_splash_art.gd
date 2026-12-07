@tool
class_name MustardSplashArt
extends Node2D
## The mustard splash where a hot dog ends: a yellow burst ring and flying blobs. [member progress]
## runs 0 to 1 over the splash.

const MUSTARD := Color(1.0, 0.85, 0.15)
const HOT := Color(1.0, 1.0, 0.75)
const RADIUS := 70.0
const BLOBS := 12

## 0 just burst, 1 gone.
@export_range(0.0, 1.0) var progress := 0.3


func _draw() -> void:
	var ease_out := 1.0 - pow(1.0 - progress, 3.0)
	var fade := 1.0 - progress

	if progress < 0.25:
		var flash := 1.0 - progress / 0.25
		var flash_color := Color(HOT.r, HOT.g, HOT.b, flash * 0.6)
		draw_circle(Vector2.ZERO, RADIUS * 0.45 * (0.6 + ease_out), flash_color)

	var ring := Neon.ellipse(Vector2.ZERO, Vector2.ONE * RADIUS * ease_out, 36)
	Neon.line(self, ring, Color(MUSTARD.r, MUSTARD.g, MUSTARD.b, fade), 5.0 * fade + 1.0, true)

	for i in BLOBS:
		var angle := TAU * i / BLOBS + sin(i * 3.1) * 0.2
		var reach := RADIUS * (0.35 + 0.65 * ease_out) * (0.75 + 0.25 * sin(i * 1.7))
		var center := Vector2(cos(angle), sin(angle)) * reach
		var radius := (6.0 + 3.0 * sin(i * 2.3)) * fade
		if radius <= 0.2:
			continue
		var tail := center - Vector2(cos(angle), sin(angle)) * radius * 1.8
		var streak := Neon.edge(Color(MUSTARD.r, MUSTARD.g, MUSTARD.b, fade), 1.3)
		draw_line(tail, center, streak, radius, true)
		draw_circle(center, radius, Neon.edge(MUSTARD, 1.4))
