class_name Note extends TimelinePoint

@export_range(0.0, 1.0, 0.0, "or_greater") var length:float = 0

var length_taken: float = 0

var parent: Receptor:
	get(): return _parent.get_ref() if _parent else null
	set(value): _parent = weakref(value) if value else null

var _parent: WeakRef

var note_state: NoteState = NoteState.NOTE_ACTIVE

enum NoteState {
	NOTE_ACTIVE,
	NOTE_STARTED,
	NOTE_COMPLETE,
	NOTE_MISSED,
}

var _just_pressed: bool:
	get(): return Input.is_action_just_pressed(parent.action)

var _held: bool:
	get(): return Input.is_action_pressed(parent.action)

var _note_distance: float:
	get(): return (time - SongAudioPlayer.instance.song_position_seconds) + SaveManager.instance.current_save.offset

func init():
	pass

func post_init():
	pass

func note_input_update() -> bool: # Returns true if the input was used, otherwise false
	return cpu_input_check() if parent.parent.cpu else player_input_check()

func cpu_input_check() -> bool:
	if _note_distance < 0:
		return press_note()
	return false

func player_input_check() -> bool:
	var note_miss_point = -NoteInputHandler.instance.hit_window
	if note_state == NoteState.NOTE_STARTED:
		note_miss_point = -NoteInputHandler.instance.hold_window
		if _note_distance + length < 0:
			return press_note()
	
	if _note_distance < note_miss_point:
		miss_note()
		return false
	
	if _note_distance < NoteInputHandler.instance.hit_window:
		if _held if note_state == NoteState.NOTE_STARTED else _just_pressed:
			return press_note()
	
	return false

func press_note() -> bool:
	if length > 0:
		press_hold()
	if length <= 0:
		finish_note()
	
	return true

func press_hold() -> void:
	var current_note_distance := _note_distance
	time -= current_note_distance
	length += current_note_distance
	length_taken -= current_note_distance
	
	parent.update_last_press(self, false, false)
	
	if note_state == NoteState.NOTE_ACTIVE:
		note_state = NoteState.NOTE_STARTED

func finish_note() -> void:
	note_state = NoteState.NOTE_COMPLETE
	
	parent.update_last_press(self, false, false)
	parent.active_note_id += 1

func miss_note() -> void:
	note_state = NoteState.NOTE_MISSED
	parent.note_missed.emit(self)
	parent.active_note_id += 1

const QUANT_LIST := [48, 24, 16, 12, 8, 6, 4, 3]

static func get_quant_id_from_beat(note_beat: float) -> int:
	var note_beat_quant_res: int = round(note_beat * QUANT_LIST[0])
	for i in QUANT_LIST.size():
		if note_beat_quant_res % QUANT_LIST[i] == 0:
			return i
	return QUANT_LIST.size()

static func get_quant_id(note_time: float) -> int:
	return get_quant_id_from_beat(SongAudioPlayer.instance.get_beat_from_seconds(note_time))
