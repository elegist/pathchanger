extends Node

onready var current_scene = $TitleScreen

func _ready():
	current_scene.connect("scene_changed", self, "handle_scene_change")

func handle_scene_change(destination_scene_name: String):
	var next_scene = load("res://src/Scenes/" + destination_scene_name + ".tscn").instance()
	add_child(next_scene)
	next_scene.connect("scene_changed", self, "handle_scene_change")
	current_scene.queue_free()
	current_scene = next_scene
