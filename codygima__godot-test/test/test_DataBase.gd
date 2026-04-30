extends GutTest

var game_manager

func before_each():
	# Create an instance of GameManager
	game_manager = preload("res://Scripts/GameManager.gd").new()
	game_manager.user_database = []  # Reset database for clean testing
	game_manager.num_users = 0
	game_manager.create_user("test_user", "password")

func after_each():
	game_manager.queue_free()  # Clean up after each test

func test_user_creation():
	assert_eq(game_manager.user_database.size(), 1, "User database should contain 1 user.")
	assert_eq(game_manager.user_database[0].username, "test_user", "Username should match.")

func test_duplicate_user():
	var result = game_manager.create_user("test_user", "password")
	assert_eq(result, false, "Duplicate usernames should not be allowed.")

func test_highscore_update():
	game_manager.update_highscore(50)
	assert_eq(game_manager.get_current_user_highscore(), 50, "High score should be updated correctly.")

func test_death_counter_persistence():
	game_manager.add_death_counter()
	game_manager.add_death_counter()
	var deaths = game_manager.get_num_deaths()
	assert_eq(deaths, 2, "Death counter should store the correct value.")

func test_save_and_load_database():
	game_manager.save_user_database()
	
	# Create a new instance to simulate loading from disk
	var new_game_manager = preload("res://Scripts/GameManager.gd").new()
	new_game_manager.load_user_database()
	
	assert_eq(new_game_manager.user_database.size(), 1, "Loaded database should contain 1 user.")
	assert_eq(new_game_manager.user_database[0].username, "test_user", "Loaded username should match.")
	
	new_game_manager.queue_free()
