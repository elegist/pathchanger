extends Node

#var next_level
#var level_folder_path = "res://src/Scenes/"
#onready var current_level = $ActiveScene.get_child(0)
#onready var animation_player = $AnimationPlayer
#
#func _ready() -> void:
#	current_level.connect("level_changed", self, "handle_level_changed")
#
#func handle_level_changed(next_level_name: String) -> void:
#	next_level = load(level_folder_path + next_level_name + ".tscn").instance()
#	next_level.visible = false
#	add_child(next_level)
#	animation_player.play("fade_in")
#	next_level.connect("level_changed", self, "handle_level_changed")
#
#
#
#func _on_AnimationPlayer_animation_finished(anim_name: String) -> void:
#	match anim_name:
#		"fade_in":
#			current_level.queue_free()
#			current_level = next_level
#			current_level.visible = true
#			next_level = null
#			animation_player.play("fade_out")
