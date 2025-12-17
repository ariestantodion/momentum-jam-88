#GameManager.gd
extends Node

signal state_changed(new_state: int)
signal request_scene(scene_id: String) # "start", "gameplay", "gameover"

enum GameState { START, PLAYING, GAME_OVER }

var state: int = GameState.START

# --------------------
# Core Runtime State
# --------------------
var momentum: float = 50.0
var lives: int = 3
var distance: float = 0.0
var elapsed_play_time: float = 0.0
var is_invulnerable: bool = false

# --------------------
# Momentum Tuning
# --------------------
@export var momentum_max: float = 100.0
@export var momentum_min: float = 0.0
@export var momentum_drain_rate: float = 5.0

@export var momentum_loss_on_hit: float = 25.0
@export var momentum_gain_near_miss: float = 5.0

# --------------------
# Handling Feel
# --------------------
@export var handling_min: float = 0.4   # sluggish, drifty
@export var handling_max: float = 1.2   # tight, responsive

# --------------------
# World Speed
# --------------------
@export var base_scroll_speed: float = 300.0
@export var min_scroll_speed: float = 100.0
@export var max_scroll_speed: float = 600.0

# --------------------
# Difficulty Scaling
# --------------------
@export var difficulty_ramp_rate: float = 0.02
var difficulty_scroll_bonus: float = 0.0

# --------------------
# Scoring
# --------------------
@export var distance_multiplier: float = 1.0

# --------------------
# Hit Invulnerability
# --------------------
@export var hit_invulnerability_time: float = 0.75

# ====================
# Engine Hooks
# ====================

func _ready() -> void:
	_set_state(GameState.START)
	request_scene.emit("start")

func _process(delta: float) -> void:
	if state != GameState.PLAYING:
		return

	elapsed_play_time += delta
	_apply_momentum_drain(delta)
	_update_difficulty(delta)
	_update_distance(delta)

# --------------------
# Debug Inputs (TEMP)
# --------------------
func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		match event.keycode:
			KEY_G:
				end_game()
			KEY_H:
				on_player_hit()
			KEY_M:
				on_near_miss()

# ====================
# Momentum Logic
# ====================

func _apply_momentum_drain(delta: float) -> void:
	momentum -= momentum_drain_rate * delta
	momentum = clamp(momentum, momentum_min, momentum_max)

func on_near_miss() -> void:
	momentum = clamp(momentum + momentum_gain_near_miss, momentum_min, momentum_max)

func get_momentum_ratio() -> float:
	if momentum_max <= 0.0:
		return 0.0
	return clamp(momentum / momentum_max, 0.0, 1.0)

# ====================
# Handling & Speed
# ====================

func get_handling_multiplier() -> float:
	return lerp(handling_min, handling_max, get_momentum_ratio())

func get_world_scroll_speed() -> float:
	var target_speed: float = base_scroll_speed + difficulty_scroll_bonus
	var speed: float = lerp(min_scroll_speed, target_speed, get_momentum_ratio())
	return clamp(speed, min_scroll_speed, max_scroll_speed)

# ====================
# Difficulty & Score
# ====================

func _update_difficulty(delta: float) -> void:
	difficulty_scroll_bonus += difficulty_ramp_rate * delta
	difficulty_scroll_bonus = min(difficulty_scroll_bonus, max_scroll_speed)

func _update_distance(delta: float) -> void:
	distance += get_world_scroll_speed() * delta * distance_multiplier

# ====================
# Damage & Death
# ====================

func on_player_hit() -> void:
	if is_invulnerable:
		return

	is_invulnerable = true
	momentum = clamp(momentum - momentum_loss_on_hit, momentum_min, momentum_max)
	lose_life()
	_start_invulnerability_timer()

func _start_invulnerability_timer() -> void:
	await get_tree().create_timer(hit_invulnerability_time).timeout
	is_invulnerable = false

func lose_life() -> void:
	lives -= 1
	lives = max(lives, 0)

	if lives <= 0:
		end_game()

# ====================
# State Transitions
# ====================

func start_game() -> void:
	momentum = 50.0
	lives = 3
	distance = 0.0
	elapsed_play_time = 0.0
	difficulty_scroll_bonus = 0.0
	is_invulnerable = false

	_set_state(GameState.PLAYING)
	request_scene.emit("gameplay")

func end_game() -> void:
	_set_state(GameState.GAME_OVER)
	request_scene.emit("gameover")

func restart_game() -> void:
	start_game()

func _set_state(new_state: int) -> void:
	if state == new_state:
		return
	state = new_state
	state_changed.emit(state)
