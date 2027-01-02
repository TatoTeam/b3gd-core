class_name SceneQueueFile extends Resource

@export var name = ""
@export_file_path var scene_queue: Array[String]

func play():
	SceneQueue.instance.start_scene_queue(scene_queue)
