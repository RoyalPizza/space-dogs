class_name Formation
extends Node
## The grid the Feline Fleet lines up in at the top of the screen. It sways and breathes, and
## builds the curved paths enemies fly in on.

const COLUMNS := 10
const COLUMN_SPACING := 124.0
const ROW_SPACING := 90.0
const TOP := 120.0
const CENTER_X := 960.0
const SWAY := 80.0
const SWAY_SPEED := 0.45
const BREATHE := 0.07
const BREATHE_SPEED := 1.1
const PATH_POINTS := 32

var _time := 0.0


func _physics_process(delta: float) -> void:
	_time += delta


func reset() -> void:
	_time = 0.0


## Where a slot (column, row) is right now.
func slot_position(slot: Vector2i) -> Vector2:
	var spread := 1.0 + BREATHE * sin(_time * BREATHE_SPEED)
	var x := (slot.x - (COLUMNS - 1) * 0.5) * COLUMN_SPACING * spread
	return Vector2(CENTER_X + x + sin(_time * SWAY_SPEED) * SWAY, TOP + slot.y * ROW_SPACING * spread)


## The resting (unswayed) position of a slot.
func slot_home(slot: Vector2i) -> Vector2:
	var x := (slot.x - (COLUMNS - 1) * 0.5) * COLUMN_SPACING
	return Vector2(CENTER_X + x, TOP + slot.y * ROW_SPACING)


## The path an enemy flies in on. [param index] alternates sides for SIDES entries.
func entry_path(entry: Enums.Entry, slot: Vector2i, index: int) -> PackedVector2Array:
	var home := slot_home(slot)
	var side := -1.0
	match entry:
		Enums.Entry.SWOOP_RIGHT:
			side = 1.0
		Enums.Entry.SIDES:
			side = -1.0 if index % 2 == 0 else 1.0
		Enums.Entry.TOP_LOOP:
			var from_x := CENTER_X + (-1.0 if index % 2 == 0 else 1.0) * 220.0
			return bezier(
					Vector2(from_x, -90),
					Vector2(from_x + (from_x - CENTER_X) * 2.6, 760),
					Vector2(CENTER_X - (from_x - CENTER_X) * 2.6, 820),
					home,
			)
	var edge := CENTER_X + side * 1080.0
	return bezier(
			Vector2(edge, 780),
			Vector2(CENTER_X + side * 280.0, 180),
			Vector2(CENTER_X - side * 120.0, 920),
			home,
	)


## A dive: loop out to one side, then sweep down through [param target] and off the bottom.
func dive_path(from: Vector2, target: Vector2, side: float) -> PackedVector2Array:
	return bezier(
			from,
			from + Vector2(side * 260.0, -160.0),
			Vector2(target.x - side * 200.0, target.y - 120.0),
			Vector2(target.x + side * 140.0, 1220.0),
	)


static func bezier(p0: Vector2, p1: Vector2, p2: Vector2, p3: Vector2) -> PackedVector2Array:
	var points := PackedVector2Array()
	for i in PATH_POINTS + 1:
		var t := float(i) / PATH_POINTS
		var u := 1.0 - t
		points.append(u * u * u * p0 + 3.0 * u * u * t * p1 + 3.0 * u * t * t * p2 + t * t * t * p3)
	return points
