#StartScreen.gd
extends Control

var has_started := false

func _ready() -> void:
	$Button.pressed.connect(_on_start_pressed)

func _on_start_pressed() -> void:
	_request_start()

func _unhandled_input(event: InputEvent) -> void:
	if event.is_pressed():
		_request_start()

func _request_start() -> void:
	if has_started:
		return

	has_started = true
	GameManager.start_game()
