extends Node2D

signal level_changed(next_level_name)
export(String, "MainMenu", "TestArea1") var next_level_name = "TestArea1"

export var scroll_duration = 0.5
var trans_type = Tween.TRANS_QUINT
var ease_type = Tween.EASE_IN_OUT

var menu_origin_position : Vector2 = Vector2.ZERO
var menu_origin_size : Vector2 = Vector2.ZERO

var current_menu
var menu_stack := []

onready var menus = $MainMenuLayer/Menus
onready var main_menu = $MainMenuLayer/Menus/Main
onready var options_menu = $MainMenuLayer/Menus/Options
onready var tween = $MainMenuLayer/Menus/Tween
onready var start_button = $MainMenuLayer/Menus/Main/CenterContainer/VBoxContainer/ButtonStart

func _ready() -> void:
	$MainMenuLayer/Menus/Main/CenterContainer/VBoxContainer/ButtonStart.grab_focus()
	menu_origin_position = Vector2(0, 0)
	menu_origin_size = menus.get_viewport_rect().size
	current_menu = main_menu

func move_to_next_menu(next_menu_id: String) -> void:
	var next_menu = get_menu_from_menu_id(next_menu_id)
	tween.interpolate_property(current_menu, "rect_global_position", current_menu.rect_global_position, Vector2(-menu_origin_size.x, 0), scroll_duration, trans_type, ease_type)
	tween.interpolate_property(next_menu, "rect_global_position", next_menu.rect_global_position, menu_origin_position, scroll_duration, trans_type, ease_type)
	tween.start()
	menu_stack.append(current_menu)
	current_menu = next_menu

func move_to_previous_menu() -> void:
	var previous_menu = menu_stack.pop_back()
	if previous_menu != null:
		tween.interpolate_property(previous_menu, "rect_global_position", previous_menu.rect_global_position, menu_origin_position, scroll_duration, trans_type, ease_type)
		tween.interpolate_property(current_menu, "rect_global_position", current_menu.rect_global_position, Vector2(menu_origin_size.x, 0), scroll_duration, trans_type, ease_type)
		tween.start()
		current_menu = previous_menu

func get_menu_from_menu_id(menu_id: String) -> Control:
	match menu_id:
		"main_menu":
			return main_menu
		"options_menu":
			return options_menu
		_:
			return main_menu


func _on_ButtonOptions_pressed() -> void:
	move_to_next_menu("options_menu")
	$MainMenuLayer/Menus/Options/CenterContainer/VBoxContainer/Button1.grab_focus()


func _on_ButtonBack_pressed() -> void:
	move_to_previous_menu()
	$MainMenuLayer/Menus/Main/CenterContainer/VBoxContainer/ButtonStart.grab_focus()


func _on_ButtonQuit_pressed() -> void:
	get_tree().quit()


func _on_ButtonStart_pressed() -> void:
	start_button.disabled = true
	emit_signal("level_changed", next_level_name)
