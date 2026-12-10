extends Node
class_name CharacterSinger

@export var strum_line_id = 1
@export var column_anim_names: Array[String] = ["left", "down", "up", "right"]
@export var sing_prefix: String = "sing_"
@export var miss_prefix: String = "miss_"
@export var extra_prefix: String = ""

@onready var character_animator: CharacterAnimator = get_parent()

func _ready() -> void:
	var strum_line = ChartPlayer.instance.chart.strum_lines[strum_line_id]
	var i = 0
	for receptor:Receptor in strum_line.receptors:
		receptor.note_pressed.connect(note_pressed.bind(i))
		receptor.note_missed.connect(note_missed.bind(i))
		i += 1

func note_pressed(note: Note, receptor: int):
	var anim_name = sing_prefix + column_anim_names[receptor]
	
	if extra_prefix + anim_name in character_animator.get_animation_list():
		character_animator.play(extra_prefix + anim_name)
	else:
		character_animator.play(anim_name)

func note_missed(note: Note, receptor: int):
	prints(note, receptor)
