extends CanvasLayer

signal scene_changed(destination_scene_name: String)
@export var destination_scene_name: String = "level"

@onready var button_start: Button = $MainMenu/CenterContainer/VBoxContainer/ButtonStart
@onready var button_options: Button = $MainMenu/CenterContainer/VBoxContainer/ButtonOptions
@onready var button_quit: Button = $MainMenu/CenterContainer/VBoxContainer/ButtonQuit


func _ready() -> void:
	button_start.grab_focus()


func _on_ButtonStart_pressed() -> void:
	scene_changed.emit(destination_scene_name)


func _on_ButtonOptions_pressed() -> void:
	pass # Replace with function body.


func _on_ButtonQuit_pressed() -> void:
	get_tree().quit()
