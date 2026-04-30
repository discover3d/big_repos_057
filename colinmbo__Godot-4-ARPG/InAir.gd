extends State


var player : Player

var can_hold = false

var buffer_time = 0.1
var coyote_time = 0.1
var in_jump_buffer = false
var in_coyote_time = false

var init_hor_velocity := Vector2.ZERO


func _ready():
	super()
	player = owner as Player


# Called when first entering state
func enter():
	# animation travel to in air state
	
	init_hor_velocity = Vector2(player.velocity.x, player.velocity.z)
	
	set_coyote_time(coyote_time)
	


# Called once per frame
func update(delta):
	pass


# Called once per physics frame
func physics_update(delta):
	
	# Store horizontal velocity
	var hor_velocity := Vector2(player.velocity.x, player.velocity.z)
	# Store vertical velocity
	var vert_velocity = player.velocity.y
	
	hor_velocity += player.relative_input_dir * player.AIR_CONTROL
	var max_length = max(player.RUN_SPEED, init_hor_velocity.length())
	hor_velocity = hor_velocity.limit_length(max_length)

#	hor_velocity = hor_velocity.move_toward(
#			player.relative_input_dir * player.RUN_SPEED, player.AIR_ACCEL)
	
	if player.input_dir:
		player.facing = player.facing.slerp(player.relative_input_dir, 0.1)
	
	# When jump is no longer being pressed, stop holding the jump velocity
	if !Input.is_action_pressed("jump"):
		can_hold = false
	
	# Set jump buffer timer upon pressing jump
	elif Input.is_action_just_pressed("jump"):
		set_jump_buffer(buffer_time)
		if in_coyote_time && vert_velocity <= 1:
			player.cam_gimbal.screenshake(0.1, 0.7)
			player.velocity.y = player.JUMP_VELOCITY
			state_machine.transition_to("InAir")
			can_hold = true
			return
	
	# Add the gravity
	if vert_velocity >= 0:
		if can_hold:
			vert_velocity -= (player.GRAVITY - player.HOLD_GRAV) * delta
		else:
			vert_velocity -= player.GRAVITY * delta
	else:
		vert_velocity -= (player.GRAVITY + player.FALL_GRAV) * delta
	
	# Set new velocity
	player.velocity = Vector3(hor_velocity.x, vert_velocity, hor_velocity.y)
	
	# Move the player
	player.move_and_slide()
	
	# If partner is activated, add vertical velocity and transition to riding state
	if Input.is_action_pressed("special"):
		player.partner.activate(delta)
		if player.partner.is_activated:
			state_machine.transition_to("Riding")
			return
	elif Input.is_action_just_released("special"):
		player.partner.deactivate()
	
	if player.is_on_floor():
		if vert_velocity <= -40:
			# die here
			print("fall damage")
		elif vert_velocity <= 0:
			var shake_mag = min(max(0, -vert_velocity - 5) / 80, 0.25)
			player.cam_gimbal.screenshake(shake_mag, 0.7, Vector2(1, 1))
			if in_jump_buffer:
				player.velocity.y = player.JUMP_VELOCITY
				state_machine.transition_to("InAir")
				can_hold = true
			elif player.input_dir:
				state_machine.transition_to("Running")
			else:
				state_machine.transition_to("Idle")


# Called when exiting state
func exit():
	var hor_velocity := Vector2(player.velocity.x, player.velocity.z)
	hor_velocity = hor_velocity.limit_length(player.RUN_SPEED)
	player.velocity = Vector3(hor_velocity.x, player.velocity.y, hor_velocity.y)
	can_hold = false


func set_jump_buffer(time:float):
	in_jump_buffer = true
	await get_tree().create_timer(time).timeout
	in_jump_buffer = false


func set_coyote_time(time:float):
	in_coyote_time = true
	await get_tree().create_timer(time).timeout
	in_coyote_time = false
