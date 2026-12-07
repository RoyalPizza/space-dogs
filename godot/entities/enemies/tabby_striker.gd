class_name TabbyStriker
extends Enemy
## Tabby Striker: drops toward the player, flies a full loop-the-loop, fires a 3-shot burst at the
## bottom of the loop, then dives off the bottom of the screen.

const LOOP_RADIUS := 130.0
const LOOP_POINTS := 28
const LOOP_HEIGHT := 470.0
const BURST_SHOTS := 3
const BURST_GAP := 0.12

## Path index where the loop ends and the burst fires.
var _burst_at := 0
var _burst_left := 0
var _burst_gap_left := 0.0


func _begin_dive() -> void:
	var target := _game.player.position
	var side := -1.0 if position.x > target.x else 1.0
	var loop_x := clampf(lerpf(position.x, target.x, 0.6), 220.0, 1700.0)
	# The loop is entered moving down at its left or right edge.
	var center := Vector2(loop_x + side * LOOP_RADIUS, LOOP_HEIGHT)
	var entry := center + Vector2(-side * LOOP_RADIUS, 0)
	_path = Formation.bezier(position, position + Vector2(side * 160, -120), entry + Vector2(0, -220), entry)
	var start_angle := PI if side > 0.0 else 0.0
	for i in range(1, LOOP_POINTS + 1):
		# Down, under, up the far side, over the top and back down: one full turn.
		var angle := start_angle - side * TAU * i / LOOP_POINTS
		_path.append(center + Vector2(cos(angle), sin(angle)) * LOOP_RADIUS)
	_burst_at = _path.size()
	var exit := Formation.bezier(entry, entry + Vector2(0, 200), Vector2(target.x, target.y - 100), Vector2(target.x + side * 120, 1220))
	_path.append_array(exit.slice(1))
	_path_index = 0
	_path_speed = data.speed
	_burst_left = 0


func _dive(delta: float) -> void:
	if _burst_at > 0 and _path_index >= _burst_at:
		_burst_at = 0
		_burst_left = BURST_SHOTS
		_burst_gap_left = 0.0
	if _burst_left > 0:
		_burst_gap_left -= delta
		if _burst_gap_left <= 0.0:
			_burst_gap_left = BURST_GAP
			_burst_left -= 1
			_shoot()
	if _follow_path(delta):
		_return_from_top()
