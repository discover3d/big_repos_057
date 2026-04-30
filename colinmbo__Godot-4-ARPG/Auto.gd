extends State


var player : Player

var distance_thresh = 0.5

var destination = Vector3.ZERO
var look_toward = Vector2.ZERO

var is_moving = false
var is_looking = false


func _ready():
	super()
	player = owner as Player


# Called when first entering state
func enter():
	player.velocity = Vector3.ZERO
	destination = player.global_transform.origin
	look_toward = player.facing
	is_moving = false
	is_looking = false


# Called once per frame
func update(delta):
	pass


# Called once per physics frame
func physics_update(delta):
	
	var current_pos = player.global_transform.origin
	var current_pos_2d = Vector2(current_pos.x, current_pos.z)
	var destination_2d = Vector2(destination.x, destination.z)
	var direction = current_pos_2d.direction_to(destination_2d)
	
	# Store horizontal velocity
	var hor_velocity = Vector2(player.velocity.x, player.velocity.z)
	# Store vertical velocity
	var vert_velocity = player.velocity.y
	
	# If the player is far from the destination
	if destination.distance_to(current_pos) > distance_thresh:
		# Accelerate towards destination
		hor_velocity = hor_velocity.move_toward(direction * 5, player.RUN_ACCEL)
		# Set facing direction based on run direction
		player.facing = player.facing.slerp(direction, 0.25)
		look_toward = player.facing
		
	else:
		# Decelerate towards zero
		hor_velocity = hor_velocity.move_toward(
			Vector2.ZERO, player.RUN_DECEL)
		# Emit signal upong reaching the destination
		if is_moving:
			player.emit_signal("finished_action")
	
	# If the player is not facing the declared direction, adjust
	if is_looking:
		player.facing = player.facing.slerp(look_toward, 0.25)
		if player.facing.angle_to(look_toward) < 0.05:
			player.facing = look_toward
			player.emit_signal("finished_action")
	
	# Add the gravity
	vert_velocity -= player.GRAVITY * delta
	
	# Set new velocity
	player.velocity = Vector3(hor_velocity.x, vert_velocity, hor_velocity.y)
	
	# Move the player
	player.move_and_slide()


# Called when exiting state
func exit():
	destination = player.global_transform.origin
	look_toward = player.facing
	is_moving = false
	is_looking = false
