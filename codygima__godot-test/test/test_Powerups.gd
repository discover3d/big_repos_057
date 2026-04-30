extends GutTest

var double_jump_powerup
var speed_powerup
var mock_player

# Mock Player class
class MockPlayer:
	var double_jump_enabled = false
	var speed_changed = false

	func is_in_group(group_name):
		return group_name == "Player"  # Simulate the player being in the correct group

	func toggle_double_jump():
		double_jump_enabled = true  # Simulate enabling double jump

	func change_speed():
		speed_changed = true  # Simulate changing speed

func before_each():
	# Load the power-ups
	double_jump_powerup = preload("res://Scripts/Powerups/DoubleJump.gd").new()
	speed_powerup = preload("res://Scripts/Powerups/Speed.gd").new()
	
	# Create a mock player
	mock_player = MockPlayer.new()

func after_each():
	double_jump_powerup.queue_free()
	speed_powerup.queue_free()

func test_double_jump_applies_correctly():
	double_jump_powerup._on_body_entered(mock_player)
	assert_eq(mock_player.double_jump_enabled, true, "Double jump should be enabled on player.")

func test_double_jump_disappears_on_pickup():
	double_jump_powerup._on_body_entered(mock_player)
	assert_eq(is_instance_valid(double_jump_powerup), false, "Double jump power-up should disappear after pickup.")

func test_speed_powerup_applies_correctly():
	speed_powerup._on_body_entered(mock_player)
	assert_eq(mock_player.speed_changed, true, "Speed should be changed on player.")

func test_speed_powerup_disappears_on_pickup():
	speed_powerup._on_body_entered(mock_player)
	assert_eq(is_instance_valid(speed_powerup), false, "Speed power-up should disappear after pickup.")

# --- Neg
