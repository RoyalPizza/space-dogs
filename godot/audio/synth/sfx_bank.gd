extends RefCounted
## Every sound effect in the game, made from scratch. [method render] returns mono samples.
## Rendered to res://audio/sfx/<name>.wav by tools/render_audio.gd.

const RATE := Synth.MIX_RATE
const NOISE_SEED := 77


static func names() -> PackedStringArray:
	return PackedStringArray([
		"shoot",
		"hot_dog_launch",
		"mustard_splat",
		"enemy_shoot",
		"hit",
		"explosion_small",
		"explosion_big",
		"pickup",
		"power_up",
		"extra_life",
		"player_hit",
		"low_health_beep",
		"shield_up",
		"shield_break",
		"bomb",
		"boss_warning",
		"laser_charge",
		"laser_fire",
		"voice_ace",
		"voice_cat",
		"menu_move",
		"menu_confirm",
		"score_tick",
	])


static func render(name: String) -> PackedFloat32Array:
	var noise := RandomNumberGenerator.new()
	noise.seed = NOISE_SEED
	match name:
		"shoot":
			return _sweep(0.09, 1500.0, 520.0, Enums.Wave.PULSE, 40.0, 0.25)
		"hot_dog_launch":
			# A cartoon "thwomp": a dropping low thump, a puff of air and a springy boing.
			var thump := _sweep(0.22, 190.0, 55.0, Enums.Wave.SINE, 14.0)
			var puff := _noise(0.12, 2500.0, 300.0, 30.0, noise)
			var boing := _boing(0.3, 330.0)
			return _mix([thump, puff, _delay(boing, 0.03)], [1.0, 0.5, 0.35])
		"mustard_splat":
			var splat := _noise(0.35, 3200.0, 250.0, 9.0, noise)
			var blobs := PackedFloat32Array()
			for i in 4:
				blobs = _mix([blobs, _delay(_sweep(0.05, 600.0 - i * 90.0, 120.0, Enums.Wave.SINE, 50.0), i * 0.045)], [1.0, 1.0])
			return _mix([splat, blobs], [0.8, 0.6])
		"enemy_shoot":
			return _sweep(0.14, 900.0, 260.0, Enums.Wave.PULSE, 22.0, 0.5)
		"hit":
			var crack := _noise(0.06, 6000.0, 1500.0, 60.0, noise)
			var tone := _sweep(0.08, 320.0, 140.0, Enums.Wave.PULSE, 35.0, 0.5)
			return _mix([crack, tone], [0.7, 0.5])
		"explosion_small":
			var blast := _noise(0.5, 2400.0, 160.0, 7.0, noise)
			var thump := _sweep(0.3, 110.0, 38.0, Enums.Wave.SINE, 10.0)
			return _mix([blast, thump], [0.9, 0.8])
		"explosion_big":
			var blast := _noise(1.6, 3000.0, 90.0, 2.6, noise)
			var thump := _sweep(0.8, 90.0, 26.0, Enums.Wave.SINE, 4.0)
			var crackle := _crackle(1.2, noise)
			return _mix([blast, thump, _delay(crackle, 0.08)], [0.9, 1.0, 0.35])
		"pickup":
			return _tones([84, 88, 91, 96], 0.055, Enums.Wave.PULSE, 0.25)
		"power_up":
			var rise := _sweep(0.45, 260.0, 1400.0, Enums.Wave.SAW, 0.5)
			rise = _tremolo(rise, 28.0)
			var ding := _tones([84, 91, 96], 0.07, Enums.Wave.PULSE, 0.5)
			return _concat([rise, ding])
		"extra_life":
			return _tones([72, 76, 79, 84, 79, 84, 88], 0.08, Enums.Wave.PULSE, 0.25)
		"player_hit":
			var crunch := _noise(0.28, 5000.0, 400.0, 10.0, noise)
			var drop := _sweep(0.3, 240.0, 70.0, Enums.Wave.PULSE, 8.0, 0.4)
			return _clip(_mix([crunch, drop], [0.7, 0.8]), 2.5)
		"low_health_beep":
			var beep := _tone(0.09, 880.0, Enums.Wave.PULSE, 0.5)
			return _concat([beep, _silence(0.06), beep])
		"shield_up":
			return _tremolo(_sweep(0.35, 400.0, 1600.0, Enums.Wave.TRIANGLE, 3.0), 18.0)
		"shield_break":
			var shatter := _noise(0.4, 9000.0, 2000.0, 9.0, noise)
			var fall := _sweep(0.35, 1600.0, 300.0, Enums.Wave.TRIANGLE, 6.0)
			return _mix([shatter, fall], [0.7, 0.6])
		"bomb":
			var whoosh := _noise(0.35, 200.0, 4000.0, 1.0, noise)
			var boom := _noise(2.2, 2200.0, 60.0, 1.8, noise)
			var sub := _sweep(1.6, 70.0, 22.0, Enums.Wave.SINE, 1.8)
			return _concat([_fade_in(whoosh), _mix([boom, sub, _crackle(1.6, noise)], [0.9, 1.2, 0.3])])
		"boss_warning":
			var siren := PackedFloat32Array()
			for i in 3:
				siren.append_array(_sweep(0.28, 520.0, 760.0, Enums.Wave.PULSE, 0.0, 0.5))
				siren.append_array(_sweep(0.28, 760.0, 520.0, Enums.Wave.PULSE, 0.0, 0.5))
			return _fade_out(siren, 0.1)
		"laser_charge":
			return _fade_in(_tremolo(_sweep(1.0, 180.0, 1300.0, Enums.Wave.SINE, 0.0), 22.0))
		"laser_fire":
			var buzz := _tone(0.8, 110.0, Enums.Wave.SAW, 0.5)
			var hiss := _noise(0.8, 7000.0, 3000.0, 0.0, noise)
			return _fade_out(_tremolo(_mix([buzz, hiss], [0.8, 0.3]), 40.0), 0.25)
		"voice_ace":
			# Low, gruff talk blip. The game varies the pitch per letter.
			return _fade_out(_low_pass(_tone(0.06, 130.0, Enums.Wave.PULSE, 0.3), 1400.0), 0.02)
		"voice_cat":
			# High, sneering "mew" blip that bends up.
			return _fade_out(_sweep(0.07, 620.0, 820.0, Enums.Wave.TRIANGLE, 6.0), 0.02)
		"menu_move":
			return _tone(0.04, 990.0, Enums.Wave.PULSE, 0.5, 40.0)
		"menu_confirm":
			return _concat([_tone(0.06, 660.0, Enums.Wave.PULSE, 0.5), _tone(0.12, 990.0, Enums.Wave.PULSE, 0.5, 12.0)])
		"score_tick":
			return _tone(0.025, 2100.0, Enums.Wave.SINE, 0.5, 80.0)
	YotesLog.error("No sound effect named %s" % name, "Sfx")
	return PackedFloat32Array()


## A tone sliding from [param from_hz] to [param to_hz] (exponentially), decaying by [param decay]
## per second (0 = no decay).
static func _sweep(
		seconds: float,
		from_hz: float,
		to_hz: float,
		wave: Enums.Wave,
		decay: float,
		duty: float = 0.5,
) -> PackedFloat32Array:
	var samples := PackedFloat32Array()
	samples.resize(int(seconds * RATE))
	var phase := 0.0
	for i in samples.size():
		var t := float(i) / RATE
		var frequency := from_hz * pow(to_hz / from_hz, t / seconds)
		var step := frequency / RATE
		var attack := minf(t / 0.002, 1.0)
		samples[i] = Synth.oscillator(wave, phase, step, duty) * exp(-t * decay) * attack
		phase = fmod(phase + step, 1.0)
	return samples


static func _tone(
		seconds: float,
		hz: float,
		wave: Enums.Wave,
		duty: float = 0.5,
		decay: float = 0.0,
) -> PackedFloat32Array:
	return _fade_out(_sweep(seconds, hz, hz, wave, decay, duty), 0.01)


## A run of short notes (MIDI numbers).
static func _tones(
		midi: Array[int],
		each_seconds: float,
		wave: Enums.Wave,
		duty: float,
) -> PackedFloat32Array:
	var parts: Array[PackedFloat32Array] = []
	for value in midi:
		var hz := 440.0 * pow(2.0, (value - 69) / 12.0)
		parts.append(_tone(each_seconds, hz, wave, duty, 6.0))
	var last := parts[parts.size() - 1]
	parts[parts.size() - 1] = _concat([last, _fade_out(_tone(each_seconds * 3.0, 440.0 * pow(2.0, (midi[midi.size() - 1] - 69) / 12.0), wave, duty, 5.0), each_seconds * 3.0)])
	return _concat(parts)


## White noise through a low-pass that sweeps from [param from_cutoff] to [param to_cutoff].
static func _noise(
		seconds: float,
		from_cutoff: float,
		to_cutoff: float,
		decay: float,
		noise: RandomNumberGenerator,
) -> PackedFloat32Array:
	var samples := PackedFloat32Array()
	samples.resize(int(seconds * RATE))
	var value := 0.0
	for i in samples.size():
		var t := float(i) / RATE
		var cutoff := from_cutoff * pow(to_cutoff / from_cutoff, t / seconds)
		var amount := 1.0 - exp(-TAU * cutoff / RATE)
		value += amount * (noise.randf_range(-1.0, 1.0) - value)
		samples[i] = value * exp(-t * decay) * minf(t / 0.002, 1.0) * 1.6
	return samples


## Random pops, like burning debris.
static func _crackle(seconds: float, noise: RandomNumberGenerator) -> PackedFloat32Array:
	var samples := PackedFloat32Array()
	samples.resize(int(seconds * RATE))
	for i in samples.size():
		var t := float(i) / RATE
		if noise.randf() < 0.0025 * exp(-t * 2.0):
			var length := noise.randi_range(40, 220)
			var level := noise.randf_range(0.3, 1.0)
			for j in length:
				if i + j < samples.size():
					samples[i + j] += noise.randf_range(-level, level) * (1.0 - float(j) / length)
	return samples


## A springy cartoon "boing": a sine with fast, fading vibrato.
static func _boing(seconds: float, hz: float) -> PackedFloat32Array:
	var samples := PackedFloat32Array()
	samples.resize(int(seconds * RATE))
	var phase := 0.0
	for i in samples.size():
		var t := float(i) / RATE
		var frequency := hz * (1.0 + 0.25 * sin(TAU * 18.0 * t) * exp(-t * 6.0)) * (1.0 + t * 0.6)
		phase = fmod(phase + frequency / RATE, 1.0)
		samples[i] = sin(TAU * phase) * exp(-t * 8.0)
	return samples


static func _tremolo(samples: PackedFloat32Array, hz: float) -> PackedFloat32Array:
	var shaped := samples.duplicate()
	for i in shaped.size():
		shaped[i] *= 0.65 + 0.35 * sin(TAU * hz * i / RATE)
	return shaped


static func _low_pass(samples: PackedFloat32Array, cutoff: float) -> PackedFloat32Array:
	var filtered := samples.duplicate()
	var amount := 1.0 - exp(-TAU * cutoff / RATE)
	var value := 0.0
	for i in filtered.size():
		value += amount * (filtered[i] - value)
		filtered[i] = value
	return filtered


static func _clip(samples: PackedFloat32Array, drive: float) -> PackedFloat32Array:
	var clipped := samples.duplicate()
	for i in clipped.size():
		clipped[i] = tanh(clipped[i] * drive)
	return clipped


static func _fade_in(samples: PackedFloat32Array) -> PackedFloat32Array:
	var faded := samples.duplicate()
	for i in faded.size():
		faded[i] *= float(i) / faded.size()
	return faded


static func _fade_out(samples: PackedFloat32Array, seconds: float) -> PackedFloat32Array:
	var faded := samples.duplicate()
	var count := mini(int(seconds * RATE), faded.size())
	for i in count:
		faded[faded.size() - 1 - i] *= float(i) / count
	return faded


static func _silence(seconds: float) -> PackedFloat32Array:
	var samples := PackedFloat32Array()
	samples.resize(int(seconds * RATE))
	return samples


static func _delay(samples: PackedFloat32Array, seconds: float) -> PackedFloat32Array:
	var delayed := _silence(seconds)
	delayed.append_array(samples)
	return delayed


static func _concat(parts: Array[PackedFloat32Array]) -> PackedFloat32Array:
	var joined := PackedFloat32Array()
	for part in parts:
		joined.append_array(part)
	return joined


## Adds the parts together with their gains. The result is as long as the longest part.
static func _mix(parts: Array[PackedFloat32Array], gains: Array[float]) -> PackedFloat32Array:
	var length := 0
	for part in parts:
		length = maxi(length, part.size())
	var mixed := PackedFloat32Array()
	mixed.resize(length)
	for p in parts.size():
		var part := parts[p]
		for i in part.size():
			mixed[i] += part[i] * gains[p]
	return mixed
