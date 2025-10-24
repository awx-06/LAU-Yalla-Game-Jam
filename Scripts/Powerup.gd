extends Area2D

@export var powerup_type: String = "bomb_no_cooldown"
@export var duration: float = 5.0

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
	var player = area.get_parent()
	if player.is_in_group("PLAYER"):
		# Block pickup while aberration/invincibility is active
		if player.is_invincible:
			print("Player invincible (aberration) – ignoring powerup pickup.")
			return
		print("Powerup collected: ", powerup_type)
		player.give_powerup(powerup_type, duration)
		queue_free()
