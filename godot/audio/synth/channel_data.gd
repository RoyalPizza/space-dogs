class_name ChannelData
extends Resource
## One instrument line in a song: its notes and how it sounds.

## What each step holds, besides a MIDI note number.
const REST := -1
const HOLD := -2

@export var wave := Enums.Wave.PULSE
## One entry per step: a MIDI note (or drum id), REST, or HOLD (keep the previous note sounding).
@export var notes := PackedInt32Array()
@export_range(0.0, 1.0) var volume := 0.3
## -1 left, 1 right.
@export_range(-1.0, 1.0) var pan := 0.0
## Pulse width, for PULSE.
@export_range(0.05, 0.95) var duty := 0.5
## A second oscillator this many cents sharp, for a fatter sound. 0 = off.
@export var detune_cents := 0.0
@export var attack := 0.005
@export var decay := 0.12
@export_range(0.0, 1.0) var sustain := 0.7
@export var release := 0.08
## Vibrato depth in semitones, and speed in Hz. Starts after [member vibrato_delay] seconds.
@export var vibrato_depth := 0.0
@export var vibrato_rate := 5.5
@export var vibrato_delay := 0.15
## One-pole low-pass cutoff in Hz. 0 = off.
@export var cutoff := 0.0
## Echo mix (0 = dry) and feedback. The echo time is a dotted eighth note.
@export_range(0.0, 1.0) var echo_mix := 0.0
@export_range(0.0, 0.9) var echo_feedback := 0.35
## Slide into each note from this many semitones below. 0 = off.
@export var slide_semitones := 0.0
@export var slide_seconds := 0.04
