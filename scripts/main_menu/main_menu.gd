extends Control

@onready var play_button: Button = $Panel/VBoxContainer/PlayButton
@onready var quit_button: Button = $Panel/VBoxContainer/QuitButton

func _ready() -> void:
	play_button.pressed.connect(_on_play_pressed)
	quit_button.pressed.connect(_on_quit_pressed)
	play_button.grab_focus()

func _on_play_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/court/shooting_range.tscn")

func _on_quit_pressed() -> void:
	get_tree().quit()
