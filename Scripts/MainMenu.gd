extends Control

@onready var main_menu := $VBoxContainer
@onready var settings_panel := $SettingsPanel
@onready var volume_slider := $SettingsPanel/VBoxContainer/VolumeSlider

func _ready():
	# main menu buttons
	$"VBoxContainer/Play".pressed.connect(_on_play_pressed)
	$"VBoxContainer/Settings".pressed.connect(_on_settings_pressed)
	$"VBoxContainer/Quit".pressed.connect(_on_quit_pressed)

	# settings buttons
	$"SettingsPanel/Back".pressed.connect(_on_back_pressed)
	volume_slider.value_changed.connect(_on_volume_changed)

	# initialize slider to current volume (0–1)
	volume_slider.value = db_to_linear(AudioServer.get_bus_volume_db(0)) * 100.0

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
