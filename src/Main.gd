extends Node

@onready var current_scene = $TitleScreen


func _ready() -> void:
	current_scene.connect("scene_changed", handle_scene_change)


func handle_scene_change(destination_scene_name: String) -> void:
	var next_scene: Node = load("res://src/Scenes/%s.tscn" % destination_scene_name).instantiate()
	add_child(next_scene)
	next_scene.connect("scene_changed", handle_scene_change)
	current_scene.queue_free()
	current_scene = next_scene
