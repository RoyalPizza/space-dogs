extends RefCounted
## Title theme: heroic E minor anthem, 150 bpm. A and B sections, 8 bars each. Loops.

const BPM := 150.0
const PROGRESSION := "Em C D Em Em C D B G D Em C G D C B"
const LEAD := (
		"E5:4 B4:2 E5:2 G5:4 F#5:2 E5:2 | G5:6 E5:2 C5:4 E5:4 | "
		+ "F#5:4 D5:2 F#5:2 A5:4 G5:2 F#5:2 | E5:12 r:4 | "
		+ "E5:4 B4:2 E5:2 G5:4 A5:2 B5:2 | C6:6 B5:2 A5:4 G5:4 | "
		+ "A5:4 F#5:2 D5:2 A5:4 B5:2 A5:2 | B5:8 D#5:4 F#5:4 | "
		+ "D5:2 G5:2 B5:4 A5:2 G5:2 D5:4 | F#5:2 A5:2 D6:4 C#6:2 A5:2 F#5:4 | "
		+ "G5:2 B5:2 E6:6 D6:2 B5:4 | C6:4 B5:2 A5:2 G5:4 E5:4 | "
		+ "D5:2 G5:2 B5:4 A5:2 B5:2 D6:4 | D6:4 C6:2 B5:2 A5:4 F#5:4 | "
		+ "E5:2 G5:2 C6:4 B5:2 G5:2 E5:4 | F#5:4 A5:4 B5:4 D#6:4"
)
const BEAT := "K...S...K.K.S..."


static func build() -> SongData:
	var song := SongData.new()
	song.bpm = BPM
	var lead := Synth.melody(LEAD)
	song.channels.append(Instruments.lead(lead))
	song.channels.append(Instruments.body(Synth.transpose(lead, -12)))
	song.channels.append(Instruments.bass(Synth.chords(PROGRESSION, "0.3.0.3.0.3.0.3.", 2)))
	song.channels.append(Instruments.arp(Synth.chords(PROGRESSION, "0123210123432101", 4)))
	song.channels.append(Instruments.drums(Synth.drums(
			"C...S...K.K.S..." + BEAT.repeat(6) + "K...S...K.S.SSSS"
			+ "C...S...K.K.S..." + BEAT.repeat(6) + "K.S.S.SSTTTTtttt"
	), 0.5))
	song.channels.append(Instruments.drums(Synth.drums("..H...H...H...HO".repeat(16)), 0.3, 0.25))
	return song
