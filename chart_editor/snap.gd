extends SpinBox

@export var snap_options: Array[int]

func _on_snap_decrease_pressed() -> void:
	var current_snap = get_closest_current_snap_index()
	if current_snap > 0:
		value = snap_options[current_snap - 1]

func _on_snap_increase_pressed() -> void:
	var current_snap = get_closest_current_snap_index()
	if current_snap < snap_options.size() - 1:
		value = snap_options[current_snap + 1]

func get_closest_current_snap_index() -> int:
	var distance = 0xffff
	var closest_one = 0
	for snap_option in snap_options.size():
		var snap_value = snap_options[snap_option]
		if snap_value == value:
			return snap_option
		
		var new_distance = abs(snap_value - value)
		if new_distance < distance:
			distance = new_distance
			closest_one = snap_value
		
	return snap_options[closest_one]
