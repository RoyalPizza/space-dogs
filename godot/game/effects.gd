class_name Effects
extends Node2D
## Explosions, sparks, debris, mustard splashes, score popups and the bomb shockwave. Pooled.
## Purely visual, so it uses its own random numbers, not the game RNG.

const EXPLOSION_ART := preload("res://art/effects/explosion_art.gd")
const SPARK_ART := preload("res://art/effects/hit_spark_art.gd")
const SHARD_ART := preload("res://art/effects/debris_shard_art.gd")
const SPLASH_ART := preload("res://art/bullets/mustard_splash_art.gd")
const SHOCKWAVE_ART := preload("res://art/effects/bomb_shockwave_art.gd")

const EXPLOSION_POOL := 48
const SPARK_POOL := 64
const SHARD_POOL := 120
const SPLASH_POOL := 12
const POPUP_POOL := 32
const EXPLOSION_SECONDS := 0.7
const SPARK_SECONDS := 0.25
const SHARD_SECONDS := 0.9
const SPLASH_SECONDS := 0.45
const POPUP_SECONDS := 0.9
const SHOCKWAVE_SECONDS := 0.9
const POPUP_RISE := 70.0
const POPUP_FONT_SIZE := 30

var _explosions: Array[Node2D] = []
var _explosion_ages := PackedFloat32Array()
var _sparks: Array[Node2D] = []
var _spark_ages := PackedFloat32Array()
var _shards: Array[Node2D] = []
var _shard_ages := PackedFloat32Array()
var _shard_velocities := PackedVector2Array()
var _shard_spins := PackedFloat32Array()
var _splashes: Array[Node2D] = []
var _splash_ages := PackedFloat32Array()
var _popup_texts := PackedStringArray()
var _popup_positions := PackedVector2Array()
var _popup_colors := PackedColorArray()
var _popup_ages := PackedFloat32Array()
var _shockwave: Node2D = null
var _shockwave_age := -1.0
var _font: Font = null
var _random := RandomNumberGenerator.new()


func _ready() -> void:
	_font = ThemeDB.fallback_font
	_explosions = _make_pool(EXPLOSION_ART, EXPLOSION_POOL)
	_explosion_ages = _ages(EXPLOSION_POOL)
	_sparks = _make_pool(SPARK_ART, SPARK_POOL)
	_spark_ages = _ages(SPARK_POOL)
	_shards = _make_pool(SHARD_ART, SHARD_POOL)
	_shard_ages = _ages(SHARD_POOL)
	_shard_velocities.resize(SHARD_POOL)
	_shard_spins.resize(SHARD_POOL)
	_splashes = _make_pool(SPLASH_ART, SPLASH_POOL)
	_splash_ages = _ages(SPLASH_POOL)
	_popup_texts.resize(POPUP_POOL)
	_popup_positions.resize(POPUP_POOL)
	_popup_colors.resize(POPUP_POOL)
	_popup_ages = _ages(POPUP_POOL)
	_shockwave = SHOCKWAVE_ART.new()
	_shockwave.visible = false
	add_child(_shockwave)


func _process(delta: float) -> void:
	_age(_explosions, _explosion_ages, EXPLOSION_SECONDS, delta)
	_age(_sparks, _spark_ages, SPARK_SECONDS, delta)
	_age(_splashes, _splash_ages, SPLASH_SECONDS, delta)

	for i in _shards.size():
		if _shard_ages[i] < 0.0:
			continue
		_shard_ages[i] += delta
		var shard := _shards[i]
		if _shard_ages[i] >= SHARD_SECONDS:
			_shard_ages[i] = -1.0
			shard.visible = false
			continue
		shard.position += _shard_velocities[i] * delta
		_shard_velocities[i] *= 0.97
		shard.rotation += _shard_spins[i] * delta
		shard.set(&"fade", _shard_ages[i] / SHARD_SECONDS)

	if _shockwave_age >= 0.0:
		_shockwave_age += delta
		if _shockwave_age >= SHOCKWAVE_SECONDS:
			_shockwave_age = -1.0
			_shockwave.visible = false
		else:
			_shockwave.set(&"progress", _shockwave_age / SHOCKWAVE_SECONDS)

	for i in POPUP_POOL:
		if _popup_ages[i] >= 0.0:
			_popup_ages[i] += delta
			if _popup_ages[i] >= POPUP_SECONDS:
				_popup_ages[i] = -1.0
	queue_redraw()


func _draw() -> void:
	for i in POPUP_POOL:
		if _popup_ages[i] < 0.0:
			continue
		var t := _popup_ages[i] / POPUP_SECONDS
		var at := _popup_positions[i] + Vector2(0, -POPUP_RISE * t)
		var color := _popup_colors[i]
		color.a = 1.0 - t * t
		var width := _font.get_string_size(_popup_texts[i], HORIZONTAL_ALIGNMENT_LEFT, -1, POPUP_FONT_SIZE).x
		draw_string_outline(_font, at - Vector2(width * 0.5, 0), _popup_texts[i],
				HORIZONTAL_ALIGNMENT_LEFT, -1, POPUP_FONT_SIZE, 6, Color(0, 0, 0, color.a))
		draw_string(_font, at - Vector2(width * 0.5, 0), _popup_texts[i],
				HORIZONTAL_ALIGNMENT_LEFT, -1, POPUP_FONT_SIZE, Neon.edge(color, 1.2))


## A blast at [param at]. [param size] is its radius; [param shards] debris pieces fly out.
func explode(at: Vector2, size: float, color: Color, shards: int = 6) -> void:
	var i := _free_slot(_explosion_ages)
	if i >= 0:
		var node := _explosions[i]
		node.position = at
		node.set(&"size", size)
		node.set(&"color", color)
		node.set(&"spark_seed", _random.randi())
		node.set(&"progress", 0.0)
		node.visible = true
		_explosion_ages[i] = 0.0

	for s in shards:
		var j := _free_slot(_shard_ages)
		if j < 0:
			return
		var shard := _shards[j]
		shard.position = at
		shard.set(&"color", color)
		shard.set(&"size", _random.randf_range(6.0, 14.0) * size / 50.0)
		shard.set(&"shard_seed", _random.randi())
		shard.visible = true
		_shard_ages[j] = 0.0
		_shard_velocities[j] = Vector2.from_angle(_random.randf() * TAU) * _random.randf_range(120.0, 420.0)
		_shard_spins[j] = _random.randf_range(-12.0, 12.0)


func spark(at: Vector2, color: Color) -> void:
	var i := _free_slot(_spark_ages)
	if i < 0:
		return
	var node := _sparks[i]
	node.position = at
	node.set(&"color", color)
	node.set(&"spin", _random.randf() * TAU)
	node.set(&"progress", 0.0)
	node.visible = true
	_spark_ages[i] = 0.0


func splash(at: Vector2) -> void:
	var i := _free_slot(_splash_ages)
	if i < 0:
		return
	var node := _splashes[i]
	node.position = at
	node.set(&"progress", 0.0)
	node.visible = true
	_splash_ages[i] = 0.0


func popup(at: Vector2, text: String, color: Color) -> void:
	var i := _free_slot(_popup_ages)
	if i < 0:
		return
	_popup_texts[i] = text
	_popup_positions[i] = at
	_popup_colors[i] = color
	_popup_ages[i] = 0.0


func shockwave(at: Vector2) -> void:
	_shockwave.position = at
	_shockwave.set(&"progress", 0.0)
	_shockwave.visible = true
	_shockwave_age = 0.0


func _make_pool(art: GDScript, count: int) -> Array[Node2D]:
	var nodes: Array[Node2D] = []
	for i in count:
		var node: Node2D = art.new()
		node.visible = false
		add_child(node)
		nodes.append(node)
	return nodes


func _ages(count: int) -> PackedFloat32Array:
	var ages := PackedFloat32Array()
	ages.resize(count)
	ages.fill(-1.0)
	return ages


func _free_slot(ages: PackedFloat32Array) -> int:
	for i in ages.size():
		if ages[i] < 0.0:
			return i
	return -1


func _age(nodes: Array[Node2D], ages: PackedFloat32Array, seconds: float, delta: float) -> void:
	for i in nodes.size():
		if ages[i] < 0.0:
			continue
		ages[i] += delta
		if ages[i] >= seconds:
			ages[i] = -1.0
			nodes[i].visible = false
		else:
			nodes[i].set(&"progress", ages[i] / seconds)
