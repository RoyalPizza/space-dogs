extends RefCounted
## Game over: a slow, sad A minor fall, 90 bpm. Plays once.

const BPM := 90.0


static func build() -> SongData:
	var song := SongData.new()
	song.bpm = BPM
	song.is_loop = false
	song.tail_seconds = 2.5
	var lead := Instruments.lead(Synth.melody("E5:4 C5:4 A4:4 E4:4 | F4:6 E4:2 D4:4 B3:4 | A3:16"))
	lead.wave = Enums.Wave.TRIANGLE
	lead.detune_cents = 0.0
	lead.volume = 0.4
	lead.vibrato_depth = 0.3
	lead.release = 0.6
	lead.echo_mix = 0.35
	song.channels.append(lead)
	var pad := Instruments.body(Synth.chords("Am:16 Dm:8 E:8 Am:16", "1---------------", 4))
	pad.wave = Enums.Wave.PULSE
	pad.duty = 0.5
	pad.volume = 0.1
	pad.attack = 0.2
	pad.release = 1.0
	song.channels.append(pad)
	var bass := Instruments.bass(Synth.melody("A2:16 | D2:8 E2:8 | A1:16"))
	bass.sustain = 0.8
	bass.release = 1.0
	song.channels.append(bass)
	song.channels.append(Instruments.drums(Synth.drums("C" + ".".repeat(31) + "K" + ".".repeat(15)), 0.4))
	return song
