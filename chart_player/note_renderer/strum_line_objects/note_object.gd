class_name NoteObject extends Node3D

var note: Note

@onready var note_sprite = $Note

signal note_updated

func update_note() -> void:
	var strum_line_id = ChartPlayer.instance.chart.strum_lines.find(note.parent.parent)
	var receptor_id = ChartPlayer.instance.chart.strum_lines[strum_line_id].receptors.find(note.parent)
	var sample_input_data = NoteSampler.SampleInputData.new(
		note, 
		NoteSampler.SampleInputData.SampleType.NOTE,
		strum_line_id,
		receptor_id,
	)
	var note_info := NoteSampler.instance.sample_point(sample_input_data)
	global_transform = note_info.transform
	note_updated.emit()
