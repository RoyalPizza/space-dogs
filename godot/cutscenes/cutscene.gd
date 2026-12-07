class_name Cutscene
extends Node
## Runs a cutscene: a subclass drives its steps from [method _update] with an enum state machine.
## See dev-standards architecture/cutscenes.md. Holds no steps and no actions of its own.

signal finished

var is_playing := false


func _ready() -> void:
	set_process(false)


## Starts the cutscene. The owner adds it to the tree first.
func play() -> void:
	is_playing = true
	_start()
	set_process(true)


## Ends it early (the player skipped).
func skip() -> void:
	if is_playing:
		end()


func end() -> void:
	is_playing = false
	set_process(false)
	_finish()
	finished.emit()


func _process(delta: float) -> void:
	if _update(delta):
		end()


## Override: set up and enter the first step.
func _start() -> void:
	pass


## Override: advance; return true when done.
func _update(_delta: float) -> bool:
	return true


## Override: clean up (hide panels).
func _finish() -> void:
	pass
