class_name StrumLineObject extends Node3D

@export var receptor_object_scene: PackedScene
@export var strum_line_idx = 0

var strum_line: StrumLine

func _ready() -> void:
	ChartLoader.instance.notes_loaded.connect(load_notes)
	load_notes()

func load_notes():
	strum_line = ChartPlayer.instance.chart.strum_lines[strum_line_idx]
	for child in get_children():
		child.queue_free()
	
	for child_id in strum_line.receptors.size():
		var child = receptor_object_scene.instantiate()
		child.receptor = strum_line.receptors[child_id]
		add_child(child)
		child.init_notes()
