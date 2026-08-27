extends Control

@onready var music_slider = $VBoxContainer/MusicSlider

func _ready() -> void:
	# Set the sliders to match the currently saved volume when opening the menu
	music_slider.value = Global.music_volume

func _on_music_slider_value_changed(value: float) -> void:
	Global.music_volume = value
	Bgm.update_volume(value)

func _on_settings_button_pressed() -> void:
	get_tree().change_scene_to_file("res://Scenes/main_menu.tscn")
