extends Control

@onready var score_texture = %Score/HighScoreTexture
@onready var score_label = %Score/HighScoreLabel
@onready var time_label = %Time/TimeLabel
@onready var death_label = %Death/DeathLabel

var COL_ID = "high_score"
var score : int = GameManager.get_current_user_highscore()
var deaths : int = GameManager.get_num_deaths()
var time : float = GameManager.get_time_spent()

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	# Set the score label text to the score variable in game maanger script
	score_label.text = ""
	if score != null:
		score_label.text = "Highscore:           x %d" % score
	
	# Set the Death tracker to the number of deaths the player has
	if deaths != null:
		death_label.text = "Deaths: %d" % deaths
		
	# Updates the time spent in the game
	if time != null:
		var text= str(snapped(time, 0.01))
		time_label.text = "Time: " + text
	

func _on_return_button_pressed() -> void:
	get_tree().change_scene_to_file("res://Scenes/Menus/title_screen.tscn")


func _on_button_pressed():
	save_data()

# Saves score data and sents it to database
func save_data():
	var auth = Firebase.Auth.auth
	if(auth.localid):
		var collection: FirestoreCollection = Firebase.Firestore.collection(COL_ID)
		
		var data = await collection.add(auth.localid, {
			"coins": score,
			"deaths": deaths,
			"time": time
		})
		
		var new_data = await collection.update(data)
