extends CharacterAnimator
## CharacterAnimator that animates an AnimatedSprite. Does not have loop point support.
class_name CharacterAnimatorAnimatedSprite

@export var animated_sprite: AnimatedSprite2D

func _process(_delta: float) -> void:
	animated_sprite.speed_scale = speed * current_animation_speed

func play(animation_name: String, position: float = 0, _use_loop_points: bool = true):
	current_animation_speed = 1.0
	
	animated_sprite.play(animation_name, 1.0, false)
	set_playback_position(position)

func get_animation_list() -> Array[String]:
	return Array(Array(animated_sprite.sprite_frames.get_animation_names()), TYPE_STRING, "", null)

func get_animation_length(_animation_name: String) -> float:
	var frame_positions = get_frame_positions(_animation_name)
	return frame_positions[-1]

func get_current_animation() -> String:
	if !animated_sprite.is_playing():
		return ""
	return animated_sprite.animation

func pause():
	animated_sprite.pause()

func cancel():
	pause()

func get_playback_position() -> float:
	if animated_sprite.animation == "":
		return 0.0
	
	var frame_positions := get_frame_positions(animated_sprite.animation)
	
	var current_frame_position = frame_positions[animated_sprite.frame]
	var next_frame_position = frame_positions[animated_sprite.frame + 1]
	var frame_length = next_frame_position - current_frame_position
	
	return (animated_sprite.frame_progress * frame_length) + current_frame_position

func set_playback_position(position: float):
	if animated_sprite.animation == "":
		return
	
	var frame_positions := get_frame_positions(animated_sprite.animation)
	var frame_id = 0
	while frame_id < frame_positions.size() - 1:
		if position < frame_positions[frame_id]:
			break
		frame_id += 1
	frame_id = max(frame_id - 1, 0)
	
	var target_frame_position = frame_positions[frame_id]
	var next_frame_position = frame_positions[frame_id + 1]
	var frame_length = next_frame_position - target_frame_position
	var frame_progress = (position - target_frame_position) / frame_length
	
	animated_sprite.set_frame_and_progress(frame_id, frame_progress)

# Includes end of animation as a frame.
func get_frame_positions(animation_name: String) -> Array[float]:
	var sprite_frames: SpriteFrames = animated_sprite.sprite_frames
	var fps := sprite_frames.get_animation_speed(animation_name)
	
	var return_array : Array[float] = []
	var frame_time = 0.0
	for frame in sprite_frames.get_frame_count(animation_name):
		var frame_duration = sprite_frames.get_frame_duration(animation_name, frame)
		return_array.append(frame_time)
		frame_time += frame_duration / fps
	return_array.append(frame_time)
	return return_array

func is_animation_playing() -> bool:
	return animated_sprite.is_playing()
