extends Control

signal resume_pressed
signal main_menu_pressed

func _ready():
	process_mode = Node.PROCESS_MODE_WHEN_PAUSED
	$"VBoxContainer/Resume".pressed.connect(func(): emit_signal("resume_pressed"))
	$"VBoxContainer/Main Menu".pressed.connect(func(): emit_signal("main_menu_pressed"))
