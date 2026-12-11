extends Node2D

@warning_ignore("unused_signal")
signal scene_changed(destination_scene_name: String)
@export var destination_scene_name: String = "level"

@onready var player: CharacterBody2D = $Player
@onready var rooms: Node2D = $Rooms


func _ready() -> void:
	var player_camera = player.get_node_or_null("Camera2D")
	var initial_room: Control = rooms.get_child(0)
	player_camera.update_limits(initial_room.get_rect())
