#GameOverScreen.gd
extends Control

func _ready() -> void:
	$Button.pressed.connect(_on_restart_pressed)
	$DistanceLabel.text = "Final Distance: %d" % int(GameManager.distance)

func _on_restart_pressed() -> void:
	GameManager.restart_game()
