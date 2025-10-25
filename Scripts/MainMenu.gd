extends Control

@onready var main_menu := $VBoxContainer
@onready var settings_panel := $SettingsPanel
@onready var volume_slider := $SettingsPanel/VBoxContainer/VolumeSlider

func _ready():
	# main menu buttons
	$"VBoxContainer/Play".pressed.connect(_on_play_pressed)
	$"VBoxContainer/Settings".pressed.connect(_on_settings_pressed)
	$"VBoxContainer/Quit".pressed.connect(_on_quit_pressed)

	Input.set_mouse_mode(Input.MOUSE_MODE_CONFINED)
	# settings buttons
	$"SettingsPanel/Back".pressed.connect(_on_back_pressed)
	volume_slider.value_changed.connect(_on_volume_changed)

	# initialize slider to current volume (0–1)
	volume_slider.value = db_to_linear(AudioServer.get_bus_volume_db(0)) * 100.0

func _process(delta):
	# Handle fullscreen toggle for MainMenu
	if Input.is_action_just_pressed("ui_fullscreen_toggle"):
		print("MainMenu: F11 pressed!")
		toggle_fullscreen()

func _on_play_pressed():
	get_tree().change_scene_to_file("res://Scenes/CG.tscn")
	# get_tree().change_scene_to_file("res://Scenes/Game.tscn")

func _on_settings_pressed():
	main_menu.visible = false
	settings_panel.visible = true

func _on_back_pressed():
	settings_panel.visible = false
	main_menu.visible = true

func _on_quit_pressed():
	get_tree().quit()

func _on_volume_changed(value):
	# value expected 0–100
	var linear = value / 100.0
	var db = linear_to_db(linear)
	AudioServer.set_bus_volume_db(0, db)

# Fullscreen system with black edges for MainMenu
var is_fullscreen = false
var side_panels = []
var FIXED_WIDTH = 720
var FIXED_HEIGHT = 960

func toggle_fullscreen():
	"""Toggle fullscreen with black edge panels"""
	is_fullscreen = !is_fullscreen
	print("MainMenu: Toggling fullscreen to: ", is_fullscreen)
	
	if is_fullscreen:
		print("MainMenu: Setting fullscreen...")
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
		# Add black edge panels after a short delay
		await get_tree().process_frame
		create_black_edge_panels()
		print("MainMenu: Fullscreen with black edges set!")
	else:
		print("MainMenu: Setting windowed...")
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
		# Remove black edge panels
		remove_black_edge_panels()
		print("MainMenu: Windowed set!")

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
