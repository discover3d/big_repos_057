extends StaticBody3D

@export var speed = 0.0

const GRAVITY = 1.0

var direction = Vector2.ZERO
var velocity = Vector3.ZERO

@onready var cam_gimbal = get_viewport().get_camera_3d().get_parent() as CameraGimbal

func _ready():
	velocity = direction * speed
	cam_gimbal.screenshake(0.2, 0.6)


func _physics_process(delta):
	
	velocity.y -= GRAVITY * delta

	var collide = move_and_collide(velocity) as KinematicCollision3D

	if collide:
		var collision_angle = collide.get_angle()
		if collision_angle < PI/4: # floor collision
			cam_gimbal.screenshake(0.15, 0.6)
			var hor_velocity = Vector3(velocity.x, 0, velocity.z).normalized() * speed
			
			hor_velocity = hor_velocity.slide(collide.get_normal())
			
			velocity.x = hor_velocity.x
			velocity.z = hor_velocity.z
			
			if Vector3(collide.get_normal().x, 0, collide.get_normal().z).normalized().angle_to(hor_velocity) > PI/2:
				velocity.y = 0.2 / collide.get_normal().y
			else:
				velocity.y = 0.2 * collide.get_normal().y
		else: # wall collision
			cam_gimbal.screenshake(0.2, 0.75)
			queue_free()
			# or bounce (OPTIONAL)
			var hor_velocity = Vector3(velocity.x, 0, velocity.z).normalized() * speed
			hor_velocity = hor_velocity.bounce(Vector3(collide.get_normal().x, 0, collide.get_normal().z).normalized())
			velocity.x = hor_velocity.x
			velocity.y = 0
			velocity.z = hor_velocity.z


func _on_timer_timeout():
	queue_free()


func _on_hitbox_area_entered(area):
	#explode or something
	pass # Replace with function body.
