extends Node
class_name CharacterDancer

@export var dance_animation_list: Array[String] = ["idle"]
@export var dance_prefix: String = ""
@export var dance_every_x_beats: int = 2
@export var dance_over_last_dance = true
@export var dance_on_sing_finished = false

@onready var character_animator: CharacterAnimator = get_parent()

var character_singer: CharacterSinger = null

var dance_anim_id = 0

func _ready() -> void:
	for sibling in get_parent().get_children():
		if sibling is CharacterSinger:
			character_singer = sibling
	
	if character_singer != null:
		character_singer.sing_finished.connect(sing_finished)
	
	if SongAudioPlayer.instance != null:
		SongAudioPlayer.instance.beat_hit.connect(beat_hit)

func beat_hit(beat: int):
	if beat % dance_every_x_beats != 0:
		return
	
	if character_animator.is_animation_playing():
		var playing_last_dance = false
		
		for dance_anim_name in dance_animation_list:
			if character_animator.get_current_animation().ends_with(dance_anim_name):
				playing_last_dance = true
		
		if !playing_last_dance:
			return
		if playing_last_dance and !dance_over_last_dance:
			return
	
	if character_singer != null and !character_singer.can_dance:
		return
	
	dance()

func dance():
	if dance_prefix + dance_animation_list[dance_anim_id] in character_animator.get_animation_list():
		character_animator.play(dance_prefix + dance_animation_list[dance_anim_id])
	else:
		character_animator.play(dance_animation_list[dance_anim_id])
	dance_anim_id = (dance_anim_id + 1) % dance_animation_list.size()

func sing_finished():
	if dance_on_sing_finished:
		dance()
