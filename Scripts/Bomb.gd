extends Area2D

@export var explosion_radius: float = 100.0
@export var explosion_delay: float = 5.0  # Time before explosion
@export var damage: float = 50.0
@export var speed: float = 300.0  # Slower than bullets
@export var max_distance: float = 960.0  # Shorter range than bullets

var has_exploded = false
var dir = Vector2(0, -1)  # Shoot upward like bullets
var distance_traveled = 0.0

# Called when the node enters the scene tree for the first time.
func _ready():
	# Connect the area_entered signal to handle collisions
	if not area_entered.is_connected(_on_area_entered):
		area_entered.connect(_on_area_entered)
	
	# Enable monitoring for areas
	monitoring = true
	monitorable = false
	
	# Start explosion timer
	$Timer.wait_time = explosion_delay
	$Timer.start()

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta):
	# Move the bomb forward
	if not has_exploded:
		var movement = dir * speed * delta
		position += movement
		distance_traveled += movement.length()
		
		# Explode if we've traveled max distance
		if distance_traveled >= max_distance:
			explode()
		
		# Explode if bomb goes off-screen
		var viewport_size = get_viewport().get_visible_rect().size
		if position.x < 0 or position.x > viewport_size.x or position.y < 0 or position.y > viewport_size.y:
			explode()

func _on_area_entered(area):
	if has_exploded:
		return
	
	# Check if collided with enemy
	if area.is_in_group("ENEMIES"):
		print("Bomb collided with enemy!")
		explode()

func _on_Timer_timeout():
	explode()

func explode():
	if has_exploded:
		return
	
	has_exploded = true
	print("BOMB EXPLODED!")
	
	# Show AOE visual indicator
	show_aoe_indicator()
	
	# Get all enemies in the explosion radius
	var enemies = get_tree().get_nodes_in_group("ENEMIES")
	for enemy in enemies:
		var distance = global_position.distance_to(enemy.global_position)
		if distance <= explosion_radius:
			print("Enemy hit by bomb explosion!")
			enemy.take_damage()
	
	# Destroy the bomb after a short delay to show the AOE
	$DestroyTimer.wait_time = 0.3
	$DestroyTimer.start()

func show_aoe_indicator():
	# Create a visual circle to show the explosion radius
	var circle = CircleShape2D.new()
	circle.radius = explosion_radius
	
	# Create a collision shape for the visual
	var collision_shape = CollisionShape2D.new()
	collision_shape.shape = circle
	collision_shape.position = Vector2.ZERO
	
	# Create a visual representation
	var visual = ColorRect.new()
	visual.size = Vector2(explosion_radius * 2, explosion_radius * 2)
	visual.position = Vector2(-explosion_radius, -explosion_radius)
	visual.color = Color(1, 0, 0, 0.3)  # Semi-transparent red
	
	# Add to scene
	add_child(collision_shape)
	add_child(visual)
	
	# Remove the visual after a short time
	var timer = Timer.new()
	timer.wait_time = 0.3
	timer.one_shot = true
	timer.timeout.connect(func(): visual.queue_free())
	add_child(timer)
	timer.start()

func _on_DestroyTimer_timeout():
	queue_free()
