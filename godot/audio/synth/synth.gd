class_name Synth
## A small chiptune synthesizer. Turns [SongData] into stereo samples and writes WAV files.
## Also holds the helpers songs use to write notes as text.
##
## Note text: "E5:4 B4:2 r:2" = E5 for 4 steps, B4 for 2, rest for 2. "|" is ignored (bar marks).
## Chord patterns, one char per step: 0 root, 1 third, 2 fifth, 3 octave, 4 high third,
## 5 high fifth, L low root, - hold, . rest.
## Drum patterns, one char per step: K kick, S snare, H hat, O open hat, C crash, P clap,
## T low tom, t high tom, . rest.

const MIX_RATE := 44100
const NOISE_SEED := 1234
## Peak level after normalizing (about -1 dBFS).
const PEAK := 0.89
const DRIVE := 1.15
## Target RMS level for sound effects.
const SFX_LOUDNESS := 0.2

enum Drum {
	KICK,
	SNARE,
	HAT,
	OPEN_HAT,
	CRASH,
	CLAP,
	LOW_TOM,
	HIGH_TOM,
}

const DRUM_CHARS: Dictionary[String, Drum] = {
	"K": Drum.KICK,
	"S": Drum.SNARE,
	"H": Drum.HAT,
	"O": Drum.OPEN_HAT,
	"C": Drum.CRASH,
	"P": Drum.CLAP,
	"T": Drum.LOW_TOM,
	"t": Drum.HIGH_TOM,
}

const NOTE_OFFSETS: Dictionary[String, int] = {
	"C": 0, "D": 2, "E": 4, "F": 5, "G": 7, "A": 9, "B": 11,
}


# -- Writing notes ------------------------------------------------------------------------------


## MIDI number for a note name like "C#5" or "Bb3". C4 = 60.
static func note(name: String) -> int:
	var letter := name.substr(0, 1).to_upper()
	assert(NOTE_OFFSETS.has(letter), "Bad note name: %s" % name)
	var semitone: int = NOTE_OFFSETS[letter]
	var index := 1
	while index < name.length() and (name[index] == "#" or name[index] == "b"):
		semitone += 1 if name[index] == "#" else -1
		index += 1
	var octave := name.substr(index).to_int()
	return (octave + 1) * 12 + semitone


## Notes from text: "E5:4 B4:2 r:2".
static func melody(text: String) -> PackedInt32Array:
	var steps := PackedInt32Array()
	for token in text.split(" ", false):
		if token == "|":
			continue
		var parts := token.split(":")
		var length := 1 if parts.size() < 2 else parts[1].to_int()
		if parts[0] == "r":
			for i in length:
				steps.append(ChannelData.REST)
			continue
		steps.append(note(parts[0]))
		for i in length - 1:
			steps.append(ChannelData.HOLD)
	return steps


## Notes from chords: "Em C D B" (one bar each) or "Em:8 C:8". [param pattern] repeats over
## each chord. [param octave] is the root's octave.
static func chords(
		progression: String,
		pattern: String,
		octave: int,
		steps_per_bar: int = 16,
) -> PackedInt32Array:
	var steps := PackedInt32Array()
	for token in progression.split(" ", false):
		if token == "|":
			continue
		var parts := token.split(":")
		var length := steps_per_bar if parts.size() < 2 else parts[1].to_int()
		var tones := chord_tones(parts[0], octave)
		for i in length:
			var char := pattern[i % pattern.length()]
			match char:
				".":
					steps.append(ChannelData.REST)
				"-":
					steps.append(ChannelData.HOLD)
				"L":
					steps.append(tones[0] - 12)
				_:
					steps.append(tones[char.to_int()])
	return steps


## Root, third, fifth, octave, high third, high fifth for a chord name: "Em", "C", "D7",
## "Am7", "Bsus4", "E5" (power chord), "Bdim".
static func chord_tones(name: String, octave: int) -> PackedInt32Array:
	var root_length := 2 if name.length() > 1 and (name[1] == "#" or name[1] == "b") else 1
	var root := note(name.substr(0, root_length) + str(octave))
	var quality := name.substr(root_length)
	var third := 4
	var fifth := 7
	match quality:
		"m", "m7":
			third = 3
		"sus4":
			third = 5
		"5":
			third = 7
		"dim":
			third = 3
			fifth = 6
	var seventh := 12
	match quality:
		"7", "m7":
			seventh = 10
	return PackedInt32Array([
		root,
		root + third,
		root + fifth,
		root + seventh,
		root + 12 + third,
		root + 12 + fifth,
	])


## Drum hits from a pattern: "K...S...K.K.S...".
static func drums(pattern: String) -> PackedInt32Array:
	var steps := PackedInt32Array()
	for char in pattern:
		if char == " " or char == "|":
			continue
		steps.append(DRUM_CHARS[char] if DRUM_CHARS.has(char) else ChannelData.REST)
	return steps


static func repeat(steps: PackedInt32Array, times: int) -> PackedInt32Array:
	var repeated := PackedInt32Array()
	for i in times:
		repeated.append_array(steps)
	return repeated


static func join(parts: Array[PackedInt32Array]) -> PackedInt32Array:
	var joined := PackedInt32Array()
	for part in parts:
		joined.append_array(part)
	return joined


static func transpose(steps: PackedInt32Array, semitones: int) -> PackedInt32Array:
	var moved := PackedInt32Array()
	for value in steps:
		moved.append(value + semitones if value >= 0 else value)
	return moved


static func rests(count: int) -> PackedInt32Array:
	var steps := PackedInt32Array()
	for i in count:
		steps.append(ChannelData.REST)
	return steps


# -- Rendering ----------------------------------------------------------------------------------


## Renders [param song] to stereo frames.
static func render(song: SongData) -> PackedVector2Array:
	var step_seconds := 60.0 / song.bpm / song.steps_per_beat
	var steps := 0
	for channel in song.channels:
		steps = maxi(steps, channel.notes.size())

	var song_seconds := steps * step_seconds
	# A loop is rendered twice and the second pass kept, so tails from the end flow into the start.
	var passes := 2 if song.is_loop else 1
	var total_seconds := song_seconds * passes + (0.0 if song.is_loop else song.tail_seconds)
	var total_frames := int(total_seconds * MIX_RATE)

	var mix := PackedVector2Array()
	mix.resize(total_frames)
	var noise := RandomNumberGenerator.new()
	noise.seed = NOISE_SEED

	for channel in song.channels:
		var buffer := PackedFloat32Array()
		buffer.resize(total_frames)
		for pass_index in passes:
			var offset := pass_index * song_seconds
			_render_channel(channel, buffer, step_seconds, offset, noise)
		if channel.cutoff > 0.0:
			_low_pass(buffer, channel.cutoff)
		if channel.echo_mix > 0.0:
			_echo(buffer, step_seconds * 3.0, channel.echo_mix, channel.echo_feedback)
		_pan_into(mix, buffer, channel.volume, channel.pan)

	if song.is_loop:
		mix = mix.slice(int(song_seconds * MIX_RATE), int(song_seconds * 2.0 * MIX_RATE))
	_master(mix)
	return mix


## Renders mono samples (a sound effect) to a WAV file at [param path].
static func save_mono(samples: PackedFloat32Array, path: String) -> Error:
	# Match loudness (RMS) across effects, without letting any peak clip.
	var peak := 0.0
	var power := 0.0
	for sample in samples:
		peak = maxf(peak, absf(sample))
		power += sample * sample
	if peak <= 0.0:
		return ERR_INVALID_DATA
	var rms := sqrt(power / samples.size())
	var gain := minf(PEAK / peak, SFX_LOUDNESS / rms)

	var data := PackedByteArray()
	data.resize(samples.size() * 2)
	for i in samples.size():
		data.encode_s16(i * 2, int(clampf(samples[i] * gain, -1.0, 1.0) * 32767.0))
	return _save(data, false, path, false)


## Writes stereo frames to a WAV file at [param path].
static func save_stereo(frames: PackedVector2Array, path: String, is_loop: bool) -> Error:
	var data := PackedByteArray()
	data.resize(frames.size() * 4)
	for i in frames.size():
		data.encode_s16(i * 4, int(clampf(frames[i].x, -1.0, 1.0) * 32767.0))
		data.encode_s16(i * 4 + 2, int(clampf(frames[i].y, -1.0, 1.0) * 32767.0))
	return _save(data, true, path, is_loop)


static func _save(data: PackedByteArray, is_stereo: bool, path: String, is_loop: bool) -> Error:
	var stream := AudioStreamWAV.new()
	stream.format = AudioStreamWAV.FORMAT_16_BITS
	stream.mix_rate = MIX_RATE
	stream.stereo = is_stereo
	stream.data = data
	if is_loop:
		stream.loop_mode = AudioStreamWAV.LOOP_FORWARD
		stream.loop_begin = 0
		stream.loop_end = data.size() / (4 if is_stereo else 2)
	return stream.save_to_wav(path)


static func _render_channel(
		channel: ChannelData,
		buffer: PackedFloat32Array,
		step_seconds: float,
		offset_seconds: float,
		noise: RandomNumberGenerator,
) -> void:
	var notes := channel.notes
	for i in notes.size():
		var value := notes[i]
		if value < 0:
			continue
		var length := 1
		while i + length < notes.size() and notes[i + length] == ChannelData.HOLD:
			length += 1
		var start := offset_seconds + i * step_seconds
		if channel.wave == Enums.Wave.DRUMS:
			_drum(buffer, value, start, noise)
		else:
			_voice(buffer, channel, value, start, length * step_seconds)


static func _voice(
		buffer: PackedFloat32Array,
		channel: ChannelData,
		midi: int,
		start: float,
		gate: float,
) -> void:
	var base_frequency := 440.0 * pow(2.0, (midi - 69) / 12.0)
	var first := int(start * MIX_RATE)
	var count := int((gate + channel.release) * MIX_RATE)
	var detune := pow(2.0, channel.detune_cents / 1200.0)
	var phase_a := 0.0
	var phase_b := 0.37
	var release_level := 1.0
	var gate_frames := int(gate * MIX_RATE)

	for n in count:
		var frame := first + n
		if frame >= buffer.size():
			break
		var t := float(n) / MIX_RATE

		var frequency := base_frequency
		if channel.slide_semitones > 0.0 and t < channel.slide_seconds:
			frequency *= pow(2.0, -channel.slide_semitones * (1.0 - t / channel.slide_seconds) / 12.0)
		if channel.vibrato_depth > 0.0 and t > channel.vibrato_delay:
			var depth := channel.vibrato_depth * minf((t - channel.vibrato_delay) * 4.0, 1.0)
			frequency *= pow(2.0, depth * sin(TAU * channel.vibrato_rate * t) / 12.0)

		var step := frequency / MIX_RATE
		var sample := oscillator(channel.wave, phase_a, step, channel.duty)
		phase_a = fmod(phase_a + step, 1.0)
		if channel.detune_cents != 0.0:
			sample = (sample + oscillator(channel.wave, phase_b, step * detune, channel.duty)) * 0.6
			phase_b = fmod(phase_b + step * detune, 1.0)

		var level := 0.0
		if n < gate_frames:
			if t < channel.attack:
				level = t / channel.attack
			elif t < channel.attack + channel.decay:
				level = 1.0 - (1.0 - channel.sustain) * (t - channel.attack) / channel.decay
			else:
				level = channel.sustain
			release_level = level
		else:
			var into_release := float(n - gate_frames) / MIX_RATE
			level = release_level * maxf(1.0 - into_release / maxf(channel.release, 0.001), 0.0)

		buffer[frame] += sample * level


static func oscillator(wave: Enums.Wave, phase: float, step: float, duty: float) -> float:
	match wave:
		Enums.Wave.PULSE:
			var value := 1.0 if phase < duty else -1.0
			value += _poly_blep(phase, step)
			value -= _poly_blep(fmod(phase + 1.0 - duty, 1.0), step)
			return value * 0.8
		Enums.Wave.SAW:
			return (2.0 * phase - 1.0 - _poly_blep(phase, step)) * 0.8
		Enums.Wave.TRIANGLE:
			return 4.0 * absf(phase - 0.5) - 1.0
		Enums.Wave.SINE:
			return sin(TAU * phase)
	return 0.0


## Smooths the jump in a square or saw wave so high notes don't alias as badly.
static func _poly_blep(phase: float, step: float) -> float:
	if phase < step:
		var t := phase / step
		return t + t - t * t - 1.0
	if phase > 1.0 - step:
		var t := (phase - 1.0) / step
		return t * t + t + t + 1.0
	return 0.0


static func _drum(buffer: PackedFloat32Array, drum: int, start: float, noise: RandomNumberGenerator) -> void:
	var length := 0.3
	match drum:
		Drum.CRASH:
			length = 1.6
		Drum.OPEN_HAT:
			length = 0.35
		Drum.HAT:
			length = 0.06
		Drum.SNARE, Drum.CLAP:
			length = 0.25
		Drum.LOW_TOM, Drum.HIGH_TOM:
			length = 0.35

	var first := int(start * MIX_RATE)
	var count := int(length * MIX_RATE)
	var phase := 0.0
	var high_pass := 0.0
	var last_noise := 0.0
	for n in count:
		var frame := first + n
		if frame >= buffer.size():
			break
		var t := float(n) / MIX_RATE
		var white := noise.randf_range(-1.0, 1.0)
		# One-pole high-pass for the cymbals.
		high_pass = 0.6 * (high_pass + white - last_noise)
		last_noise = white
		var sample := 0.0
		match drum:
			Drum.KICK:
				var frequency := 46.0 + 120.0 * exp(-t * 28.0)
				phase += frequency / MIX_RATE
				sample = sin(TAU * phase) * exp(-t * 9.0) * 1.4
				sample += white * exp(-t * 200.0) * 0.3
			Drum.SNARE:
				phase += 185.0 / MIX_RATE
				sample = sin(TAU * phase) * exp(-t * 30.0) * 0.6
				sample += white * exp(-t * 16.0) * 0.7
			Drum.CLAP:
				var bursts := exp(-fmod(t, 0.011) * 300.0) if t < 0.033 else 0.0
				sample = white * (bursts * 0.8 + exp(-t * 14.0) * 0.6)
			Drum.HAT:
				sample = high_pass * exp(-t * 70.0) * 0.5
			Drum.OPEN_HAT:
				sample = high_pass * exp(-t * 9.0) * 0.4
			Drum.CRASH:
				sample = (high_pass * 0.7 + white * 0.3) * exp(-t * 2.4) * 0.5
			Drum.LOW_TOM, Drum.HIGH_TOM:
				var base := 90.0 if drum == Drum.LOW_TOM else 150.0
				phase += (base + base * exp(-t * 20.0)) / MIX_RATE
				sample = sin(TAU * phase) * exp(-t * 8.0)
		buffer[frame] += sample


static func _low_pass(buffer: PackedFloat32Array, cutoff: float) -> void:
	var amount := 1.0 - exp(-TAU * cutoff / MIX_RATE)
	var value := 0.0
	for i in buffer.size():
		value += amount * (buffer[i] - value)
		buffer[i] = value


static func _echo(buffer: PackedFloat32Array, delay_seconds: float, mix: float, feedback: float) -> void:
	var delay := int(delay_seconds * MIX_RATE)
	var wet := PackedFloat32Array()
	wet.resize(buffer.size())
	for i in range(delay, buffer.size()):
		wet[i] = (buffer[i - delay] + wet[i - delay] * feedback) * 0.8
	for i in buffer.size():
		buffer[i] += wet[i] * mix


static func _pan_into(mix: PackedVector2Array, buffer: PackedFloat32Array, volume: float, pan: float) -> void:
	var angle := (pan + 1.0) * PI * 0.25
	var left := cos(angle) * volume * sqrt(2.0)
	var right := sin(angle) * volume * sqrt(2.0)
	for i in buffer.size():
		mix[i] += Vector2(buffer[i] * left, buffer[i] * right)


static func _master(mix: PackedVector2Array) -> void:
	var peak := 0.0
	for i in mix.size():
		var frame := Vector2(tanh(mix[i].x * DRIVE), tanh(mix[i].y * DRIVE))
		mix[i] = frame
		peak = maxf(peak, maxf(absf(frame.x), absf(frame.y)))
	if peak <= 0.0:
		return
	var gain := PEAK / peak
	for i in mix.size():
		mix[i] *= gain
