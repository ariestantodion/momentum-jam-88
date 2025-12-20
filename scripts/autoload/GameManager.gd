# GameManager.gd
extends Node

# ====================
# Signals (Day 4 contracts)
# ====================
signal state_changed(new_state: int)
signal request_scene(scene_id: String)

signal momentum_changed(value: float)
signal lives_changed(value: int)
signal distance_changed(value: float)
signal restart_requested

# ====================
# Game State
# ====================
enum GameState { START, PLAYING, GAME_OVER }
var state: int = GameState.START

# ====================
# Core Runtime State
# ====================
var momentum: float = 50.0
var lives: int = 3
var distance: float = 0.0
var elapsed_play_time: float = 0.0
var is_invulnerable: bool = false
var damage_effect = false

# ====================
# Debug
# ====================
@export var debug_enabled: bool = true

# ====================
# Momentum Tuning
# ====================
@export var momentum_max: float = 100.0
@export var momentum_min: float = 0.0
@export var momentum_drain_rate: float = 4.0
@export var momentum_loss_on_hit: float = 25.0
@export var momentum_gain_near_miss: float = 5.0

# ====================
# Handling Feel
# ====================
@export var handling_min: float = 0.4
@export var handling_max: float = 1.2

# ====================
# World Speed & Difficulty
# ====================
@export var base_scroll_speed: float = 50.0
@export var min_scroll_speed: float = 50.0
@export var max_scroll_speed: float = 1000.0
@export var speed_curve_power: float = 1.25

# ====================
# Difficulty Scaling
# ====================
@export var difficulty_ramp_rate: float = 0.02
var difficulty_scroll_bonus: float = 0.0

# ====================
# Scoring
# ====================
@export var distance_multiplier: float = 0.03

# ====================
# Hit Invulnerability
# ====================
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

# ====================
# Debug Inputs (GATED)
# ====================
func _unhandled_input(event: InputEvent) -> void:
	if not debug_enabled:
		return

	if event is InputEventKey and event.pressed and not event.echo:
		match event.keycode:
			KEY_G:
				end_game()
			KEY_H:
				on_player_hit()
			KEY_M:
				on_near_miss()

# ====================
# Momentum Logic (Single Source of Truth)
# ====================
func _apply_momentum_drain(delta: float) -> void:
	add_momentum(-momentum_drain_rate * delta)

func on_near_miss() -> void:
	if state != GameState.PLAYING:
		return
	add_momentum(momentum_gain_near_miss)

func add_momentum(amount: float) -> void:
	var old: float = momentum
	momentum = clamp(momentum + amount, momentum_min, momentum_max)
	if momentum != old:
		momentum_changed.emit(momentum)

func get_momentum_ratio() -> float:
	if momentum_max <= 0.0:
		return 0.0
	return clamp(momentum / momentum_max, 0.0, 1.0)

# ====================
# Handling & World Speed
# ====================
func get_handling_multiplier() -> float:
	return lerp(handling_min, handling_max, get_momentum_ratio())

func get_world_scroll_speed() -> float:
	var t := pow(get_momentum_ratio(), speed_curve_power)
	var target_speed: float = base_scroll_speed + difficulty_scroll_bonus
	var speed: float = lerp(min_scroll_speed, target_speed, t)
	return clamp(speed, min_scroll_speed, max_scroll_speed)

# ====================
# Difficulty & Distance
# ====================
func _update_difficulty(delta: float) -> void:
	difficulty_scroll_bonus = min(
		difficulty_scroll_bonus + difficulty_ramp_rate * delta,
		max_scroll_speed
	)

func _update_distance(delta: float) -> void:
	distance += get_world_scroll_speed() * delta * distance_multiplier
	distance_changed.emit(distance)

# ====================
# Damage & Death
# ====================
func on_player_hit() -> void:
	if state != GameState.PLAYING:
		return
	if is_invulnerable:
		return

	is_invulnerable = true
	add_momentum(-momentum_loss_on_hit)
	lose_life()
	_start_invulnerability_timer()

func _start_invulnerability_timer() -> void:
	await get_tree().create_timer(hit_invulnerability_time).timeout
	is_invulnerable = false

func lose_life() -> void:
	lives = max(lives - 1, 0)
	lives_changed.emit(lives)

	if lives <= 0:
		end_game()

# ====================
# State Transitions
# ====================
func start_game() -> void:
	if state == GameState.PLAYING:
		return

	momentum = 50.0
	lives = 3
	distance = 0.0
	elapsed_play_time = 0.0
	difficulty_scroll_bonus = 0.0
	is_invulnerable = false

	momentum_changed.emit(momentum)
	lives_changed.emit(lives)
	distance_changed.emit(distance)

	_set_state(GameState.PLAYING)
	request_scene.emit("gameplay")

func end_game() -> void:
	if state == GameState.GAME_OVER:
		return

	_set_state(GameState.GAME_OVER)
	request_scene.emit("gameover")

func restart_game() -> void:
	if state == GameState.PLAYING:
		return

	restart_requested.emit()
	start_game()

func _set_state(new_state: int) -> void:
	if state == new_state:
		return

	state = new_state
	state_changed.emit(state)
