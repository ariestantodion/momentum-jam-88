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

# Momentum tuning (placeholders)
@export var momentum_max: float = 100.0
@export var momentum_min: float = 0.0
@export var momentum_drain_rate: float = 5.0 # per second

@export var momentum_loss_on_hit: float = 25.0
@export var momentum_gain_near_miss: float = 5.0

# World Speed Logic
@export var base_scroll_speed: float = 300.0
@export var min_scroll_speed: float = 100.0

func get_world_scroll_speed() -> float:
	if momentum_max <= 0.0:
		return min_scroll_speed

	var t := momentum / momentum_max
	var speed := base_scroll_speed * t
	return max(speed, min_scroll_speed)

# Scoring System
@export var distance_multiplier: float = 1.0

func _update_distance(delta: float) -> void:
	var speed := get_world_scroll_speed()
	distance += speed * delta * distance_multiplier
	

# Temporary Debug
func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		match event.keycode:
			KEY_G:
				end_game()
			KEY_H:
				on_player_hit()
			KEY_M:
				on_near_miss()

func _ready() -> void:
	# Boot into START; Main will listen and load correct scene.
	_set_state(GameState.START)
	request_scene.emit("start")

func _process(delta: float) -> void:
	if state != GameState.PLAYING:
		return

	_apply_momentum_drain(delta)
	_update_distance(delta)
	
func _apply_momentum_drain(delta: float) -> void:
	momentum -= momentum_drain_rate * delta
	momentum = clamp(momentum, momentum_min, momentum_max)

func _set_state(new_state: int) -> void:
	if state == new_state:
		return
	state = new_state
	state_changed.emit(state)
	
func on_player_hit() -> void:
	momentum -= momentum_loss_on_hit
	momentum = clamp(momentum, momentum_min, momentum_max)

	lose_life()

func lose_life() -> void:
	lives -= 1
	lives = max(lives, 0)

	if lives <= 0:
		end_game()

func on_near_miss() -> void:
	momentum += momentum_gain_near_miss
	momentum = clamp(momentum, momentum_min, momentum_max)

func start_game() -> void:
	# Reset placeholder values for a clean run
	momentum = 50.0
	lives = 3
	distance = 0.0

	_set_state(GameState.PLAYING)
	request_scene.emit("gameplay")

func end_game() -> void:
	_set_state(GameState.GAME_OVER)
	request_scene.emit("gameover")

func restart_game() -> void:
	# For now: same as start_game
	start_game()
