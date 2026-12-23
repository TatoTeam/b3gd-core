class_name NoteSkinColumnRotation extends Node

@onready var parent = get_parent()
@export var column_layouts: Dictionary[int, PackedFloat32Array] = {
	1: PackedFloat32Array([0]),
	2: PackedFloat32Array([0, 180]),
	3: PackedFloat32Array([0, 0, 180]),
	4: PackedFloat32Array([0, 90, -90, 180]),
	5: PackedFloat32Array([0, 90, 0, -90, 180]),
	6: PackedFloat32Array([0, 90, 180, 0, -90, 180]),
	7: PackedFloat32Array([0, 90, 180, 0, 0, -90, 180]),
	8: PackedFloat32Array([0, 90, -90, 180, 0, 90, -90, 180]),
	9: PackedFloat32Array([0, 90, -90, 180, 0, 0, 90, -90, 180]),
	10: PackedFloat32Array([0, 90, -90, 180, 0, 180, 0, 90, -90, 180]),
}
@export var nodes_to_rotate: Array[Node3D]
@export_enum("x", "y", "z") var rotation_axis = "z"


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
		node.rotation_degrees[rotation_axis] = column_layouts[column_count][column]
