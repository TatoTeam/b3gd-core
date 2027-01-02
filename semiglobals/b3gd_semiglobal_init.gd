extends Node

var nodes_to_init = []

var save_manager
var scene_queue

func _init() -> void:
	nodes_to_init.append(SaveManager.new())
	nodes_to_init.append(SceneQueue.new())

func _ready() -> void:
	for node in nodes_to_init:
		get_tree().root.add_child.call_deferred(node)
	queue_free()
