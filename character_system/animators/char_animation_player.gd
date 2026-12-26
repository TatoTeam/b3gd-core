extends CharacterAnimator
class_name CharacterAnimatorAnimationPlayer

@export var animation_player: AnimationPlayer

var use_loop_points_on_animation = false
var last_registered_animation = ""

var animation_play_to_handle = false

func _ready() -> void:
	animation_player.current_animation_changed.connect(animation_updated)

func _process(_delta: float) -> void:
	animation_player.speed_scale = speed * current_animation_speed

func animation_updated(_anim_name: String):
	if animation_play_to_handle:
		animation_play_to_handle = false
		return
	
	use_loop_points_on_animation = false

func play(animation_name: String, position: float = 0, use_loop_points: bool = true):
	current_animation_speed = 1.0
	
	use_loop_points_on_animation = use_loop_points
	
	last_registered_animation = animation_name
	animation_play_to_handle = true
	animation_player.play(animation_name)
	animation_player.seek(position)

func get_animation_list() -> Array[String]:
	return Array(Array(animation_player.get_animation_list()), TYPE_STRING, "", null)

func get_animation_length(_animation_name: String) -> float:
	return animation_player.get_animation(_animation_name).length

func get_current_animation() -> String:
	return animation_player.current_animation

func pause():
	animation_player.pause()

func cancel():
	animation_player.stop(true)

func get_playback_position() -> float:
	if animation_player.current_animation == "":
		return 0.0
	
	return animation_player.current_animation_position

func is_animation_playing() -> bool:
	return animation_player.is_playing()
