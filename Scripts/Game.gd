extends Node2D

const ENEMY_BASE_COUNT = 20
const BASE_Y_OFFSET = 300
const BASE_X_OFFSET = 70
const DEFAULT_SPEED = 3

@onready var player: CharacterBody2D = $Player

var enemy_scene = load("res://Scenes/Enemy.tscn")
var bomb_powerup_scene = load("res://Scenes/Powerup.tscn")
var double_shot_powerup_scene = load("res://Scenes/DoubleShotPowerup.tscn")
var laser_powerup_scene = load("res://Scenes/LaserPowerup.tscn")
var time_freeze_powerup_scene = load("res://Scenes/TimeFreezePowerup.tscn")
var powerup_spawn_timer = 0.0
var powerup_spawn_interval = 8.0  # Spawn powerup every 8 seconds
var expected_powerup = 20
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

# Aberration system
var aberration_material: ShaderMaterial
var aberration_timer = 0.0

var withraw_timer = 0.0

# Fullscreen system with black edges
var is_fullscreen = false
var side_panels = []
var FIXED_WIDTH = 720
var FIXED_HEIGHT = 960

# Called when the node enters the scene tree for the first time.
func _ready():
	Input.set_mouse_mode(Input.MOUSE_MODE_CONFINED_HIDDEN)
	
	# Start background music
	AudioManager.play_background_music()
	
	# Setup aberration system
	setup_aberration_system()
	
	# Create wave display label
	create_wave_label()
	
	# Spawn first wave
	spawn_wave()
	

func _process(delta):
	# Handle fullscreen toggle
	if Input.is_action_just_pressed("ui_fullscreen_toggle"):
		print("Game: F11 pressed!")
		toggle_fullscreen()
	
	# Spawn powerups periodically
	powerup_spawn_timer += delta
	
	# Update wave cooldown
	if wave_cooldown > 0:
		wave_cooldown -= delta
	
	# Update aberration effect
	if aberration_timer > 0:
		aberration_timer -= delta
		if aberration_timer <= 0:
			reset_aberration()
			start_withdraw()
	
	# Update withdraw effect
	if withraw_timer > 0:
		withraw_timer -= delta
		if withraw_timer <= 0:
			reset_withdraw()
	
	# Check if all enemies are defeated - simplified condition
	if enemies_alive <= 0 and wave_cooldown <= 0:
		print("All enemies defeated! Spawning next wave...")
		# Check if powerup freeze is activated
		if not player.time_freeze_active:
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
	#Set the powerup sprite
	var powerup_sprite = load("res://Art/" + powerup.powerup_type + ".png")
	powerup.get_node("Sprite2D").texture = powerup_sprite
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
	wave_label.z_index = 100
	
	# Center the label properly
	var screen_size = get_viewport_rect().size
	wave_label.position = Vector2(
		screen_size.x / 2 - 100,  # Center horizontally (subtract half label width)
		60  # Distance from top
	)
	
	add_child(wave_label)

func spawn_wave():
	# Clear existing enemies
	enemy_list.clear()
	
	# Reset formation position
	x_offset = BASE_X_OFFSET
	y_offset = BASE_Y_OFFSET
	
	#random enemy count for wave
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

func setup_aberration_system():
	"""Setup the aberration shader material"""
	# Find the ColorRect node called "filter" that has the shader
	var color_rect = get_node_or_null("filter")
	if color_rect and color_rect.material:
		aberration_material = color_rect.material as ShaderMaterial
		print("Aberration system setup complete!")
		print("Found filter node: ", color_rect.name)
	else:
		print("Could not find filter node or material!")

func set_max_aberration():
	"""Set aberration to maximum value"""
	if aberration_material:
		aberration_material.set_shader_parameter("aberration", 1.0)  # Max aberration
		
		# Get aberration duration from Player's invincibility duration
		var player = get_node_or_null("Player")
		var aberration_duration = 2.0  # Default fallback
		if player and player.has_method("get") and player.get("invincibility_duration"):
			aberration_duration = player.invincibility_duration
		
		aberration_timer = aberration_duration
		print("Max aberration activated for ", aberration_duration, " seconds!")

func reset_aberration():
	"""Reset aberration to normal value"""
	player.total_powerups_collected = 0
	get_node("Aberationbar10").z_index = 99
	if aberration_material:
		aberration_material.set_shader_parameter("aberration", 0.03)  # Normal aberration
		print("Aberration reset to normal (0.03)!")
	else:
		print("No aberration material found to reset!")

func check_aberration_powerup(powerup_count: int):
	"""Check if player should get aberration powerup (multiples of 10)"""
	if powerup_count > 0 and powerup_count % 10 == 0:
		# Give aberration ready powerup
		var player = get_node_or_null("Player")
		if player:
			player.active_powerups["aberration_ready"] = true
			print("Aberration powerup ready! Press SPACE to activate!")

#Withdraw System functions
func start_withdraw():
	get_node("Aberationbar0").z_index = 100
	get_node("BaldiHead0").z_index = 100
	get_node("BaldiHead2").z_index = 99
	player.withdraw_active = true
	withraw_timer = 5

func reset_withdraw():
	Input.warp_mouse(player.position)
	player.withdraw_active = false
	withraw_timer = 0

# Fullscreen with black edges
func toggle_fullscreen():
	is_fullscreen = !is_fullscreen
	print("Game: Toggling fullscreen to: ", is_fullscreen)
	
	if is_fullscreen:
		print("Game: Setting fullscreen...")
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
		await get_tree().process_frame
		create_black_edge_panels()
		
		# 🖱️ Confine mouse inside the game screen (invisible)
		Input.set_mouse_mode(Input.MOUSE_MODE_CONFINED_HIDDEN)
		
		print("Game: Fullscreen with black edges set and mouse confined!")
	else:
		print("Game: Setting windowed...")
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
		remove_black_edge_panels()
		
		# 🖱️ Restore normal mouse for menus or windowed mode
		Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
		
		print("Game: Windowed set and mouse visible.")


func create_black_edge_panels():
	"""Create black panels on the left and right sides in fullscreen"""
	# Clear existing panels
	remove_black_edge_panels()
	
	# Get screen size
	var screen_size = DisplayServer.screen_get_size()
	
	# Calculate scaling to maintain aspect ratio
	var scale_x = screen_size.x / float(FIXED_WIDTH)
	var scale_y = screen_size.y / float(FIXED_HEIGHT)
	var scale = min(scale_x, scale_y)
	
	# Calculate the actual game area size
	var game_width = FIXED_WIDTH * scale
	var game_height = FIXED_HEIGHT * scale
	
	# Calculate offsets to center the game area
	var offset_x = (screen_size.x - game_width) / 2
	var offset_y = (screen_size.y - game_height) / 2
	
	# Create left side black panel
	if offset_x > 0:
		var left_panel = ColorRect.new()
		left_panel.color = Color.BLACK
		left_panel.position = Vector2(0, offset_y)
		left_panel.size = Vector2(offset_x, game_height)
		left_panel.z_index = -1000
		add_child(left_panel)
		side_panels.append(left_panel)
	
	# Create right side black panel
	if offset_x + game_width < screen_size.x:
		var right_panel = ColorRect.new()
		right_panel.color = Color.BLACK
		right_panel.position = Vector2(offset_x + game_width, offset_y)
		right_panel.size = Vector2(screen_size.x - offset_x - game_width, game_height)
		right_panel.z_index = -1000
		add_child(right_panel)
		side_panels.append(right_panel)

func remove_black_edge_panels():
	"""Remove all black edge panels"""
	for panel in side_panels:
		if is_instance_valid(panel):
			panel.queue_free()
	side_panels.clear()
	
