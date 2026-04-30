extends Control

func _ready():
	# Check if save file exists to enable/disable load button
	var load_button = $VBoxContainer/ButtonsContainer/LoadGameButton
	load_button.disabled = not DataManager.has_save_file()

func _on_new_game_button_pressed():
	print("Starting new game...")
	get_tree().change_scene_to_file("res://scenes/GameMain.tscn")

func _on_load_game_button_pressed():
	print("Loading game...")
	if DataManager.load_game():
		get_tree().change_scene_to_file("res://scenes/GameMain.tscn")
	else:
		print("Failed to load game")

func _on_settings_button_pressed():
	print("Opening settings...")
	# TODO: Implement settings menu

func _on_quit_button_pressed():
	print("Quitting game...")
	get_tree().quit()
