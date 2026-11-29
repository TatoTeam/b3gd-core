extends Node3D

@onready var hold_join = $HoldEnd2

func _on_note_updated() -> void:
	var note: Note = get_parent().note
	
	if note.length <= 0:
		hide()
		return
	if !visible:
		show()
	
	var strum_line_id = ChartPlayer.instance.chart.strum_lines.find(note.parent.parent)
	var receptor_id = ChartPlayer.instance.chart.strum_lines[strum_line_id].receptors.find(note.parent)
	var sample_input_data = NoteSampler.SampleInputData.new(
		note, 
		NoteSampler.SampleInputData.SampleType.HOLD,
		strum_line_id,
		receptor_id,
		note.length
	)
	var hold_info := NoteSampler.instance.sample_point(sample_input_data)
	global_transform = hold_info.transform
	if global_position != get_parent().global_position:
		look_at(get_parent().global_position, Vector3(1, 0, 0))
	var distance = global_position.distance_to(get_parent().global_position)
	hold_join.scale.y = distance * 3.125
