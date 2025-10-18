extends Node2D

const ENEMY_BASE_COUNT = 20
const BASE_Y_OFFSET = 200
const BASE_X_OFFSET = 20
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

var x_offset = BASE_X_OFFSET
var y_offset = BASE_Y_OFFSET

# Called when the node enters the scene tree for the first time.
func _ready():
	Input.set_mouse_mode(Input.MOUSE_MODE_HIDDEN)
	for i in range(enemy_count):
		print("enemy spawned")
		var enemy = enemy_scene.instantiate()
		enemy.position = enemy.get_random_spawn_position()
		add_child(enemy)
		seek_enemy_position(enemy)
		enemy_list.append(enemy)

func _process(delta):
	# Spawn powerups periodically
	powerup_spawn_timer += delta

func animate_to_position(enemy, new_position, speed):
	var tween = get_tree().create_tween()
	tween.tween_property(enemy, "position", new_position, speed)

func seek_enemy_position(enemy):
	var screen_limit = get_viewport_rect().size.x
	if(x_offset >= screen_limit):
		x_offset = 20
		y_offset -= 40
	var new_position = Vector2(x_offset, y_offset)
	x_offset += 40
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
