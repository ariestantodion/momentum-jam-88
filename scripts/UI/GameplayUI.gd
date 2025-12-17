#GameplayUI
extends Control

@onready var momentum_bar: ProgressBar = $MomentumBar
@onready var lives_label: Label = $LivesLabel
@onready var distance_label: Label = $DistanceLabel

func _ready() -> void:
	# Initial setup
	momentum_bar.min_value = GameManager.momentum_min
	momentum_bar.max_value = GameManager.momentum_max

func _process(_delta: float) -> void:
	# Real-time updates (temporary, safe)
	momentum_bar.value = clamp(
		GameManager.momentum,
		GameManager.momentum_min,
		GameManager.momentum_max
	)

	lives_label.text = "Lives: %d" % GameManager.lives
	distance_label.text = "Distance: %d" % int(GameManager.distance)
