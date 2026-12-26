class_name NoteObjectMissDim extends Node

@export var sprites_to_modulate: Array[Node]
@export var dim_by = Color.DIM_GRAY
@export_exp_easing("attenuation", "positive_only") var dim_speed = 2.0

@onready var parent: NoteObject = get_parent()

func _ready() -> void:
	parent.note_updated.connect(note_updated)

func note_updated():
	var miss_percent = 0.0
	if parent.note.note_state == Note.NoteState.NOTE_MISSED:
		miss_percent = 1.0
		
	elif parent.note.note_state == Note.NoteState.NOTE_STARTED:
		miss_percent = 1.0 - pow(1.0 - (parent.note._note_distance / -NoteInputHandler.instance.hold_window), dim_speed)
	for sprite in sprites_to_modulate:
		sprite.modulate = Color.WHITE.lerp(dim_by, miss_percent)
