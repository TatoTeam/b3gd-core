extends Node3D
class_name ReceptorObject

@export var note_object_scene:PackedScene
@export var receptor_index = 0

@onready var notes = $Notes

var receptor: Receptor

signal initialised

func init_notes() -> void:
	for old_note_object in notes.get_children():
		notes.remove_child(old_note_object)
		old_note_object.queue_free()
	
	for note in receptor.notes:
		var note_object: NoteObject = note_object_scene.instantiate()
		note_object.note = note
		notes.add_child(note_object)
	
	update_notes()
	initialised.emit()

func _process(_delta: float) -> void:
	update_receptor()
	update_notes()

func update_receptor():
	var strum_line_id = ChartPlayer.instance.chart.strum_lines.find(receptor.parent)
	var receptor_id = ChartPlayer.instance.chart.strum_lines[strum_line_id].receptors.find(receptor)
	var sample_input_data = NoteSampler.SampleInputData.new(
		receptor, 
		NoteSampler.SampleInputData.SampleType.RECEPTOR,
		strum_line_id,
		receptor_id,
	)
	var note_info := NoteSampler.instance.sample_point(sample_input_data)
	global_transform = note_info.transform

func update_notes() -> void:
	for note_object:NoteObject in notes.get_children():
		note_object.update_note()
		if note_object.note.note_state == Note.NoteState.NOTE_COMPLETE:
			note_object.queue_free()
		if note_object.note.note_state == Note.NoteState.NOTE_MISSED:
			note_object.queue_free()
