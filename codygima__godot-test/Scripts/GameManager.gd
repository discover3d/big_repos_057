# This script is an autoload, that can be accessed from any other script!

extends Node2D

# --- User Management Variables & Functions ---
# Dictionary to hold user records. Each key is the username.
var user_database := []
# Counts the number of players (mainly used to create a new ID for new users)
var num_users: int = 0
# format is as follows:
#var new_user: Dictionary = {
#		"username": username,
#		"password": password,	# TO-DO: store a hashed password!
#		"user_key": new_vals
#		"highscore": new_vals,	# Start with a highscore of 0.
#		"deaths": new_vals
#		"timeplayed": new_vals	# Start with a timeplayed of 0.
#	}
# Global variable to hold the currently logged-in user's username.
var current_ID: int = -1
# score of the current game
var score: int = 0
# Tracks if time spent in the game should be tracked
var time_tracker : bool = false
# This is a potential fix to a death counter bug
const death_frames_constant : int = 540 #if this works it was made by Wes Helms otherwise idk
var death_manager : bool = false # managges when the death counter should be edited

func _ready() -> void:
	create_user("admin2","godot")
	set_time_tracker(false)
	update_death_count()
	load_user_database()

# Creates a new user with a username, password, and an initial highscore.
# Returns true if the user was created, false if the username already exists.
func create_user(username: String, password: String) -> bool:
	if username.is_empty():
		push_error("Invalid username")
		return false # prevent empty usernames
	
	if user_database.has(username):
		push_error("User already exists!")
		return false  # Prevent duplicate users.
	
	# Create a new user record.
	var new_vals: int = 0
	var new_user: Dictionary = {
		"username": username,
		"password": password,	# TODO: store a hashed password!
		"userID": num_users,
		"highscore": new_vals,	# Start with a highscore of 0.
		"deaths": new_vals,		# Start with no deaths
		"timeplayed": new_vals	# Start with a timeplayed of 0.
	}
	
	# Add the new user to the database.
	user_database.append(new_user)
	# Set this user as the currently logged in user.
	current_ID = new_user.userID
	num_users += 1
	save_user_database()  # Save the updated database to disk.
	
	print("User created successfully!")
	return true

# Saves the user database to a JSON file.
# Updates the highscore for the current user if the global score is higher.
func save_user_database() -> void:
	# Update highscore of the current user based on the global score variable.
	if current_ID != -1 and user_database.has(current_ID):
		var curent_score = get_score()
		var current_highscore = get_current_user_highscore()
		if curent_score > current_highscore:
			update_highscore(score)
	
	var file_path: String = "user://user_database.json"
	var file: FileAccess = FileAccess.open(file_path, FileAccess.WRITE)
	if file:
		# Convert the dictionary to a JSON string.
		var json_string: String = JSON.stringify(user_database)
		file.store_string(json_string)
		file.close()
		print("User database saved.")
	else:
		push_error("Failed to open file for writing.")

# Loads the user database from the JSON file, if it exists.
func load_user_database() -> void:
	var file_path: String = "user://user_database.json"
	if FileAccess.file_exists(file_path):
		var file: FileAccess = FileAccess.open(file_path, FileAccess.READ)
		if file:
			var data: String = file.get_as_text()
			file.close()
			var json = JSON.new()
			var result = json.parse(data)
			if result == OK:
				var parsed_data = json.get_data()
				if typeof(parsed_data) == TYPE_ARRAY:
					user_database = parsed_data
					print("User database loaded.")
				else:
					push_error("Error: JSON data is not a dictionary.")
			else:
				push_error("Error parsing JSON")
		else:
			push_error("Failed to open file for reading.")
	else:
		push_error("User database file not found. A new one will be created.")
	save_user_database()

# --- Game Score & Level Functions ---

# Adds 1 to the score variable.
func add_score() -> void:
	score += 1

# NOTE: Should ONLY be called by the restart
# and return to menu button(s) & maybe more later
func restart_score() -> void:
	score = 0

# Returns the current score.
func get_score() -> int:
	return score

func get_current_user_highscore() -> int:
	return user_database[current_ID].highscore

func update_highscore(new_val : int) -> void:
	if new_val > user_database[current_ID].highscore:
		user_database[current_ID].highscore = new_val

func add_death_counter() -> void:
	user_database[current_ID].deaths += 1

func get_num_deaths() -> int:
	return user_database[current_ID].deaths

func update_death_count() -> void:
	user_database[current_ID].deaths = (1 + user_database[current_ID].deaths) * Engine.get_frames_per_second() / death_frames_constant
	# Debugging
	print("GM says: player has died %d times" % get_num_deaths())
	death_manager = true

func get_time_spent() -> float:
	return user_database[current_ID].timeplayed

func get_time_tracker() -> bool:
	return time_tracker

func set_time_tracker(checker : bool) -> void:
	time_tracker = checker

# Loads the next level by changing the scene to the provided PackedScene.
func load_next_level(next_scene: PackedScene) -> void:
	get_tree().change_scene_to_packed(next_scene)

func _process(delta : float):
	# Updates the timeplayed if the game is running
	if get_tree().paused != true && time_tracker:
		user_database[current_ID].timeplayed += delta
	# if the score is currently higher than the highscore update the value
	if get_score() > get_current_user_highscore():
		update_highscore(score)
	# Maybe fixes fps bug
	if death_manager && (get_num_deaths() >= death_frames_constant / Engine.get_frames_per_second()):
		death_manager = false
		update_death_count()
	
