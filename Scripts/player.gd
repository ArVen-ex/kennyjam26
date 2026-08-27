extends CharacterBody2D 

signal died(survival_time)

var speed = 500
@onready var chomp_sound = $ChompSound
@onready var damage_sound = $DamageSound
@onready var grow_particles = $GrowParticles
@onready var shrink_particles = $ShrinkParticles
@export var min_scale: float = 0.4
@export var max_scale: float = 3.0
@export var scale_increment: float = 0.15

var score: int = 5 
var click_pos = Vector2()
var survival_time: float = 0.0
var target_color: String = "red" 
var is_dead: bool = false

func _ready() -> void:
	click_pos = global_position 
	
	$PenaltyTimer.timeout.connect(_on_penalty_timer_timeout)
	$MouthArea.area_entered.connect(_on_mouth_area_entered)
	update_size()

func _process(delta: float) -> void:
	if is_dead: return
	survival_time += delta

func _physics_process(delta):
	if is_dead: return
	
	if Input.is_action_just_pressed("click"):
		click_pos = get_global_mouse_position()

	if global_position.distance_to(click_pos) > 10.0:
		var direction = global_position.direction_to(click_pos)
		velocity = direction * speed
		
		if direction.x > 0:
			$Sprite2D.flip_h = false
		elif direction.x < 0:
			$Sprite2D.flip_h = true
			
	else:
		velocity = Vector2.ZERO
		
	move_and_slide()

func _on_mouth_area_entered(area: Area2D) -> void:
	if is_dead: return
	
	if area.is_in_group("food_fish"):
		if area.fish_color == target_color:
			score += 1 
			grow_particles.restart()
			chomp_sound.play()
		else:
			score -= 1 
			shrink_particles.restart()
			damage_sound.play()
		
		area.queue_free() 
		update_size()
		check_death()

func _on_penalty_timer_timeout() -> void:
	print("Timer fired! Score was: ", score) # ADD THIS
	if is_dead: return
	score -= 1 
	update_size()
	check_death()

func update_size() -> void:
	var new_size = min_scale + (max(0, score) * scale_increment)
	var final_scale = clamp(new_size,min_scale, max_scale)
	var new_scale_vector = Vector2(final_scale, final_scale)
	var tween = create_tween()
	tween.tween_property(self, "scale", new_scale_vector, 0.3)\
		.set_trans(Tween.TRANS_BACK)\
		.set_ease(Tween.EASE_OUT)

func check_death() -> void:
	if score <= 0 and not is_dead:
		is_dead = true
		set_process(false) 
		set_physics_process(false) 
		hide() 
		$PenaltyTimer.stop()
		Global.update_best_time(survival_time)
		died.emit(survival_time) 
		print("Run ended! Survived for: ", survival_time, " seconds")
