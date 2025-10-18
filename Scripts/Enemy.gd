extends Area2D

const SPEED = 200
const BASE_Y_OFFSET = 200
const BASE_X_OFFSET = 20
const DEFAULT_SPEED = 0.01

@export var shoot_interval: float = 2.0  # Exportable variable for shoot interval in seconds
@onready var game: Node2D = $".."
@onready var player: CharacterBody2D = $"../Player"
@onready var sprite: Sprite2D = $Sprite2D

var enemy_scene = load("res://Scenes/Enemy.tscn")
var bullet_scene = load("res://Scenes/Bullet.tscn")
var is_freezed = false;
var x_offset = BASE_X_OFFSET
var y_offset = BASE_Y_OFFSET
var enemy_placed = 0
var enemy_position

func _ready():
	set_random_sprite()
	randomize()
	shoot_interval = randf_range(1.0, 3.0) #randomize shooting interval between 1.0 and 3.0 seconds
	$Timer.set_wait_time(shoot_interval)
	$Timer.start()


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta):
	pass

func set_random_sprite():
	if randi() % 2 == 0:
		sprite.texture = preload("res://Art/human cop.png")
	else:
		sprite.texture = preload("res://Art/police octopus.png")
	
func get_random_spawn_position():
	var screen_size = get_viewport_rect().size
	var side = randi() % 3  # 0 = top, 1 = right, 2 = left
	var pos = Vector2.ZERO
	
	match side:
		0:  # Top
			print("top")
			pos.x = randf_range(0, 800)
			pos.y = -50  # above the screen
		1:  # Right
			print("right")
			pos.x = 800  # right outside
			pos.y = randf_range(200, 0)
		2:  # Left
			print("left")
			pos.x = -50  # left outside
			pos.y = randf_range(200, 0)
	print(pos)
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
	print(randf())
	if randf() - 0.25 <= (game.expected_powerup / max(game.enemy_count, 1)):
		game.spawn_powerup(self.position)
	
	if game.has_method("enemy_died"):
		game.enemy_died()
	
	# Destroy the enemy when hit
	queue_free()
