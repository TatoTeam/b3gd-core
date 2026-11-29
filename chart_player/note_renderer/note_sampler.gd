class_name NoteSampler extends Node

static var instance: NoteSampler

@export var root_position: Vector3 = Vector3(0, 0, 0)
@export var camera_view_size: Vector2 = Vector2(8.0, 4.5)

@export var modifiers: Array[Callable]

class SampleInputData:
	enum SampleType {
		NOTE,
		HOLD,
		RECEPTOR,
	}
	var ref: Resource
	
	var last_output: SampleOutputData = SampleOutputData.new()
	var sample_type: SampleType
	var strum_line_owner_id: int = -1
	var column: int = -1
	var hold_position_seconds: float = 0.0 # in seconds (same as song_position_seconds)
	
	func _init(_ref: Resource, _sample_type: SampleType, _strum_line_owner_id: int = -1, _column: int = -1, _hold_position_seconds: float = 0.0):
		self.ref = _ref
		self.sample_type = _sample_type
		self.strum_line_owner_id = _strum_line_owner_id
		self.column = _column
		self.hold_position_seconds = _hold_position_seconds

class SampleOutputData:
	var transform: Transform3D = Transform3D.IDENTITY
	var modulate: Color = Color.WHITE
	var tint: Color = Color.WHITE
	
	var custom_data: Dictionary[String, Variant]

func _init() -> void:
	instance = self

func sample_point(sample_input_data: SampleInputData) -> SampleOutputData:
	var output := SampleOutputData.new()
	for modifier in modifiers:
		output = modifier.call(sample_input_data)
		sample_input_data.last_output = output
	return output
