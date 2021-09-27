extends Node

var level_folder_path = "res://src/Scenes/"
onready var current_level = $MainMenu
onready var animation_player = $AnimationPlayer

func _ready() -> void:
	current_level.connect("level_changed", self, "handle_level_changed")

func handle_level_changed(next_level_name: String) -> void:
	var next_level = load(level_folder_path + next_level_name + ".tscn").instance()
	add_child(next_level)
	current_level.queue_free()
	current_level = next_level
	current_level.connect("level_changed", self, "handle_level_changed")

