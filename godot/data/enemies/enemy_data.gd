class_name EnemyData
extends Resource
## Stats for one kind of Feline Fleet enemy. One .tres per enemy in res://data/enemies/.

## Matches the file name.
@export var id := &""
@export var hp := 1
## Points in formation. Diving enemies are worth double.
@export var points := 50
## Dive speed in pixels per second.
@export var speed := 420.0
@export_range(0.0, 1.0) var drop_chance := 0.08
## Seconds between shots while diving.
@export var fire_interval := 1.2
## Hit circle radius in pixels.
@export var radius := 34.0
## The enemy's scene.
@export_file("*.tscn") var scene_path := ""
