extends Control

signal resume_pressed
signal main_menu_pressed

func _ready():
	process_mode = Node.PROCESS_MODE_WHEN_PAUSED
	$"Resume".pressed.connect(func(): emit_signal("resume_pressed"))
	$"Main Menu".pressed.connect(func(): emit_signal("main_menu_pressed"))
