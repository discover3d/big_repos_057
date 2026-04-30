extends Area3D

@export var cam_angle := Vector2(-PI/6, 0)

@onready var target = get_parent().get_node("Player") as Player
@onready var cam_gimbal = get_viewport().get_camera_3d().get_parent()


func _ready():
	pass


func _process(delta):
	pass


func _on_camera_region_body_entered(body):
	if body is Player:
		cam_gimbal.set_cam_angle(cam_angle)

