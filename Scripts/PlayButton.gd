extends Button

func _ready():
	connect("mouse_entered", _on_hover)
	connect("mouse_exited", _on_hover_end)

	var tween := create_tween().set_loops()
	tween.tween_property(self, "modulate:a", 0.3, 0.6)
	tween.tween_property(self, "modulate:a", 1.0, 0.6)

func _on_hover():
	# Keep same modulate so hover doesn’t override theme
	self_modulate = Color(1, 1, 1)  

func _on_hover_end():
	self_modulate = Color(1, 1, 1)
