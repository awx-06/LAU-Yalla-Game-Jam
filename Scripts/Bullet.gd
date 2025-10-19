extends Area2D

const BASE_SPEED = 500

var dir = Vector2(1, 0)
var speed = BASE_SPEED
var is_player_bullet = false  # True if shot by player, false if shot by enemy

# Called when the node enters the scene tree for the first time.
func _ready():
	# Connect the area_entered signal to handle collisions (only if not already connected)
	if not area_entered.is_connected(_on_area_entered):
		area_entered.connect(_on_area_entered)
	if not body_entered.is_connected(_on_body_entered):
		body_entered.connect(_on_body_entered)
	
	# Enable monitoring for both areas and bodies
	monitoring = true
	monitorable = false  # Bullets don't need to be detected by other things

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta):
	self.position += dir * speed * delta
	
	# Check if bullet is out of bounds and remove it
	var viewport_size = get_viewport().get_visible_rect().size
	if position.x < 0 or position.x > viewport_size.x or position.y < 0 or position.y > viewport_size.y:
		queue_free()

func _on_area_entered(area):
	# Player bullets damage enemies (enemies are Area2D)
	if is_player_bullet and area.is_in_group("ENEMIES"):
		# Damage the enemy
		area.take_damage()
		
		# Destroy the bullet
		queue_free()

func _on_body_entered(body):
	# Enemy bullets damage player (player is CharacterBody2D)
	if not is_player_bullet and body.is_in_group("PLAYER"):
		# Damage the player
		body.take_damage()
		# Destroy the bullet
		queue_free()
