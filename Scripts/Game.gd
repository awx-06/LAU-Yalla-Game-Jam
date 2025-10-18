extends Node2D

const ENEMY_BASE_COUNT = 20
const BASE_Y_OFFSET = 300
const BASE_X_OFFSET = 70
const DEFAULT_SPEED = 3

var enemy_scene = load("res://Scenes/Enemy.tscn")
var bomb_powerup_scene = load("res://Scenes/Powerup.tscn")
var double_shot_powerup_scene = load("res://Scenes/DoubleShotPowerup.tscn")
var laser_powerup_scene = load("res://Scenes/LaserPowerup.tscn")
var time_freeze_powerup_scene = load("res://Scenes/TimeFreezePowerup.tscn")
var powerup_spawn_timer = 0.0
var powerup_spawn_interval = 8.0  # Spawn powerup every 8 seconds
var expected_powerup = 10
var enemy_count = ENEMY_BASE_COUNT
var enemy_list = []

# Wave system variables
var current_wave = 1
var wave_label
var enemies_alive = 0
var wave_cooldown = 0.0
var wave_cooldown_duration = 1.0  # 1 second cooldown between waves

var x_offset = BASE_X_OFFSET
var y_offset = BASE_Y_OFFSET

# Called when the node enters the scene tree for the first time.
func _ready():
	Input.set_mouse_mode(Input.MOUSE_MODE_HIDDEN)
	
	# Create wave display label
	create_wave_label()
	
	# Spawn first wave
	spawn_wave()

func _process(delta):
	# Spawn powerups periodically
	powerup_spawn_timer += delta
	
	# Update wave cooldown
	if wave_cooldown > 0:
		wave_cooldown -= delta
	
	# Check if all enemies are defeated - simplified condition
	if enemies_alive <= 0 and wave_cooldown <= 0:
		print("All enemies defeated! Spawning next wave...")
		spawn_next_wave()

func animate_to_position(enemy, new_position, speed):
	var tween = get_tree().create_tween()
	tween.tween_property(enemy, "position", new_position, speed)

func seek_enemy_position(enemy):
	var screen_limit = get_viewport_rect().size.x
	if(x_offset >= screen_limit):
		x_offset = 20
		y_offset -= 40
	var new_position = Vector2(x_offset, y_offset)
	x_offset += 80
	animate_to_position(enemy, new_position, DEFAULT_SPEED)

func spawn_powerup(spawn_position):
	# Randomly choose between all four powerup types
	var powerup_scene_to_use
	var powerup_type
	
	var rand = randf()
	if rand < 0.25:  # 25% chance for bomb
		powerup_scene_to_use = bomb_powerup_scene
		powerup_type = "bomb_no_cooldown"
	elif rand < 0.5:  # 25% chance for double shot
		powerup_scene_to_use = double_shot_powerup_scene
		powerup_type = "double_shot"
	elif rand < 0.75:  # 25% chance for laser
		powerup_scene_to_use = laser_powerup_scene
		powerup_type = "laser"
	else:  # 25% chance for time freeze
		powerup_scene_to_use = time_freeze_powerup_scene
		powerup_type = "time_freeze"
	
	var powerup = powerup_scene_to_use.instantiate()
	# Set the powerup type
	powerup.powerup_type = powerup_type
	powerup.duration = 5.0  # 5 seconds duration
	
	# Spawn powerup at random position
	#var viewport_size = get_viewport().get_visible_rect().size
	powerup.position = spawn_position
	add_child(powerup)

# Wave system functions
func create_wave_label():
	wave_label = Label.new()
	wave_label.text = "Wave: " + str(current_wave)
	wave_label.add_theme_font_size_override("font_size", 32)
	wave_label.modulate = Color(1, 1, 0)  # Yellow color
	wave_label.position = Vector2(20, 60)  # Below health label
	wave_label.z_index = 100
	add_child(wave_label)

func spawn_wave():
	# Clear existing enemies
	enemy_list.clear()
	
	# Reset formation position
	x_offset = BASE_X_OFFSET
	y_offset = BASE_Y_OFFSET
	
	# Random enemy count for this wave (increases with wave number)
	var min_enemies = 8 + (current_wave * 1)
	var max_enemies = 12 + (current_wave * 2)
	enemy_count = randi_range(min_enemies, max_enemies)
	enemies_alive = enemy_count
	
	print("Spawning Wave ", current_wave, " with ", enemy_count, " enemies")
	
	# Spawn enemies
	for i in range(enemy_count):
		var enemy = enemy_scene.instantiate()
		enemy.position = enemy.get_random_spawn_position()
		add_child(enemy)
		seek_enemy_position(enemy)
		enemy_list.append(enemy)
	
	# Update wave display
	if wave_label:
		wave_label.text = "Wave: " + str(current_wave)

func spawn_next_wave():
	current_wave += 1
	wave_cooldown = wave_cooldown_duration  # Set cooldown to prevent multiple waves
	spawn_wave()

func enemy_died():
	enemies_alive -= 1
	print("Enemy died! Enemies remaining: ", enemies_alive)
