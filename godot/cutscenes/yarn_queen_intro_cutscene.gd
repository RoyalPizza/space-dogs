extends Cutscene
## Queen Purrcilla is offended; Ace points out the yarn in her fur.
## Pre-fight comms, played by the stage director when the boss arrives.

enum Step {
	OPEN,
	QUEEN_SCOFFS,
	ACE_TEASES,
	QUEEN_SNAPS,
	ACE_SHRUGS,
	CLOSE,
	DONE,
}

const BOSS_ID := &"yarn_queen"

var _step := Step.OPEN
var _panel: CommsPanel = null


func _start() -> void:
	_panel = CommsPanel.new()
	add_child(_panel)
	_panel.setup(GameData.boss(BOSS_ID))
	_step = Step.OPEN
	_enter(_step)


func _update(_delta: float) -> bool:
	if not _panel.is_ready():
		return false
	if _step == Step.DONE:
		return true
	_step = (_step + 1) as Step
	_enter(_step)
	return false


func _finish() -> void:
	_panel.queue_free()


func _enter(step: Step) -> void:
	match step:
		Step.OPEN:
			_panel.open()
		Step.QUEEN_SCOFFS:
			_panel.say(Enums.Speaker.BOSS, "name.purrcilla", "intro.yarn_queen.1", Enums.Mood.GRIN)
		Step.ACE_TEASES:
			_panel.say(Enums.Speaker.ACE, "name.ace", "intro.yarn_queen.2", Enums.Mood.GRIN)
		Step.QUEEN_SNAPS:
			_panel.say(Enums.Speaker.BOSS, "name.purrcilla", "intro.yarn_queen.3", Enums.Mood.ANGRY)
		Step.ACE_SHRUGS:
			_panel.say(Enums.Speaker.ACE, "name.ace", "intro.yarn_queen.4", Enums.Mood.NEUTRAL)
		Step.CLOSE:
			_panel.close()
		Step.DONE:
			pass
