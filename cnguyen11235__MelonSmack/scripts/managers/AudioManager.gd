extends Node

# Audio manager for handling sound effects and music
var audio_enabled: bool = true
var music_volume: float = 0.7
var sfx_volume: float = 0.8

var music_player: AudioStreamPlayer
var sfx_players: Array = []

func _ready():
	_setup_audio_players()

func _setup_audio_players():
	# Music player
	music_player = AudioStreamPlayer.new()
	music_player.bus = "Music"
	add_child(music_player)
	
	# SFX players pool
	for i in range(8):
		var sfx_player = AudioStreamPlayer.new()
		sfx_player.bus = "SFX"
		sfx_players.append(sfx_player)
		add_child(sfx_player)

func play_sfx(sound_name: String):
	if not audio_enabled:
		return
	
	# Find available SFX player
	for player in sfx_players:
		if not player.playing:
			var sound_path = "res://audio/sfx/" + sound_name + ".ogg"
			if ResourceLoader.exists(sound_path):
				player.stream = load(sound_path)
				player.volume_db = linear_to_db(sfx_volume)
				player.play()
			break

func play_music(music_name: String, loop: bool = true):
	if not audio_enabled:
		return
	
	var music_path = "res://audio/music/" + music_name + ".ogg"
	if ResourceLoader.exists(music_path):
		music_player.stream = load(music_path)
		music_player.volume_db = linear_to_db(music_volume)
		if loop and music_player.stream:
			music_player.stream.loop = true
		music_player.play()

func stop_music():
	music_player.stop()

func set_music_volume(volume: float):
	music_volume = clamp(volume, 0.0, 1.0)
	music_player.volume_db = linear_to_db(music_volume)

func set_sfx_volume(volume: float):
	sfx_volume = clamp(volume, 0.0, 1.0)

func toggle_audio():
	audio_enabled = not audio_enabled
	if not audio_enabled:
		stop_music()
		for player in sfx_players:
			player.stop()

# Predefined sound effects for game events
func play_money_sound():
	play_sfx("coin")

func play_success_sound():
	play_sfx("success")

func play_error_sound():
	play_sfx("error")

func play_notification_sound():
	play_sfx("notification")

func play_phase_transition_sound():
	play_sfx("phase_transition")