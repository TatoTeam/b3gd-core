extends Node
class_name NoteInputHandler
static var instance: NoteInputHandler

## Hit window in seconds. 
## a hit window of 0.2 means 0.2 seconds before and after.
@export var hit_window = 0.12
@export var hold_window = 0.15

@onready var chart_loader: ChartLoader = ChartLoader.instance
@onready var song_audio_player: SongAudioPlayer = SongAudioPlayer.instance

var strum_lines: Array[StrumLine] = []

func _init():
	instance = self

func _ready() -> void:
	var strum_line_id = 0
	for strum_line in strum_lines:
		for receptor in strum_line.receptors:
			receptor.note_pressed.connect(note_pressed.bind(strum_line_id))
			receptor.note_missed.connect(note_missed.bind(strum_line_id))
		strum_line_id += 1

func _process(_delta: float) -> void:
	for strum_line in strum_lines:
		for receptor in strum_line.receptors:
			var input_unused = receptor.active_note == null or !receptor.active_note.note_input_update()
			
			if strum_line.cpu:
				continue
			
			if input_unused:
				if Input.is_action_just_pressed(receptor.action):
					receptor.update_last_press(null, true, false)
					continue
				
				if !receptor.last_press.dummy:
					continue
				
				if !receptor.last_press.ignore_draw and !Input.is_action_pressed(receptor.action):
					if receptor.last_press.dummy:
						receptor.update_last_press(null, true, true)

func note_pressed(_note: Note, strum_line_id: int):
	mute_strumline(strum_line_id, false)

func note_missed(_note: Note, strum_line_id: int):
	mute_strumline(strum_line_id, true)

func mute_strumline(strum_line_id, mute):
	if !chart_loader.vocal_layers.has(strum_line_id):
		return
	var vocal_layer = chart_loader.vocal_layers[strum_line_id]
	song_audio_player.stream.set_sync_stream_volume(vocal_layer, -50 if mute else 0)
