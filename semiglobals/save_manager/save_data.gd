class_name SaveData extends Resource

# array should always be Array[InputEvent] (matching InputMap.action_get_events())
# I would make this explicit, but godot does not support nested collection types!!
@export var keybinds: Dictionary[String, Array] = {}
@export var downscroll = false
@export var offset = 0.0

@export var vsync: DisplayServer.VSyncMode = DisplayServer.VSyncMode.VSYNC_DISABLED
@export var fullscreen = false
@export var max_fps = 240

@export var custom_data: Dictionary[String, Variant] = {}
