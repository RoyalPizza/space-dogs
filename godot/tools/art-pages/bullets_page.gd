extends Node2D
## Art review page: every bullet and projectile, large and at game size.

const PlayerShot := preload("res://art/bullets/player_shot_art.gd")
const HotDog := preload("res://art/bullets/hot_dog_art.gd")
const MustardSplash := preload("res://art/bullets/mustard_splash_art.gd")
const EnemyBullet := preload("res://art/bullets/enemy_bullet_art.gd")
const YarnBall := preload("res://art/bullets/yarn_ball_art.gd")
const LaserBeam := preload("res://art/bullets/laser_beam_art.gd")
const Hairball := preload("res://art/bullets/hairball_art.gd")


func _ready() -> void:
	var row: Array[GDScript] = [PlayerShot, HotDog, EnemyBullet, YarnBall, Hairball]
	for i in row.size():
		_add(row[i], Vector2(160 + i * 230, 260), 3.0)
		_add(row[i], Vector2(160 + i * 230, 520), 1.0)

	for i in 4:
		var splash := _add(MustardSplash, Vector2(170 + i * 250, 800), 1.5)
		splash.set(&"progress", 0.05 + i * 0.25)

	var warning := _add(LaserBeam, Vector2(1400, 80), 1.0)
	warning.set(&"length", 900.0)
	var beam := _add(LaserBeam, Vector2(1600, 80), 1.0)
	beam.set(&"length", 900.0)
	beam.set(&"is_firing", true)

	# A volley at game size, the way they'll look in play.
	for i in 6:
		_add(PlayerShot, Vector2(1760 + (i % 2) * 24, 300 + i * 40), 1.0)
	_add(HotDog, Vector2(1800, 620), 1.0)


func _add(script: GDScript, at: Vector2, size: float) -> Node2D:
	var node: Node2D = script.new()
	node.position = at
	node.scale = Vector2(size, size)
	add_child(node)
	return node
