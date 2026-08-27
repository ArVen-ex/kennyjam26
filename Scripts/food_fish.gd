extends Area2D

@export var fish_color: String = "red" 

@onready var animated_sprite = $AnimatedSprite2D

func _ready() -> void:
	# This automatically plays the animation matching the string (e.g., "blue")
	animated_sprite.play(fish_color)
