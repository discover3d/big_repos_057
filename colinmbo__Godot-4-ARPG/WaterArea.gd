extends Area3D


# Called when the node enters the scene tree for the first time.
func _ready():
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta):
	pass


func _on_water_area_area_entered(area):
	print("entered")
	#area.owner.is_underwater = true

func _on_water_area_area_exited(area):
	print("exited")
	#area.owner.is_underwater = false
