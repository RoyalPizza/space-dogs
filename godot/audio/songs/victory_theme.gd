extends RefCounted
## Victory theme: the title melody reborn in D major, 140 bpm. Plays under the credits. Loops.

const BPM := 140.0
const PROGRESSION := "D A Bm G D A G A G A F#m Bm G A D D"
const LEAD := (
		"D5:4 A4:2 D5:2 F#5:4 E5:2 D5:2 | E5:6 C#5:2 A4:4 C#5:4 | "
		+ "D5:4 B4:2 D5:2 F#5:4 E5:2 D5:2 | B4:8 D5:4 G5:4 | "
		+ "A5:4 F#5:2 A5:2 D6:4 C#6:2 A5:2 | C#6:6 B5:2 A5:4 E5:4 | "
		+ "B5:4 G5:2 B5:2 D6:4 E6:2 D6:2 | C#6:8 A5:4 E5:4 | "
		+ "B5:2 D6:2 G6:4 F#6:2 D6:2 B5:4 | C#6:2 E6:2 A6:4 G6:2 E6:2 C#6:4 | "
		+ "A5:2 C#6:2 F#6:6 E6:2 C#6:4 | D6:4 C#6:2 B5:2 F#5:4 B5:4 | "
		+ "G5:2 B5:2 D6:4 E6:2 F#6:2 G6:4 | A6:4 G6:2 F#6:2 E6:4 C#6:4 | "
		+ "D6:12 A5:2 F#5:2 | D6:8 r:4 A5:2 C#6:2"
)
const BEAT := "K...S...K.K.S..."


static func build() -> SongData:
	var song := SongData.new()
	song.bpm = BPM
	var lead_notes := Synth.melody(LEAD)
	song.channels.append(Instruments.lead(lead_notes))
	song.channels.append(Instruments.body(Synth.transpose(lead_notes, -12)))
	song.channels.append(Instruments.bass(Synth.chords(PROGRESSION, "0.3.0.3.0.3.0.3.", 2)))
	song.channels.append(Instruments.arp(Synth.chords(PROGRESSION, "0123432101234321", 4)))
	song.channels.append(Instruments.drums(Synth.drums(
			("C" + BEAT.substr(1)) + BEAT.repeat(6) + "K...S...K.S.SSSS"
			+ ("C" + BEAT.substr(1)) + BEAT.repeat(6) + "K.S.S.SSTTTTtttt"
	), 0.48))
	song.channels.append(Instruments.drums(Synth.drums("..H...H...H...HO".repeat(16)), 0.28, 0.25))
	return song
