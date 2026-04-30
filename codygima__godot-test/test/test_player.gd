extends GutTest

# Load the Player scene
var Player = preload("res://Scripts/player.gd")
var player: CharacterBody2D

func before_each() -> void:
	player = Player.new()
	add_child(player)
	await get_tree().process_frame

func setup():
	player = player.instance()

func test_jump() -> void:
	player.velocity.y = 0
	
	player.jump()
	
	assert_true(player.velocity.y != 0, "Player should be moving up after jump")
	assert_true(player.is_on_floor() == false, "Player should not be on the floor after jump")
