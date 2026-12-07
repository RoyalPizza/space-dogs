extends RefCounted
## Stage theme B (stages 3 and 4): moody D minor synthwave, 140 bpm. Loops.

const BPM := 140.0
const PROGRESSION := "Dm Bb C Am Dm Bb C A Gm Dm Bb C Gm Dm A A"
const LEAD := (
		"D5:6 F5:2 A5:4 G5:2 F5:2 | F5:6 D5:2 Bb4:4 C5:2 D5:2 | "
		+ "E5:6 C5:2 G5:4 F5:2 E5:2 | E5:8 C5:4 A4:4 | "
		+ "D5:6 F5:2 A5:4 D6:4 | C6:4 Bb5:2 A5:2 F5:4 D5:4 | "
		+ "E5:4 G5:2 C6:2 Bb5:4 G5:4 | A5:8 C#6:4 E6:4 | "
		+ "D6:4 Bb5:4 G5:4 Bb5:4 | A5:4 F5:4 D5:4 F5:4 | "
		+ "F5:2 G5:2 A5:2 Bb5:2 D6:4 C6:2 Bb5:2 | C6:8 G5:4 E5:4 | "
		+ "G5:2 Bb5:2 D6:4 C6:2 Bb5:2 G5:4 | F5:2 A5:2 D6:4 E6:2 F6:2 D6:4 | "
		+ "E6:4 C#6:4 A5:4 G5:4 | A5:12 r:4"
)
const BEAT := "K.......S...K..."


static func build() -> SongData:
	var song := SongData.new()
	song.bpm = BPM
	var lead_notes := Synth.melody(LEAD)
	var lead := Instruments.lead(lead_notes)
	lead.wave = Enums.Wave.SAW
	lead.cutoff = 2600.0
	lead.volume = 0.32
	lead.echo_mix = 0.4
	lead.echo_feedback = 0.45
	lead.attack = 0.02
	song.channels.append(lead)

	var pad := Instruments.body(Synth.chords(PROGRESSION, "1---------------", 4))
	pad.volume = 0.16
	pad.attack = 0.3
	pad.release = 0.4
	song.channels.append(pad)

	var bass := Instruments.bass(Synth.chords(PROGRESSION, "0.3.0.3.0.3.0.3.", 2))
	bass.cutoff = 700.0
	song.channels.append(bass)

	var arp := Instruments.arp(Synth.chords(PROGRESSION, "0242", 5))
	arp.duty = 0.25
	arp.volume = 0.09
	arp.echo_mix = 0.45
	song.channels.append(arp)

	song.channels.append(Instruments.drums(Synth.drums(
			("C" + BEAT.substr(1)) + BEAT.repeat(6) + "K.......S...S.SS"
			+ ("C" + BEAT.substr(1)) + BEAT.repeat(6) + "K.......S.SSTTtt"
	), 0.5))
	song.channels.append(Instruments.drums(Synth.drums("H.H.H.H.H.H.H.O.".repeat(16)), 0.25, 0.25))
	return song
