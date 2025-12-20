extends CharacterBody2D

@onready var sprite = $AnimatedSprite2D
@export var speed = 100
@onready var player_sprite = $AnimatedSprite2D
var vector = Vector2()

func damage_flash_effect():
	set_collision_layer_value(1, false)
	for i in range(6):
		player_sprite.self_modulate.a = 0.3
		await get_tree().create_timer(0.1).timeout
		player_sprite.self_modulate.a = 1
		await get_tree().create_timer(0.1).timeout
	await get_tree().create_timer(1).timeout
	GameManager.damage_effect = false
	
func _physics_process(delta):
	if Input.is_action_pressed("move_right"):
		vector.x = 1
		sprite.frame = 2
	elif Input.is_action_pressed("move_left"):
		vector.x = -1
		sprite.frame = 1
	else:
		vector.x = 0
		sprite.frame = 0
	velocity = vector * speed 
	move_and_slide()
	
	if GameManager.damage_effect:
		damage_flash_effect()
