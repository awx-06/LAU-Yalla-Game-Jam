extends Node

@onready var pause_menu = $"../PauseLayer/PauseMenu"
@onready var mainMenuScene = preload("res://Scenes/MainMenu.tscn")

func _ready():
	process_mode = Node.PROCESS_MODE_ALWAYS
	pause_menu.process_mode = Node.PROCESS_MODE_WHEN_PAUSED
	pause_menu.visible = false

	# Connect signals from PauseMenu
	pause_menu.resume_pressed.connect(_on_resume)
	pause_menu.main_menu_pressed.connect(_on_main_menu)

func _unhandled_input(event):
	# Block pause key if player is in Game Over
	var player = get_tree().current_scene.get_node_or_null("Player")
	if player and player.game_over_active:
		return
	
	if event.is_action_pressed("pause"):
		toggle_pause()

func toggle_pause():
	var tree = get_tree()

	if not tree.paused:
		pause_menu.visible = true
		tree.paused = true
		Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
	else:
		tree.paused = false
		pause_menu.visible = false
		Input.set_mouse_mode(Input.MOUSE_MODE_HIDDEN)

func _on_resume():
	var tree = get_tree()
	tree.paused = false
	pause_menu.visible = false
	Input.set_mouse_mode(Input.MOUSE_MODE_HIDDEN)

func _on_main_menu():
	var tree = get_tree()
	tree.paused = false
	pause_menu.visible = false
	Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
	get_tree().change_scene_to_packed(mainMenuScene)
