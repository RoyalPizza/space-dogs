class_name Neon
## Drawing helpers for the neon vector art style. Every piece of art is drawn in `_draw()` with these.
##
## Colors above 1.0 bloom through the glow in [code]neon_environment.tres[/code]. [method edge] boosts
## a color into that range, so outlines glow and fills stay dark and solid.

## How much an outline is boosted past 1.0 to make it bloom.
const GLOW_BOOST := 1.45
## Width of the soft halo pass, as a multiple of the line width.
const HALO_WIDTH := 3.0
const HALO_ALPHA := 0.12
const CIRCLE_SEGMENTS := 40

const CYAN := Color(0.2, 0.9, 1.0)
const MAGENTA := Color(1.0, 0.2, 0.75)
const RED := Color(1.0, 0.22, 0.2)
const ORANGE := Color(1.0, 0.55, 0.12)
const YELLOW := Color(1.0, 0.88, 0.2)
const GREEN := Color(0.35, 1.0, 0.45)
const PURPLE := Color(0.62, 0.35, 1.0)
const WHITE := Color(1.0, 1.0, 1.0)
const NAVY := Color(0.07, 0.1, 0.22)
const SPACE := Color(0.02, 0.02, 0.05)


## Returns [param color] boosted past 1.0 so it blooms.
static func edge(color: Color, boost: float = GLOW_BOOST) -> Color:
	return Color(color.r * boost, color.g * boost, color.b * boost, color.a)


## Returns a dark fill version of [param color].
static func fill(color: Color, amount: float = 0.22) -> Color:
	return Color(color.r * amount, color.g * amount, color.b * amount, color.a)


## A glowing line: a soft halo under a bright core.
static func line(
		canvas: CanvasItem,
		points: PackedVector2Array,
		color: Color,
		width: float = 3.0,
		closed: bool = false,
) -> void:
	if points.size() < 2:
		return

	var drawn := points
	if closed:
		drawn = points.duplicate()
		drawn.append(points[0])

	var halo := Color(color.r, color.g, color.b, color.a * HALO_ALPHA)
	canvas.draw_polyline(drawn, halo, width * HALO_WIDTH, true)
	canvas.draw_polyline(drawn, edge(color), width, true)


## A solid shape with a glowing outline. [param fill_color] is drawn as-is.
static func shape(
		canvas: CanvasItem,
		points: PackedVector2Array,
		fill_color: Color,
		edge_color: Color,
		width: float = 3.0,
) -> void:
	solid(canvas, points, fill_color)
	line(canvas, points, edge_color, width, true)


## A solid shape with no outline. Logs an error for a polygon that can't be filled.
static func solid(canvas: CanvasItem, points: PackedVector2Array, color: Color) -> void:
	if Geometry2D.triangulate_polygon(points).is_empty():
		YotesLog.error("Polygon can't be filled (%d points)" % points.size(), "Neon", canvas)
		return

	canvas.draw_colored_polygon(points, color)


## A solid shape filled with a vertical gradient from [param top] to [param bottom].
static func gradient(
		canvas: CanvasItem,
		points: PackedVector2Array,
		top: Color,
		bottom: Color,
) -> void:
	if Geometry2D.triangulate_polygon(points).is_empty():
		YotesLog.error("Polygon can't be filled (%d points)" % points.size(), "Neon", canvas)
		return

	var min_y := INF
	var max_y := -INF
	for point in points:
		min_y = minf(min_y, point.y)
		max_y = maxf(max_y, point.y)

	var height := maxf(max_y - min_y, 0.001)
	var colors := PackedColorArray()
	for point in points:
		colors.append(top.lerp(bottom, (point.y - min_y) / height))

	canvas.draw_polygon(points, colors)


## A glowing circle outline over a solid fill.
static func circle(
		canvas: CanvasItem,
		center: Vector2,
		radius: float,
		fill_color: Color,
		edge_color: Color,
		width: float = 3.0,
) -> void:
	shape(canvas, ellipse(center, Vector2(radius, radius)), fill_color, edge_color, width)


## A soft round glow, for engine flames, eyes and lights.
static func glow_dot(canvas: CanvasItem, center: Vector2, radius: float, color: Color) -> void:
	canvas.draw_circle(center, radius * 2.2, Color(color.r, color.g, color.b, 0.12))
	canvas.draw_circle(center, radius * 1.4, Color(color.r, color.g, color.b, 0.3))
	canvas.draw_circle(center, radius, edge(color, 2.4))


## Points around an ellipse.
static func ellipse(
		center: Vector2,
		radii: Vector2,
		segments: int = CIRCLE_SEGMENTS,
		rotation: float = 0.0,
) -> PackedVector2Array:
	var points := PackedVector2Array()
	for i in segments:
		var angle := TAU * i / segments
		var point := Vector2(cos(angle) * radii.x, sin(angle) * radii.y).rotated(rotation)
		points.append(center + point)
	return points


## Points along an arc, from [param from_angle] to [param to_angle] (radians).
static func arc(
		center: Vector2,
		radii: Vector2,
		from_angle: float,
		to_angle: float,
		segments: int = 16,
) -> PackedVector2Array:
	var points := PackedVector2Array()
	for i in segments + 1:
		var angle := lerpf(from_angle, to_angle, float(i) / segments)
		points.append(center + Vector2(cos(angle) * radii.x, sin(angle) * radii.y))
	return points


## Makes a symmetric shape from its right half. [param half] runs top to bottom with x >= 0.
## Points on the center line (x == 0) are not doubled.
static func mirror(half: PackedVector2Array) -> PackedVector2Array:
	var points := half.duplicate()
	for i in range(half.size() - 1, -1, -1):
		var point := half[i]
		if is_zero_approx(point.x):
			continue
		points.append(Vector2(-point.x, point.y))
	return points


## Returns [param points] mirrored left to right (x flipped).
static func flip_x(points: PackedVector2Array) -> PackedVector2Array:
	var flipped := PackedVector2Array()
	for point in points:
		flipped.append(Vector2(-point.x, point.y))
	return flipped


## Returns [param points] moved by [param offset] and scaled by [param scale].
static func place(
		points: PackedVector2Array,
		offset: Vector2,
		scale: Vector2 = Vector2.ONE,
) -> PackedVector2Array:
	var placed := PackedVector2Array()
	for point in points:
		placed.append(point * scale + offset)
	return placed


## A smooth curve through [param points] (Catmull-Rom), [param steps] points per segment.
static func smooth(points: PackedVector2Array, steps: int = 6, closed: bool = false) -> PackedVector2Array:
	var count := points.size()
	if count < 3:
		return points

	var curve := PackedVector2Array()
	var segments := count if closed else count - 1
	for i in segments:
		var p0 := points[(i - 1 + count) % count] if closed or i > 0 else points[0]
		var p1 := points[i]
		var p2 := points[(i + 1) % count]
		var p3 := points[(i + 2) % count] if closed or i + 2 < count else points[count - 1]
		for step in steps:
			var t := float(step) / steps
			curve.append(_catmull_rom(p0, p1, p2, p3, t))

	if not closed:
		curve.append(points[count - 1])
	return curve


static func _catmull_rom(p0: Vector2, p1: Vector2, p2: Vector2, p3: Vector2, t: float) -> Vector2:
	var t2 := t * t
	var t3 := t2 * t
	return 0.5 * (
			(2.0 * p1)
			+ (-p0 + p2) * t
			+ (2.0 * p0 - 5.0 * p1 + 4.0 * p2 - p3) * t2
			+ (-p0 + 3.0 * p1 - 3.0 * p2 + p3) * t3
	)
