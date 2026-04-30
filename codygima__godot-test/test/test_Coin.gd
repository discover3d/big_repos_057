extends GutTest

# Load the Player scene
var Player = preload("res://Scripts/player.gd")
var player: CharacterBody2D
var PlayerScene = preload("res://Scenes/Prefabs/player.tscn") 
var CoinScene = preload("res://Scenes/Prefabs/Coin.tscn")

func test_Coin():
	var player = PlayerScene.instantiate()
	var coin = CoinScene.instantiate()
	
	add_child(player)
	add_child(coin)

	var initial_score = GameManager.get_score()

	coin._on_body_entered(player)

	assert_eq(GameManager.get_score(), initial_score +1, "score should have increased by 1")
