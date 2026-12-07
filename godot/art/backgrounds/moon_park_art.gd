@tool
class_name MoonParkArt
extends Node2D
## Stage 1 backdrop: a big cratered moon curving across the bottom of the screen, slowly turning,
## with a dog park (fence, dog house, hydrant, bone flag) on its horizon and a blue planet far off.
## Draw it above the starfield: its haze is translucent, the moon is solid.

const SIZE := Vector2(1920.0, 1080.0)
const HAZE_TOP := Color(0.02, 0.04, 0.12, 0.0)
const HAZE_BOTTOM := Color(0.05, 0.1, 0.26, 0.5)

const MOON_CENTER := Vector2(1250.0, 2420.0)
const MOON_RADIUS := 1620.0
const MOON_SEGMENTS := 360
const MOON_LIGHT := Color(0.25, 0.3, 0.43)
const MOON_DARK := Color(0.09, 0.11, 0.2)
const RIM := Color(0.6, 0.76, 1.0, 0.85)
const RIM_HALO := Color(0.45, 0.6, 1.0, 0.12)
const RIM_FROM := -2.3
const RIM_TO := -0.84
const MARE := Color(0.06, 0.08, 0.16, 0.35)
const CRATER_FILL := Color(0.08, 0.1, 0.18, 0.85)
const CRATER_SHADOW := Color(0.04, 0.05, 0.1, 0.7)
const CRATER_RIM := Color(0.48, 0.58, 0.78, 0.6)
const CRATER_COUNT := 140
const MARE_COUNT := 14
## Radians per second. Positive turns the surface left to right.
const DEFAULT_SPIN := 0.006

const PARK_ANGLE := -1.78
const FENCE := Color(0.55, 0.66, 0.88)
const FENCE_POSTS := 13
const FENCE_SPACING := 0.011
const FENCE_HEIGHT := 18.0
const HOUSE := Color(0.42, 0.16, 0.2)
const HOUSE_EDGE := Color(0.9, 0.5, 0.45)
const ROOF := Color(0.24, 0.1, 0.14)
const HYDRANT := Color(0.75, 0.2, 0.18)
const FLAG := Color(0.9, 0.22, 0.24)
const BONE := Color(1.0, 0.96, 0.86)
const POLE := Color(0.7, 0.76, 0.9)

const PLANET_CENTER := Vector2(1660.0, 200.0)
const PLANET_RADIUS := 80.0
const PLANET_LIGHT := Color(0.25, 0.55, 0.75)
const PLANET_DEEP := Color(0.05, 0.15, 0.3)
const PLANET_NIGHT := Color(0.03, 0.05, 0.1)
const PLANET_SHADOW_OFFSET := Vector2(38.0, 26.0)

## Spin speed of the moon in radians per second.
@export var spin_speed := DEFAULT_SPIN
@export var art_seed := 3:
	set(value):
		art_seed = value
		_build()

var _time := 0.0
var _haze := PackedVector2Array()
var _moon := PackedVector2Array()
var _rim := PackedVector2Array()
var _planet := PackedVector2Array()
var _planet_lit := PackedVector2Array()
var _crater_angles := PackedFloat32Array()
var _crater_distances := PackedFloat32Array()
var _crater_radii := PackedFloat32Array()
var _mare_angles := PackedFloat32Array()
var _mare_distances := PackedFloat32Array()
var _mare_radii := PackedFloat32Array()


func _init() -> void:
	_build()


func _process(delta: float) -> void:
	_time += delta
	queue_redraw()


func _draw() -> void:
	Neon.gradient(self, _haze, HAZE_TOP, HAZE_BOTTOM)
	_draw_planet()

	Neon.gradient(self, _moon, MOON_LIGHT, MOON_DARK)
	var spin := _time * spin_speed
	_draw_maria(spin)
	_draw_craters(spin)
	draw_polyline(_rim, RIM_HALO, 12.0, true)
	draw_polyline(_rim, RIM, 2.5, true)
	_draw_park(PARK_ANGLE + spin)


func _draw_planet() -> void:
	Neon.solid(self, _planet, PLANET_NIGHT)
	if not _planet_lit.is_empty():
		Neon.gradient(self, _planet_lit, PLANET_LIGHT, PLANET_DEEP)

	var rim := Neon.arc(PLANET_CENTER, Vector2(PLANET_RADIUS, PLANET_RADIUS), PI * 0.6, PI * 1.45, 20)
	draw_polyline(rim, Color(0.5, 0.8, 1.0, 0.55), 2.0, true)


func _draw_maria(spin: float) -> void:
	for i in _mare_angles.size():
		var angle := _mare_angles[i] + spin
		var center := MOON_CENTER + Vector2.from_angle(angle) * _mare_distances[i]
		var radius := _mare_radii[i]
		if center.y - radius > SIZE.y:
			continue
		var squash := _foreshorten(_mare_distances[i])
		var points := Neon.ellipse(center, Vector2(radius * squash, radius), 24, angle)
		Neon.solid(self, points, MARE)


func _draw_craters(spin: float) -> void:
	for i in _crater_angles.size():
		var angle := _crater_angles[i] + spin
		var distance := _crater_distances[i]
		var center := MOON_CENTER + Vector2.from_angle(angle) * distance
		var radius := _crater_radii[i]
		if center.y - radius > SIZE.y or center.x + radius < 0.0 or center.x - radius > SIZE.x:
			continue
		var squash := _foreshorten(distance)
		var radii := Vector2(radius * squash, radius)
		var bowl := Neon.ellipse(center, radii, 20, angle)
		Neon.solid(self, bowl, CRATER_FILL)
		# Shadow on the side away from the light (light comes from above the moon).
		var shadow_center := center - Vector2.from_angle(angle) * radius * squash * 0.25
		var shadow := Neon.ellipse(shadow_center, radii * 0.7, 16, angle)
		Neon.solid(self, shadow, CRATER_SHADOW)
		var lit := Neon.ellipse(center, radii, 20, angle)
		lit.append(lit[0])
		draw_polyline(lit, CRATER_RIM, 1.5, true)


func _draw_park(angle: float) -> void:
	_draw_flag(angle - 0.03)

	var rail_low := PackedVector2Array()
	var rail_high := PackedVector2Array()
	for i in FENCE_POSTS:
		var post_angle := angle + i * FENCE_SPACING
		var base := _surface(post_angle, 0.0)
		var top := _surface(post_angle, FENCE_HEIGHT)
		draw_line(base, top, FENCE, 2.0, true)
		rail_low.append(_surface(post_angle, FENCE_HEIGHT * 0.4))
		rail_high.append(_surface(post_angle, FENCE_HEIGHT * 0.8))
	draw_polyline(rail_low, FENCE, 1.5, true)
	draw_polyline(rail_high, FENCE, 1.5, true)

	_draw_hydrant(angle + FENCE_POSTS * FENCE_SPACING + 0.025)
	_draw_dog_house(angle + FENCE_POSTS * FENCE_SPACING + 0.075)


func _draw_flag(angle: float) -> void:
	var base := _surface(angle, 0.0)
	var up := Vector2.from_angle(angle)
	var right := up.orthogonal() * -1.0
	var top := base + up * 92.0
	draw_line(base, top, POLE, 2.5, true)
	Neon.glow_dot(self, top, 2.0, POLE)

	var flag := PackedVector2Array()
	var steps := 8
	for i in steps + 1:
		var t := float(i) / steps
		var wave := sin(_time * 4.0 - t * 5.0) * 4.0 * t
		flag.append(top + right * (t * 50.0) - up * (wave + 2.0))
	for i in range(steps, -1, -1):
		var t := float(i) / steps
		var wave := sin(_time * 4.0 - t * 5.0) * 4.0 * t
		flag.append(top + right * (t * 50.0) - up * (wave + 32.0))
	Neon.solid(self, flag, FLAG)
	draw_polyline(flag, Color(1.0, 0.55, 0.55, 0.8), 1.5, true)

	var center := top + right * 26.0 - up * 17.0
	var wave_mid := sin(_time * 4.0 - 2.6) * 2.0
	center -= up * wave_mid
	draw_line(center - right * 8.0, center + right * 8.0, BONE, 4.0, true)
	for side: float in [-1.0, 1.0]:
		for lift: float in [-1.0, 1.0]:
			draw_circle(center + right * 9.0 * side + up * 2.5 * lift, 3.2, BONE)


func _draw_hydrant(angle: float) -> void:
	var base := _surface(angle, 0.0)
	var up := Vector2.from_angle(angle)
	var right := up.orthogonal() * -1.0
	var body := PackedVector2Array([
		base - right * 6.0,
		base + right * 6.0,
		base + right * 5.0 + up * 18.0,
		base + right * 3.0 + up * 23.0,
		base - right * 3.0 + up * 23.0,
		base - right * 5.0 + up * 18.0,
	])
	Neon.solid(self, body, HYDRANT)
	draw_line(base + up * 12.0 - right * 9.0, base + up * 12.0 + right * 9.0, HYDRANT, 4.0, true)
	draw_circle(base + up * 24.0, 3.0, Color(0.95, 0.75, 0.3))


func _draw_dog_house(angle: float) -> void:
	var base := _surface(angle, 0.0)
	var up := Vector2.from_angle(angle)
	var right := up.orthogonal() * -1.0
	var walls := PackedVector2Array([
		base - right * 26.0,
		base + right * 26.0,
		base + right * 26.0 + up * 32.0,
		base - right * 26.0 + up * 32.0,
	])
	Neon.solid(self, walls, HOUSE)
	var roof := PackedVector2Array([
		base - right * 33.0 + up * 30.0,
		base + right * 33.0 + up * 30.0,
		base + up * 58.0,
	])
	Neon.solid(self, roof, ROOF)
	var outline := PackedVector2Array([
		base - right * 26.0,
		base - right * 26.0 + up * 30.0,
		base - right * 33.0 + up * 30.0,
		base + up * 58.0,
		base + right * 33.0 + up * 30.0,
		base + right * 26.0 + up * 30.0,
		base + right * 26.0,
	])
	draw_polyline(outline, HOUSE_EDGE, 2.0, true)

	var door := PackedVector2Array()
	door.append(base - right * 10.0)
	for i in 9:
		var t := PI * float(i) / 8.0
		door.append(base + up * 16.0 - right * 10.0 * cos(t) + up * 10.0 * sin(t))
	door.append(base + right * 10.0)
	Neon.solid(self, door, Color(0.02, 0.02, 0.05))


func _surface(angle: float, height: float) -> Vector2:
	return MOON_CENTER + Vector2.from_angle(angle) * (MOON_RADIUS + height)


## Craters near the moon's edge are seen side-on, so they flatten toward the center.
func _foreshorten(distance: float) -> float:
	var depth := sqrt(maxf(1.0 - pow(distance / MOON_RADIUS, 2.0), 0.0))
	return clampf(depth * 2.0, 0.3, 1.0)


func _build() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = art_seed

	_haze = PackedVector2Array([
		Vector2.ZERO,
		Vector2(SIZE.x, 0.0),
		SIZE,
		Vector2(0.0, SIZE.y),
	])

	var circle := Neon.ellipse(MOON_CENTER, Vector2(MOON_RADIUS, MOON_RADIUS), MOON_SEGMENTS)
	var screen := PackedVector2Array([
		Vector2(-20.0, -20.0),
		Vector2(SIZE.x + 20.0, -20.0),
		SIZE + Vector2(20.0, 20.0),
		Vector2(-20.0, SIZE.y + 20.0),
	])
	var clipped := Geometry2D.intersect_polygons(circle, screen)
	_moon = clipped[0] if not clipped.is_empty() else PackedVector2Array()
	_rim = Neon.arc(MOON_CENTER, Vector2(MOON_RADIUS, MOON_RADIUS), RIM_FROM, RIM_TO, 160)

	_planet = Neon.ellipse(PLANET_CENTER, Vector2(PLANET_RADIUS, PLANET_RADIUS), 48)
	var shadow := Neon.ellipse(
			PLANET_CENTER + PLANET_SHADOW_OFFSET,
			Vector2(PLANET_RADIUS, PLANET_RADIUS) * 1.02,
			48,
	)
	var lit := Geometry2D.clip_polygons(_planet, shadow)
	_planet_lit = lit[0] if not lit.is_empty() else PackedVector2Array()

	_crater_angles.clear()
	_crater_distances.clear()
	_crater_radii.clear()
	for i in CRATER_COUNT:
		var radius := rng.randf_range(10.0, 60.0) * (1.0 if rng.randf() > 0.15 else 1.6)
		_crater_angles.append(rng.randf() * TAU)
		_crater_distances.append(rng.randf_range(MOON_RADIUS * 0.8, MOON_RADIUS - radius - 6.0))
		_crater_radii.append(radius)

	_mare_angles.clear()
	_mare_distances.clear()
	_mare_radii.clear()
	for i in MARE_COUNT:
		var radius := rng.randf_range(80.0, 180.0)
		_mare_angles.append(rng.randf() * TAU)
		_mare_distances.append(rng.randf_range(MOON_RADIUS * 0.82, MOON_RADIUS - radius - 10.0))
		_mare_radii.append(radius)
