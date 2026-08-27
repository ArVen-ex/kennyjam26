extends Node2D

@export var food_fish_scene: PackedScene
@onready var notif_label = $UI/NotificationLabel
@onready var timer_tilemap = $UI/TimerTileMap
@onready var score_label = $UI/TimerLabel 
@onready var player = $Player
@onready var levelup_sound = $LevelUp
@onready var pause_overlay = $PauseOverlay
@onready var game_over_overlay = $GameOverOverlay
@onready var final_label = $GameOverOverlay/FinalLabel
@onready var pb_label = $GameOverOverlay/PBLabel

var colors: Array[String] = ["red", "blue", "green", "yellow"]

# Make sure your coordinates match your TileSet!
var number_tiles = {
	"0": Vector2i(6, 7), 
	"1": Vector2i(6, 6),
	"2": Vector2i(6, 5),
	"3": Vector2i(6, 4),
	"4": Vector2i(6, 3),
	"5": Vector2i(6, 2),
	"6": Vector2i(6, 1),
	"7": Vector2i(6, 0),
	"8": Vector2i(5, 11), # Example coordinate
	"9": Vector2i(5, 10), # Example coordinate
	":": Vector2i(6, 10),
	"." : Vector2i(6,8)    # Find a small dot or symbol tile to act as the colon!
}

var tile_source_id: int = 1 

func _ready() -> void:
	var spawn_timer = Timer.new()
	spawn_timer.wait_time = 1.5 
	spawn_timer.autostart = true
	spawn_timer.timeout.connect(_on_spawn_timer_timeout)
	add_child(spawn_timer)
	$GameOverOverlay.hide()
	
	player.died.connect(_on_player_died)
	var color_timer = Timer.new()
	color_timer.wait_time = 8.0 
	color_timer.autostart = true
	color_timer.timeout.connect(_change_target_color)
	add_child(color_timer)

func _process(_delta: float) -> void:
	if is_instance_valid(player) and not player.is_dead:
		var time = player.survival_time
		
		# Fixed the integer division warning here by using floor()
		var minutes = floor(time / 60.0) 
		var seconds = int(time) % 60
		var milliseconds = int((time - int(time)) * 100)
		
		var time_string = "%02d:%02d:%02d" % [minutes, seconds, milliseconds]
		
		# Safety check to prevent crashes if the label is missing
		
		timer_tilemap.clear() 
		
		for i in range(time_string.length()):
			# Renamed variable from 'char' to 'char_str' to fix the warning
			var char_str = time_string[i] 
			if number_tiles.has(char_str):
				var atlas_coord = number_tiles[char_str]
				timer_tilemap.set_cell(Vector2i(i, 0), tile_source_id, atlas_coord)

func _on_spawn_timer_timeout() -> void:
	if not is_instance_valid(player) or player.is_dead: return
	
	var new_fish = food_fish_scene.instantiate()
	new_fish.fish_color = colors.pick_random()
	
	var random_x = randf_range(50, 1500) 
	var random_y = randf_range(50, 800)
	new_fish.global_position = Vector2(random_x, random_y)
	
	add_child(new_fish)
func _change_target_color() -> void:
	if not is_instance_valid(player) or player.is_dead: return
	
	# 1. Pick a NEW color that isn't the current one
	var new_color = player.target_color
	while new_color == player.target_color:
		new_color = colors.pick_random()
		levelup_sound.play()
		
	player.target_color = new_color
	
	# 2. Show the alert text
	notif_label.text = "NEW TARGET:\n" + new_color.to_upper() + "!"
	
	# 3. Reset the label's color to fully visible (Alpha = 1.0)
	notif_label.modulate = Color(1, 1, 1, 1)
	
	# 4. Fade it out smoothly over 2 seconds (Alpha = 0.0)
	var tween = create_tween()
	tween.tween_property(notif_label, "modulate", Color(1, 1, 1, 0), 2.0)


func _on_main_menu_pressed() -> void:
	get_tree().paused = false
	get_tree().change_scene_to_file("res://Scenes/main_menu.tscn")


func _on_resume_button_pressed() -> void:
	pause_overlay.hide()
	get_tree().paused = false


func _on_pause_button_pressed() -> void:
	get_tree().paused = true
	pause_overlay.show()
	
func show_game_over():
	get_tree().paused = true
	$GameOverOverlay.show()
	
	
	# Display times
	final_label.text = "Final Time: " + format_time(Global.last_survival_time)
	pb_label.text = "PB Time: " + format_time(Global.best_time)

func format_time(time: float) -> String:
	var minutes = floor(time / 60.0)
	var seconds = int(time) % 60
	return "%02d:%02d" % [minutes, seconds]
func _on_player_died(_time: float)-> void:
	show_game_over()


func _on_restart_pressed() -> void:
	get_tree().paused = false
	get_tree().reload_current_scene()


func _on_main_menu_2_pressed() -> void:
	get_tree().paused = false
	get_tree().change_scene_to_file("res://Scenes/main_menu.tscn")
