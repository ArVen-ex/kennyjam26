extends Control



func _on_play_button_pressed() -> void:
	get_tree().change_scene_to_file("res://Scenes/sea.tscn")



func _on_settings_button_pressed() -> void:
	get_tree().change_scene_to_file("res://Scenes/settings.tscn")
