class_name Receptor extends Resource

@export var notes: Array[Note]:
	set(value):
		notes = value
		for note in notes:
			if note != null:
				note.parent = self

var parent: StrumLine:
	get():
		return _parent.get_ref() if _parent else null
	set(value):
		_parent = weakref(value) if value else null

var _parent: WeakRef

signal pre_note_pressed(note: Note)
signal note_pressed(note: Note)
signal pre_dummy_pressed()
signal dummy_pressed()

@warning_ignore("unused_signal")
signal note_missed(note: Note)

class ReceptorInput extends RefCounted:
	## The time the input occured. Used for rendering
	var input_time: float = -1000.0
	## If drawing this press should be ignored. For when an input is released
	var ignore_draw: bool = true
	## This is "true" when the input didnt hit any notes.
	var dummy: bool = false
	var note: Note = null


var last_press:ReceptorInput = ReceptorInput.new()

var action = "receptor_0"
var active_note_id: int = -1
var active_note: Note:
	get():
		if active_note_id < 0:
			return null
		if active_note_id >= notes.size():
			return null
		return notes[active_note_id]

func update_last_press(note: Note, dummy: bool, ignore_draw: bool):
	last_press.input_time = SongAudioPlayer.instance.song_position_seconds
	last_press.note = note
	last_press.dummy = dummy
	last_press.ignore_draw = ignore_draw
	if !dummy:
		pre_note_pressed.emit(last_press.note)
		note_pressed.emit(last_press.note)
	else:
		pre_dummy_pressed.emit()
		dummy_pressed.emit()

func sort_notes():
	for note in notes:
		note.parent = self

	notes.sort_custom(func(a: Note, b: Note): return a.time < b.time)
