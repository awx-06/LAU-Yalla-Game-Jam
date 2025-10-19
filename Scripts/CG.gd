extends Node2D

var sprites: Array
var current_index := 0  # start on sprite 2 (0-based index: 0=Sprite1, 1=Sprite2, 2=Sprite3)

func _ready():
	# Collect the sprite nodes
	sprites = [$"1", $"2", $"3"]
	_update_z_indexes()

func _input(event):
	if event is InputEventMouseButton and event.pressed:
		if event.button_index == MOUSE_BUTTON_LEFT:
			_next_sprite()
		elif event.button_index == MOUSE_BUTTON_RIGHT:
			_previous_sprite()

func _next_sprite():
	if current_index < sprites.size() - 1:
		current_index += 1
		_update_z_indexes()
	else:
		# If we’re on the last one (3), go to Game.tscn
		get_tree().change_scene_to_file("res://Scenes/Game.tscn")

func _previous_sprite():
	if current_index > 0:
		current_index -= 1
		_update_z_indexes()

func _update_z_indexes():
	for i in range(sprites.size()):
		sprites[i].z_index = i
	sprites[current_index].z_index = 10  # bring current one to front
