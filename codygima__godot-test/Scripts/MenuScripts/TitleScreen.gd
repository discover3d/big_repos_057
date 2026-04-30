extends Control

func _ready() -> void:
	# Allows arrow keys to be used for selecting buttons
	$MainMenu/MenuOptions/StartButton.grab_focus()

# Handles button events on Title Screen
func _on_start_button_pressed() -> void:
	GameManager.set_time_tracker(true)
	get_tree().change_scene_to_file("res://Scenes/Levels/Level_01.tscn")

func _on_high_scores_pressed() -> void:
	GameManager.set_time_tracker(false)
	get_tree().change_scene_to_file("res://Scenes/Menus/score_screen.tscn")

func _on_options_button_pressed() -> void:
	pass 

func _on_exit_button_pressed() -> void:
	get_tree().quit()


func _on_logout_button_pressed():
	Firebase.Auth.logout()
	get_tree().change_scene_to_file("res://Scenes/Menus/Authentication.tscn")
