extends Node

@onready var song_audio_player = ChartEditor.song_audio_player
@onready var note_manager: NoteInputHandler = NoteInputHandler.instance
@onready var audio_stream_player = $AudioStreamPlayer

const NOTE_CLICK = preload("uid://nwgw3lpaxmje")

@export var strum_line_container: EditorStrumLineContainer

var hit_note_ids = []
var hitsound_played = []

var polyphonic_playback: AudioStreamPlaybackPolyphonic

func _ready() -> void:
	init_hit_notes()
	
	ChartLoader.instance.notes_loaded.connect(func():
		init_hit_notes()
	)
	
	audio_stream_player.play()
	polyphonic_playback = audio_stream_player.get_stream_playback()

func init_hit_notes():
	hit_note_ids = []
	hitsound_played = []
	
	# This can probably be optimized more, lol
	for strum_line_id in range(note_manager.strum_lines.size()):
		hit_note_ids.append([])
		hitsound_played.append([])
		
		for receptor_id in note_manager.strum_lines[strum_line_id].receptors.size():
			hit_note_ids[-1].append(-1)
			hitsound_played[-1].append(false)
			
			for note_id in note_manager.strum_lines[strum_line_id].receptors[receptor_id].notes.size():
				var note_to_hit = note_manager.strum_lines[strum_line_id].receptors[receptor_id].notes[note_id]
				if note_to_hit.time <= song_audio_player.song_position_seconds:
					hit_note_ids[-1][-1] = note_id

var _last_note_id: int
func _process(_delta: float) -> void:
	for strum_line_id in range(note_manager.strum_lines.size()):
		for receptor_id in note_manager.strum_lines[strum_line_id].receptors.size():
			if receptor_id >= hit_note_ids[strum_line_id].size():
				init_hit_notes()
			_last_note_id = hit_note_ids[strum_line_id][receptor_id]
			handle_note(strum_line_id, receptor_id)

func handle_note(strum_line_id, receptor_id):
	var receptor = note_manager.strum_lines[strum_line_id].receptors[receptor_id]
	
	if receptor.notes.size() == 0:
		return
	
	var current_note_id = hit_note_ids[strum_line_id][receptor_id]
	
	if receptor.notes.size() <= current_note_id:
		hit_note_ids[strum_line_id][receptor_id] -= 1
		return 
	
	if current_note_id >= 0 and !receptor.notes[current_note_id].time <= song_audio_player.song_position_seconds:
		hit_note_ids[strum_line_id][receptor_id] -= 1
		return
	
	if receptor.notes.size() <= current_note_id + 1:
		return
	
	var next_note: Note = receptor.notes[current_note_id + 1]
	if next_note.time <= song_audio_player.song_position_seconds:
		if !song_audio_player.paused:
			if strum_line_container.strumlines[strum_line_id].hitsounds and !hitsound_played[strum_line_id][receptor_id]:
				polyphonic_playback.play_stream(NOTE_CLICK)
				hitsound_played[strum_line_id][receptor_id] = true
			else:
				next_note.note_state = Note.NoteState.NOTE_STARTED
			
			receptor.note_pressed.emit(next_note)
			next_note.note_state = Note.NoteState.NOTE_ACTIVE
		
		if next_note.time + next_note.length <= song_audio_player.song_position_seconds:
			hit_note_ids[strum_line_id][receptor_id] = current_note_id + 1
			hitsound_played[strum_line_id][receptor_id] = false
