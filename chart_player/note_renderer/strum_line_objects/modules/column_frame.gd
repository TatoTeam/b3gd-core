class_name NoteSkinColumnFrame extends Node

@onready var parent = get_parent()
@export var column_layouts: Dictionary[int, PackedInt32Array] = {
	1: PackedInt32Array([0]),
	2: PackedInt32Array([0, 0]),
	3: PackedInt32Array([0, 1, 0]),
	4: PackedInt32Array([0, 0, 0, 0]),
	5: PackedInt32Array([0, 0, 1, 0, 0]),
	6: PackedInt32Array([0, 0, 0, 0, 0, 0]),
	7: PackedInt32Array([0, 0, 0, 1, 0, 0, 0]),
	8: PackedInt32Array([0, 0, 0, 0, 0, 0, 0, 0]),
	9: PackedInt32Array([0, 0, 0, 0, 1, 0, 0, 0, 0]),
	10: PackedInt32Array([0, 0, 0, 0, 0, 0, 0, 0, 0, 0]),
}
@export var nodes: Array[Node3D]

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
	
	for node in nodes:
		node.frame += column_layouts[column_count][column]
