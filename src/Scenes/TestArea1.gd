extends Node2D

signal scene_changed(destination_scene_name)
export(String) var destination_scene_name = "level"

onready var player = $Player
onready var rooms = $Rooms

func _ready() -> void:
	var player_camera = player.get_node_or_null("Camera2D")
	var initial_room = rooms.get_child(0)
	player_camera.update_limits(initial_room.get_rect())
