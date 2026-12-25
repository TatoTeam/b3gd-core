@icon("uid://fqdjk4wjoxty")
class_name NotePrefix extends Note

@export var prefix = "alt_"

var connected_character_singers: Array[CharacterSinger]
var just_activated = false

func init() -> void:
	connected_character_singers.clear()
	if parent == null:
		return
	for connection in parent.note_pressed.get_connections():
		var callable = connection.callable as Callable
		var source = callable.get_object()
		if source is CharacterSinger:
			connected_character_singers.append(source)
		if source == self:
			parent.note_pressed.disconnect(callable)
	print(connected_character_singers)
	
	parent.note_pressed.connect(on_note_press)

func on_note_press(note: Note):
	if !note == self:
		if just_activated and note is not NotePrefix:
			set_temp_prefix_on_chars("")
		return
	set_temp_prefix_on_chars(prefix)

func set_temp_prefix_on_chars(new_prefix: String):
	for character_singer in connected_character_singers:
		character_singer.temp_prefix = new_prefix
