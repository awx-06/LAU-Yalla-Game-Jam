extends Area2D

@export var powerup_type: String = "bomb_no_cooldown"
@export var duration: float = 5.0



# Called when the node enters the scene tree for the first time.
func _ready():
	# Connect the area_entered signal to handle collisions
	if not area_entered.is_connected(_on_area_entered):
		area_entered.connect(_on_area_entered)
	
	# Enable monitoring for areas
	monitoring = true
	monitorable = true

func _process(delta: float) -> void:
	self.position.y += 200 * delta

func _on_area_entered(area):
	print("Powerup hit area: ", area.name, " Parent: ", area.get_parent().name, " Groups: ", area.get_parent().get_groups())
	# Check if player picked up the powerup
	if area.get_parent().is_in_group("PLAYER"):
		print("Powerup collected: ", powerup_type)
		# Give powerup to player
		area.get_parent().give_powerup(powerup_type, duration)
		
		# Remove the powerup
		queue_free()
