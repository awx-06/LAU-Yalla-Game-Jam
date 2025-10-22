extends Node2D

# Fullscreen system with side images
var is_fullscreen = false
var side_images = []
var FIXED_WIDTH = 720
var FIXED_HEIGHT = 960

func _ready():
	# Set up initial state
	print("Fullscreen handler ready")

func _input(event):
	"""Handle input events"""
	if event.is_action_pressed("ui_fullscreen_toggle"):
		print("Fullscreen toggle detected in: ", get_tree().current_scene.name)
		toggle_fullscreen()

func toggle_fullscreen():
	"""Toggle fullscreen with side images"""
	is_fullscreen = !is_fullscreen
	print("Toggling fullscreen to: ", is_fullscreen)
	
	if is_fullscreen:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
		print("Set to fullscreen")
		# Add side images after a short delay to allow window resize
		await get_tree().process_frame
		create_side_images()
	else:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
		print("Set to windowed")
		# Remove side images
		remove_side_images()

func create_side_images():
	"""Create images on the left and right sides in fullscreen"""
	# Clear existing images
	remove_side_images()
	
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
	
	# Determine background color based on current scene
	var bg_color = get_background_color()
	
	# Create left side image
	if offset_x > 0:
		var left_image = ColorRect.new()
		left_image.color = bg_color
		left_image.position = Vector2(0, offset_y)
		left_image.size = Vector2(offset_x, game_height)
		left_image.z_index = -1000
		add_child(left_image)
		side_images.append(left_image)
	
	# Create right side image
	if offset_x + game_width < screen_size.x:
		var right_image = ColorRect.new()
		right_image.color = bg_color
		right_image.position = Vector2(offset_x + game_width, offset_y)
		right_image.size = Vector2(screen_size.x - offset_x - game_width, game_height)
		right_image.z_index = -1000
		add_child(right_image)
		side_images.append(right_image)

func remove_side_images():
	"""Remove all side images"""
	for image in side_images:
		if is_instance_valid(image):
			image.queue_free()
	side_images.clear()

func get_background_color() -> Color:
	"""Determine background color based on current scene"""
	var current_scene = get_tree().current_scene
	if current_scene:
		var scene_name = current_scene.scene_file_path
		if "MainMenu" in scene_name or "Menu" in scene_name:
			return Color.WHITE
		elif "Game" in scene_name:
			return Color.RED
	
	# Default to white if we can't determine the scene
	return Color.WHITE
