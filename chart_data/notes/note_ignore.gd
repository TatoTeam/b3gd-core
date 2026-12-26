@icon("uid://cl6dwenj0cnkl")
class_name NoteIgnore extends Note

var connected_character_singers: Array[CharacterSinger]
var just_activated = false
var column_id = -1

func post_init() -> void:
	connected_character_singers.clear()
	
	if parent == null:
		return
	
	column_id = parent.parent.receptors.find(parent)
	
	for connection in parent.note_pressed.get_connections():
		var callable = connection.callable as Callable
		var source = callable.get_object()
		if source is CharacterSinger:
			connected_character_singers.append(source)
	
	for connection in parent.pre_note_pressed.get_connections():
		var callable = connection.callable as Callable
		if callable.get_object() == self:
			parent.pre_note_pressed.disconnect(callable)
	
	parent.pre_note_pressed.connect(pre_note_press)

func pre_note_press(note: Note):
	if !note == self:
		if just_activated and note is not NoteIgnore:
			just_activated = false
			connect_note_pressed()
		return
	
	just_activated = true
	disconnect_note_pressed()

func disconnect_note_pressed():
	for character_singer in connected_character_singers:
		
		for connection in parent.note_pressed.get_connections():
			if connection.callable.get_object() == character_singer:
				parent.note_pressed.disconnect(character_singer.note_pressed)

func connect_note_pressed():
	for character_singer in connected_character_singers:
		var character_connected = false
		for connection in parent.note_pressed.get_connections():
			if connection.callable.get_object() == character_singer:
				character_connected = true
		
		if !character_connected:
			parent.note_pressed.connect(character_singer.note_pressed.bind(column_id))
