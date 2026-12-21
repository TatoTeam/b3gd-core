extends Node
class_name CharacterSinger

@export var strum_line_id = 1

@export_subgroup("Animation Info")
@export var column_anim_names: Array[String] = ["left", "down", "up", "right"]
@export var sing_prefix: String = "sing_"
@export var miss_prefix: String = "miss_"
@export var extra_prefix: String = ""
@export_subgroup("Playback Info")
@export var sing_time = 4.0

signal sing_finished

@onready var character_animator: CharacterAnimator = get_parent()

var time_from_cancel = -1.0

func _ready() -> void:
	var strum_line = ChartPlayer.instance.chart.strum_lines[strum_line_id]
	var i = 0
	for receptor:Receptor in strum_line.receptors:
		receptor.note_pressed.connect(note_pressed.bind(i))
		receptor.note_missed.connect(note_missed.bind(i))
		i += 1

func note_pressed(note: Note, receptor: int):
	var anim_name = sing_prefix + column_anim_names[receptor]
	
	time_from_cancel = sing_time
	
	if note.note_state == Note.NoteState.NOTE_STARTED:
		return
	if note.length_taken > 0 and note.note_state == Note.NoteState.NOTE_COMPLETE:
		#character_animator.cancel()
		return
	
	if extra_prefix + anim_name in character_animator.get_animation_list():
		character_animator.play(extra_prefix + anim_name)
	else:
		character_animator.play(anim_name)
	
	#if note.length_taken >= 0 and note.note_state == Note.NoteState.NOTE_COMPLETE:
	#	character_animator.cancel()

func note_missed(note: Note, receptor: int):
	pass

func _process(delta: float) -> void:
	if time_from_cancel >= 0:
		time_from_cancel -= delta
		if time_from_cancel <= 0:
			character_animator.cancel()
			sing_finished.emit()
