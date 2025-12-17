#Main.gd
extends Node

@onready var scene_root: Node = $SceneRoot
var current_scene: Node = null

const START_SCENE := preload("res://scenes/UI/StartScreen.tscn")
const GAMEPLAY_SCENE := preload("res://scenes/gameplay/Gameplay.tscn")
const GAMEOVER_SCENE := preload("res://scenes/UI/GameOverScreen.tscn")

func _ready() -> void:
	GameManager.request_scene.connect(_on_request_scene)

	# If GameManager already emitted in _ready, this ensures we still show something:
	_on_request_scene("start")

func _on_request_scene(scene_id: String) -> void:
	var packed: PackedScene
	match scene_id:
		"start":
			packed = START_SCENE
		"gameplay":
			packed = GAMEPLAY_SCENE
		"gameover":
			packed = GAMEOVER_SCENE
		_:
			push_warning("Unknown scene_id: %s" % scene_id)
			return

	if current_scene:
		current_scene.queue_free()
		current_scene = null

	current_scene = packed.instantiate()
	scene_root.add_child(current_scene)
