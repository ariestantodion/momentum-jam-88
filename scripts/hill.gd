extends Node2D

@onready var ground_layer = $Parallax2D
@onready var heart1 = $CanvasLayer/Heart1
@onready var heart2 = $CanvasLayer/Heart2
@onready var heart3 = $CanvasLayer/Heart3
var random_numb = RandomNumberGenerator.new()
var trees_spawned = false
const obstacle = preload("res://scenes/Obstacle.tscn")

func scroll_accelerate():
	if GameManager.base_scroll_speed < GameManager.max_scroll_speed and GameManager.lives > 0:
		GameManager.base_scroll_speed += 1
		ground_layer.autoscroll.y = GameManager.base_scroll_speed
		await get_tree().create_timer(1.5).timeout

func _ready():
	random_numb.randomize()
	ground_layer.autoscroll.y = GameManager.base_scroll_speed
	heart1.show()
	heart2.show()
	heart3.show()
	
	spawn_trees()

func spawn_trees():
	trees_spawned = true
	var tree1 = obstacle.instantiate()
	var tree2 = obstacle.instantiate()
	var tree3 = obstacle.instantiate()
	var tree1_tree2_overlap: bool
	var tree1_tree3_overlap: bool
	var tree2_tree3_overlap: bool
	
	tree1.global_position.x = random_numb.randi_range(-545, 550)
	tree1.global_position.y = random_numb.randi_range(-2100, -680)
	while true:
		tree2.global_position.x = random_numb.randi_range(-545, 550)
		tree2.global_position.y = random_numb.randi_range(-2100, -680)
		var overlap = abs(tree1.global_position.x - tree2.global_position.x) <= 300 and abs(tree1.global_position.y - tree2.global_position.y) <= 300
		if not overlap:
			break
	while true:
		tree3.global_position.x = random_numb.randi_range(-545, 550)
		tree3.global_position.y = random_numb.randi_range(-2100, -680)
		var overlap1 = abs(tree1.global_position.x - tree3.global_position.x) <= 300 and abs(tree1.global_position.y - tree3.global_position.y) <= 300
		var overlap2 = abs(tree2.global_position.x - tree3.global_position.x) <= 300 and abs(tree2.global_position.y - tree3.global_position.y) <= 300
		if not overlap1 and not overlap2:
			break
	add_child(tree1)
	add_child(tree2)
	add_child(tree3)
	
	
func _physics_process(delta):
	scroll_accelerate()
	
	if GameManager.lives == 2:
		heart3.hide()
	if GameManager.lives == 1:
		heart3.hide()
		heart2.hide()
	if GameManager.lives == 0:
		heart3.hide()
		heart2.hide()
		heart1.hide()
		ground_layer.autoscroll.y = 0

	
