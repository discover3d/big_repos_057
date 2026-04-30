extends CanvasLayer

@onready var fps_label = $Control/Label

func _ready() -> void:
	pass
	#Debugging:
	var frames : int = 60
	Engine.set_max_fps(frames) # max number of frames
	#TODO #1 Frames affect jump height and this should not be the case
	#TODO #2 Frames affect how many time a death is counted and also should not be the case

func _process(delta):
	var fps : float = Engine.get_frames_per_second()
	#Debugging:
	#print(fps)
	#print(delta)
	if fps != null:
		fps_label.text = "FPS: " + str(fps)
	
