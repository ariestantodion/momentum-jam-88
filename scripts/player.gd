extends CharacterBody2D

@onready var sprite = $AnimatedSprite2D
@export var speed = 100
var vector = Vector2()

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
