class_name BossData
extends Resource
## One boss. One .tres per boss in res://data/bosses/.

@export var id := &""
@export var hp := 200
@export var points := 5000
## Translation keys.
@export var name_key := ""
@export var pilot_key := ""
@export_file("*.tscn") var scene_path := ""
## The cat pilot's comms portrait art script.
@export_file("*.gd") var portrait_path := ""
## The pre-fight comms cutscene script.
@export_file("*.gd") var intro_path := ""
