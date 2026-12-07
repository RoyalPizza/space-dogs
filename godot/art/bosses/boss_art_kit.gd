@tool
extends RefCounted
## Shared drawing helpers for boss art: hit flash tint, battle damage cracks and sparks.
## Deterministic (no RNG), so the same damage always draws the same cracks.

const CRACK_DARK := Color(0.02, 0.01, 0.01)
const CRACK_HOT := Color(1.0, 0.45, 0.1)
const SPARK := Color(1.0, 0.85, 0.4)
const SMOKE := Color(0.05, 0.05, 0.06, 0.55)
const CRACK_SEGMENTS := 4
const SPARK_THRESHOLD := 0.82
## Hit flash target brightness (above 1.0 so it blooms).
const FLASH_WHITE := 1.6
## Full flash only goes this far toward white, so details stay readable.
const FLASH_STRENGTH := 0.7


## Pushes [param color] toward white by [param flash], keeping alpha.
static func tint(color: Color, flash: float) -> Color:
	if flash <= 0.0:
		return color
	var white := Color(FLASH_WHITE, FLASH_WHITE, FLASH_WHITE, color.a)
	return color.lerp(white, flash * FLASH_STRENGTH)


## A stable pseudo-random value in [0, 1) for [param index] and [param seed_value].
static func hash01(index: int, seed_value: float) -> float:
	var value := sin(float(index) * 12.9898 + seed_value * 78.233) * 43758.5453
	return value - floorf(value)


## Draws [param damage] worth of glowing cracks inside the ellipse at [param center].
static func cracks(
		canvas: CanvasItem,
		center: Vector2,
		radii: Vector2,
		damage: float,
		max_cracks: int,
		seed_value: float,
		time: float,
) -> void:
	var count := int(ceilf(damage * max_cracks))
	for i in count:
		var angle := hash01(i, seed_value) * TAU
		var reach := 0.25 + hash01(i + 50, seed_value) * 0.6
		var start := center + Vector2(cos(angle) * radii.x, sin(angle) * radii.y) * reach
		var heading := hash01(i + 100, seed_value) * TAU
		var length := 40.0 + hash01(i + 150, seed_value) * 50.0
		var points := PackedVector2Array([start])
		var point := start
		for segment in CRACK_SEGMENTS:
			heading += (hash01(i * 7 + segment, seed_value + 3.0) - 0.5) * 1.6
			point += Vector2(cos(heading), sin(heading)) * length / CRACK_SEGMENTS
			points.append(point)

		canvas.draw_polyline(points, CRACK_DARK, 8.0, true)
		var pulse := 0.7 + 0.3 * sin(time * 5.0 + i)
		canvas.draw_polyline(points, Neon.edge(CRACK_HOT, 1.8 * pulse), 3.0, true)

		var spark := sin(time * (7.0 + i) + i * 2.3)
		if spark > SPARK_THRESHOLD:
			sparks(canvas, point, time + i)


## A small burst of flickering sparks at [param at].
static func sparks(canvas: CanvasItem, at: Vector2, time: float) -> void:
	Neon.glow_dot(canvas, at, 2.5, SPARK)
	for i in 4:
		var angle := time * 13.0 + i * TAU / 4.0
		var tip := at + Vector2(cos(angle), sin(angle)) * (6.0 + 4.0 * sin(time * 21.0 + i))
		canvas.draw_line(at, tip, Neon.edge(SPARK, 2.0), 1.5, true)


## A row of rivets along [param points].
static func rivets(canvas: CanvasItem, points: PackedVector2Array, color: Color) -> void:
	for point in points:
		canvas.draw_circle(point, 2.5, color)
