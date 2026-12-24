class_name Countdown extends Node

@export var beat_count = 5.0
@export var countdown_animator: AnimationPlayer
@export var countdown_animations: Dictionary[int, String] = {
	-4: "3",
	-3: "2",
	-2: "1",
	-1: "go"
}

func _ready() -> void:
	var old_volume = SongAudioPlayer.instance.volume_db
	SongAudioPlayer.instance.volume_db = -INF
	await get_tree().process_frame
	SongAudioPlayer.instance.beat_hit.connect(beat_hit)
	var time_to_seek = SongAudioPlayer.instance.get_seconds_from_beat(-beat_count)
	SongAudioPlayer.instance.song_position_seconds = time_to_seek
	SongAudioPlayer.instance.volume_db = old_volume

func beat_hit(beat: int):
	if countdown_animator == null:
		return
	if countdown_animations.has(beat):
		countdown_animator.play(countdown_animations[beat])
