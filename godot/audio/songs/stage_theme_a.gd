extends RefCounted
## Stage theme A (stages 1 and 2): driving A minor run, 160 bpm. Loops.

const BPM := 160.0
const PROGRESSION := "Am F G Am Am F G E F G Em Am F G E E"
const LEAD := (
		"A4:2 C5:2 E5:2 A5:2 G5:3 E5:1 r:2 D5:2 | C5:2 F5:2 A5:4 G5:2 F5:2 E5:2 C5:2 | "
		+ "D5:2 G5:2 B5:4 A5:2 G5:2 D5:2 B4:2 | A4:8 r:2 E5:2 A5:2 B5:2 | "
		+ "C6:3 B5:1 A5:2 E5:2 A5:2 C6:2 B5:2 A5:2 | A5:4 F5:2 A5:2 C6:4 A5:2 F5:2 | "
		+ "B5:3 A5:1 G5:2 D5:2 G5:2 B5:2 D6:4 | B5:8 G#5:4 E5:4 | "
		+ "A5:2 r:1 A5:1 C6:2 A5:2 F5:4 r:2 F5:2 | G5:2 r:1 G5:1 B5:2 G5:2 D6:6 r:2 | "
		+ "E6:4 D6:2 B5:2 G5:4 B5:2 D6:2 | C6:6 B5:2 A5:8 | "
		+ "A5:2 C6:2 F6:4 E6:2 C6:2 A5:4 | B5:2 D6:2 G6:4 F6:2 D6:2 B5:4 | "
		+ "G#5:4 B5:4 E6:4 D6:2 B5:2 | G#5:8 E5:4 B4:4"
)
const BEAT := "K...S...K.K.S..K"


static func build() -> SongData:
	var song := SongData.new()
	song.bpm = BPM
	var lead_notes := Synth.melody(LEAD)
	var lead := Instruments.lead(lead_notes)
	lead.duty = 0.5
	lead.volume = 0.3
	song.channels.append(lead)
	song.channels.append(Instruments.body(Synth.transpose(lead_notes, -12)))
	song.channels.append(Instruments.bass(Synth.chords(PROGRESSION, "0.0.3.0.0.0.3.0.", 2)))
	song.channels.append(Instruments.arp(Synth.chords(PROGRESSION, "0124212401242124", 4)))
	song.channels.append(Instruments.drums(Synth.drums(
			("C" + BEAT.substr(1)) + BEAT.repeat(6) + "K...S...K.S.S.SS"
			+ ("C" + BEAT.substr(1)) + BEAT.repeat(6) + "K.S.S.S.SSSStttT"
	), 0.5))
	song.channels.append(Instruments.drums(Synth.drums("H.H.H.H.H.H.H.HO".repeat(16)), 0.28, 0.25))
	return song
