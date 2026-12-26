class_name NoteObjectBendyHolds extends MeshInstance3D

@onready var parent: NoteObject = get_parent()

@export var width := 0.3
@export var extra_uv_height := 0.0
@export var hold_points_per_second := 16.0
@export var hold_material: Material
@export var rotate_towards_next_sample := true
@export var modulate = Color.WHITE

var immediate_mesh: ImmediateMesh

func _init():
	immediate_mesh = ImmediateMesh.new()
	mesh = immediate_mesh

func _ready() -> void:
	parent.note_updated.connect(note_updated)

func note_updated() -> void:
	if !is_visible_in_tree():
		return
	
	immediate_mesh.clear_surfaces()
	var note: Note = parent.note
	
	if parent.note_stick_on_note_started and note.note_state == Note.NoteState.NOTE_STARTED:
		var old_parent = note.parent
		note = note.duplicate()
		note.parent = old_parent
		var move_note_by = SongAudioPlayer.instance.song_position_seconds - note.time
		note.time += move_note_by
		note.length -= move_note_by
	
	if note.length <= 0:
		hide()
		return
	
	if !visible:
		show()
	
	global_transform = Transform3D.IDENTITY
	
	var strum_line_id = ChartPlayer.instance.chart.strum_lines.find(note.parent.parent)
	var receptor_id = ChartPlayer.instance.chart.strum_lines[strum_line_id].receptors.find(note.parent)
	
	var quality: int = max(ceil(note.length * hold_points_per_second), 2)
	var step := 1.0 / (quality - 1.0)
	
	
	var sample_input_data := NoteSampler.SampleInputData.new(
		self,
		note, 
		NoteSampler.SampleInputData.SampleType.HOLD,
		strum_line_id,
		receptor_id,
		0
	)
	
	var samples: Array[NoteSampler.SampleOutputData] = []
	samples.resize(quality)
	var sample_distance: Array[float] = []
	
	for i in quality:
		var y := i * step
		sample_input_data.hold_position_seconds = y * note.length
		
		samples[i] = NoteSampler.instance.sample_point(sample_input_data)
		if i == 0:
			sample_distance.append(0.0)
		else:
			var distance = samples[i - 1].transform.origin.distance_to(samples[i].transform.origin)
			sample_distance.append(sample_distance[i - 1] + distance)
	
	immediate_mesh.surface_begin(Mesh.PRIMITIVE_TRIANGLES, hold_material)
	
	var last_left: Vector3
	var last_right: Vector3
	var last_uv_left: Vector2
	var last_uv_right: Vector2
	var last_color: Color
	var has_last := false
	
	for i in quality:
		var hold_info := samples[i]
		var sample_transform := hold_info.transform
		
		var transform_position := sample_transform.origin
		var transform_scale := sample_transform.basis.get_scale()
		
		var width_transformed := width * transform_scale.x
		
		var perpendicular := Vector3.RIGHT
		
		if rotate_towards_next_sample and i - 1 < 0:
			var next_position := samples[i - 1].transform.origin
			var direction := (next_position - transform_position).normalized()
			perpendicular = Vector3(-direction.y, direction.x, 0)
		
		var left := transform_position - perpendicular * width_transformed
		var right := transform_position + perpendicular * width_transformed
		
		var distance_from_end := (sample_distance[i] - sample_distance[-1]) * 0.5
		var uv_left := Vector2(0, distance_from_end / width)
		var uv_right := Vector2(1, distance_from_end / width)
		var color = hold_info.modulate * modulate
		
		if has_last:
			_add_vertex(immediate_mesh, last_left,  Vector3(1, 0, 0), last_uv_left, last_color)
			_add_vertex(immediate_mesh, last_right, Vector3(1, 0, 0), last_uv_right, last_color)
			_add_vertex(immediate_mesh, left,       Vector3(1, 0, 0), uv_left, color)
			_add_vertex(immediate_mesh, left,       Vector3(1, 0, 0), uv_left, color)
			_add_vertex(immediate_mesh, last_right, Vector3(1, 0, 0), last_uv_right, last_color)
			_add_vertex(immediate_mesh, right,      Vector3(1, 0, 0), uv_right, color)
		
		last_left = left
		last_right = right
		last_uv_left = uv_left
		last_uv_right = uv_right
		last_color = color
		has_last = true
		
	immediate_mesh.surface_end()

func _add_vertex(p_mesh: ImmediateMesh, pos: Vector3, normal: Vector3, uv: Vector2, color: Color) -> void:
	p_mesh.surface_set_normal(normal)
	p_mesh.surface_set_uv(uv)
	p_mesh.surface_set_color(color)
	p_mesh.surface_add_vertex(pos)
