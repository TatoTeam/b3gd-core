class_name NoteObjectQuantShaderInstanceVar extends Node

@export var set_var_on: Array[Node] = []
@export var var_name: String = "instance_offset"
@onready var note_object:NoteObject = get_parent()
@export var quant_var_offsets: Array[Vector2i] = []

func _ready() -> void:
	update_note_quant()

func update_note_quant() -> void:
	var note_root_position = note_object.note.time - note_object.note.length_taken
	var quant_var_offset = quant_var_offsets[Note.get_quant_id(note_root_position)]
	for node in set_var_on:
		node.set_instance_shader_parameter(var_name, quant_var_offset)
