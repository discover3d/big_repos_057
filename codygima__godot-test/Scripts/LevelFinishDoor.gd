extends Area2D

# Define the next scene to load in the inspector
@export var next_scene : PackedScene
var lvl : int = 1
# Load next level scene when player collide with level finish door.
func _on_body_entered(body):
	if body.is_in_group("Player"):
		lvl += 1
		get_tree().call_group("Player", "death_tween") # death_tween is called here just to give the feeling of player entering the door.
		AudioManager.level_complete_sfx.play()
		SceneTransition.load_scene(next_scene)
		if lvl > 2:
			get_tree().change_scene_to_file("res://Scenes/Menus/title_screen.tscn")
	
