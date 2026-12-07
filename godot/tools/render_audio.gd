extends SceneTree
## Renders every song and sound effect to WAV files in res://audio/music and res://audio/sfx.
## Run headless through launch.gd:
##   godot_console --headless --path godot -s res://tools/launch.gd -- res://tools/render_audio.gd [name]
## [name] renders only the song or sound effect with that name; "music" or "sfx" renders one group.

const SONG_FOLDER := "res://audio/songs/"
const MUSIC_FOLDER := "res://audio/music/"
const SFX_FOLDER := "res://audio/sfx/"
const SFX_BANK := "res://audio/synth/sfx_bank.gd"


func _initialize() -> void:
	var args := OS.get_cmdline_user_args().slice(1)
	var only := args[0] if not args.is_empty() else ""
	var failures := 0

	for file in DirAccess.get_files_at(SONG_FOLDER):
		if not file.ends_with(".gd"):
			continue
		var name := file.get_basename()
		if not only.is_empty() and only != name and only != "music":
			continue
		failures += _render_song(SONG_FOLDER + file, name)

	if ResourceLoader.exists(SFX_BANK):
		var bank: GDScript = load(SFX_BANK)
		var names: PackedStringArray = bank.call(&"names")
		for name in names:
			if not only.is_empty() and only != name and only != "sfx":
				continue
			var samples: PackedFloat32Array = bank.call(&"render", name)
			var path := SFX_FOLDER + name + ".wav"
			if Synth.save_mono(samples, ProjectSettings.globalize_path(path)) != OK:
				YotesLog.error("Couldn't save %s" % path, "Audio")
				failures += 1
				continue
			YotesLog.info("%s: %.2f s" % [path, samples.size() / float(Synth.MIX_RATE)], "Audio")

	quit(1 if failures > 0 else 0)


func _render_song(script_path: String, name: String) -> int:
	var script: GDScript = load(script_path)
	if script == null or not script.can_instantiate():
		YotesLog.error("Song script doesn't compile: %s" % script_path, "Audio")
		return 1

	var started := Time.get_ticks_msec()
	var song: SongData = script.call(&"build")
	var steps := song.channels[0].notes.size()
	for channel in song.channels:
		if channel.notes.size() != steps:
			YotesLog.warn("%s: channels differ in length (%d vs %d steps)" % [
				name, channel.notes.size(), steps,
			], "Audio")
	var frames := Synth.render(song)
	var path := MUSIC_FOLDER + name + ".wav"
	if Synth.save_stereo(frames, ProjectSettings.globalize_path(path), song.is_loop) != OK:
		YotesLog.error("Couldn't save %s" % path, "Audio")
		return 1

	YotesLog.info("%s: %.1f s, rendered in %.1f s" % [
		path, frames.size() / float(Synth.MIX_RATE), (Time.get_ticks_msec() - started) / 1000.0,
	], "Audio")
	return 0
