extends RefCounted
## Stage clear fanfare: a bright C major flourish, 160 bpm. Plays once.

const BPM := 160.0


static func build() -> SongData:
	var song := SongData.new()
	song.bpm = BPM
	song.is_loop = false
	song.tail_seconds = 1.5
	song.channels.append(Instruments.lead(Synth.melody(
			"C5:2 E5:2 G5:2 C6:4 G5:2 A5:2 B5:2 | C6:12 r:4"
	)))
	song.channels.append(Instruments.body(Synth.melody(
			"E4:2 G4:2 C5:2 E5:4 E5:2 F5:2 G5:2 | E5:12 r:4"
	)))
	song.channels.append(Instruments.bass(Synth.melody("C3:4 G2:4 F2:4 G2:4 | C3:12 r:4")))
	var arp := Instruments.arp(Synth.join([Synth.rests(16), Synth.chords("C:12", "012345543210", 5), Synth.rests(4)]))
	song.channels.append(arp)
	song.channels.append(Instruments.drums(Synth.drums("K.S.K.S.KKS.SSSS|C..............."), 0.5))
	return song
