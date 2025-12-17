#start_screen.gd
extends Control

func _ready() -> void:
	$Button.pressed.connect(_on_start_pressed)

func _on_start_pressed() -> void:
	GameManager.start_game()
