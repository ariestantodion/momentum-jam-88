#GameManager.gd
extends Node

signal state_changed(new_state: int)
signal request_scene(scene_id: String) # "start", "gameplay", "gameover"

enum GameState { START, PLAYING, GAME_OVER }

var state: int = GameState.START

# --- GLOBAL PLACEHOLDERS (NO TUNING TODAY) ---
var momentum: float = 50.0
var lives: int = 3
var distance: float = 0.0
var world_scroll_speed: float = 300.0

func _ready() -> void:
	# Boot into START; Main will listen and load correct scene.
	_set_state(GameState.START)
	request_scene.emit("start")

func _set_state(new_state: int) -> void:
	if state == new_state:
		return
	state = new_state
	state_changed.emit(state)

func start_game() -> void:
	# Reset placeholder values for a clean run
	momentum = 50.0
	lives = 3
	distance = 0.0
	world_scroll_speed = 300.0

	_set_state(GameState.PLAYING)
	request_scene.emit("gameplay")

func end_game() -> void:
	_set_state(GameState.GAME_OVER)
	request_scene.emit("gameover")

func restart_game() -> void:
	# For now: same as start_game
	start_game()

func _unhandled_input(event: InputEvent) -> void:
	# TEMP DEBUG: press G to force game over from anywhere
	if event.is_action_pressed("ui_cancel"): # ESC default
		pass
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_G:
			end_game()
