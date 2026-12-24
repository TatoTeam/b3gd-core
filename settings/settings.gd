class_name UserSettings extends Resource

# Array should always be from the Key enum. Would define this explicitly but godot does not let you nest collection types!!
var keybinds: Dictionary[String, Array] 
