extends Node2D

signal level_changed(next_level_name)
export(String, "MainMenu", "TestArea1") var next_level_name = "MainMenu"

onready var player = $Player

func _ready() -> void:
	player.connect("died", self, "handle_player_died")

func handle_player_died() -> void:
	emit_signal("level_changed", next_level_name)
