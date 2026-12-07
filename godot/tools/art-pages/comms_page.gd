extends Node2D
## Review page: a boss intro cutscene (picked by the COMMS_BOSS env var) plus a bark panel.

const STARFIELD := preload("res://art/backgrounds/starfield_art.gd")


func _ready() -> void:
	add_child(STARFIELD.new())
	var boss_id := OS.get_environment("COMMS_BOSS")
	if boss_id.is_empty():
		boss_id = "big_tom"
	var layer := CanvasLayer.new()
	add_child(layer)
	var script: GDScript = load("res://cutscenes/%s_intro_cutscene.gd" % boss_id)
	var cutscene: Cutscene = script.new()
	layer.add_child(cutscene)
	cutscene.play()

	var boss: Boss = Boss.new()
	boss.data = GameData.boss(StringName(boss_id))

	var bark := BarkPanel.create(boss)
	layer.add_child(bark)
	boss.barked.emit("bark.%s.phase_2" % boss_id)
