extends Node
## Settings and high scores, saved to user://.

signal settings_changed

const PATH := "user://space_dogs.cfg"
const HIGH_SCORE_COUNT := 10
const DEFAULT_SCORES: Array[int] = [50000, 40000, 30000, 25000, 20000, 15000, 10000, 7500, 5000, 2500]
const DEFAULT_NAMES: PackedStringArray = ["ACE", "REX", "MAX", "BUD", "COO", "PUP", "WOF", "DOG", "ARF", "BOW"]

var music_volume := 0.8
var sfx_volume := 0.9
var is_screen_shake_on := true
var is_fullscreen := false
## Parallel arrays, best first.
var high_score_names := PackedStringArray()
var high_scores := PackedInt32Array()


func _ready() -> void:
	load_file()
	apply_settings()


func load_file() -> void:
	var config := ConfigFile.new()
	var error := config.load(PATH)
	if error != OK and error != ERR_FILE_NOT_FOUND:
		YotesLog.warn("Couldn't read %s (%s); using defaults" % [PATH, error_string(error)], "Save")

	music_volume = config.get_value("settings", "music_volume", music_volume)
	sfx_volume = config.get_value("settings", "sfx_volume", sfx_volume)
	is_screen_shake_on = config.get_value("settings", "screen_shake", is_screen_shake_on)
	is_fullscreen = config.get_value("settings", "fullscreen", is_fullscreen)

	high_score_names = config.get_value("scores", "names", PackedStringArray(DEFAULT_NAMES))
	high_scores = config.get_value("scores", "scores", PackedInt32Array(DEFAULT_SCORES))
	if high_scores.size() != HIGH_SCORE_COUNT or high_score_names.size() != HIGH_SCORE_COUNT:
		high_score_names = PackedStringArray(DEFAULT_NAMES)
		high_scores = PackedInt32Array(DEFAULT_SCORES)


func save_file() -> void:
	var config := ConfigFile.new()
	config.set_value("settings", "music_volume", music_volume)
	config.set_value("settings", "sfx_volume", sfx_volume)
	config.set_value("settings", "screen_shake", is_screen_shake_on)
	config.set_value("settings", "fullscreen", is_fullscreen)
	config.set_value("scores", "names", high_score_names)
	config.set_value("scores", "scores", high_scores)
	var error := config.save(PATH)
	if error != OK:
		YotesLog.error("Couldn't save %s (%s)" % [PATH, error_string(error)], "Save")


## Applies volumes and window mode, saves, and tells listeners.
func apply_settings() -> void:
	AudioServer.set_bus_volume_db(AudioServer.get_bus_index(&"Music"), linear_to_db(music_volume))
	AudioServer.set_bus_volume_db(AudioServer.get_bus_index(&"SFX"), linear_to_db(sfx_volume))
	if not DisplayServer.get_name() == "headless":
		var mode := DisplayServer.WINDOW_MODE_FULLSCREEN if is_fullscreen else DisplayServer.WINDOW_MODE_WINDOWED
		if DisplayServer.window_get_mode() != mode:
			DisplayServer.window_set_mode(mode)
	settings_changed.emit()


## Where [param score] would place in the table (0 = best), or -1 if it doesn't make it.
func high_score_rank(score: int) -> int:
	for i in high_scores.size():
		if score > high_scores[i]:
			return i
	return -1


func add_high_score(player_name: String, score: int) -> int:
	var rank := high_score_rank(score)
	if rank < 0:
		return rank
	high_scores.insert(rank, score)
	high_score_names.insert(rank, player_name)
	high_scores.resize(HIGH_SCORE_COUNT)
	high_score_names.resize(HIGH_SCORE_COUNT)
	save_file()
	return rank
