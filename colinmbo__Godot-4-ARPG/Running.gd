extends State


var player : Player


func _ready():
	super()
	player = owner as Player


# Called when first entering state
func enter():
	# animation travel to running state
	pass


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
			player.relative_input_dir * player.RUN_SPEED, player.RUN_ACCEL)
		# Set facing direction based on run direction
		player.facing = player.facing.slerp(player.relative_input_dir, 0.25)
	else:
		# Decelerate towards zero
		hor_velocity = hor_velocity.move_toward(
			Vector2.ZERO, player.RUN_DECEL)
	
	# Add the gravity
	vert_velocity -= player.GRAVITY * delta
	
	# Set new velocity
	player.velocity = Vector3(hor_velocity.x, vert_velocity, hor_velocity.y)
	
	# Move the player
	player.move_and_slide()
	
	# If partner button is pressed, add vertical velocity and activate partner
	if Input.is_action_pressed("special"):
		player.velocity.y = player.JUMP_VELOCITY * 0.75
		player.partner.activating = true
	else:
		player.partner.activating = false
	
	# If jump button is just pressed, add vertical velocity and transition to InAir state
	if Input.is_action_just_pressed("jump"):
		player.cam_gimbal.screenshake(0.1, 0.7)
		player.velocity.y = player.JUMP_VELOCITY
		state_machine.transition_to("InAir")
		state_machine.get_node("InAir").can_hold = true
	
	# If partner is activated, add vertical velocity and transition to riding state
	if Input.is_action_pressed("special"):
		player.partner.activate(delta)
		player.velocity.y = player.JUMP_VELOCITY * 0.75
		state_machine.transition_to("InAir")
		if player.partner.is_activated:
			state_machine.transition_to("Riding")
		return
	elif Input.is_action_just_released("special"):
		player.partner.deactivate()
	
	# If player is not on the floor, transition to InAir state
	if !player.is_on_floor():
		state_machine.transition_to("InAir")
	
	# If there is no input, transition to Idle state
	if player.input_dir.length() == 0:
		state_machine.transition_to("Idle")
	
	# UNDERWATER
	if player.is_point_underwater(player.global_transform.origin):
		state_machine.transition_to("Swimming")
		

# Called when exiting state
func exit():
	pass
