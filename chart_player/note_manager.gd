extends Node
class_name NoteInputHandler
static var instance: NoteInputHandler

signal note_press(strum_line_id: int, receptor_id: int, note: Note, hold_delta: float)
signal note_miss(strum_line_id: int, receptor_id: int, note: Note)

## Hit window in seconds. Spans both sides. 
## (e.g. a hit window of 0.2 means 0.1 seconds before and after.)

@export var hit_window = 0.2
@onready var chart_loader: ChartLoader = ChartLoader.instance
@onready var song_audio_player: SongAudioPlayer = SongAudioPlayer.instance

var strum_lines: Array[StrumLine] = []

func _init():
	instance = self

func _process(_delta: float) -> void:
	for strum_line in strum_lines:
		for receptor in strum_line.receptors:
			if receptor.active_note == null:
				return
			receptor.active_note.note_input_update()

func mute_strumline(strum_line_id, mute):
	var vocal_layer = chart_loader.vocal_layers[strum_line_id]
	song_audio_player.stream.set_sync_stream_volume(vocal_layer, -50 if mute else 0)
