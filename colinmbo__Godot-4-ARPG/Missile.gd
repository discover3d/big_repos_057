extends StaticBody3D

@export var speed = 0.0

const GRAVITY = 1.0

var direction = Vector3.ZERO
var velocity = Vector3.ZERO

@onready var cam_gimbal = get_viewport().get_camera_3d().get_parent() as CameraGimbal

func _ready():
	velocity = Vector3(direction.x, direction.y, direction.z) * speed
	cam_gimbal.screenshake(0.2, 0.6)


func _physics_process(delta):
	var collide = move_and_collide(velocity) as KinematicCollision3D
	if collide:
		cam_gimbal.screenshake(0.2, 0.75)
		queue_free()


func _on_timer_timeout():
	queue_free()


func _on_hitbox_area_entered(area):
	#explode or something
	pass
