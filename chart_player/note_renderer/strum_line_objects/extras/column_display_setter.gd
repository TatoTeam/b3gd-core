class_name NoteObjectColumnRotation extends Node

@onready var parent = get_parent()
@export var column_layouts: Dictionary[int, PackedFloat32Array]
@export var nodes_to_rotate: Array[Node3D]


func _ready() -> void:
	var column = -1
	var column_count = -1
	if parent is NoteObject:
		var note = parent.note
		var strum_line_id = ChartPlayer.instance.chart.strum_lines.find(note.parent.parent)
		column = ChartPlayer.instance.chart.strum_lines[strum_line_id].receptors.find(note.parent)
		column_count = ChartPlayer.instance.chart.strum_lines[strum_line_id].receptors.size()
	
	if parent is ReceptorObject:
		var receptor = parent.receptor
		var strum_line_id = ChartPlayer.instance.chart.strum_lines.find(receptor.parent)
		column = ChartPlayer.instance.chart.strum_lines[strum_line_id].receptors.find(receptor)
		column_count = ChartPlayer.instance.chart.strum_lines[strum_line_id].receptors.size()
	
	if !column_layouts.has(column_count):
		return
	
	for node in nodes_to_rotate:
		node.rotation_degrees.z = column_layouts[column_count][column]
