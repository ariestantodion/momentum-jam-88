extends CharacterBody2D

var vector = Vector2()

func obstacle_hit(body: Node2D) -> void:
	GameManager.base_scroll_speed = GameManager.min_scroll_speed
	GameManager.lives -= 1

func _physics_process(delta):
	vector.y = 1
	velocity = vector * GameManager.base_scroll_speed
	move_and_slide()
	if global_position.y >= 1000:
		print("Tree despawned")
		queue_free()
