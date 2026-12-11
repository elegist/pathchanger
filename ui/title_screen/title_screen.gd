extends CanvasLayer

signal scene_change_requested(scene_path: String)

@export_file("*.tscn") var next_scene: String

@onready var button_start: Button = $MainMenu/CenterContainer/VBoxContainer/ButtonStart
@onready var button_options: Button = $MainMenu/CenterContainer/VBoxContainer/ButtonOptions
@onready var button_quit: Button = $MainMenu/CenterContainer/VBoxContainer/ButtonQuit


func _ready() -> void:
	button_start.grab_focus()


func _on_ButtonStart_pressed() -> void:
	scene_change_requested.emit(next_scene)


func _on_ButtonOptions_pressed() -> void:
	pass # Replace with function body.


func _on_ButtonQuit_pressed() -> void:
	get_tree().quit()
