@tool
class_name BombShockwaveArt
extends Node2D
## The Bark Bomb blast, driven by [member progress] from 0 to 1: a white flash, then a huge ring
## split into cyan, magenta and yellow (a chromatic edge) racing out past the screen edges, with
## speed lines and a fading wash behind it. Place it at the ship.

const FLASH_END := 0.12
const CHROMA := [Color(0.2, 0.9, 1.0), Color(1.0, 0.2, 0.75), Color(1.0, 0.88, 0.2)]
## How far apart the colored rings are, as a fraction of the radius.
const CHROMA_SPLIT := 0.025
const SPEED_LINE_COUNT := 36
const RING_SEGMENTS := 96
const WASH := Color(0.7, 0.9, 1.0)
## Width of the trailing wash, as a fraction of the radius.
const WASH_BAND := 0.22
## The wash fades in steps from the ring inward.
const WASH_STEPS := 8

@export_range(0.0, 1.0) var progress := 0.0:
	set(value):
		progress = value
		queue_redraw()
## Radius at the end of the blast. 2300 reaches every corner from anywhere on a 1920x1080 screen.
@export var max_radius := 2300.0:
	set(value):
		max_radius = value
		queue_redraw()


func _draw() -> void:
	if progress >= 1.0:
		return

	var out := 1.0 - pow(1.0 - progress, 2.5)
	var fade := 1.0 - progress
	var radius := max_radius * out

	# A wash that trails just inside the ring, so the blast reads as a wave, not a disc.
	var band := radius * WASH_BAND
	var step := band / WASH_STEPS
	for i in WASH_STEPS:
		var wash := Color(WASH.r, WASH.g, WASH.b, 0.09 * fade * (1.0 - float(i) / WASH_STEPS))
		draw_arc(Vector2.ZERO, radius - step * (i + 0.5), 0.0, TAU, RING_SEGMENTS, wash, step + 1.0)

	var width := 6.0 + 30.0 * fade
	for i in CHROMA.size():
		var base: Color = CHROMA[i]
		var ring := Neon.edge(base, 1.5)
		ring.a = fade
		var ring_radius := radius * (1.0 - CHROMA_SPLIT * i)
		draw_arc(Vector2.ZERO, ring_radius, 0.0, TAU, RING_SEGMENTS, ring, width / (i + 1.0), true)

	var line_color := Color(1.0, 1.0, 1.0, 0.5 * fade)
	for i in SPEED_LINE_COUNT:
		var direction := Vector2.from_angle(TAU * i / SPEED_LINE_COUNT + 0.05 * (i % 3))
		var reach := 0.7 + 0.2 * float(i % 4) / 3.0
		draw_line(direction * radius * reach, direction * radius * 0.96, line_color, 2.0, true)

	if progress < FLASH_END:
		var t := progress / FLASH_END
		var flash := Neon.edge(Neon.WHITE, 1.4)
		flash.a = (1.0 - t) * 0.8
		draw_circle(Vector2.ZERO, 70.0 + 150.0 * t, flash)
