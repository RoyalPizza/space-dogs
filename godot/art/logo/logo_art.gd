@tool
class_name LogoArt
extends Node2D
## The "SPACE DOGS" title: neon-tube block letters, slanted for speed, with a bone underline.
## About 900 x 420 px at scale 1, centered on the origin.

const SPACE_COLOR := Neon.CYAN
const DOGS_COLOR := Color(1.0, 0.45, 0.12)
const CORE := Color(1.0, 0.96, 0.85)
const OUTLINE := Color(0.03, 0.02, 0.06)
const BONE_COLOR := Color(1.0, 0.95, 0.82)
const SLANT := 0.2
const GLYPH_WIDTH := 4.0
const GLYPH_HEIGHT := 6.0

const SPACE_UNIT := 22.0
const SPACE_STROKE := 13.0
const SPACE_TRACKING := 78.0
const SPACE_TOP := -282.0

const DOGS_UNIT := 38.0
const DOGS_STROKE := 28.0
const DOGS_TRACKING := 62.0
const DOGS_TOP := -86.0

const SHIMMER_PERIOD := 3.5
## Seconds between a random-looking letter flicker, like an old neon sign.
const FLICKER_PERIOD := 7.0

## Strokes per letter, on a 4 x 6 grid (y down). Each stroke is a polyline.
const GLYPHS: Dictionary[String, Array] = {
	"S": [[
		Vector2(4, 0.8), Vector2(3.2, 0), Vector2(0.8, 0), Vector2(0, 0.8), Vector2(0, 2.2),
		Vector2(0.8, 3), Vector2(3.2, 3), Vector2(4, 3.8), Vector2(4, 5.2), Vector2(3.2, 6),
		Vector2(0.8, 6), Vector2(0, 5.2),
	]],
	"P": [[
		Vector2(0, 6), Vector2(0, 0), Vector2(3.2, 0), Vector2(4, 0.8), Vector2(4, 2.4),
		Vector2(3.2, 3.2), Vector2(0, 3.2),
	]],
	"A": [
		[Vector2(0, 6), Vector2(0, 1.2), Vector2(1.2, 0), Vector2(2.8, 0), Vector2(4, 1.2), Vector2(4, 6)],
		[Vector2(0, 3.4), Vector2(4, 3.4)],
	],
	"C": [[
		Vector2(4, 0.8), Vector2(3.2, 0), Vector2(0.8, 0), Vector2(0, 0.8), Vector2(0, 5.2),
		Vector2(0.8, 6), Vector2(3.2, 6), Vector2(4, 5.2),
	]],
	"E": [
		[Vector2(4, 0), Vector2(0, 0), Vector2(0, 6), Vector2(4, 6)],
		[Vector2(0, 3), Vector2(3, 3)],
	],
	"D": [[
		Vector2(0, 0), Vector2(2.8, 0), Vector2(4, 1.2), Vector2(4, 4.8), Vector2(2.8, 6),
		Vector2(0, 6), Vector2(0, 0),
	]],
	"O": [[
		Vector2(0.8, 0), Vector2(3.2, 0), Vector2(4, 0.8), Vector2(4, 5.2), Vector2(3.2, 6),
		Vector2(0.8, 6), Vector2(0, 5.2), Vector2(0, 0.8), Vector2(0.8, 0),
	]],
	"G": [[
		Vector2(4, 0.8), Vector2(3.2, 0), Vector2(0.8, 0), Vector2(0, 0.8), Vector2(0, 5.2),
		Vector2(0.8, 6), Vector2(3.2, 6), Vector2(4, 5.2), Vector2(4, 3.2), Vector2(2.2, 3.2),
	]],
}

var _time := 0.0
var _space_strokes: Array[PackedVector2Array] = []
var _space_letters: Array[int] = []
var _dogs_strokes: Array[PackedVector2Array] = []
var _dogs_letters: Array[int] = []


func _ready() -> void:
	_build("SPACE", SPACE_UNIT, SPACE_TRACKING, SPACE_TOP, _space_strokes, _space_letters)
	_build("DOGS", DOGS_UNIT, DOGS_TRACKING, DOGS_TOP, _dogs_strokes, _dogs_letters)


func _process(delta: float) -> void:
	_time += delta
	queue_redraw()


func _draw() -> void:
	if _dogs_strokes.is_empty():
		return

	_draw_word(_space_strokes, _space_letters, SPACE_COLOR, SPACE_STROKE, 1)
	_draw_bone(Vector2(0, 196))
	_draw_word(_dogs_strokes, _dogs_letters, DOGS_COLOR, DOGS_STROKE, 3)
	_draw_paw(_dogs_center(1), DOGS_UNIT * 1.25)


func _build(
		word: String,
		unit: float,
		tracking: float,
		top: float,
		strokes: Array[PackedVector2Array],
		letters: Array[int],
) -> void:
	var advance := GLYPH_WIDTH * unit + tracking
	var width := advance * word.length() - tracking
	var left := -width * 0.5
	for i in word.length():
		var glyph: Array = GLYPHS[word[i]]
		for stroke: Array in glyph:
			var points := PackedVector2Array()
			for grid: Vector2 in stroke:
				var y := grid.y * unit
				var x := grid.x * unit + (GLYPH_HEIGHT - grid.y) * unit * SLANT
				points.append(Vector2(left + i * advance + x, top + y))
			strokes.append(points)
			letters.append(i)


## Draws a word as neon tubes: dark outline, colored tube, hot white core, with a shimmer
## sweeping across and [param flicker_letter] blinking out now and then.
func _draw_word(
		strokes: Array[PackedVector2Array],
		letters: Array[int],
		color: Color,
		width: float,
		flicker_letter: int,
) -> void:
	var shimmer_x := lerpf(-700.0, 700.0, fmod(_time, SHIMMER_PERIOD) / SHIMMER_PERIOD * 1.6)
	var flicker_phase := fmod(_time, FLICKER_PERIOD)
	var is_flickering := flicker_phase > 0.1 and flicker_phase < 0.45 and sin(_time * 60.0) > 0.0

	for i in strokes.size():
		_draw_tube(strokes[i], OUTLINE, width + 10.0)

	for i in strokes.size():
		var tube := color
		if is_flickering and letters[i] == flicker_letter:
			tube = Neon.fill(color, 0.35)
		_draw_tube(strokes[i], Color(tube, 0.25), width * 1.9)
		_draw_tube(strokes[i], Neon.edge(tube, 1.25), width)

	for i in strokes.size():
		if is_flickering and letters[i] == flicker_letter:
			continue
		var core := CORE
		var center := _stroke_center(strokes[i])
		var hot := clampf(1.0 - absf(center.x - shimmer_x) / 160.0, 0.0, 1.0)
		core = Neon.edge(core, 1.1 + hot * 1.2)
		_draw_tube(strokes[i], core, width * 0.28)


func _draw_tube(points: PackedVector2Array, color: Color, width: float) -> void:
	draw_polyline(points, color, width, true)
	for point in points:
		draw_circle(point, width * 0.5, color)


func _draw_bone(center: Vector2) -> void:
	var length := 760.0
	var thickness := 22.0
	var knob := 22.0
	var bar := Rect2(center - Vector2(length * 0.5, thickness * 0.5), Vector2(length, thickness))
	var outline := bar.grow(5.0)
	draw_rect(outline, OUTLINE)
	for x: float in [-length * 0.5, length * 0.5]:
		for y: float in [-knob * 0.6, knob * 0.6]:
			draw_circle(center + Vector2(x, y), knob + 5.0, OUTLINE)

	draw_rect(bar, Neon.edge(BONE_COLOR, 1.1))
	for x: float in [-length * 0.5, length * 0.5]:
		for y: float in [-knob * 0.6, knob * 0.6]:
			draw_circle(center + Vector2(x, y), knob, Neon.edge(BONE_COLOR, 1.1))
	draw_line(
			center + Vector2(-length * 0.48, -thickness * 0.2),
			center + Vector2(length * 0.48, -thickness * 0.2),
			Color(2.0, 2.0, 2.0, 0.7),
			3.0,
			true,
	)


func _draw_paw(center: Vector2, size: float) -> void:
	var color := Neon.edge(CORE, 1.2)
	var pad := Neon.ellipse(center + Vector2(0, size * 0.35), Vector2(size * 0.42, size * 0.34), 20)
	draw_colored_polygon(pad, color)
	var toes: Array[Vector2] = [
		Vector2(-0.46, -0.12), Vector2(-0.17, -0.42), Vector2(0.17, -0.42), Vector2(0.46, -0.12),
	]
	for toe in toes:
		draw_circle(center + toe * size, size * 0.15, color)


## Center of the [param index]-th letter of "DOGS".
func _dogs_center(index: int) -> Vector2:
	var total := Vector2.ZERO
	var count := 0
	for i in _dogs_strokes.size():
		if _dogs_letters[i] != index:
			continue
		for point in _dogs_strokes[i]:
			total += point
			count += 1
	return total / maxf(count, 1)


func _stroke_center(points: PackedVector2Array) -> Vector2:
	var total := Vector2.ZERO
	for point in points:
		total += point
	return total / points.size()
