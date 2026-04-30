extends State


var player : Player

var hurt_duration = 0.25


func _ready():
	super()
	player = owner as Player


# Called when first entering state
func enter():
	# animation travel to hurt state
	
	# Disable the hurtbox
	#player.get_node("Hurtbox").set_deferred("monitoring", false)
	player.is_damage_boosted = true
	
	# Set the duration of the hurt state
	var hurt_timer = get_tree().create_timer(hurt_duration)
	await hurt_timer.timeout
	state_machine.transition_to("Idle")


# Called once per frame
func update(delta):
	pass


# Called once per physics frame
func physics_update(delta):
	
	# Store horizontal velocity
	var hor_velocity := Vector2(player.velocity.x, player.velocity.z)
	# Store vertical velocity
	var vert_velocity = player.velocity.y
	
	# Decelerate towards zero
	hor_velocity = hor_velocity.move_toward(
		Vector2.ZERO, 0.1)
	
	# Add the gravity
	if vert_velocity >= 0:
		vert_velocity -= player.GRAVITY * delta
	else:
		vert_velocity -= (player.GRAVITY + player.FALL_GRAV) * delta
	
	# Set new velocity
	player.velocity = Vector3(hor_velocity.x, vert_velocity, hor_velocity.y)
	
	# Move the player
	player.move_and_slide()


# Called when exiting state
func exit():
	
	var player_sprite = player.get_node("Sprite3D")
	var partner_sprite = player.partner.get_node("Sprite3D")
	
	# Define the blink lambda function
	var blink = func():
		player_sprite.visible = !player_sprite.visible
		partner_sprite.visible = !partner_sprite.visible
	
	# Make the player blink during damage boost
	var blink_timer = Timer.new()
	blink_timer.connect("timeout", blink)
	player.add_child(blink_timer)
	blink_timer.one_shot = false
	blink_timer.wait_time = 0.05
	blink_timer.start()
	
	# Set the duration of the damage boost
	var invuln_timer = get_tree().create_timer(player.DAMAGE_BOOST)
	await invuln_timer.timeout
	#player.get_node("Hurtbox").set_deferred("monitoring", true)
	player.is_damage_boosted = false
	blink_timer.stop()
	blink_timer.queue_free()
	player_sprite.visible = true
	partner_sprite.visible = true

