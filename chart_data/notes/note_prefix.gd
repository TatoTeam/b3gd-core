@icon("uid://fqdjk4wjoxty")
class_name NotePrefix extends Note

@export var prefix = "alt_"

var connected_character_singers: Array[CharacterSinger]
var just_activated = false

func post_init() -> void:
	connected_character_singers.clear()
	
	if parent == null:
		return
	
	for connection in parent.note_pressed.get_connections():
		var callable = connection.callable as Callable
		var source = callable.get_object()
		if source is CharacterSinger:
			connected_character_singers.append(source)
	
	for column in parent.parent.receptors:
		for connection in column.pre_note_pressed.get_connections():
			var callable = connection.callable as Callable
			if callable.get_object() == self:
				column.pre_note_pressed.disconnect(callable)
		
		column.pre_note_pressed.connect(pre_note_press)

func pre_note_press(note: Note):
	if !note == self:
		if just_activated and note is not NotePrefix:
			just_activated = false
			set_temp_prefix_on_chars("")
		return
	
	just_activated = true
	set_temp_prefix_on_chars(prefix)

func set_temp_prefix_on_chars(new_prefix: String):
	for character_singer in connected_character_singers:
		character_singer.temp_prefix = new_prefix
