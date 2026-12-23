extends Node

@export var beat_count = 5.0

func _ready() -> void:
	var old_volume = SongAudioPlayer.instance.volume_db
	SongAudioPlayer.instance.volume_db = -INF
	await get_tree().process_frame
	SongAudioPlayer.instance.beat_hit.connect(beat_hit)
	var time_to_seek = SongAudioPlayer.instance.get_seconds_from_beat(-beat_count)
	SongAudioPlayer.instance.song_position_seconds = time_to_seek
	SongAudioPlayer.instance.volume_db = old_volume
	print("pls ", SongAudioPlayer.instance.song_position_beats)

func beat_hit(beat: int):
	print(beat)
