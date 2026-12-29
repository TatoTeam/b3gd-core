@abstract 
extends Node
class_name CharacterAnimator


static var characters: Dictionary[String, CharacterAnimator]

class CharacterAnimationLoopPoints:
	var start: float = 0
	var end: float = 0

## A unique identifier for the character. Should be unique for every character. 
## If that is not the case, will be given a number suffix at runtime.
@export var reference_name: String = ""

@export_group("Animation Playback")
@export var speed: float = 1.0
var current_animation_speed := 1.0 

func _enter_tree():
	var true_reference_name = reference_name
	var i = 2
	while characters.has(true_reference_name): 
		true_reference_name = reference_name + str(i)
		i += 1
	reference_name = true_reference_name
	characters[reference_name] = self

func _exit_tree() -> void:
	if characters.find_key(self) != null:
		characters.erase(characters.find_key(self))

func play(_animation_name: String , _position: float = 0, _use_loop_points: bool = true):
	current_animation_speed = 1.0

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
