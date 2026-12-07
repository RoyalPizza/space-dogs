extends Node2D
## Art review page: explosions, hit sparks, debris, sparks and the shield bubble at several stages.

const EXPLOSION: GDScript = preload("res://art/effects/explosion_art.gd")
const HIT_SPARK: GDScript = preload("res://art/effects/hit_spark_art.gd")
const DEBRIS: GDScript = preload("res://art/effects/debris_shard_art.gd")
const SPARK: GDScript = preload("res://art/effects/spark_art.gd")
const SHIELD: GDScript = preload("res://art/effects/shield_bubble_art.gd")
const SHIP: GDScript = preload("res://art/player/good_boy_art.gd")
const STEPS := [0.03, 0.12, 0.25, 0.45, 0.7, 0.9]


func _ready() -> void:
	for i in STEPS.size():
		var small: Node2D = EXPLOSION.new()
		small.set("progress", STEPS[i])
		small.set("size", 40.0)
		small.position = Vector2(160.0 + i * 180.0, 120.0)
		add_child(small)

		var big: Node2D = EXPLOSION.new()
		big.set("progress", STEPS[i])
		big.set("size", 90.0)
		big.set("color", Neon.MAGENTA)
		big.set("spark_seed", 4)
		big.position = Vector2(160.0 + i * 180.0, 360.0)
		add_child(big)

		var hit: Node2D = HIT_SPARK.new()
		hit.set("progress", STEPS[i])
		hit.set("spin", i * 0.4)
		hit.position = Vector2(1300.0 + (i % 3) * 120.0, 120.0 + int(i / 3) * 110.0)
		add_child(hit)

	var colors := [Neon.ORANGE, Neon.MAGENTA, Neon.CYAN, Neon.GREEN, Neon.YELLOW, Neon.RED]
	for i in 12:
		var shard: Node2D = DEBRIS.new()
		shard.set("color", colors[i % colors.size()])
		shard.set("shard_seed", i + 1)
		shard.set("size", 10.0 + (i % 4) * 5.0)
		shard.set("fade", 0.0 if i < 8 else 0.5)
		shard.position = Vector2(140.0 + i * 70.0, 620.0)
		shard.rotation = i * 0.7
		add_child(shard)

	for i in 10:
		var spark: Node2D = SPARK.new()
		spark.set("color", colors[i % colors.size()])
		spark.set("length", 14.0 + i * 3.0)
		spark.position = Vector2(140.0 + i * 80.0, 760.0)
		spark.rotation = -0.6 + i * 0.13
		add_child(spark)

	var strengths := [1.0, 0.6, 0.25]
	for i in strengths.size():
		var ship: Node2D = SHIP.new()
		ship.position = Vector2(1250.0 + i * 220.0, 560.0)
		add_child(ship)
		var shield: Node2D = SHIELD.new()
		shield.set("strength", strengths[i])
		shield.position = ship.position + Vector2(0.0, -4.0)
		add_child(shield)
