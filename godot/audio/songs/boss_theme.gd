extends RefCounted
## Boss theme: aggressive E Phrygian riffing, 176 bpm. Loops.

const BPM := 176.0
const PROGRESSION := "Em F Em F Em F G F Am G F E Am G F E"
const LEAD := (
		"E5:2 E5:1 E5:1 G5:2 F5:2 E5:2 B4:2 E5:4 | F5:2 F5:1 F5:1 A5:2 G5:2 F5:2 C5:2 F5:4 | "
		+ "E5:2 G5:2 B5:4 A5:2 G5:2 F5:2 E5:2 | F5:6 E5:2 F5:4 A5:4 | "
		+ "B5:2 B5:1 B5:1 C6:2 B5:2 G5:2 E5:2 B5:4 | C6:2 C6:1 C6:1 D6:2 C6:2 A5:2 F5:2 C6:4 | "
		+ "D6:4 B5:2 G5:2 D6:4 F6:4 | E6:8 F6:4 E6:4 | "
		+ "A5:4 C6:4 E6:4 C6:4 | B5:4 D6:4 G6:4 D6:4 | "
		+ "A5:2 C6:2 F6:4 E6:2 C6:2 A5:4 | G#5:4 B5:4 E6:4 G#6:4 | "
		+ "E6:2 C6:2 A5:2 C6:2 E6:2 A6:2 G6:2 E6:2 | D6:2 B5:2 G5:2 B5:2 D6:2 G6:2 F6:2 D6:2 | "
		+ "C6:4 A5:2 F5:2 F6:4 E6:2 C6:2 | B5:4 G#5:2 E5:2 E6:8"
)
const BEAT := "K.S.K.S.K.S.KKS."


static func build() -> SongData:
	var song := SongData.new()
	song.bpm = BPM
	var lead_notes := Synth.melody(LEAD)
	var lead := Instruments.lead(lead_notes)
	lead.wave = Enums.Wave.SAW
	lead.detune_cents = 14.0
	lead.cutoff = 3200.0
	lead.volume = 0.32
	lead.echo_mix = 0.2
	song.channels.append(lead)

	var body := Instruments.body(Synth.transpose(lead_notes, -12))
	body.wave = Enums.Wave.PULSE
	body.duty = 0.5
	body.volume = 0.12
	song.channels.append(body)

	var bass := Instruments.bass(Synth.chords(PROGRESSION, "000.000.000.0.0.", 2))
	bass.wave = Enums.Wave.PULSE
	bass.duty = 0.3
	bass.cutoff = 700.0
	bass.volume = 0.4
	song.channels.append(bass)

	var stabs := Instruments.arp(Synth.chords(PROGRESSION, "..2...2...2...2.", 4))
	stabs.duty = 0.5
	stabs.volume = 0.12
	stabs.pan = 0.3
	song.channels.append(stabs)

	song.channels.append(Instruments.drums(Synth.drums(
			("C" + BEAT.substr(1)) + BEAT.repeat(6) + "KKS.KKS.SSSSTTtt"
			+ ("C" + BEAT.substr(1)) + BEAT.repeat(6) + "K.S.K.S.SSSSSSSS"
	), 0.52))
	song.channels.append(Instruments.drums(Synth.drums("HHHHHHHHHHHHHHHH".repeat(16)), 0.2, 0.25))
	return song
