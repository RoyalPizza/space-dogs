class_name Instruments
## Instrument presets for the songs. A song takes a preset and tweaks what it needs.


## Bright detuned pulse lead with vibrato, a little slide and echo.
static func lead(notes: PackedInt32Array) -> ChannelData:
	var channel := ChannelData.new()
	channel.wave = Enums.Wave.PULSE
	channel.duty = 0.25
	channel.notes = notes
	channel.volume = 0.34
	channel.pan = 0.08
	channel.detune_cents = 7.0
	channel.vibrato_depth = 0.18
	channel.sustain = 0.75
	channel.release = 0.1
	channel.echo_mix = 0.28
	channel.slide_semitones = 0.6
	return channel


## Soft triangle that doubles a line an octave down, for body.
static func body(notes: PackedInt32Array) -> ChannelData:
	var channel := ChannelData.new()
	channel.wave = Enums.Wave.TRIANGLE
	channel.notes = notes
	channel.volume = 0.22
	channel.pan = -0.05
	channel.sustain = 0.8
	return channel


## Punchy filtered saw bass.
static func bass(notes: PackedInt32Array) -> ChannelData:
	var channel := ChannelData.new()
	channel.wave = Enums.Wave.SAW
	channel.notes = notes
	channel.volume = 0.36
	channel.cutoff = 900.0
	channel.decay = 0.08
	channel.sustain = 0.5
	channel.release = 0.04
	return channel


## Thin plucky pulse for fast arpeggios.
static func arp(notes: PackedInt32Array) -> ChannelData:
	var channel := ChannelData.new()
	channel.wave = Enums.Wave.PULSE
	channel.duty = 0.125
	channel.notes = notes
	channel.volume = 0.11
	channel.pan = -0.35
	channel.decay = 0.06
	channel.sustain = 0.3
	channel.release = 0.03
	channel.echo_mix = 0.3
	return channel


static func drums(notes: PackedInt32Array, volume: float, pan: float = 0.0) -> ChannelData:
	var channel := ChannelData.new()
	channel.wave = Enums.Wave.DRUMS
	channel.notes = notes
	channel.volume = volume
	channel.pan = pan
	return channel
