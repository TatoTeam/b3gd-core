extends Node

func _ready() -> void:
	NoteSampler.instance.modifiers.append(modifier)

func modifier(sample_input_data: NoteSampler.SampleInputData) -> NoteSampler.SampleOutputData:
	var new_output = sample_input_data.last_output
	match sample_input_data.sample_type: 
		NoteSampler.SampleInputData.SampleType.NOTE, NoteSampler.SampleInputData.SampleType.HOLD:
			var note: Note = sample_input_data.ref
			var note_y: float = note.time - SongAudioPlayer.instance.song_position_seconds
			note_y += sample_input_data.hold_position_seconds
			
			new_output.transform = new_output.transform.translated(Vector3(0, -note_y * ChartPlayer.instance.chart.scroll_speed, 0))
			
			# Uncomment to test modchart stuff without a modchart
			#new_output.transform = new_output.transform.translated(Vector3(sin(note_y * 32.0) * 0.2, 0, 0))
	
	return new_output
