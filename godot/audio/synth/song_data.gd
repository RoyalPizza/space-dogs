class_name SongData
extends Resource
## A song for the synth: tempo plus instrument lines. Built in code by the song scripts.

@export var bpm := 140.0
## Steps per beat. 4 = sixteenth notes.
@export var steps_per_beat := 4
@export var channels: Array[ChannelData] = []
## Loops render seamlessly (the tail wraps into the start). Jingles keep their tail at the end.
@export var is_loop := true
## Extra seconds rendered after a jingle, for its release and echo.
@export var tail_seconds := 1.5
