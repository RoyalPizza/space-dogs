extends Node
## Music and sound effects. Music crossfades between tracks; sound effects are pooled.

const MUSIC_FOLDER := "res://audio/music/"
const SFX_FOLDER := "res://audio/sfx/"
const MUSIC_BUS := &"Music"
const SFX_BUS := &"SFX"
const SILENT_DB := -60.0
const DUCK_DB := -9.0
const DUCK_RECOVER_SPEED := 12.0
## Voices per sound effect, so rapid repeats overlap instead of cutting off.
const VOICES := 6
## Per-effect level trims in dB, so the mix sits right.
const SFX_TRIM_DB: Dictionary[StringName, float] = {
	&"shoot": -9.0,
	&"enemy_shoot": -11.0,
	&"hit": -6.0,
	&"score_tick": -10.0,
	&"voice_ace": -8.0,
	&"voice_cat": -8.0,
	&"menu_move": -6.0,
	&"low_health_beep": -6.0,
	&"explosion_big": 2.0,
	&"bomb": 3.0,
}

var _music: Dictionary[StringName, AudioStream] = {}
var _sfx: Dictionary[StringName, AudioStreamPlayer] = {}
var _music_players: Array[AudioStreamPlayer] = []
## Each music player's fade level in dB, before ducking.
var _levels: Array[float] = [SILENT_DB, SILENT_DB]
var _current := 0
var _current_track := &""
var _fade_speed := 1.0
var _duck_left := 0.0
var _duck_db := 0.0
## Cosmetic only (pitch wobble), so it doesn't use the game RNG.
var _wobble := RandomNumberGenerator.new()


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	for i in 2:
		var player := AudioStreamPlayer.new()
		player.bus = MUSIC_BUS
		player.volume_db = SILENT_DB
		add_child(player)
		_music_players.append(player)

	for file in ResourceLoader.list_directory(MUSIC_FOLDER):
		if file.ends_with(".wav"):
			_music[StringName(file.get_basename())] = load(MUSIC_FOLDER + file)

	for file in ResourceLoader.list_directory(SFX_FOLDER):
		if not file.ends_with(".wav"):
			continue
		var id := StringName(file.get_basename())
		var player := AudioStreamPlayer.new()
		player.stream = load(SFX_FOLDER + file)
		player.bus = SFX_BUS
		player.max_polyphony = VOICES
		player.volume_db = SFX_TRIM_DB.get(id, 0.0)
		add_child(player)
		_sfx[id] = player


func _process(delta: float) -> void:
	var real_delta := delta / maxf(Engine.time_scale, 0.001)
	_duck_left = maxf(_duck_left - real_delta, 0.0)
	var duck_target := DUCK_DB if _duck_left > 0.0 else 0.0
	_duck_db = move_toward(_duck_db, duck_target, DUCK_RECOVER_SPEED * real_delta * 3.0)

	for i in _music_players.size():
		var player := _music_players[i]
		var target := 0.0 if i == _current and not _current_track.is_empty() else SILENT_DB
		_levels[i] = move_toward(_levels[i], target, -SILENT_DB * _fade_speed * real_delta)
		player.volume_db = _levels[i] + _duck_db
		if player.playing and _levels[i] <= SILENT_DB:
			player.stop()


## Crossfades to [param track] over [param seconds]. Does nothing if it's already playing.
func play_music(track: StringName, seconds: float = 0.8) -> void:
	if track == _current_track:
		return
	if not _music.has(track):
		YotesLog.error("No music track %s" % track, "Audio")
		return
	_current_track = track
	_current = 1 - _current
	_fade_speed = 1.0 / maxf(seconds, 0.01)
	var player := _music_players[_current]
	player.stream = _music[track]
	_levels[_current] = SILENT_DB if seconds > 0.0 else 0.0
	player.play()


func stop_music(seconds: float = 0.8) -> void:
	_current_track = &""
	_fade_speed = 1.0 / maxf(seconds, 0.01)


func current_music() -> StringName:
	return _current_track


## Plays a sound effect. [param pitch_wobble] randomizes the pitch by up to that fraction.
func play_sfx(id: StringName, pitch_wobble: float = 0.0, pitch: float = 1.0) -> void:
	if not _sfx.has(id):
		YotesLog.error("No sound effect %s" % id, "Audio")
		return
	var player := _sfx[id]
	player.pitch_scale = pitch * (1.0 + _wobble.randf_range(-pitch_wobble, pitch_wobble))
	player.play()


## Lowers the music for [param seconds], for big moments.
func duck(seconds: float) -> void:
	_duck_left = maxf(_duck_left, seconds)
