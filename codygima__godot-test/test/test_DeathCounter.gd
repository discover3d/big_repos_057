extends GutTest

var game_manager

func before_each():
	game_manager = preload("res://Scripts/GameManager.gd").new()
	game_manager.create_user("test_user", "password")

func test_death_counter_initially_zero():
	assert_eq(game_manager.get_num_deaths(), 0, "Death counter should start at 0.")

func test_add_death_counter():
	game_manager.add_death_counter()
	assert_eq(game_manager.get_num_deaths(), 1, "Death counter should increment to 1.")

func test_multiple_deaths():
	game_manager.add_death_counter()
	game_manager.add_death_counter()
	game_manager.add_death_counter()
	assert_eq(game_manager.get_num_deaths(), 3, "Death counter should increment correctly.")

func test_update_death_count():
	game_manager.add_death_counter()
	var fps = Engine.get_frames_per_second()
	var expected_deaths = 1 + 1 * fps / game_manager.death_frames_constant
	game_manager.update_death_count()
	assert_eq(game_manager.get_num_deaths(), expected_deaths, "update_death_count should modify death count correctly.")
	
func after_each():
	game_manager.queue_free()  
