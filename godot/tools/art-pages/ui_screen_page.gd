extends Node2D
## Review page: shows one screen with a fake run result. Pick it with the UI_SCREEN environment
## variable (game_over, victory, high_scores) and the score with UI_SCORE.

const SCREENS: Dictionary[String, String] = {
	"game_over": "res://ui/game_over/game_over.tscn",
	"victory": "res://ui/victory/victory.tscn",
	"high_scores": "res://ui/high_scores/high_scores.tscn",
}


func _ready() -> void:
	var which := OS.get_environment("UI_SCREEN")
	var scene: PackedScene = load(SCREENS.get(which, SCREENS["game_over"]))
	var screen: Screen = scene.instantiate()
	var run := RunResult.new()
	run.score = OS.get_environment("UI_SCORE").to_int() if not OS.get_environment("UI_SCORE").is_empty() else 123450
	run.stage_reached = 3
	screen.run = run
	add_child(screen)
