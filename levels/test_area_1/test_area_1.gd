extends Node2D

@warning_ignore("unused_signal")
signal scene_changed_requested(scene_path: String)

@export_file("*.tscn") var next_scene: String

@onready var player: CharacterBody2D = $Player
@onready var rooms: Node2D = $Rooms


func _ready() -> void:
	var player_camera = player.get_node_or_null("Camera2D")
	var initial_room: Control = rooms.get_child(0)
	player_camera.update_limits(initial_room.get_rect())
