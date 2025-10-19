extends Node

# AudioManager singleton for centralized sound management
# Maps sound file names to AudioStreamPlayer nodes

var audio_players = {}
var music_player: AudioStreamPlayer

func _ready():
	# Preload all sound effects from the sfx folder
	load_sound_effects()
	# Setup music player
	setup_music_player()

func load_sound_effects():
	# Define sound file mappings
	var sound_files = {
		"player_shot": "res://Audio/sfx/Player_shot.wav",
		"player_bomb": "res://Audio/sfx/Player_bomb.wav", 
		"player_laser": "res://Audio/sfx/Player_laser.wav",
		"player_doubleshot": "res://Audio/sfx/Player_doubleshot.wav",
		"player_hurt": "res://Audio/sfx/playerHurt.wav",
		"player_death": "res://Audio/sfx/playerDeath.wav",
		"police_gunshot": "res://Audio/sfx/Police_gunshot.wav",
		"police_death": "res://Audio/sfx/Police_death_1.wav"
	}
	
	# Create AudioStreamPlayer for each sound
	for sound_name in sound_files:
		var audio_player = AudioStreamPlayer.new()
		audio_player.stream = load(sound_files[sound_name])
		audio_player.volume_db = 0.0
		audio_player.pitch_scale = 1.0
		add_child(audio_player)
		audio_players[sound_name] = audio_player

func play_sound(sound_name: String, volume_db: float = 0.0, pitch_scale: float = 1.0):
	"""Play a sound effect by name"""
	if audio_players.has(sound_name):
		var player = audio_players[sound_name]
		player.volume_db = volume_db
		player.pitch_scale = pitch_scale
		player.play()
	else:
		print("Warning: Sound '", sound_name, "' not found!")

func play_player_shot():
	play_sound("player_shot", -15.0)

func play_player_bomb():
	play_sound("player_bomb", -12.0)

func play_player_laser():
	play_sound("player_laser", -10.0)

func play_player_doubleshot():
	play_sound("player_doubleshot", -14.0)

func play_player_hurt():
	play_sound("player_hurt", -10.0)

func play_player_death():
	play_sound("player_death", -8.0)

func play_police_gunshot():
	play_sound("police_gunshot", -12.0)

func play_police_death():
	play_sound("police_death", -10.0)

func setup_music_player():
	# Create music player for background music
	music_player = AudioStreamPlayer.new()
	music_player.volume_db = -2.0  # Lower volume for background music
	music_player.autoplay = false
	add_child(music_player)

func play_background_music():
	"""Play the main background music"""
	if music_player:
		music_player.stream = load("res://Audio/Music/I still got ptsd from neon white 2.wav")
		music_player.play()

func stop_background_music():
	"""Stop the background music"""
	if music_player:
		music_player.stop()

func set_music_volume(volume_db: float):
	"""Set the volume of background music"""
	if music_player:
		music_player.volume_db = volume_db
