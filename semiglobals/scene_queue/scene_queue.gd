class_name SceneQueue extends Node

static var instance: SceneQueue

## List of resource paths!
var scene_queue: Array[String] = []
var index_in_scene_queue = -1
var scene_on_queue_over: String = ""

func _init() -> void:
	instance = self

func end_scene():
	get_tree().change_scene_to_node(next_scene_in_queue())
	index_in_scene_queue = next_index_in_scene_queue()

func next_index_in_scene_queue() -> int:
	if index_in_scene_queue == -1:
		return -1
	
	if index_in_scene_queue >= scene_queue.size() - 1:
		return -1
	
	return index_in_scene_queue + 1

func next_scene_in_queue() -> Node:
	var next_scene: Node = get_tree().current_scene
	
	if index_in_scene_queue == -1:
		return next_scene
	
	if index_in_scene_queue >= scene_queue.size() - 1:
		next_scene = load(scene_on_queue_over).instantiate()
		return next_scene
	
	next_scene = load(scene_queue[index_in_scene_queue + 1]).instantiate()
	
	return next_scene

func start_scene_queue(new_scene_queue: Array[String]):
	scene_queue = new_scene_queue
	index_in_scene_queue = 0
	get_tree().change_scene_to_node(load(new_scene_queue[0]).instantiate())
