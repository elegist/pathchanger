extends CanvasLayer

onready var button_start = $MainMenu/CenterContainer/VBoxContainer/ButtonStart
onready var button_options = $MainMenu/CenterContainer/VBoxContainer/ButtonOptions
onready var button_quit = $MainMenu/CenterContainer/VBoxContainer/ButtonQuit

func _ready():
	button_start.grab_focus()


func _on_ButtonStart_pressed():
	pass # Replace with function body.


func _on_ButtonOptions_pressed():
	pass # Replace with function body.


func _on_ButtonQuit_pressed():
	get_tree().quit()
