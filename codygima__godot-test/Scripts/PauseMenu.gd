extends Control
	
func _ready() -> void:
	var anim_player = get_node_or_null("../AnimationPlayer")  # Safely get the AnimationPlayer node
	if anim_player:
		anim_player.play("RESET")
	self.hide()  # Hide the pause menu when the game starts

# Helper functions
func resume():
	# Sets the game to resume and hides the pause menu
	get_tree().paused = false
	self.hide()  # Hide the pause menu
	var anim_player = get_node_or_null("../AnimationPlayer")
	if anim_player:
		anim_player.play_backwards("blur")


func pause():
	# Sets the game to pause and shows the pause menu
	get_tree().paused = true
	self.show()  # Show the pause menu
	var anim_player = get_node_or_null("../AnimationPlayer")
	if anim_player:
		anim_player.play("blur")
		
	self.show()
		
	# Allows arrow keys to be used for selecting buttons
	#$VBoxContainer/ResumeButton.grab_focus() 
	

# returns if the game is paused
func is_paused() -> bool:
	return get_tree().paused

# Checks if the "Escape" key was pressed
func _input(event):
	if event.is_action_pressed("Escape"):
		if get_tree().paused:
			resume()
		else:
			pause()

# Handles button presses in the pause menu
func _on_resume_button_pressed() -> void:
	resume()

func _on_restart_button_pressed() -> void:
	GameManager.restart_score()
	resume()
	get_tree().reload_current_scene()

func _on_return_button_pressed() -> void:
	GameManager.restart_score()
	resume()
	GameManager.set_time_tracker(false)
	get_tree().change_scene_to_file("res://Scenes/Menus/title_screen.tscn")
