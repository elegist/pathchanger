extends CanvasLayer

signal scene_changed(destination_scene_name)
export(String) var destination_scene_name = "level"

onready var button_start = $MainMenu/CenterContainer/VBoxContainer/ButtonStart
onready var button_options = $MainMenu/CenterContainer/VBoxContainer/ButtonOptions
onready var button_quit = $MainMenu/CenterContainer/VBoxContainer/ButtonQuit

func _ready():
	button_start.grab_focus()


func _on_ButtonStart_pressed():
	emit_signal("scene_changed", destination_scene_name)


func _on_ButtonOptions_pressed():
	pass # Replace with function body.


func _on_ButtonQuit_pressed():
	get_tree().quit()
