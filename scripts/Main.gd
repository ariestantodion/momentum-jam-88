#Main.gd
extends Node
# --------------------
# Temporary Gameplay UI (Day 4 scaffolding)
# --------------------
const GAMEPLAY_UI_PATH := "res://scenes/UI/GameplayUI.tscn"
var gameplay_ui: Node = null

# --------------------
# Scene swapping
# --------------------
@onready var scene_root: Node = $SceneRoot
var current_scene: Node = null

const START_SCENE_PATH := "res://scenes/UI/StartScreen.tscn"
const GAMEPLAY_SCENE_PATH := "res://scenes/gameplay/Gameplay.tscn"
const GAMEOVER_SCENE_PATH := "res://scenes/UI/GameOverScreen.tscn"

func _ready() -> void:
	GameManager.request_scene.connect(_on_request_scene)
	_on_request_scene("start")

func _on_request_scene(scene_id: String) -> void:
	var packed: PackedScene = null

	# --- Always clean up temporary GameplayUI first ---
	if gameplay_ui:
		gameplay_ui.queue_free()
		gameplay_ui = null

	match scene_id:
		"start":
			packed = load(START_SCENE_PATH)

		"gameplay":
			# Gameplay scene may or may not exist yet
			if ResourceLoader.exists(GAMEPLAY_SCENE_PATH):
				packed = load(GAMEPLAY_SCENE_PATH)
			else:
				packed = null  # This is OK for now

			# TEMP: Attach GameplayUI during PLAYING
			if ResourceLoader.exists(GAMEPLAY_UI_PATH):
				gameplay_ui = load(GAMEPLAY_UI_PATH).instantiate()
				scene_root.add_child(gameplay_ui)

		"gameover":
			packed = load(GAMEOVER_SCENE_PATH)

		_:
			push_warning("Unknown scene_id: %s" % scene_id)
			return

	# --- Swap main scene if one exists ---
	if current_scene:
		current_scene.queue_free()
		current_scene = null

	if packed:
		current_scene = packed.instantiate()
		scene_root.add_child(current_scene)
