extends Control

func _ready():
	process_mode = Node.PROCESS_MODE_WHEN_PAUSED
	$"VBoxContainer/Resume".pressed.connect(_on_resume)
	$"VBoxContainer/Main Menu".pressed.connect(_on_main_menu)

func _on_resume():
	get_tree().paused = false
	visible = false

func _on_main_menu():
	get_tree().paused = false
	get_tree().change_scene_to_file("res://scenes/MainMenu.tscn")
