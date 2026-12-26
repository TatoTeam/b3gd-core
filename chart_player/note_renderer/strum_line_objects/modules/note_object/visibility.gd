class_name NoteObjectVisibility extends Node

@onready var parent: NoteObject = get_parent()

@export var head: Node
@export var head_visible_in_state: Dictionary[Note.NoteState, bool] = {
	Note.NoteState.NOTE_ACTIVE: true,
	Note.NoteState.NOTE_STARTED: false,
	Note.NoteState.NOTE_COMPLETE: false,
	Note.NoteState.NOTE_MISSED: true,
}

@export var remove_note_in_state: Dictionary[Note.NoteState, bool] = {
	Note.NoteState.NOTE_ACTIVE: false,
	Note.NoteState.NOTE_STARTED: false,
	Note.NoteState.NOTE_COMPLETE: true,
	Note.NoteState.NOTE_MISSED: false,
}

@export var note_visible_from_distance = 8.0
@export var note_remove_past_distance = -4.0

func _ready() -> void:
	parent.note_updated.connect(note_updated)

func note_updated() -> void:
	var note_distance = parent.note._note_distance
	var visible = note_distance <= note_visible_from_distance
	
	if !parent.visible and visible:
		parent.visible = visible
		parent.update_note()
	else:
		parent.visible = visible
	
	if remove_note_in_state[parent.note.note_state]:
		parent.queue_free()
	
	if note_distance + parent.note.length < note_remove_past_distance:
		parent.queue_free()
	
	if !visible:
		return
	
	var head_visible = head_visible_in_state[parent.note.note_state]
	if head != null and head.get("visible") != null:
		head.visible = head_visible
