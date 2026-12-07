extends Camera3D

signal beat_bop

const bpm := 77.0 # Soundtrack BPM: 77
const bpm_offset := 0.15

var bop_enabled := true:
	set(enabled):
		bop_enabled = enabled
		if not enabled:
			if bop:
				bop.kill()
			size = rest_size
var last_beat := -1
var output_latency := AudioServer.get_output_latency()
var bop: Tween

@onready var rest_size := size
@onready var music: AudioStreamPlayer = $"../Music"

func _process(_delta: float) -> void:
	if not music.playing:
		return
	var song_time := music.get_playback_position() + AudioServer.get_time_since_last_mix() - output_latency
	var beat := floori((maxf(song_time, 0.0) - bpm_offset) / get_beat_duration())
	if beat == last_beat:
		return
	last_beat = beat
	if bop_enabled:
		beat_bop.emit()
		if bop:
			bop.kill()
		size = rest_size * (1.0 - 0.04 * GameSettings.bop)
		bop = create_tween()
		bop.set_trans(Tween.TRANS_QUAD)
		bop.set_ease(Tween.EASE_OUT)
		bop.tween_property(self, ^"size", rest_size, 0.22)

func get_beat_duration() -> float:
	return 60 / bpm
