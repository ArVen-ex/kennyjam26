extends Node

# This variable is what you reference as global.music_volume
var music_volume: float = 1.0
var sfx_volume: float = 1.0
var last_survival_time: float = 0.0
var best_time : float = 0.0

func _ready() -> void:
	if has_node("/root/Bgm"):
		Bgm.update_volume(music_volume)
	
func update_best_time(current_time: float):
	last_survival_time = current_time
	if current_time > best_time:
		best_time = current_time
