class_name NoteSkinSpriteModulate extends Node

@export var sprites_to_modulate: Array[Sprite3D]

@onready var parent: Node3D = get_parent()
@export var modulate = Color(1.0, 1.0, 1.0)

func _ready() -> void:
	parent.note_updated.connect(note_updated)

func note_updated():
	for sprite in sprites_to_modulate:
		sprite.modulate = parent.note_sample_info.modulate * modulate
