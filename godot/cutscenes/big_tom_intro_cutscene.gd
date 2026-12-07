extends Cutscene
## Big Tom gloats about the stolen bones; Ace offers to play fetch.
## Pre-fight comms, played by the stage director when the boss arrives.

enum Step {
	OPEN,
	TOM_GLOATS,
	ACE_WARNS,
	TOM_DARES,
	ACE_FETCH,
	CLOSE,
	DONE,
}

const BOSS_ID := &"big_tom"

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
		Step.TOM_GLOATS:
			_panel.say(Enums.Speaker.BOSS, "name.big_tom", "intro.big_tom.1", Enums.Mood.GRIN)
		Step.ACE_WARNS:
			_panel.say(Enums.Speaker.ACE, "name.ace", "intro.big_tom.2", Enums.Mood.NEUTRAL)
		Step.TOM_DARES:
			_panel.say(Enums.Speaker.BOSS, "name.big_tom", "intro.big_tom.3", Enums.Mood.SHOUT)
		Step.ACE_FETCH:
			_panel.say(Enums.Speaker.ACE, "name.ace", "intro.big_tom.4", Enums.Mood.GRIN)
		Step.CLOSE:
			_panel.close()
		Step.DONE:
			pass
