class_name StageData
extends Resource
## One stage: its look, music, waves, boss and difficulty. One .tres per stage.

@export var number := 1
## Translation key for the stage name.
@export var name_key := ""
## Translation key for Ace's comms one-liner on the stage banner.
@export var intro_key := ""
@export var music := &"stage_theme_a"
@export_file("*.gd") var backdrop_path := ""
@export var waves: Array[WaveData] = []
@export var boss_id := &""
## Seconds between enemies leaving the formation to dive.
@export var dive_interval := 2.2
## Seconds between potshots from enemies sitting in formation.
@export var formation_fire_interval := 1.3
## Multiplies enemy fire rates and bullet speed.
@export var aggression := 1.0
