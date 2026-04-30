extends State


var player : Player


var floaty_pos2 : Vector3
var floaty_pos3 : Vector3

var is_underwater : bool = false

var hit_water : bool = false


func _ready():
	super()
	player = owner as Player


# Called when first entering state
func enter():
	# animation travel to running state
	player.velocity.y *= 0.5
	hit_water = true


# Called once per frame
func update(delta):
	pass


# Called once per physics frame
func physics_update(delta):
	
	# Store horizontal velocity
	var hor_velocity = Vector2(player.velocity.x, player.velocity.z)
	# Store vertical velocity
	var vert_velocity = player.velocity.y
	
	# If there is input, accelerate towards run speed
	if player.input_dir:
		# Accelerate towards run speed
		hor_velocity = hor_velocity.move_toward(
			player.relative_input_dir * player.SWIM_SPEED, player.SWIM_ACCEL)
		# Set facing direction based on run direction 
		player.facing = player.facing.slerp(player.relative_input_dir, 0.25)
	else:
		# Decelerate towards zero
		hor_velocity = hor_velocity.move_toward(
			Vector2.ZERO, player.SWIM_DECEL)
	
	
	var buoyancy = 0.2
	
	var new_underwater = player.is_point_underwater(player.global_transform.origin + Vector3.UP * 0.5)
	
	if new_underwater:
		#vert_velocity = vert_velocity * damping + buoyancy
		vert_velocity += buoyancy
	else:
		#vert_velocity = vert_velocity * damping
		vert_velocity -= player.GRAVITY * delta
	
	if new_underwater != is_underwater:
		if new_underwater == false:
			vert_velocity *= 0.4
		else:
			vert_velocity *= 0.5
		
		if abs(vert_velocity) < 1:
			vert_velocity = 0
		
		hit_water = true
	else:
		hit_water = false
	
	is_underwater = new_underwater
	
	# Set new velocity
	player.velocity = Vector3(hor_velocity.x, vert_velocity, hor_velocity.y)
	
	# Move the player
	player.move_and_slide()
	
	
#	if player.input_dir.length() == 0:
#		state_machine.transition_to("Idle")
#
#	if !player.is_on_floor():
#		state_machine.transition_to("InAir")


	if player.is_on_floor() && !is_underwater:
		if player.input_dir:
			state_machine.transition_to("Running")
		else:
			state_machine.transition_to("Idle")
	
	
	if Input.is_action_just_pressed("jump"):
		player.cam_gimbal.screenshake(0.1, 0.7)
		player.velocity.y = player.JUMP_VELOCITY
		state_machine.transition_to("InAir")
		state_machine.get_node("InAir").can_hold = true
#
#	if Input.is_action_pressed("special"):
#		player.velocity.y = player.JUMP_VELOCITY*0.75
#		player.partner.activating = true
#	else:
#		player.partner.activating = false


# Called when exiting state
func exit():
	hit_water = false
