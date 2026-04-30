extends GutTest

var game_manager = preload("res://Scripts/GameManager.gd").new()

func before_each():
	game_manager.restart_score()

func test_initial_score():
	assert_eq(game_manager.get_score(), 0, "Score should start at 0")

func test_add_score():
	game_manager.add_score()
	assert_eq(game_manager.get_score(), 1, "Score should increase by 1")

func test_multiple_score_increases():
	game_manager.add_score()
	game_manager.add_score()
	game_manager.add_score()
	assert_eq(game_manager.get_score(), 3, "Score should correctly increment multiple times")

func test_restart_score():
	game_manager.add_score()
	game_manager.add_score()
	game_manager.restart_score()
	assert_eq(game_manager.get_score(), 0, "Score should reset to 0")

func test_update_highscore():
	var user_id = 0 
	game_manager.current_ID = user_id
	game_manager.user_database.append({"highscore": 5})  

	game_manager.score = 10
	game_manager.update_highscore(game_manager.score)
	assert_eq(game_manager.get_current_user_highscore(), 10, "Highscore should update if the new score is higher")

	game_manager.score = 3
	game_manager.update_highscore(game_manager.score)
	assert_eq(game_manager.get_current_user_highscore(), 10, "Highscore should not update if the new score is lower")
func after_each():
	queue_free()  #Should clear up orphans
