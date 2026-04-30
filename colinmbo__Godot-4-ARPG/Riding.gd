extends State


var player : Player

var init_hor_velocity := Vector2.ZERO

var partner = 0

var fuel = 0
var triggered = false


func _ready():
	super()
	player = owner as Player


# Called when first entering state
func enter():
	player.partner.is_activated = true
	init_hor_velocity = Vector2(player.velocity.x, player.velocity.z)
	if partner == 0:
		player.velocity.y = -player.MAX_VELOCITY
	elif partner == 1:
		player.velocity.y = player.JUMP_VELOCITY * 1.5
	elif partner == 2:
		player.velocity.y = 0
		fuel = 1
	elif partner == 3:
		player.velocity.y = -player.MAX_VELOCITY
	elif partner == 4:
		fuel = 0
	#player.cam_gimbal.freeze_time = 4
	

# Called once per frame
func update(delta):
	pass


# Called once per physics frame
func physics_update(delta):
	
	# Store horizontal velocity
	var hor_velocity = Vector2(player.velocity.x, player.velocity.z)
	# Store vertical velocity
	var vert_velocity = player.velocity.y
	
	# PARTNER 0
	if partner == 0:
		var partner_speed = player.RUN_SPEED * 1.75
		var partner_accel = player.RUN_ACCEL * 0.5
		# Activate partner's hitbox to hit enemies
		player.partner.get_node("Hitbox").set_deferred("monitorable", true)
		
		# If there is input, accelerate towards run speed
		if player.input_dir:
			# Accelerate towards run speed
			# PUT THE ACTUAL SPEED VALUES AND STATS AND ALL OF THAT INSIDE THE PARTNER
			hor_velocity = hor_velocity.move_toward(
				player.relative_input_dir * partner_speed, partner_accel)
			# Set facing direction based on run direction
			player.facing = player.facing.slerp(player.relative_input_dir, 0.25)
		else:
			# Decelerate towards zero
			hor_velocity = hor_velocity.move_toward(
				Vector2.ZERO, player.RUN_DECEL * 0.6)
		
		# Add the gravity
		vert_velocity -= (player.GRAVITY + player.FALL_GRAV) * delta
		
		# Add bumpiness
		if player.is_on_floor():
			var bumpiness = 1.5
			vert_velocity += pow(randf()*2, 2) * clamp(hor_velocity.length() / (player.RUN_SPEED*1.75), 0, 1) * bumpiness
		
		# Set new velocity
		player.velocity = Vector3(hor_velocity.x, vert_velocity, hor_velocity.y)
		
		# Move the player
		player.move_and_slide()
		
		if player.is_on_floor() and vert_velocity < -2:
			player.velocity.y = -vert_velocity * 0.25
			
		# If partner is deactivated, hop off
		if Input.is_action_just_released("special"):
			player.partner.deactivate()
			player.cam_gimbal.screenshake(0.05, 0.7)
			player.velocity.y = player.JUMP_VELOCITY * 0.75
			state_machine.transition_to("InAir")
			return
	
	# PARTNER 1
	elif partner == 1:
		hor_velocity += player.relative_input_dir * player.AIR_CONTROL
		var max_length = max(player.RUN_SPEED, init_hor_velocity.length())
		hor_velocity = hor_velocity.limit_length(max_length*0.9)
		# If there is input, accelerate towards run speed
		if player.input_dir:
			# Set facing direction based on run direction
			player.facing = player.facing.slerp(player.relative_input_dir, 0.25)
			
		vert_velocity = lerp(vert_velocity, -1, 0.25)
		
		# Set new velocity
		player.velocity = Vector3(hor_velocity.x, vert_velocity, hor_velocity.y)
		
		# Move the player
		player.move_and_slide()
	
		if player.is_on_floor():
			state_machine.transition_to("Running")
			return
		
		# If partner is deactivated, hop off
		if Input.is_action_just_released("special"):
			player.partner.deactivate()
			player.cam_gimbal.screenshake(0.05, 0.7)
			player.velocity.y = player.JUMP_VELOCITY * 0.75
			state_machine.transition_to("InAir")
			return
	
	# PARTNER 2
	if partner == 2:
		var partner_speed = player.RUN_SPEED * 1.5
		var partner_accel = player.RUN_ACCEL * 0.3
		# Activate partner's hitbox to hit enemies
		player.partner.get_node("Hitbox").set_deferred("monitorable", true)
		
		# If there is input, accelerate towards run speed
		if player.input_dir:
			# Set facing direction based on run direction
			player.facing = player.facing.slerp(player.relative_input_dir, 0.03)
		
		hor_velocity = hor_velocity.move_toward(
				player.facing.normalized() * partner_speed, partner_accel)
		
		if player.is_on_floor():
			fuel = 1
			
		if fuel > 0:
			fuel -= 0.5 * delta
			vert_velocity = abs((abs(fuel - 0.5) * 2) - 1) * 5
		if fuel <= 0:
			fuel = 0
			# Add the gravity
			vert_velocity = -2.5
		
		# Set new velocity
		player.velocity = Vector3(hor_velocity.x, vert_velocity, hor_velocity.y)
		
		# Move the player
		player.move_and_slide()
			
		# If partner is deactivated, hop off
		if Input.is_action_just_released("special"):
			player.partner.deactivate()
			player.cam_gimbal.screenshake(0.05, 0.7)
			player.velocity.y = player.JUMP_VELOCITY * 0.75
			state_machine.transition_to("InAir")
			return
	# PARTNER 3
	if partner == 3:
		var partner_speed = player.RUN_SPEED * 2
		var partner_accel = player.RUN_ACCEL * 0.5
		# Activate partner's hitbox to hit enemies
		player.partner.get_node("Hitbox").set_deferred("monitorable", true)
		
		# If there is input, accelerate towards run speed
		if player.input_dir:
			# Set facing direction based on run direction
			player.facing = player.facing.slerp(player.relative_input_dir, 0.05)
		
		hor_velocity = hor_velocity.move_toward(
				player.facing.normalized() * partner_speed, partner_accel)
				
		# Add the gravity
		vert_velocity -= (player.GRAVITY + player.FALL_GRAV) * delta
		
		# Add bumpiness
		if player.is_on_floor():
			var bumpiness = 1.5
			vert_velocity += pow(randf()*2, 2) * clamp(hor_velocity.length() / (player.RUN_SPEED*1.75), 0, 1) * bumpiness
		
		# Set new velocity
		player.velocity = Vector3(hor_velocity.x, vert_velocity, hor_velocity.y)
		
		# Move the player
		player.move_and_slide()
		
		if player.is_on_floor() and vert_velocity < -2:
			player.velocity.y = -vert_velocity * 0.25
			
		# If partner is deactivated, hop off
		if Input.is_action_just_released("special"):
			player.partner.deactivate()
			player.cam_gimbal.screenshake(0.05, 0.7)
			player.velocity.y = player.JUMP_VELOCITY * 0.75
			state_machine.transition_to("InAir")
			return
	
	# PARTNER 4
	if partner == 4:
		var partner_speed = player.RUN_SPEED * 1.2
		var partner_accel = player.RUN_ACCEL * 0.5
		# Activate partner's hitbox to hit enemies
		player.partner.get_node("Hitbox").set_deferred("monitorable", true)
		
		# If there is input, accelerate towards run speed
		if player.input_dir:
			# Accelerate towards run speed
			# PUT THE ACTUAL SPEED VALUES AND STATS AND ALL OF THAT INSIDE THE PARTNER
			hor_velocity = hor_velocity.move_toward(
				player.relative_input_dir * partner_speed, partner_accel)
			# Set facing direction based on run direction
			player.facing = player.facing.slerp(player.relative_input_dir, 0.25)
		else:
			# Decelerate towards zero
			hor_velocity = hor_velocity.move_toward(
				Vector2.ZERO, player.RUN_DECEL * 0.6)
		
		
		if fuel < 1:
			fuel += 1.25 * delta
		if fuel >= 1:
			fuel = -1
			vert_velocity = player.JUMP_VELOCITY * 3
		
		if player.is_on_floor() and fuel == 0:
			fuel = 1
		
		# Add the gravity
		if vert_velocity >= 0:
			vert_velocity -= player.GRAVITY * delta
		else:
			vert_velocity -= (player.GRAVITY + player.FALL_GRAV) * delta
		
		# Set new velocity
		player.velocity = Vector3(hor_velocity.x, vert_velocity, hor_velocity.y)
		
		# Move the player
		player.move_and_slide()
			
		# If partner is deactivated, hop off
		if Input.is_action_just_released("special"):
			player.partner.deactivate()
			if player.is_on_floor():
				player.cam_gimbal.screenshake(0.05, 0.7)
				player.velocity.y = player.JUMP_VELOCITY * 0.75
			state_machine.transition_to("InAir")
			return


# Called when exiting state
func exit():
	player.partner.is_activated = false
	player.partner.get_node("Hitbox").set_deferred("monitorable", false)
