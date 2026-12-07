extends Cutscene
## Sergeant Clawson brags about his fortress; Ace isn't impressed.
## Pre-fight comms, played by the stage director when the boss arrives.

enum Step {
	OPEN,
	SERGEANT_BARKS,
	ACE_DEADPANS,
	SERGEANT_FIRES,
	CLOSE,
	DONE,
}

const BOSS_ID := &"scratch_post_fortress"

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
		Step.SERGEANT_BARKS:
			_panel.say(Enums.Speaker.BOSS, "name.clawson", "intro.scratch_post_fortress.1", Enums.Mood.SHOUT)
		Step.ACE_DEADPANS:
			_panel.say(Enums.Speaker.ACE, "name.ace", "intro.scratch_post_fortress.2", Enums.Mood.GRIN)
		Step.SERGEANT_FIRES:
			_panel.say(Enums.Speaker.BOSS, "name.clawson", "intro.scratch_post_fortress.3", Enums.Mood.ANGRY)
		Step.CLOSE:
			_panel.close()
		Step.DONE:
			pass
