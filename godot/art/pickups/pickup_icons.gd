class_name PickupIcons
## Draws the upgrade icons. Shared by the pickup badges and the HUD, at any size.
##
## Icons are drawn in a box about 28 px across at size 1.

const HotDogDrawing := preload("res://art/bullets/hot_dog_art.gd")
const HOT_DOG_SIZE := 0.5
const BONE_COLOR := Color(1.0, 0.96, 0.86)
const SHIELD_BLUE := Color(0.4, 0.62, 1.0)
const BOMB_BODY := Color(0.14, 0.1, 0.16)
const SPARK := Color(1.0, 0.85, 0.3)
const SPREAD_STEP := 0.44


## The badge color for [param kind].
static func color_of(kind: Enums.Pickup) -> Color:
	match kind:
		Enums.Pickup.HOT_DOG_CANNON:
			return Neon.ORANGE
		Enums.Pickup.SPREAD_SHOT:
			return Neon.YELLOW
		Enums.Pickup.RAPID_FIRE:
			return Neon.GREEN
		Enums.Pickup.PUP_WINGMAN:
			return Neon.CYAN
		Enums.Pickup.SHIELD:
			return SHIELD_BLUE
		Enums.Pickup.BONE:
			return BONE_COLOR
		Enums.Pickup.BARK_BOMB:
			return Neon.RED
	return Neon.WHITE


## Draws the icon for [param kind] centered on [param center].
static func draw_icon(canvas: CanvasItem, kind: Enums.Pickup, center: Vector2, size: float = 1.0) -> void:
	match kind:
		Enums.Pickup.HOT_DOG_CANNON:
			HotDogDrawing.draw_hot_dog(canvas, center, HOT_DOG_SIZE * size)
		Enums.Pickup.SPREAD_SHOT:
			_draw_spread(canvas, center, size)
		Enums.Pickup.RAPID_FIRE:
			_draw_rapid(canvas, center, size)
		Enums.Pickup.PUP_WINGMAN:
			draw_paw(canvas, center, size, Neon.CYAN)
		Enums.Pickup.SHIELD:
			_draw_shield(canvas, center, size)
		Enums.Pickup.BONE:
			draw_bone(canvas, center, size, BONE_COLOR)
		Enums.Pickup.BARK_BOMB:
			draw_bomb(canvas, center, size)


## A bone lying flat, about 28 px long at size 1.
static func draw_bone(canvas: CanvasItem, center: Vector2, size: float, color: Color) -> void:
	var shaft := PackedVector2Array([
		center + Vector2(-9, -2.8) * size,
		center + Vector2(9, -2.8) * size,
		center + Vector2(9, 2.8) * size,
		center + Vector2(-9, 2.8) * size,
	])
	var glow := Color(color.r, color.g, color.b, 0.25)
	for x: float in [-10.0, 10.0]:
		for y: float in [-3.6, 3.6]:
			canvas.draw_circle(center + Vector2(x, y) * size, 6.5 * size, glow)
	for x: float in [-10.0, 10.0]:
		for y: float in [-3.6, 3.6]:
			canvas.draw_circle(center + Vector2(x, y) * size, 4.6 * size, Neon.edge(color, 1.15))
	canvas.draw_colored_polygon(shaft, Neon.edge(color, 1.15))


## A paw print, about 26 px tall at size 1.
static func draw_paw(canvas: CanvasItem, center: Vector2, size: float, color: Color) -> void:
	var lit := Neon.edge(color, 1.3)
	var pad := Neon.ellipse(center + Vector2(0, 5) * size, Vector2(8, 6.5) * size, 20)
	canvas.draw_colored_polygon(pad, lit)
	var toes: Array[Vector2] = [
		Vector2(-9, -3),
		Vector2(-3.5, -8.5),
		Vector2(3.5, -8.5),
		Vector2(9, -3),
	]
	for toe in toes:
		canvas.draw_circle(center + toe * size, 3.4 * size, lit)


## A round bomb with a lit fuse and bark waves, about 28 px across at size 1.
static func draw_bomb(canvas: CanvasItem, center: Vector2, size: float) -> void:
	var body := center + Vector2(-2, 3) * size
	Neon.circle(canvas, body, 9.5 * size, BOMB_BODY, Neon.RED, 2.0 * size)
	var shine := Neon.arc(body, Vector2(6, 6) * size, PI * 1.1, PI * 1.45, 5)
	canvas.draw_polyline(shine, Color(1, 1, 1, 0.7), 1.5 * size, true)
	var fuse := PackedVector2Array([
		body + Vector2(5, -8) * size,
		body + Vector2(8, -12) * size,
		body + Vector2(12, -13) * size,
	])
	canvas.draw_polyline(fuse, Neon.edge(SPARK, 1.0), 1.8 * size, true)
	Neon.glow_dot(canvas, body + Vector2(12.5, -13.5) * size, 2.2 * size, SPARK)
	for i in 2:
		var wave := Neon.arc(body, Vector2(13 + i * 4, 13 + i * 4) * size, -0.5, 0.5, 6)
		canvas.draw_polyline(wave, Neon.edge(Neon.RED, 1.3), 1.6 * size, true)


static func _draw_spread(canvas: CanvasItem, center: Vector2, size: float) -> void:
	var origin := center + Vector2(0, 11) * size
	for i in 5:
		var angle := -PI * 0.5 + (i - 2) * SPREAD_STEP
		var tip := origin + Vector2(cos(angle), sin(angle)) * 21.0 * size
		var mid := origin + Vector2(cos(angle), sin(angle)) * 8.0 * size
		var direction := Vector2(cos(angle), sin(angle))
		var side := direction.orthogonal()
		canvas.draw_line(mid, tip - direction * 4.0 * size, Neon.edge(Neon.YELLOW, 1.4), 2.2 * size, true)
		var head := PackedVector2Array([
			tip + direction * 2.0 * size,
			tip - direction * 5.0 * size + side * 3.0 * size,
			tip - direction * 5.0 * size - side * 3.0 * size,
		])
		canvas.draw_colored_polygon(head, Neon.edge(Neon.YELLOW, 1.7))


static func _draw_rapid(canvas: CanvasItem, center: Vector2, size: float) -> void:
	for i in 3:
		var y := (-9.0 + i * 7.5) * size
		var chevron := PackedVector2Array([
			center + Vector2(-9 * size, y + 6 * size),
			center + Vector2(0, y),
			center + Vector2(9 * size, y + 6 * size),
		])
		canvas.draw_polyline(chevron, Neon.edge(Neon.GREEN, 1.2 + 0.25 * (2 - i)), 3.0 * size, true)


static func _draw_shield(canvas: CanvasItem, center: Vector2, size: float) -> void:
	var crest := Neon.mirror(PackedVector2Array([
		Vector2(0, -12),
		Vector2(6, -10),
		Vector2(11, -10),
		Vector2(11, -1),
		Vector2(8, 6),
		Vector2(0, 13),
	]))
	var placed := Neon.place(crest, center, Vector2(size, size))
	Neon.shape(canvas, placed, Neon.fill(SHIELD_BLUE, 0.35), SHIELD_BLUE, 2.2 * size)
	var shine := PackedVector2Array([
		center + Vector2(-6, -6) * size,
		center + Vector2(-6, 2) * size,
		center + Vector2(-2, 7) * size,
	])
	canvas.draw_polyline(shine, Neon.edge(SHIELD_BLUE, 1.6), 2.0 * size, true)
