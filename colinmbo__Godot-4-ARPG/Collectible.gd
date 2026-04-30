extends Node3D


@export var item_resource : Resource
@onready var item = item_resource as Item


# Called when the node enters the scene tree for the first time.
func _ready():
	pass

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta):
	pass


func _on_area_3d_body_entered(body):
	if body is Player:
		var player = body as Player
		player.inventory.append(item)
		player.cam_gimbal.freeze_time = 30
		queue_free()
