class_name AceHead
## Draws Commander Ace Barkley's head, facing the viewer. Shared by the full figure and the portrait
## so he always looks the same. Head is about 220 px wide and 330 px tall (ear tip to chin) at
## scale 1, centered on the eyes' midpoint.

const TAN := Color(0.86, 0.58, 0.3)
const TAN_LIGHT := Color(0.98, 0.78, 0.5)
const TAN_DARK := Color(0.6, 0.36, 0.16)
const BLACK_FUR := Color(0.12, 0.09, 0.09)
const BLACK_FUR_LIGHT := Color(0.42, 0.3, 0.22)
const MASK_TOP := Color(0.34, 0.22, 0.14)
const MASK_BOTTOM := Color(0.2, 0.13, 0.1)
const NOSE_SHINE := Color(0.45, 0.45, 0.52)
const EAR_INNER := Color(0.75, 0.45, 0.42)
const IRIS := Color(0.95, 0.62, 0.12)
const NOSE := Color(0.05, 0.05, 0.07)
const MOUTH := Color(0.25, 0.05, 0.08)
const TONGUE := Color(0.95, 0.4, 0.5)
const TOOTH := Color(1.0, 0.98, 0.92)
const SCAR := Color(0.95, 0.65, 0.6)
const OUTLINE := Color(0.05, 0.04, 0.08)
const VISOR_GLASS_TOP := Color(0.2, 0.75, 1.0, 0.85)
const VISOR_GLASS_BOTTOM := Color(0.05, 0.2, 0.45, 0.9)
const GOLD := Color(1.0, 0.78, 0.25)
const RIM := Neon.CYAN
const OUTLINE_WIDTH := 3.0
## Seconds between visor glints.
const GLINT_PERIOD := 4.5
const GLINT_SECONDS := 0.6


## Draws the head. [param blink] is 0 open to 1 closed. [param twitch] tilts the notched ear
## (-1 to 1). [param talk] is 0 closed to 1 open, used when talking or shouting.
static func draw(
		canvas: CanvasItem,
		center: Vector2,
		size: float,
		mood: Enums.Mood,
		time: float,
		blink: float,
		twitch: float,
		talk: float,
) -> void:
	canvas.draw_set_transform(center, 0.0, Vector2(size, size))
	var ear_lift := -10.0 if mood == Enums.Mood.SHOUT else 0.0
	_draw_ears(canvas, twitch, ear_lift)
	_draw_skull(canvas)
	_draw_visor(canvas, time)
	_draw_brows(canvas, mood)
	_draw_eyes(canvas, mood, blink)
	_draw_scar(canvas)
	_draw_muzzle(canvas, mood, talk)
	canvas.draw_set_transform(Vector2.ZERO)


static func _draw_ears(canvas: CanvasItem, twitch: float, lift: float) -> void:
	# Left ear (viewer's left) has the battle notch.
	var left := PackedVector2Array([
		Vector2(-30, -70),
		Vector2(-62, -128 + lift),
		Vector2(-84, -168 + lift),
		Vector2(-92, -192 + lift),
		Vector2(-98, -176 + lift),
		Vector2(-102, -150 + lift),
		# Notch.
		Vector2(-114, -138 + lift),
		Vector2(-106, -122 + lift),
		Vector2(-110, -92),
		Vector2(-104, -52),
	])
	var right := PackedVector2Array([
		Vector2(104, -52),
		Vector2(112, -100),
		Vector2(110, -150 + lift),
		Vector2(96, -194 + lift),
		Vector2(86, -170 + lift),
		Vector2(62, -128 + lift),
		Vector2(30, -70),
	])
	var pivot := Vector2(-70, -60)
	left = _rotate_around(left, pivot, twitch * 0.12)

	for ear: PackedVector2Array in [left, right]:
		Neon.gradient(canvas, ear, BLACK_FUR_LIGHT, BLACK_FUR)
		canvas.draw_polyline(_closed(ear), OUTLINE, OUTLINE_WIDTH, true)
		canvas.draw_polyline(ear, TAN_DARK, 1.5, true)

	var left_inner := _rotate_around(PackedVector2Array([
		Vector2(-46, -76),
		Vector2(-86, -170 + lift),
		Vector2(-94, -110),
		Vector2(-88, -70),
	]), pivot, twitch * 0.12)
	var right_inner := PackedVector2Array([
		Vector2(46, -76),
		Vector2(90, -172 + lift),
		Vector2(96, -110),
		Vector2(88, -70),
	])
	Neon.gradient(canvas, left_inner, EAR_INNER.darkened(0.4), EAR_INNER)
	Neon.gradient(canvas, right_inner, EAR_INNER.darkened(0.4), EAR_INNER)

	# Rim light along the right ear's outer edge.
	var rim := PackedVector2Array([Vector2(104, -52), Vector2(112, -100), Vector2(110, -150 + lift)])
	Neon.line(canvas, rim, RIM, 2.5)


static func _draw_skull(canvas: CanvasItem) -> void:
	var half := PackedVector2Array([
		Vector2(0, -88),
		Vector2(36, -84),
		Vector2(70, -66),
		Vector2(96, -36),
		Vector2(108, 0),
		# Cheek fur tufts.
		Vector2(122, 22),
		Vector2(106, 30),
		Vector2(116, 50),
		Vector2(96, 54),
		Vector2(98, 74),
		Vector2(70, 82),
		Vector2(40, 100),
		Vector2(0, 108),
	])
	var skull := Neon.mirror(half)
	Neon.gradient(canvas, skull, TAN_LIGHT, TAN_DARK)

	# Black saddle on top of the head, coming down in a point between the eyes.
	var saddle := Neon.mirror(PackedVector2Array([
		Vector2(0, -88),
		Vector2(36, -84),
		Vector2(66, -68),
		Vector2(50, -48),
		Vector2(20, -36),
		Vector2(0, -14),
	]))
	Neon.gradient(canvas, saddle, BLACK_FUR_LIGHT, BLACK_FUR)

	canvas.draw_polyline(_closed(skull), OUTLINE, OUTLINE_WIDTH, true)

	# Rim light down the right cheek.
	var rim := PackedVector2Array([
		Vector2(70, -66), Vector2(96, -36), Vector2(108, 0), Vector2(122, 22),
	])
	Neon.line(canvas, rim, RIM, 2.5)


static func _draw_visor(canvas: CanvasItem, time: float) -> void:
	var top := Neon.arc(Vector2(0, -20), Vector2(84, 80), PI * 1.18, PI * 1.82, 18)
	var bottom := Neon.arc(Vector2(0, -6), Vector2(80, 62), PI * 1.82, PI * 1.18, 18)
	var band := top.duplicate()
	band.append_array(bottom)
	Neon.gradient(canvas, band, VISOR_GLASS_TOP, VISOR_GLASS_BOTTOM)

	Neon.line(canvas, top, GOLD, 3.5)
	Neon.line(canvas, bottom, GOLD, 3.0)

	# Hinge bolts where the visor meets the head.
	for side: float in [-1.0, 1.0]:
		var bolt := Vector2(top[0].x if side < 0.0 else top[top.size() - 1].x, -46)
		Neon.circle(canvas, bolt, 6.0, Neon.fill(GOLD, 0.5), GOLD, 2.0)

	# A glint sweeps across the glass every few seconds.
	var phase := fmod(time, GLINT_PERIOD)
	if phase < GLINT_SECONDS:
		var x := lerpf(-70.0, 70.0, phase / GLINT_SECONDS)
		var glint := PackedVector2Array([
			Vector2(x - 6, -84),
			Vector2(x + 4, -84),
			Vector2(x - 6, -62),
			Vector2(x - 16, -62),
		])
		canvas.draw_colored_polygon(glint, Color(2.2, 2.2, 2.2, 0.85))
	else:
		var resting := PackedVector2Array([
			Vector2(-50, -80), Vector2(-44, -80), Vector2(-52, -66), Vector2(-58, -66),
		])
		canvas.draw_colored_polygon(resting, Color(1.0, 1.0, 1.0, 0.5))


static func _draw_brows(canvas: CanvasItem, mood: Enums.Mood) -> void:
	# Tan eyebrow spots, like a real shepherd's. Angle sells the mood.
	var inner_drop := 0.0
	var outer_drop := 0.0
	match mood:
		Enums.Mood.SHOUT, Enums.Mood.ANGRY:
			inner_drop = 10.0
			outer_drop = -6.0
		Enums.Mood.WINCE, Enums.Mood.DEFEATED:
			inner_drop = -8.0
			outer_drop = 6.0
		Enums.Mood.GRIN:
			inner_drop = 4.0
			outer_drop = -4.0

	for side: float in [-1.0, 1.0]:
		var brow := PackedVector2Array([
			Vector2(16 * side, -34 + inner_drop),
			Vector2(34 * side, -42 + (inner_drop + outer_drop) * 0.5),
			Vector2(58 * side, -40 + outer_drop),
			Vector2(56 * side, -32 + outer_drop),
			Vector2(34 * side, -32 + (inner_drop + outer_drop) * 0.5),
			Vector2(18 * side, -27 + inner_drop),
		])
		if side > 0.0:
			brow.reverse()
		Neon.solid(canvas, brow, TAN_LIGHT)


static func _draw_eyes(canvas: CanvasItem, mood: Enums.Mood, blink: float) -> void:
	var squint := 0.0
	match mood:
		Enums.Mood.GRIN:
			squint = 0.3
		Enums.Mood.SHOUT, Enums.Mood.ANGRY:
			squint = 0.2

	for side: float in [-1.0, 1.0]:
		var center := Vector2(38 * side, -12)
		if mood == Enums.Mood.WINCE:
			# Squeezed shut: a sideways chevron.
			var shut := PackedVector2Array([
				center + Vector2(-16 * side, -8),
				center + Vector2(10 * side, 0),
				center + Vector2(-16 * side, 8),
			])
			canvas.draw_polyline(shut, OUTLINE, 5.0, true)
			continue

		var openness := clampf(1.0 - blink, 0.0, 1.0) * (1.0 - squint)
		if openness < 0.12:
			var lid := Neon.arc(center, Vector2(17, 6), 0.1 * PI, 0.9 * PI, 8)
			canvas.draw_polyline(lid, OUTLINE, 4.5, true)
			continue

		var eye := _almond(center, 21.0, 15.0 * openness, side)
		Neon.solid(canvas, eye, Color(0.98, 0.96, 0.9))
		var look := Vector2(3.0 * side, 0.0)
		canvas.draw_circle(center + look, 11.0 * minf(openness * 1.3, 1.0), IRIS)
		canvas.draw_circle(center + look, 5.5 * minf(openness * 1.3, 1.0), NOSE)
		canvas.draw_circle(center + look + Vector2(-3.5, -4.5), 3.2, Color(2.0, 2.0, 2.0))
		canvas.draw_polyline(_closed(eye), OUTLINE, 3.5, true)
		# Heavy upper lid line for a confident look.
		var lid := PackedVector2Array([eye[0], eye[1], eye[2], eye[3], eye[4]])
		canvas.draw_polyline(lid, OUTLINE, 5.0, true)


static func _draw_scar(canvas: CanvasItem) -> void:
	# Over his left eye (the viewer's right).
	var scar := PackedVector2Array([Vector2(44, -52), Vector2(50, -30), Vector2(54, -6)])
	canvas.draw_polyline(scar, SCAR, 4.0, true)
	for i in 3:
		var at := scar[0].lerp(scar[2], (i + 1) / 4.0)
		canvas.draw_line(at + Vector2(-6, 1), at + Vector2(6, -1), SCAR, 2.5, true)


static func _draw_muzzle(canvas: CanvasItem, mood: Enums.Mood, talk: float) -> void:
	# Light tan muzzle with the black shepherd mask over the top.
	var muzzle := Neon.mirror(PackedVector2Array([
		Vector2(0, -8),
		Vector2(26, 0),
		Vector2(44, 30),
		Vector2(50, 60),
		Vector2(38, 86),
		Vector2(0, 98),
	]))
	muzzle = Neon.smooth(muzzle, 4, true)
	Neon.gradient(canvas, muzzle, TAN, TAN_LIGHT)

	var mask := Neon.mirror(PackedVector2Array([
		Vector2(0, -14),
		Vector2(22, -4),
		Vector2(36, 20),
		Vector2(40, 40),
		Vector2(26, 50),
		Vector2(0, 54),
	]))
	Neon.gradient(canvas, mask, MASK_TOP, MASK_BOTTOM)

	var nose := Neon.mirror(PackedVector2Array([
		Vector2(0, 22),
		Vector2(16, 22),
		Vector2(26, 29),
		Vector2(22, 42),
		Vector2(8, 50),
		Vector2(0, 52),
	]))
	Neon.gradient(canvas, nose, NOSE_SHINE, NOSE)
	canvas.draw_polyline(_closed(nose), OUTLINE, 2.5, true)
	canvas.draw_circle(Vector2(-7, 31), 4.0, Color(1.6, 1.6, 1.8, 0.85))
	for side: float in [-1.0, 1.0]:
		canvas.draw_circle(Vector2(8 * side, 40), 3.2, OUTLINE)

	_draw_mouth(canvas, mood, talk)
	canvas.draw_polyline(_closed(muzzle), OUTLINE, OUTLINE_WIDTH, true)


static func _draw_mouth(canvas: CanvasItem, mood: Enums.Mood, talk: float) -> void:
	var open := 0.0
	match mood:
		Enums.Mood.TALKING:
			open = talk * 0.8
		Enums.Mood.SHOUT:
			open = 0.8 + talk * 0.2

	if open > 0.05:
		var depth := 10.0 + 26.0 * open
		var mouth := PackedVector2Array([
			Vector2(-26, 62),
			Vector2(0, 60),
			Vector2(26, 62),
			Vector2(18, 62 + depth * 0.8),
			Vector2(0, 62 + depth),
			Vector2(-18, 62 + depth * 0.8),
		])
		Neon.solid(canvas, mouth, MOUTH)
		var tongue := Neon.ellipse(Vector2(0, 62 + depth * 0.75), Vector2(13, depth * 0.3), 16)
		Neon.solid(canvas, tongue, TONGUE)
		for side: float in [-1.0, 1.0]:
			var fang := PackedVector2Array([
				Vector2(16 * side, 62), Vector2(22 * side, 62), Vector2(19 * side, 72),
			])
			canvas.draw_colored_polygon(fang, TOOTH)
		canvas.draw_polyline(_closed(mouth), OUTLINE, 3.0, true)
		return

	# Closed mouth: the line from the nose, then a smile. Stronger on his left for the half-grin.
	canvas.draw_line(Vector2(0, 52), Vector2(0, 62), OUTLINE, 3.5, true)
	var left_lift := 4.0
	var right_lift := 10.0
	match mood:
		Enums.Mood.GRIN:
			left_lift = 6.0
			right_lift = 18.0
		Enums.Mood.WINCE, Enums.Mood.DEFEATED:
			left_lift = -6.0
			right_lift = -6.0
		Enums.Mood.ANGRY:
			left_lift = -2.0
			right_lift = -2.0

	var smile := Neon.smooth(PackedVector2Array([
		Vector2(-34, 60 - left_lift),
		Vector2(-16, 66),
		Vector2(0, 62),
		Vector2(18, 66),
		Vector2(38, 60 - right_lift),
	]), 5)
	canvas.draw_polyline(smile, OUTLINE, 4.0, true)

	if mood == Enums.Mood.WINCE:
		var teeth := PackedVector2Array([
			Vector2(-20, 62), Vector2(20, 62), Vector2(18, 70), Vector2(-18, 70),
		])
		canvas.draw_colored_polygon(teeth, TOOTH)
		canvas.draw_polyline(_closed(teeth), OUTLINE, 2.5, true)
		return

	# The fang that pokes out of the grin.
	var fang := PackedVector2Array([Vector2(22, 64), Vector2(30, 62), Vector2(27, 76)])
	canvas.draw_colored_polygon(fang, TOOTH)
	canvas.draw_polyline(_closed(fang), OUTLINE, 2.0, true)


## An almond eye shape: upper lid first (points 0-4), then the lower lid. [param side] -1 is the
## viewer's left eye, 1 the right; the outer corner points away from the nose.
static func _almond(center: Vector2, width: float, height: float, side: float) -> PackedVector2Array:
	var shape := PackedVector2Array([
		Vector2(width, -2),
		Vector2(width * 0.6, -height * 0.6),
		Vector2(0, -height),
		Vector2(-width * 0.5, -height * 0.9),
		Vector2(-width, 2),
		Vector2(-width * 0.4, height * 0.6),
		Vector2(width * 0.5, height * 0.7),
	])
	var points := PackedVector2Array()
	for point in shape:
		points.append(center + Vector2(point.x * -side, point.y))
	return points


static func _rotate_around(
		points: PackedVector2Array,
		pivot: Vector2,
		angle: float,
) -> PackedVector2Array:
	var rotated := PackedVector2Array()
	for point in points:
		rotated.append(pivot + (point - pivot).rotated(angle))
	return rotated


static func _closed(points: PackedVector2Array) -> PackedVector2Array:
	var closed := points.duplicate()
	closed.append(points[0])
	return closed
