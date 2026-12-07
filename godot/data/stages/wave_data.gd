class_name WaveData
extends Resource
## One wave of enemies: their formation layout and how they fly in.

## Formation rows, top first. One char per column: K Kitten Drone, T Tabby Striker,
## Y Yarn Bomber, L Laser Lynx, S Sphynx Guard, . empty.
@export var layout := PackedStringArray()
@export var entry := Enums.Entry.SWOOP_LEFT
## Hairball Mines that drift down during the wave.
@export var mines := 0
