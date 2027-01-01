extends Node
class_name CharacterSinger

@export var strum_line_id = 0

@export_subgroup("Animation Info")
@export var column_anim_names: Array[String] = ["left", "down", "up", "right"]
@export var ignore_sing: bool = false
@export var sing_prefix: String = "sing_"

@export var ignore_miss: bool = false
@export var miss_prefix: String = "miss_"

@export var global_prefix: String = ""
@export var temp_prefix: String = ""
@export_subgroup("Playback Info")
@export var note_press_sing_time := 0.35
@export var hold_complete_sing_time := 0.05
@export var miss_player: AudioStreamPlayer

signal sing_finished

@onready var character_animator: CharacterAnimator = get_parent()

var time_from_cancel = -1.0
var can_dance = true

func _ready() -> void:
	if ChartPlayer.instance == null:
		return
	
	var strum_line = ChartPlayer.instance.chart.strum_lines[strum_line_id]
	var i = 0
	for receptor:Receptor in strum_line.receptors:
		receptor.note_pressed.connect(note_pressed.bind(i))
		receptor.note_missed.connect(note_missed.bind(i))
		i += 1

func note_pressed(note: Note, receptor: int):
	if ignore_sing:
		return
	
	time_from_cancel = note_press_sing_time
	
	if note.note_state == Note.NoteState.NOTE_STARTED:
		return
	if note.length_taken > 0 and note.note_state == Note.NoteState.NOTE_COMPLETE:
		time_from_cancel = hold_complete_sing_time
		return
	
	if temp_prefix != "":
		play_column_animation(receptor, sing_prefix, temp_prefix)
	else:
		play_column_animation(receptor, sing_prefix, global_prefix)

func play_column_animation(column: int, prefix: String, try_prefix: String = ""):
	can_dance = false
	if try_prefix != "" and try_prefix + column_anim_names[column] in character_animator.get_animation_list():
		character_animator.play(try_prefix + column_anim_names[column])
	else:
		character_animator.play(prefix + column_anim_names[column])

func cancel_column_animation(force: bool, column: int = 0, prefix: String = sing_prefix):
	var anim_name = prefix + column_anim_names[column]
	if !force and !character_animator.get_current_animation().ends_with(anim_name):
		return
	can_dance = true
	temp_prefix = ""
	character_animator.cancel()
	sing_finished.emit()

func note_missed(_note: Note, receptor: int):
	if ignore_miss:
		return
	
	time_from_cancel = note_press_sing_time
	
	if miss_player != null:
		miss_player.play()
	play_column_animation(receptor, miss_prefix)

func _process(delta: float) -> void:
	if time_from_cancel >= 0:
		time_from_cancel -= delta
		if time_from_cancel <= 0:
			cancel_column_animation(true)
