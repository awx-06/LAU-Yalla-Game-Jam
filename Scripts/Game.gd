extends Node2D

@onready var pause_menu = $PauseLayer/PauseMenu

var bomb_powerup_scene = load("res://Scenes/Powerup.tscn")
var double_shot_powerup_scene = load("res://Scenes/DoubleShotPowerup.tscn")
var laser_powerup_scene = load("res://Scenes/LaserPowerup.tscn")
var time_freeze_powerup_scene = load("res://Scenes/TimeFreezePowerup.tscn")
var powerup_spawn_timer = 0.0
var powerup_spawn_interval = 8.0  # Spawn powerup every 8 seconds

# Called when the node enters the scene tree for the first time.
func _ready():
	Input.set_mouse_mode(Input.MOUSE_MODE_HIDDEN)
	pause_menu.process_mode = Node.PROCESS_MODE_WHEN_PAUSED
	pause_menu.get_parent().process_mode = Node.PROCESS_MODE_ALWAYS
	pause_menu.visible = false


func _process(delta):
	# Spawn powerups periodically
	powerup_spawn_timer += delta
	if powerup_spawn_timer >= powerup_spawn_interval:
		spawn_powerup()
		powerup_spawn_timer = 0.0

func spawn_powerup():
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
	var viewport_size = get_viewport().get_visible_rect().size
	powerup.position = Vector2(
		randf_range(50, viewport_size.x - 50),
		randf_range(50, viewport_size.y - 50)
	)
	add_child(powerup)

func _unhandled_input(event):
	if event.is_action_pressed("pause"):
		toggle_pause()

func toggle_pause():
	var tree = get_tree()

	if not tree.paused:
		# --- Pausing the game ---
		pause_menu.visible = true
		tree.paused = true
		Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)  # show cursor
	else:
		# --- Resuming the game ---
		tree.paused = false
		pause_menu.visible = false
		Input.set_mouse_mode(Input.MOUSE_MODE_HIDDEN)   # hide cursor
