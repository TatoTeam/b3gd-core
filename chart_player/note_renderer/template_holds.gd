extends MeshInstance3D

const WIDTH := 0.3
const TAIL_QUALITY: float = 4.0

@export var tail_material: Material
@export var rotate_towards_next_sample := true

var immediate_mesh: ImmediateMesh

func _init():
	immediate_mesh = ImmediateMesh.new()
	mesh = immediate_mesh

func _on_note_updated() -> void:
	immediate_mesh.clear_surfaces()
	var note: Note = get_parent().note
	
	if note.length <= 0:
		hide()
		return
	
	if !visible:
		show()
	
	global_transform = Transform3D.IDENTITY
	
	var strum_line_id = ChartPlayer.instance.chart.strum_lines.find(note.parent.parent)
	var receptor_id = ChartPlayer.instance.chart.strum_lines[strum_line_id].receptors.find(note.parent)
	
	var sample_input_data = NoteSampler.SampleInputData.new(
		note, 
		NoteSampler.SampleInputData.SampleType.HOLD,
		strum_line_id,
		receptor_id,
		0
	)
	
	var hold_info := NoteSampler.instance.sample_point(sample_input_data)

	
	# TODO: maybe remove scroll speed here idk
	var quality: int = ceil(note.length * ChartPlayer.instance.chart.scroll_speed * TAIL_QUALITY)
	var step := 1.0 / quality
	
	immediate_mesh.surface_begin(Mesh.PRIMITIVE_TRIANGLES, tail_material)
	
	var last_left: Vector3
	var last_right: Vector3
	var last_uv_left: Vector2
	var last_uv_right: Vector2
	var has_last := false
	
	var samples: Array[NoteSampler.SampleOutputData] = []
	
	samples.resize(quality)
	
	for i in quality:
		var y := i * step
		
		sample_input_data = NoteSampler.SampleInputData.new(
			note, 
			NoteSampler.SampleInputData.SampleType.HOLD,
			strum_line_id,
			receptor_id,
			y * note.length
		)
		
		samples[i] = NoteSampler.instance.sample_point(sample_input_data)
	
	for i in quality:
		hold_info = samples[i]
		var sample_transform := hold_info.transform
		
		var transform_position := sample_transform.origin
		# var transform_rotation := sample_transform.basis.get_euler()
		var transform_scale := sample_transform.basis.get_scale()
		
		var width := WIDTH * transform_scale.x
		
		var perpendicular := Vector3.RIGHT
		
		if rotate_towards_next_sample && i - 1 < 0:
			var next_position := samples[i - 1].transform.origin
			
			var direction := (next_position - transform_position).normalized()
			perpendicular = Vector3(-direction.y, direction.x, 0)
			
		
		var left := transform_position - perpendicular * width
		var right := transform_position + perpendicular * width
		
		var uv_left := Vector2(0, 0)
		var uv_right := Vector2(0, 0)
		
		if has_last:
			_add_vertex(immediate_mesh, last_left,  Vector3(1,0,0), last_uv_left)
			_add_vertex(immediate_mesh, last_right, Vector3(1,0,0), last_uv_right)
			_add_vertex(immediate_mesh, left,       Vector3(1,0,0), uv_left)
		
			_add_vertex(immediate_mesh, left,       Vector3(1,0,0), uv_left)
			_add_vertex(immediate_mesh, last_right, Vector3(1,0,0), last_uv_right)
			_add_vertex(immediate_mesh, right,      Vector3(1,0,0), uv_right)
		
		last_left = left
		last_right = right
		last_uv_left = uv_left
		last_uv_right = uv_right
		has_last = true
		
	immediate_mesh.surface_end()


func _add_vertex(p_mesh: ImmediateMesh, pos: Vector3, normal: Vector3, uv: Vector2) -> void:
	p_mesh.surface_set_normal(normal)
	p_mesh.surface_set_uv(uv)
	p_mesh.surface_add_vertex(pos)
