#DummyObstacle.gd
extends Area2D

func _ready() -> void:
	body_entered.connect(_on_body_entered)

func _on_body_entered(body: Node) -> void:
	# Prototype: treat any body as “player”
	GameManager.on_player_hit()
