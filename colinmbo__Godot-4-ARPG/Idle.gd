extends State


var player : Player


func _ready():
	super()
	player = owner as Player


# Called when first entering state
func enter():
	# animation travel to idle state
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
	
	# Decelerate towards zero
	hor_velocity = hor_velocity.move_toward(Vector2.ZERO, player.RUN_DECEL)
	
	# Add the gravity
	vert_velocity -= player.GRAVITY * delta
	
	# Set new velocity
	player.velocity = Vector3(hor_velocity.x, vert_velocity, hor_velocity.y)
	
	# Move the player
	player.move_and_slide()
	
	# TRANSITION STATES
	
	# If jump button is just pressed, add vertical velocity and transition to InAir state
	if Input.is_action_just_pressed("jump"):
		player.cam_gimbal.screenshake(0.1, 0.7)
		player.velocity.y = player.JUMP_VELOCITY
		state_machine.transition_to("InAir")
		state_machine.get_node("InAir").can_hold = true
		return
	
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
		return
	
	# If there is input, transition to Running state
	if player.input_dir.length() > 0:
		state_machine.transition_to("Running")
		return


# Called when exiting state
func exit():
	pass
