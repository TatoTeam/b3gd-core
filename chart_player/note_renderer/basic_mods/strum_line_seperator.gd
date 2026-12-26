extends Node

@export var strum_line_offsets: Array[Vector2] = [
	Vector2(0.25, 0.85),
	Vector2(0.75, 0.85),
]

@export var column_spacing: float = 0.7


func _ready() -> void:
	NoteSampler.instance.modifiers.append(modifier)

const impacts = [
	NoteSampler.SampleInputData.SampleType.NOTE, 
	NoteSampler.SampleInputData.SampleType.HOLD,
	NoteSampler.SampleInputData.SampleType.RECEPTOR,
]

func modifier(last_output: NoteSampler.SampleOutputData, sample_input_data: NoteSampler.SampleInputData) -> NoteSampler.SampleOutputData:
	if !sample_input_data.sample_type in impacts:
		return last_output
	
	var new_output = last_output
	var strum_line_offset = strum_line_offsets[sample_input_data.strum_line_owner_id]
	if SaveManager.current_save.downscroll:
		strum_line_offset.y = 1.0 - strum_line_offset.y
	
	var strum_line_position = NoteSampler.instance.camera_view_size * (strum_line_offset - Vector2(0.5, 0.5))
	new_output.transform = new_output.transform.translated(Vector3(strum_line_position.x, strum_line_position.y, 0.0))
	
	var column = sample_input_data.column
	var column_count: int = 4
	
	match NoteSampler.SampleInputData.SampleType:
		NoteSampler.SampleInputData.SampleType.NOTE, NoteSampler.SampleInputData.SampleType.HOLD:
			var note: Note = sample_input_data.ref
			column_count = note.parent.parent.receptors.size()
		NoteSampler.SampleInputData.SampleType.RECEPTOR:
			var receptor: Receptor = sample_input_data.ref
			column_count = receptor.parent.receptors.size()
	
	var column_position = (column - (float(column_count - 1) / 2)) * column_spacing
	new_output.transform = new_output.transform.translated(Vector3(column_position, 0, 0))
	
	new_output.custom_data.set("column", column)
	new_output.custom_data.set("column_count", column_count)
	
	return new_output
