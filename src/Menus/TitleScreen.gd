extends Control

onready var animation_player = $AnimationPlayer
onready var button_start = $MainMenu/HBoxContainer/Buttons/ButtonStart
onready var button_options = $MainMenu/HBoxContainer/Buttons/ButtonOptions
onready var button_quit = $MainMenu/HBoxContainer/Buttons/ButtonQuit

func _ready() -> void:
    button_start.grab_focus()
    animation_player.play("fade_in")

func _on_ButtonQuit_pressed() -> void:
    get_tree().quit()