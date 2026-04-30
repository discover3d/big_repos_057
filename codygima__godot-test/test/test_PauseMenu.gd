extends GutTest

var pause_menu

func before_each():
	pause_menu = preload("res://Scripts/PauseMenu.gd").new()
	# Create and add a mock AnimationPlayer
	add_child(pause_menu)

func test_game_pauses():
	pause_menu.pause()
	assert_eq(get_tree().paused, true, "Game should be paused when pause() is called")
	assert_eq(pause_menu.visible, true, "Pause menu should be visible when paused")
	# Ensure the AnimationPlayer is found before testing it

func test_game_resumes():
	pause_menu.pause()
	pause_menu.resume()
	assert_eq(get_tree().paused, false, "Game should be unpaused when resume() is called")
	assert_eq(pause_menu.visible, false, "Pause menu should be hidden when resumed")


func test_resume_button():
	pause_menu.pause()
	pause_menu._on_resume_button_pressed()
	assert_eq(get_tree().paused, false, "Game should resume when Resume button is pressed")
	assert_eq(pause_menu.visible, false, "Pause menu should be hidden after resuming")

func after_each():
	pause_menu.queue_free()  # Clean up to prevent orphan nodes
