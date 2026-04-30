extends Control

@onready var score_texture = %Score/ScoreTexture
@onready var score_label = %Score/ScoreLabel
@onready var time_label = %Time/TimeLabel

func _process(_delta):
	# Set the score label text to the score variable in game maanger script
	var score : int = GameManager.get_score()
	score_label.text = ""
	if score != null:
		score_label.text = "x %d" % score
	# Set the timespent label text to the timespent variable in game
	var time : float = GameManager.get_time_spent()
	if time != null:
		var text= str(snapped(time, 0.01))
		time_label.text = "Time: " + text
