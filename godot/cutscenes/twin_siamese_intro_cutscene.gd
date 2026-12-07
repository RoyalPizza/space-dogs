extends Cutscene
## Pix and Purr finish each other's sentences; Ace likes the odds.
## Pre-fight comms, played by the stage director when the boss arrives.

enum Step {
	OPEN,
	PIX_SPOTS,
	PURR_ADDS,
	TWINS_TOGETHER,
	ACE_ODDS,
	CLOSE,
	DONE,
}

const BOSS_ID := &"twin_siamese"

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
		Step.PIX_SPOTS:
			_panel.say(Enums.Speaker.BOSS, "name.pix", "intro.twin_siamese.1", Enums.Mood.GRIN, 1)
		Step.PURR_ADDS:
			_panel.say(Enums.Speaker.BOSS, "name.purr", "intro.twin_siamese.2", Enums.Mood.GRIN, 2)
		Step.TWINS_TOGETHER:
			_panel.say(Enums.Speaker.BOSS, "name.pix_and_purr", "intro.twin_siamese.3", Enums.Mood.ANGRY)
		Step.ACE_ODDS:
			_panel.say(Enums.Speaker.ACE, "name.ace", "intro.twin_siamese.4", Enums.Mood.GRIN)
		Step.CLOSE:
			_panel.close()
		Step.DONE:
			pass
