extends Cutscene
## Emperor Whiskers boasts of nine lives; Ace goes full power.
## Pre-fight comms, played by the stage director when the boss arrives.

enum Step {
	OPEN,
	EMPEROR_GREETS,
	ACE_DEFIES,
	EMPEROR_BOASTS,
	ACE_FULL_POWER,
	CLOSE,
	DONE,
}

const BOSS_ID := &"emperor_whiskers"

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
		Step.EMPEROR_GREETS:
			_panel.say(Enums.Speaker.BOSS, "name.whiskers", "intro.emperor_whiskers.1", Enums.Mood.GRIN)
		Step.ACE_DEFIES:
			_panel.say(Enums.Speaker.ACE, "name.ace", "intro.emperor_whiskers.2", Enums.Mood.NEUTRAL)
		Step.EMPEROR_BOASTS:
			_panel.say(Enums.Speaker.BOSS, "name.whiskers", "intro.emperor_whiskers.3", Enums.Mood.SHOUT)
		Step.ACE_FULL_POWER:
			_panel.say(Enums.Speaker.ACE, "name.ace", "intro.emperor_whiskers.4", Enums.Mood.SHOUT)
		Step.CLOSE:
			_panel.close()
		Step.DONE:
			pass
