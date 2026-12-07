extends RefCounted
## Final stage theme: urgent C minor charge through the Mothership, 168 bpm. Loops.

const BPM := 168.0
const PROGRESSION := "Cm Ab Bb Cm Cm Ab Bb G Fm Cm Ab Bb Fm Cm G G"
const LEAD := (
		"C5:2 Eb5:2 G5:2 C6:4 Bb5:2 G5:2 Eb5:2 | Ab5:4 G5:2 Eb5:2 C5:4 Eb5:4 | "
		+ "D5:2 F5:2 Bb5:4 Ab5:2 G5:2 F5:4 | G5:8 r:2 G5:2 Bb5:2 C6:2 | "
		+ "Eb6:4 D6:2 C6:2 G5:4 C6:4 | Eb6:4 C6:2 Ab5:2 Eb5:4 Ab5:4 | "
		+ "F6:4 D6:2 Bb5:2 F5:4 D6:4 | D6:8 B5:4 G5:4 | "
		+ "F5:2 Ab5:2 C6:4 Ab5:2 F5:2 C5:4 | Eb5:2 G5:2 C6:4 G5:2 Eb5:2 C5:4 | "
		+ "Ab5:2 C6:2 Eb6:4 D6:2 C6:2 Ab5:4 | Bb5:4 D6:4 F6:4 D6:4 | "
		+ "C6:3 Ab5:1 F5:4 C6:3 Ab5:1 F6:4 | Eb6:3 C6:1 G5:4 Eb6:3 C6:1 G6:4 | "
		+ "F6:4 D6:4 B5:4 G5:4 | B5:4 D6:4 F6:4 G6:4"
)
const BEAT := "K.K.S..KK.K.S..K"


static func build() -> SongData:
	var song := SongData.new()
	song.bpm = BPM
	var lead_notes := Synth.melody(LEAD)
	var lead := Instruments.lead(lead_notes)
	lead.detune_cents = 12.0
	lead.volume = 0.32
	song.channels.append(lead)
	song.channels.append(Instruments.body(Synth.transpose(lead_notes, -12)))

	var bass := Instruments.bass(Synth.chords(PROGRESSION, "0.03.0.30.03.0.3", 2))
	bass.volume = 0.38
	song.channels.append(bass)
	song.channels.append(Instruments.arp(Synth.chords(PROGRESSION, "0123", 4)))
	song.channels.append(Instruments.drums(Synth.drums(
			("C" + BEAT.substr(1)) + BEAT.repeat(6) + "K.K.S.S.SSSSTTtt"
			+ ("C" + BEAT.substr(1)) + BEAT.repeat(6) + "KKS.KKS.SSSSSSSS"
	), 0.52))
	song.channels.append(Instruments.drums(Synth.drums("HHHHHHHHHHHHHHHO".repeat(16)), 0.22, 0.25))
	return song
