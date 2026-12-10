extends Node
class_name CharacterAnimator
@abstract

class CharacterAnimationLoopPoints:
	var start: float = 0
	var end: float = 0

@export var reference_name: String = ""
 
func play(_animation_name: String , _position: float = 0, _use_loop_points: bool = true):
	pass

func get_loop_points(_animation_name: String) -> CharacterAnimationLoopPoints:
	return null

func get_animation_length(_animation_name: String) -> float:
	return -1.0

func get_current_animation() -> String:
	return ""

func get_animation_list() -> Array[String]:
	return []

func pause():
	pass

func cancel():
	pass

func get_playback_position() -> float:
	return -1.0

func get_wrap_from_loop_points(position: float, animation_name: String):
	var loop_points := get_loop_points(animation_name)
	var animation_length := get_animation_length(animation_name)
	if loop_points != null:
		if position > loop_points.start:
			return fmod(position - loop_points.start, loop_points.end - loop_points.start) + loop_points.start
	elif animation_length != -1.0:
		return min(position, animation_length)
	
	return position

func is_animation_playing() -> bool:
	return get_current_animation() != ""
