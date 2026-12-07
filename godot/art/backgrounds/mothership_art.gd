@tool
class_name MothershipArt
extends Node2D
## Stage 5 backdrop: inside the Feline Fleet flagship. A dark red deck with a scrolling grid,
## chasing lane lights, armoured side walls with paw-print panels and hazard stripes, blinking
## warning lights, and truss girders passing overhead. Draw it above the starfield; it hides most
## of the stars.

const SIZE := Vector2(1920.0, 1080.0)
const DECK_TOP := Color(0.08, 0.02, 0.035)
const DECK_BOTTOM := Color(0.13, 0.03, 0.05)
const GRID := Color(0.2, 0.04, 0.07)
const PLATE_EDGE := Color(0.3, 0.06, 0.1)
const RIVET := Color(0.36, 0.08, 0.12)
const EMBLEM := Color(0.15, 0.03, 0.06)
const EMBLEM_EYE := Color(0.45, 0.06, 0.1)
const EMBLEM_SPACING := 1300.0
const EMBLEM_RADIUS := 150.0
const GRID_SPACING := 120.0
const LANE_XS := [560.0, 1360.0]
const LANE_LIGHT := Color(1.0, 0.25, 0.2)
const LANE_SPACING := 60.0
const LANE_CHASE_SPEED := 3.0

const WALL_WIDTH := 230.0
const WALL := Color(0.12, 0.03, 0.05)
const WALL_EDGE := Color(0.55, 0.1, 0.14)
const PANEL_HEIGHT := 180.0
const PANEL_SEAM := Color(0.28, 0.06, 0.09)
const PAW := Color(0.32, 0.06, 0.1)
const STRIPE_WIDTH := 22.0
const STRIPE_YELLOW := Color(0.45, 0.34, 0.05)
const STRIPE_DARK := Color(0.08, 0.04, 0.02)
const STRIPE_SPACING := 40.0
const WARNING := Color(1.0, 0.15, 0.1)
const WARNING_SPACING := 360.0
const WARNING_BLINK_SPEED := 2.2

const GIRDER_SPACING := 620.0
const GIRDER_GAP := 46.0
const GIRDER_RAIL := 12.0
const GIRDER := Color(0.16, 0.04, 0.06, 0.92)
const GIRDER_EDGE := Color(0.5, 0.1, 0.13, 0.9)
const GIRDER_SHADOW := Color(0.0, 0.0, 0.0, 0.35)
const GIRDER_SPEED_SCALE := 1.6

## Scroll speed of the deck in pixels per second.
@export var scroll_speed := 90.0

var _time := 0.0
var _deck := PackedVector2Array()
var _paw_pad := PackedVector2Array()
var _emblem_head := PackedVector2Array()
var _emblem_eye := PackedVector2Array()


func _init() -> void:
	_deck = PackedVector2Array([Vector2.ZERO, Vector2(SIZE.x, 0.0), SIZE, Vector2(0.0, SIZE.y)])
	_paw_pad = Neon.ellipse(Vector2.ZERO, Vector2(26.0, 21.0), 24)
	_build_emblem()


func _process(delta: float) -> void:
	_time += delta
	queue_redraw()


func _draw() -> void:
	var scroll := _time * scroll_speed
	Neon.gradient(self, _deck, DECK_TOP, DECK_BOTTOM)
	_draw_grid(scroll)
	_draw_emblem(scroll)
	_draw_lanes()
	_draw_wall(0.0, 1.0, scroll)
	_draw_wall(SIZE.x, -1.0, scroll)
	_draw_girders(scroll * GIRDER_SPEED_SCALE)


func _draw_grid(scroll: float) -> void:
	var offset := fposmod(scroll, GRID_SPACING)
	var y := offset - GRID_SPACING
	while y < SIZE.y:
		draw_line(Vector2(WALL_WIDTH, y), Vector2(SIZE.x - WALL_WIDTH, y), GRID, 2.0)
		y += GRID_SPACING
	var x := WALL_WIDTH + GRID_SPACING
	while x < SIZE.x - WALL_WIDTH:
		draw_line(Vector2(x, 0.0), Vector2(x, SIZE.y), GRID, 2.0)
		x += GRID_SPACING

	# Every other grid line is a plate seam with rivets at the corners.
	var plate := GRID_SPACING * 2.0
	var plate_y := fposmod(scroll, plate) - plate
	while plate_y < SIZE.y:
		draw_line(Vector2(WALL_WIDTH, plate_y), Vector2(SIZE.x - WALL_WIDTH, plate_y), PLATE_EDGE, 3.0)
		var rivet_x := WALL_WIDTH + plate
		while rivet_x < SIZE.x - WALL_WIDTH:
			draw_circle(Vector2(rivet_x, plate_y), 4.0, RIVET)
			rivet_x += plate
		plate_y += plate


func _draw_emblem(scroll: float) -> void:
	var y := fposmod(scroll * 0.6, EMBLEM_SPACING) - EMBLEM_RADIUS * 2.0
	while y < SIZE.y + EMBLEM_RADIUS * 2.0:
		var center := Vector2(SIZE.x * 0.5, y)
		draw_set_transform(center)
		draw_colored_polygon(_emblem_head, EMBLEM)
		draw_set_transform(center + Vector2(-55.0, 0.0))
		draw_colored_polygon(_emblem_eye, EMBLEM_EYE)
		draw_set_transform(center + Vector2(55.0, 0.0))
		draw_colored_polygon(_emblem_eye, EMBLEM_EYE)
		draw_set_transform(Vector2.ZERO)
		y += EMBLEM_SPACING


func _build_emblem() -> void:
	var r := EMBLEM_RADIUS
	_emblem_head = PackedVector2Array()
	var arc := Neon.arc(Vector2.ZERO, Vector2(r, r * 0.85), -0.15, PI + 0.15, 28)
	_emblem_head.append_array(arc)
	_emblem_head.append_array(PackedVector2Array([
		Vector2(-r * 1.0, -r * 0.2),
		Vector2(-r * 0.95, -r * 1.15),
		Vector2(-r * 0.45, -r * 0.72),
		Vector2(r * 0.45, -r * 0.72),
		Vector2(r * 0.95, -r * 1.15),
		Vector2(r * 1.0, -r * 0.2),
	]))
	_emblem_eye = PackedVector2Array([
		Vector2(0.0, -26.0),
		Vector2(14.0, 0.0),
		Vector2(0.0, 26.0),
		Vector2(-14.0, 0.0),
	])


func _draw_lanes() -> void:
	var count := int(SIZE.y / LANE_SPACING) + 1
	var head := fposmod(_time * LANE_CHASE_SPEED, 1.0)
	for lane_x: float in LANE_XS:
		for i in count:
			var y := i * LANE_SPACING + LANE_SPACING * 0.5
			# A wave of light runs down each lane.
			var phase := fposmod(float(i) / 6.0 - head, 1.0)
			var glow := pow(1.0 - phase, 3.0)
			var color := Color(LANE_LIGHT.r, LANE_LIGHT.g, LANE_LIGHT.b, 0.15 + 0.65 * glow)
			draw_circle(Vector2(lane_x, y), 2.5 + glow * 1.5, color)


func _draw_wall(edge_x: float, inward: float, scroll: float) -> void:
	var inner_x := edge_x + WALL_WIDTH * inward
	var wall := PackedVector2Array([
		Vector2(edge_x, 0.0),
		Vector2(inner_x, 0.0),
		Vector2(inner_x, SIZE.y),
		Vector2(edge_x, SIZE.y),
	])
	Neon.solid(self, wall, WALL)

	# Panels with seams and a paw print on every other one.
	var offset := fposmod(scroll, PANEL_HEIGHT * 2.0)
	var y := offset - PANEL_HEIGHT * 2.0
	var index := 0
	while y < SIZE.y + PANEL_HEIGHT:
		var seam_left := edge_x + 18.0 * inward
		var seam_right := inner_x - (STRIPE_WIDTH + 14.0) * inward
		draw_line(Vector2(seam_left, y), Vector2(seam_right, y), PANEL_SEAM, 3.0)
		var rect_points := PackedVector2Array([
			Vector2(seam_left, y + 12.0),
			Vector2(seam_right, y + 12.0),
			Vector2(seam_right, y + PANEL_HEIGHT - 12.0),
			Vector2(seam_left, y + PANEL_HEIGHT - 12.0),
			Vector2(seam_left, y + 12.0),
		])
		draw_polyline(rect_points, PANEL_SEAM, 2.0)
		if index % 2 == 0:
			_draw_paw(Vector2((seam_left + seam_right) * 0.5, y + PANEL_HEIGHT * 0.5))
		y += PANEL_HEIGHT
		index += 1

	_draw_stripes(inner_x, inward, scroll)
	draw_line(Vector2(inner_x, 0.0), Vector2(inner_x, SIZE.y), WALL_EDGE, 3.0)

	# Warning lights on the inner edge.
	var light_offset := fposmod(scroll, WARNING_SPACING)
	var light_y := light_offset - WARNING_SPACING * 0.5
	var light_index := 0
	while light_y < SIZE.y + WARNING_SPACING:
		var on := sin(_time * TAU * WARNING_BLINK_SPEED * 0.5 + light_index * 1.7) > 0.2
		var center := Vector2(inner_x - 52.0 * inward, light_y)
		draw_circle(center, 9.0, Color(0.2, 0.03, 0.03))
		if on:
			Neon.glow_dot(self, center, 5.0, WARNING)
		light_y += WARNING_SPACING
		light_index += 1


func _draw_stripes(inner_x: float, inward: float, scroll: float) -> void:
	var outer_x := inner_x - STRIPE_WIDTH * inward
	var strip := PackedVector2Array([
		Vector2(outer_x, 0.0),
		Vector2(inner_x, 0.0),
		Vector2(inner_x, SIZE.y),
		Vector2(outer_x, SIZE.y),
	])
	Neon.solid(self, strip, STRIPE_DARK)
	var offset := fposmod(scroll, STRIPE_SPACING)
	var y := offset - STRIPE_SPACING
	while y < SIZE.y:
		var stripe := PackedVector2Array([
			Vector2(outer_x, y),
			Vector2(outer_x, y + STRIPE_SPACING * 0.5),
			Vector2(inner_x, y + STRIPE_SPACING * 0.5 + STRIPE_WIDTH),
			Vector2(inner_x, y + STRIPE_WIDTH),
		])
		draw_colored_polygon(stripe, STRIPE_YELLOW)
		y += STRIPE_SPACING


func _draw_paw(center: Vector2) -> void:
	draw_set_transform(center + Vector2(0.0, 12.0))
	draw_colored_polygon(_paw_pad, PAW)
	draw_set_transform(Vector2.ZERO)
	for toe: Vector2 in [Vector2(-27.0, -14.0), Vector2(-10.0, -30.0), Vector2(10.0, -30.0), Vector2(27.0, -14.0)]:
		draw_circle(center + toe, 9.5, PAW)


func _draw_girders(scroll: float) -> void:
	var offset := fposmod(scroll, GIRDER_SPACING)
	var y := offset - GIRDER_SPACING
	while y < SIZE.y + GIRDER_SPACING:
		_draw_girder(y)
		y += GIRDER_SPACING


func _draw_girder(top: float) -> void:
	var bottom := top + GIRDER_GAP
	draw_rect(Rect2(0.0, bottom + GIRDER_RAIL, SIZE.x, 18.0), GIRDER_SHADOW)
	draw_rect(Rect2(0.0, top - GIRDER_RAIL, SIZE.x, GIRDER_RAIL), GIRDER)
	draw_rect(Rect2(0.0, bottom, SIZE.x, GIRDER_RAIL), GIRDER)
	var x := 0.0
	var step := GIRDER_GAP
	var zig := PackedVector2Array()
	var up := true
	while x <= SIZE.x + step:
		zig.append(Vector2(x, top if up else bottom))
		x += step
		up = not up
	draw_polyline(zig, GIRDER, 6.0)
	draw_polyline(zig, GIRDER_EDGE, 1.5, true)
	draw_line(Vector2(0.0, top - GIRDER_RAIL), Vector2(SIZE.x, top - GIRDER_RAIL), GIRDER_EDGE, 1.5)
	draw_line(Vector2(0.0, bottom + GIRDER_RAIL), Vector2(SIZE.x, bottom + GIRDER_RAIL), GIRDER_EDGE, 1.5)
