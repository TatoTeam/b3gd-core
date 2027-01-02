class_name SaveManager extends Node

static var instance: SaveManager

var current_save: SaveData

func _init() -> void:
	instance = self
	load_current_save_from_file()

func save_current_save_to_file(file_path: String = "user://saves/save1.tres"):
	var folder_path = file_path.substr(0, file_path.rfind("/"))
	var global_folder_path = ProjectSettings.globalize_path(folder_path)
	
	if !DirAccess.dir_exists_absolute(global_folder_path):
		DirAccess.make_dir_recursive_absolute(global_folder_path)
	
	ResourceSaver.save(current_save, file_path)

func load_current_save_from_file(file_path: String = "user://saves/save1.tres"):
	if FileAccess.file_exists(file_path):
		var file = load(file_path)
		if file != null:
			load_save(file)
		else:
			load_save(SaveData.new())
	else:
		load_save(SaveData.new())
		save_current_save_to_file()

func load_save(new_save: SaveData) -> void:
	current_save = new_save
	apply_keybinds_from_current_save()
	apply_visual_settings()

func apply_keybinds_from_current_save() -> void:
	InputMap.load_from_project_settings()
	
	if current_save.keybinds.size() == 0:
		return
	
	for action in current_save.keybinds.keys():
		if !InputMap.has_action(action):
			InputMap.add_action(action)
		InputMap.action_erase_events(action)
		for event in current_save.keybinds[action]:
			InputMap.action_add_event(action, event)

func apply_keybinds_to_current_save() -> void:
	current_save.keybinds = get_current_keybinds()

func apply_visual_settings() -> void:
	# Apply vsync
	DisplayServer.window_set_vsync_mode(current_save.vsync)
	
	# Apply fullscreen ( Fullscreen does not allow exclusive fullscreen because exclusive fullscreen
	#                    kind of sucks. I can't think of a single use case for exclusive fullscreen )
	if current_save.fullscreen:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
	else:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
	
	# Apply max fps
	Engine.max_fps = current_save.max_fps

func get_current_keybinds() -> Dictionary[String, Array]:
	var keybinds: Dictionary[String, Array]
	for action in InputMap.get_actions():
		keybinds[action] = InputMap.action_get_events(action)
	return keybinds

func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_CLOSE_REQUEST or what == NOTIFICATION_WM_GO_BACK_REQUEST:
		save_current_save_to_file()
