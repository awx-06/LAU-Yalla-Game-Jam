extends Area2D

@export var shoot_interval: float = 2.0  # Exportable variable for shoot interval in seconds
@onready var game: Node2D = $".."



var bullet_scene = load("res://Scenes/Bullet.tscn")
var is_freezed = false;
var enemy_count = 0

func _ready():
	$Timer.set_wait_time(shoot_interval)
	$Timer.start()


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta):
	pass  # Enemy no longer rotates
	
func spawn_bullets():
	# Shoot 1 bullet in front of the enemy
	var bullet = bullet_scene.instantiate()
	bullet.position = self.position
	bullet.rotation = self.rotation
	bullet.dir = Vector2(0, 1)  # Shoot forward (downward in screen space)
	bullet.is_player_bullet = false  # Mark as enemy bullet
	enemy_count += 1
	
	get_parent().add_child(bullet)



func _on_Timer_timeout():
	if !is_freezed:
		spawn_bullets()

func take_damage():
	# Handle enemy taking damage
	print("ENEMY TOOK DAMAGE")
	if randf() <= (game.expected_powerup / max(enemy_count, 1)):
		game.spawn_powerup(self.position)
	# Destroy the enemy when hit
	queue_free()
