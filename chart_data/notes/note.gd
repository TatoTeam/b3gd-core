class_name Note extends TimelinePoint

# Needed for chart data
## The length of the note, if zero this is not a hold note. 
@export_range(0.0, 1.0, 0.0, "or_greater") var length:float = 0

var length_taken:float = 0

enum NoteState {
	NOTE_ACTIVE,
	NOTE_STARTED,
	NOTE_COMPLETE,
	NOTE_MISSED,
}

var note_state: NoteState = NoteState.NOTE_ACTIVE

var parent: Receptor:
	get():
		return _parent.get_ref() if _parent else null
	set(value):
		_parent = weakref(value) if value else null

var _parent: WeakRef

const QUANT_LIST := [48, 24, 16, 12, 8, 6, 4, 3]

static func get_quant_id_from_beat(note_beat: float) -> int:
	var note_beat_quant_res: int = round(note_beat * QUANT_LIST[0])
	for i in QUANT_LIST.size():
		if note_beat_quant_res % QUANT_LIST[i] == 0:
			return i
	return QUANT_LIST.size()

static func get_quant_id(note_time: float) -> int:
	return get_quant_id_from_beat(SongAudioPlayer.instance.get_beat_from_seconds(note_time))

var receptor_key = "receptor_0"

var just_pressed:
	get():
		return Input.is_action_just_pressed(receptor_key)

var receptor_held:
	get():
		return Input.is_action_pressed(receptor_key)

var just_released:
	get():
		return Input.is_action_just_released(receptor_key)

var in_range:
	get():
		var note_distance = time - SongAudioPlayer.instance.song_position_seconds
		return note_distance < NoteInputHandler.instance.hit_window

func note_input_update() -> void:
	if just_pressed and in_range:
		note_state = NoteState.NOTE_COMPLETE
