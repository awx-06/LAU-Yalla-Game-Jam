extends Node2D


@onready var mainMenuScene = preload("res://Scenes/MainMenu.tscn")

var motion = Vector2()
var bullet_scene = load("res://Scenes/Bullet.tscn")
var bomb_scene = load("res://Scenes/Bomb.tscn")
var shoot_cooldown = 0.0
var shoot_delay = 0.1  # 100ms cooldown between shots
var shoot_debuff_delay = 0.5
var bomb_cooldown = 0.0
var bomb_delay = 5.0  # 5 second cooldown between bombs
var screen_limit;
var aberration_label: Label

# Powerup system
var active_powerups = {}
var powerup_timers = {}
var double_shot_count = 0
var max_double_shot = 8

# Laser system
var laser_cooldown = 0.0
var laser_delay = 2.0  # 2 second cooldown between laser shots

# Time freeze system
var time_freeze_active = false
var frozen_objects = []

var health = 5

#Withdraw System
var withdraw_active = false
var delayed_speed = 0.8

# Invincibility system
@export var invincibility_duration: float = 3.0  # Duration of invincibility in seconds
var is_invincible = false
var invincibility_timer = 0.0

# Powerup counter for aberration system
var total_powerups_collected = 0

# Called when the node enters the scene tree for the first time.
var health_label

var game_over_active = false

func _ready():
	# Create a health label at the top-left corner
	health_label = Label.new()
	health_label.text = "Health: " + str(health)
	health_label.add_theme_font_size_override("font_size", 32)
	health_label.modulate = Color(1, 0, 0)
	health_label.position = Vector2(20, 20)
	health_label.z_index = 100

	# Add to UI layer if it exists, otherwise to current scene
	var ui = get_tree().current_scene.get_node_or_null("Scenes")
	if ui:
		ui.add_child(health_label)
	else:
		get_tree().current_scene.add_child(health_label)
	screen_limit = get_viewport_rect().size
	pass # Replace with function body.

func _process(delta):
	var mouse_position = get_global_mouse_position()
	
	# Update invincibility timer
	if is_invincible:
		invincibility_timer -= delta
		if invincibility_timer <= 0:
			is_invincible = false
			print("Invincibility ended!")
	
	# Constrain mouse position to screen bounds
	var constrained_mouse_x = clamp(mouse_position.x, 0, screen_limit.x)
	var constrained_mouse_y = clamp(mouse_position.y, screen_limit.y * 2/3, screen_limit.y)
	
	# Mouse warping disabled to prevent mouse getting stuck
	# if mouse_position.x != constrained_mouse_x or mouse_position.y != constrained_mouse_y:
	#	Input.warp_mouse(Vector2(constrained_mouse_x, constrained_mouse_y))
	var constrained_mouse_pos = Vector2(constrained_mouse_x, constrained_mouse_y)
	
	#Slow mouse if withdraw active
	if withdraw_active:
		var follow_speed = delayed_speed
		self.position = self.position.lerp(constrained_mouse_pos, delta * follow_speed)
	else:
		# Set player position to the constrained mouse position
		self.position = Vector2(constrained_mouse_x, constrained_mouse_y)
	
	# Update shoot cooldown
	if shoot_cooldown > 0:
		shoot_cooldown -= delta
	
	# Update bomb cooldown
	if bomb_cooldown > 0:
		bomb_cooldown -= delta
	
	# Update laser cooldown
	if laser_cooldown > 0:
		laser_cooldown -= delta
	
	#Stop laser if withdraw active
	if not withdraw_active:
		# Auto-shoot lasers if powerup is active
		if active_powerups.has("laser") and laser_cooldown <= 0:
			shoot_lasers()
	
	# Handle left click shooting
	if Input.is_action_just_pressed("left_click") and shoot_cooldown <= 0:
		shoot()
	
	#Stop bombs if withdraw active
	if not withdraw_active:
		# Handle right click bomb (check if bomb cooldown is disabled by powerup)
		var can_shoot_bomb = bomb_cooldown <= 0 or active_powerups.has("bomb_no_cooldown")
		if Input.is_action_just_pressed("right_click") and can_shoot_bomb:
			shoot_bomb()
	
	# Handle space bar for aberration effect
	if Input.is_action_just_pressed("ui_accept"):
		print("SPACE pressed! Aberration ready: ", active_powerups.has("aberration_ready"))
		if active_powerups.has("aberration_ready"):
			trigger_aberration_effect()
			# Remove label
			if aberration_label:
				aberration_label.queue_free()
				aberration_label = null
			
		else:
			print("No aberration powerup ready. Total collected: ", total_powerups_collected)

func shoot():
	# Determine how many bullets to shoot (doubles each time)
	var bullets_to_shoot = 1
	if active_powerups.has("double_shot"):
		bullets_to_shoot = min(pow(2, double_shot_count), max_double_shot)
	
	# Play appropriate sound effect
	if bullets_to_shoot > 1:
		AudioManager.play_player_doubleshot()
	else:
		AudioManager.play_player_shot()
	
	# Shoot the determined number of bullets simultaneously
	for i in range(bullets_to_shoot):
		var bullet = bullet_scene.instantiate()
		
		# Spread bullets slightly so they're visible
		var offset = Vector2(0, 0)
		if bullets_to_shoot > 1:
			var spread = 20.0  # Distance between bullets
			var start_offset = -(bullets_to_shoot - 1) * spread / 2.0
			offset.x = start_offset + i * spread
		
		bullet.position = self.position + offset
		
		# Shoot vertically upward
		bullet.dir = Vector2(0, -1)  # Upward direction
		
		
		# Mark as player bullet
		bullet.is_player_bullet = true
		
		# Add bullet to the scene
		get_parent().add_child(bullet)
	
	# Reset cooldown
	if not withdraw_active:
		shoot_cooldown = shoot_delay
	else:
		shoot_cooldown = shoot_debuff_delay #Debuff if withdraw active

func shoot_bomb():
	# Play bomb sound effect
	AudioManager.play_player_bomb()
	
	var bomb = bomb_scene.instantiate()
	bomb.position = self.position
	
	# Add bomb to the scene
	get_parent().add_child(bomb)
	
	# Reset bomb cooldown
	bomb_cooldown = bomb_delay
	print("Bomb launched!")

func shoot_lasers():
	print("LASERS FIRED!")
	
	# Play laser sound effect
	AudioManager.play_player_laser()
	
	# Get all enemies
	var enemies = get_tree().get_nodes_in_group("ENEMIES")
	
	# Shoot two lasers - one left, one right
	var laser_positions = [
		Vector2(self.position.x - 12.5, self.position.y),  # Left laser
		Vector2(self.position.x + 12.5, self.position.y)   # Right laser
	]
	
	for laser_pos in laser_positions:
		# Find enemies in the laser's path (vertical line)
		for enemy in enemies:
			var distance = abs(enemy.global_position.x - laser_pos.x)
			if distance <= 15:  # Within laser width
				print("Enemy hit by laser!")
				enemy.take_damage()
		
		# Create visual laser effect
		create_laser_visual(laser_pos)
	
	# Reset laser cooldown
	laser_cooldown = laser_delay

func create_laser_visual(pos: Vector2):
	# Create a visual laser line
	var laser = ColorRect.new()
	laser.size = Vector2(10, get_viewport().get_visible_rect().size.y)
	laser.position = Vector2(pos.x+5, self.position.y)  # Center the laser
	laser.rotation = deg_to_rad(180)
	laser.color = Color(1, 0, 1, 0.8)  # Magenta laser
	laser.z_index = 10  # Make sure it's visible
	
	# Add to scene
	get_parent().add_child(laser)
	
	# Remove after short time
	var timer = Timer.new()
	timer.wait_time = 0.2
	timer.one_shot = true
	timer.timeout.connect(func(): laser.queue_free())
	add_child(timer)
	timer.start()

func activate_time_freeze():
	if not time_freeze_active:
		# Create visual effect
		create_time_freeze_visual()
	print("TIME FREEZE ACTIVATED!")
	time_freeze_active = true
	
	# Get the main scene node
	var main_scene = get_tree().current_scene
	
	# Freeze all enemies
	var enemies = get_tree().get_nodes_in_group("ENEMIES")
	print("Found ", enemies.size(), " enemies to freeze")
	for enemy in enemies:
		print("Freezing enemy: ", enemy.name)
		enemy.set_process(false)
		enemy.set_physics_process(false)
		enemy.is_freezed = true
		frozen_objects.append(enemy)
	
	# Freeze all bullets by finding them in the scene
	var all_nodes = main_scene.get_children()
	var bullets_frozen = 0
	for node in all_nodes:
		# Check if it's a bullet (has the Bullet script)
		if node.get_script() and node.get_script().get_path().ends_with("Bullet.gd"):
			if not node.is_player_bullet:
				print("Freezing bullet: ", node.name)
				node.set_process(false)
				node.set_physics_process(false)
				frozen_objects.append(node)
				bullets_frozen += 1
	
	print("Froze ", bullets_frozen, " enemy bullets")
	print("Total frozen objects: ", frozen_objects.size())
	
	

func deactivate_time_freeze():
	print("TIME FREEZE DEACTIVATED!")
	time_freeze_active = false
	
	# Unfreeze all objects
	print("Unfreezing ", frozen_objects.size(), " objects")
	for obj in frozen_objects:
		if obj:
			print("Unfreezing: ", obj.name)
			obj.set_process(true)
			obj.set_physics_process(true)
			if obj.get_script() and obj.get_script().get_path().ends_with("Enemy.gd"):
				obj.is_freezed = false
	frozen_objects.clear()

func freeze_object(obj):
	print("Freezing object: ", obj.name, " Type: ", obj.get_class())
	if obj.has_method("set_process"):
		obj.set_process(false)
		print("  - Disabled _process")
	if obj.has_method("set_physics_process"):
		obj.set_physics_process(false)
		print("  - Disabled _physics_process")
	if obj:
		obj.is_freezed = true
	
	# Store the object for later unfreezing
	frozen_objects.append(obj)

func unfreeze_object(obj):
	print("Unfreezing object: ", obj.name)
	if obj.has_method("set_process"):
		obj.set_process(true)
		print("  - Enabled _process")
	if obj.has_method("set_physics_process"):
		obj.set_physics_process(true)
		print("  - Enabled _physics_process")
	if obj:
		obj.is_freezed = false

func create_time_freeze_visual():
	# Create a screen overlay effect
	var overlay = ColorRect.new()
	overlay.size = get_viewport().get_visible_rect().size
	overlay.position = Vector2.ZERO
	overlay.color = Color(0, 0.5, 1, 0.3)  # Blue tint
	overlay.z_index = 100  # Make sure it's on top
	
	# Add to scene
	get_parent().add_child(overlay)
	
	# Remove after powerup duration
	var timer = Timer.new()
	timer.wait_time = 5.0  # Match powerup duration
	timer.one_shot = true
	timer.timeout.connect(func(): overlay.queue_free())
	add_child(timer)
	timer.start()

func give_powerup(powerup_type: String, duration: float):
	print("Powerup received: ", powerup_type, " for ", duration, " seconds")
	get_parent().get_node(powerup_type + "_cooldown").get_node("AnimationPlayer").play("cooldown")
	# Increment total powerup counter
	if total_powerups_collected != 10:
		get_parent().get_node("Aberationbar"+str(total_powerups_collected)).z_index = 99
		total_powerups_collected += 1
		if total_powerups_collected < 5:
			get_parent().get_node("BaldiHead2").z_index = 99
			get_parent().get_node("BaldiHead0").z_index = 100
		elif total_powerups_collected < 10:
			get_parent().get_node("BaldiHead0").z_index = 99
			get_parent().get_node("BaldiHead1").z_index = 100
		else:
			get_parent().get_node("BaldiHead1").z_index = 99
			get_parent().get_node("BaldiHead2").z_index = 100
		get_parent().get_node("Aberationbar"+str(total_powerups_collected)).z_index = 100
		print("Total powerups collected: ", total_powerups_collected)
	
	# Check for aberration powerup (multiples of 10)
	if total_powerups_collected % 10 == 0:
		active_powerups["aberration_ready"] = true
		print("Aberration powerup ready! Press SPACE to activate!")
		
		# Create the flashing label
		if aberration_label == null:
			aberration_label = Label.new()
			aberration_label.text = "PRESS SPACE TO ACTIVATE!"
			aberration_label.add_theme_font_size_override("font_size", 28)
			aberration_label.modulate = Color(1, 1, 0)  # yellow
			aberration_label.anchor_left = 0.5
			aberration_label.anchor_top = 0.9
			aberration_label.anchor_right = 0.5
			aberration_label.anchor_bottom = 0.9
			aberration_label.position = get_viewport().get_visible_rect().size / 2 + Vector2(-170, 150)
			aberration_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			aberration_label.z_index = 100
			get_tree().current_scene.add_child(aberration_label)

			# Add flashing tween
			var tween := create_tween()
			tween.set_loops()  # infinite
			tween.tween_property(aberration_label, "modulate:a", 0.2, 0.5)
			tween.tween_property(aberration_label, "modulate:a", 1.0, 0.5)
	
	# Handle different powerup types
	if powerup_type == "double_shot":
		# Increase double shot count (up to max)
		double_shot_count = min(double_shot_count + 1, max_double_shot)
		var bullets_per_shot = min(pow(2, double_shot_count), max_double_shot)
		print("Double shot count: ", double_shot_count, " (", bullets_per_shot, " bullets per shot)")
		# Activate the powerup
		active_powerups[powerup_type] = true
	elif powerup_type == "time_freeze":
		print("TIME FREEZE POWERUP COLLECTED!")
		# Activate time freeze immediately
		activate_time_freeze()
		active_powerups[powerup_type] = true
	else:
		# Activate other powerups normally
		active_powerups[powerup_type] = true
	
	# Set up timer to remove powerup
	var timer = Timer.new()
	timer.wait_time = duration
	timer.one_shot = true
	timer.timeout.connect(func(): remove_powerup(powerup_type))
	add_child(timer)
	timer.start()
	
	# Store timer reference
	powerup_timers[powerup_type] = timer

func remove_powerup(powerup_type: String):
	print("Powerup expired: ", powerup_type)
	get_parent().get_node(powerup_type + "_cooldown").get_node("AnimationPlayer").play("RESET")
	active_powerups.erase(powerup_type)
	
	# Handle double shot count reset
	if powerup_type == "double_shot":
		double_shot_count = 0
		print("Double shot count reset to 0")
	elif powerup_type == "time_freeze":
		deactivate_time_freeze()
	
	if powerup_timers.has(powerup_type):
		powerup_timers[powerup_type].queue_free()
		powerup_timers.erase(powerup_type)

func take_damage():
	# Check if player is invincible
	if is_invincible:
		print("Player is invincible! Damage blocked!")
		return
	
	print("PLAYER TOOK DAMAGE")
	get_parent().get_node("Hpbar" + str(health)).z_index = 99
	if health > 0:
		health -= 1
	get_parent().get_node("Hpbar" + str(health)).z_index = 100
	print("Health remaining: ", health)

	# Play appropriate sound effect
	if health <= 0:
		AudioManager.play_player_death()
	else:
		AudioManager.play_player_hurt()

	# Update health display
	if health_label:
		health_label.text = "Health: " + str(health)

	if health <= 0:
		game_over()

func game_over():
	print("GAME OVER!")

	game_over_active = true
	
	# --- Container setup ---
	var game_over_container := VBoxContainer.new()
	game_over_container.anchor_left = 0.5
	game_over_container.anchor_top = 0.5
	game_over_container.anchor_right = 0.5
	game_over_container.anchor_bottom = 0.5
	game_over_container.position = get_viewport().get_visible_rect().size / 2
	game_over_container.grow_horizontal = Control.GROW_DIRECTION_BOTH
	game_over_container.grow_vertical = Control.GROW_DIRECTION_BOTH
	game_over_container.alignment = BoxContainer.ALIGNMENT_CENTER
	game_over_container.set_anchors_preset(Control.PRESET_CENTER)
	game_over_container.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	game_over_container.z_index = 100
	game_over_container.process_mode = Node.PROCESS_MODE_WHEN_PAUSED
	get_tree().current_scene.add_child(game_over_container)

		# --- Label ---
	
	# --- Texture Background ---
	var texture_rect = TextureRect.new()
	texture_rect.texture = load("res://Art/rectangle 2-06.png") # replace with your texture path
	texture_rect.stretch_mode = TextureRect.STRETCH_SCALE
	texture_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	texture_rect.custom_minimum_size = Vector2(300, 100)
	var rect_position = get_viewport().get_visible_rect().size / 2
	texture_rect.position = Vector2(rect_position.x - 150, rect_position.y)
	texture_rect.z_index = 50
	texture_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	#texture_rect.modulate = Color(1, 1, 1, 0.8)  # optional transparency
	texture_rect.process_mode = Node.PROCESS_MODE_WHEN_PAUSED
	get_parent().add_child(texture_rect)
	
	# --- Label ---
	var label = Label.new()
	label.text = "GAME OVER"
	label.add_theme_font_size_override("font_size", 64)
	label.modulate = Color(1, 0, 0)
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	game_over_container.add_child(label)

	# --- Buttons ---
	var restart_button = Button.new()
	restart_button.text = "Restart"
	restart_button.custom_minimum_size = Vector2(150, 40)
	restart_button.process_mode = Node.PROCESS_MODE_WHEN_PAUSED
	restart_button.custom_minimum_size = Vector2(180, 40)
	restart_button.add_theme_font_size_override("font_size", 24)
	restart_button.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	style_button(restart_button)
	game_over_container.add_child(restart_button)

	var exit_button = Button.new()
	exit_button.text = "Return to Main Menu"
	exit_button.custom_minimum_size = Vector2(150, 40)
	exit_button.process_mode = Node.PROCESS_MODE_WHEN_PAUSED
	exit_button.custom_minimum_size = Vector2(180, 40)
	exit_button.add_theme_font_size_override("font_size", 24)
	exit_button.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	style_button(exit_button)
	game_over_container.add_child(exit_button)

	# --- Signals ---
	restart_button.pressed.connect(func():
		game_over_active = false
		get_tree().paused = false

		# 🔧 Reset aberration & invincibility manually before reload
		is_invincible = false
		if "aberration_ready" in active_powerups:
			active_powerups.erase("aberration_ready")

		# Also reset shader effect if it’s active
		var game_scene = get_tree().current_scene
		if game_scene.has_method("reset_aberration"):
			game_scene.reset_aberration()

		# Reload cleanly
		get_tree().reload_current_scene()
	)

	exit_button.pressed.connect(func():
		game_over_active = false
		get_tree().paused = false
		get_tree().change_scene_to_packed(mainMenuScene)
	)

	# --- Pause after a small delay ---
	var pause_timer = Timer.new()
	pause_timer.wait_time = 0.3
	pause_timer.one_shot = true
	pause_timer.timeout.connect(func():
		get_tree().paused = true
		Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
	)
	get_tree().current_scene.add_child(pause_timer)
	pause_timer.start()

# --- Define a function to style buttons ---
func style_button(button: Button):
	var normal = StyleBoxEmpty.new()

	var hover = StyleBoxEmpty.new()

	var pressed = StyleBoxEmpty.new()

	var focus = StyleBoxEmpty.new()

	# Apply to button theme overrides
	button.add_theme_stylebox_override("normal", normal)
	button.add_theme_stylebox_override("hover", hover)
	button.add_theme_stylebox_override("pressed", pressed)
	button.add_theme_stylebox_override("focus", focus)

	# Optional text color overrides
	button.add_theme_color_override("font_color", Color.WHITE)
	button.add_theme_color_override("font_hover_color", Color("6dc9ff"))
	button.add_theme_color_override("font_pressed_color", Color("006e9d"))

func activate_invincibility():
	"""Activate invincibility for the set duration"""
	is_invincible = true
	invincibility_timer = invincibility_duration
	print("Invincibility activated for ", invincibility_duration, " seconds!")

func trigger_aberration_effect():
	"""Trigger the aberration effect and invincibility"""
	print("Should be max aberration!")
	
	# Activate invincibility
	activate_invincibility()
	
	# Trigger aberration effect in the game scene
	var game_scene = get_tree().current_scene
	if game_scene.has_method("set_max_aberration"):
		game_scene.set_max_aberration()
	
	# Remove the aberration ready powerup
	active_powerups.erase("aberration_ready")
	
func _unhandled_input(event):
	# Disable all keyboard inputs during Game Over
	if game_over_active and event is InputEventKey:
		return
