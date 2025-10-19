extends Node2D

@export var scroll_speed: float = 100.0  # pixels per second
var sprites: Array = []

func _ready():
	sprites = []
	for child in get_children():
		# accept Sprite2D or Sprite nodes that have a texture
		if child.has_method("get_texture") or child.has_meta("texture"):
			sprites.append(child)
	if sprites.size() < 2:
		push_warning("You need at least two background sprites for infinite scrolling!")

func _process(delta):
	if get_tree().paused:
		return

	var screen_h = get_viewport_rect().size.y * 2.6

	# move each sprite down
	for sprite in sprites:
		sprite.position.y += scroll_speed * delta

	# find the smallest Y (top-most) among sprites
	var top_y = 1e9
	for s in sprites:
		if s.position.y < top_y:
			top_y = s.position.y

	# when a sprite moves completely below the screen, move it above the top-most sprite
	for sprite in sprites:
		var tex_h = 0
		# get texture height safely (works for Sprite2D / Sprite)
		if sprite.has_method("get_texture") and sprite.get_texture() != null:
			tex_h = sprite.get_texture().get_height()
		elif sprite.has_meta("texture") and sprite.get_meta("texture") != null:
			tex_h = sprite.get_meta("texture").get_height()
		else:
			# fallback: if the sprite has a collision or custom size, try a 'rect' property
			if sprite.has_method("get_size"):
				tex_h = sprite.get_size().y

		# If we couldn't find a texture height, skip repositioning to avoid weird results
		if tex_h <= 0:
			continue

		if sprite.position.y >= screen_h:
			# place it right above the currently top-most sprite
			sprite.position.y = top_y - tex_h
			# update top_y because this sprite is now the new top-most
			top_y = sprite.position.y
