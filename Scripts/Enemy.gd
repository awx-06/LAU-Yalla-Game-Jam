extends Area2D

const SPEED = 200
const ENEMY_BASE_COUNT = 2
@export var shoot_interval: float = 2.0  # Exportable variable for shoot interval in seconds
@onready var game: Node2D = $".."
@onready var player: CharacterBody2D = $"../Player"

var enemy_scene = load("res://Scenes/Enemy.tscn")
var bullet_scene = load("res://Scenes/Bullet.tscn")
var is_freezed = false;
var enemy_count = ENEMY_BASE_COUNT
var enemy_list = []

func _ready():
	$Timer.set_wait_time(shoot_interval)
	$Timer.start()
	for i in range(enemy_count):
		print("enemy spawned")
		var enemy = enemy_scene.instantiate()
		enemy.position = get_random_spawn_position()
		#enemy.position = Vector2(300, 300)
		enemy_list.append(enemy)
		get_parent().add_child(enemy)


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta):
	for enemy in enemy_list:
		var direction = (player.position - enemy.position).normalized()
		enemy.position += direction * SPEED * delta
		print(enemy.position)

func get_random_spawn_position():
	var screen_size = get_viewport_rect().size
	var side = randi() % 3  # 0 = top, 1 = right, 2 = left
	var pos = Vector2.ZERO
	
	match side:
		0:  # Top
			pos.x = randf_range(0, screen_size.x)
			pos.y = -50  # above the screen
		1:  # Right
			pos.x = screen_size.x + 50  # right outside
			pos.y = randf_range(0, screen_size.y)
		2:  # Left
			pos.x = -50  # left outside
			pos.y = randf_range(0, screen_size.y)
	return pos

func spawn_bullets():
	# Shoot 1 bullet in front of the enemy
	var bullet = bullet_scene.instantiate()
	bullet.position = self.position
	bullet.rotation = self.rotation
	bullet.dir = Vector2(0, 1)  # Shoot forward (downward in screen space)
	bullet.is_player_bullet = false  # Mark as enemy bullet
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
