extends CharacterBody2D

var vector = Vector2()
var can_move = true

func obstacle_hit(body: Node2D) -> void:
	if not GameManager.damage_effect:
		GameManager.base_scroll_speed = GameManager.min_scroll_speed
		GameManager.lives -= 1
		GameManager.damage_effect = true

func _physics_process(delta):
	vector.y = 1
	velocity = vector * GameManager.base_scroll_speed
	if can_move:
		move_and_slide()
	if global_position.y >= 1000:
		print("Tree despawned")
		queue_free()
	if GameManager.lives == 0:
		can_move = false
