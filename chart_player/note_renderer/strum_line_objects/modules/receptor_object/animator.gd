class_name ReceptorObjectAnimator extends Node

@export var animation_player: AnimationPlayer

@onready var receptor: Receptor

func _process(_delta: float) -> void:
	update_receptor()

func update_receptor():
	if receptor == null or receptor.last_press == null: 
		return
	
	var time = SongAudioPlayer.instance.song_position_seconds
	var input_time = receptor.last_press.input_time
	var time_since_input = time - input_time
	animation_player.stop()
	
	if receptor.last_press.note == null:
		if receptor.last_press.ignore_draw:
			play_animation_at("idle", 0.0)
		else:
			play_animation_at("dummy", time_since_input)
	elif receptor.last_press.note.length_taken == 0:
		play_animation_at("hit", time_since_input)
	else:
		if receptor.last_press.note.note_state == Note.NoteState.NOTE_COMPLETE:
			var last_time = looped_animation_time("hit_hold", receptor.last_press.note.length_taken)
			play_animation_at("hit_hold", last_time + time_since_input, true)
		else:
			play_animation_at("hit_hold", receptor.last_press.note.length_taken)

func play_animation_at(anim_name: String, at: float, force_disable_loop: bool = false):
	var processed_time = at
	
	if !force_disable_loop:
		processed_time = looped_animation_time(anim_name, processed_time)
	
	animation_player.play(anim_name)
	animation_player.seek(processed_time, true)

func looped_animation_time(anim_name: String, at: float) -> float:
	var animation: Animation = animation_player.get_animation(anim_name)
	
	if animation.get_marker_names().has("loop_start"):
		var loop_start = animation.get_marker_time("loop_start")
		var loop_end = animation.get_marker_time("loop_end")
		if at > loop_start:
			return fmod(at - loop_start, loop_end - loop_start) + loop_start
	
	return min(at, animation.length)


func _on_receptor_initialised() -> void:
	receptor = get_parent().receptor
