class_name NoteObject extends Node3D

var note: Note

@onready var note_sprite = $Note
@onready var strum_line_id = ChartPlayer.instance.chart.strum_lines.find(note.parent.parent)
@onready var receptor_id = ChartPlayer.instance.chart.strum_lines[strum_line_id].receptors.find(note.parent)
@onready var note_sample_info: NoteSampler.SampleOutputData = null

@export var note_stick_on_note_started = true

signal note_updated

func update_note() -> void:
	if !is_visible_in_tree():
		note_updated.emit()
		return
	
	var note_to_ref = note
	if note_stick_on_note_started and note.note_state == Note.NoteState.NOTE_STARTED:
		note_to_ref = note.duplicate()
		note_to_ref.parent = note.parent
		var move_note_by = SongAudioPlayer.instance.song_position_seconds - note_to_ref.time
		note_to_ref.time += move_note_by
		note_to_ref.length -= move_note_by
	
	var sample_input_data = NoteSampler.SampleInputData.new(
		self,
		note_to_ref, 
		NoteSampler.SampleInputData.SampleType.NOTE,
		strum_line_id,
		receptor_id,
	)
	note_sample_info = NoteSampler.instance.sample_point(sample_input_data)
	global_transform = note_sample_info.transform
	note_updated.emit()
