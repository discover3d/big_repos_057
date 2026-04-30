class_name Partner
extends PathfindingEntity


var activating = false
var is_activated = false
var activation_distance = 1
var activation_speed = 4
var player_radius = 2.0

@onready var player = get_parent().get_node("Player") as Player


func _ready():
	super()
	move_speed = player.RUN_SPEED
	
	$Hitbox.caster = player


func _physics_process(delta):
	
	if is_activated:
		global_transform.origin = player.global_transform.origin
		velocity = Vector3.ZERO
		return
	
	# Move the partner
	ai_move(delta, player.global_transform.origin, 2.0, true)
	
	# Respawn if too far away from player
	if global_transform.origin.distance_to(player.global_transform.origin) > 6.0:
		if player.is_on_floor():
			var respawn_point = player.global_transform.origin + Vector3.UP * 3.0
			global_transform.origin = respawn_point


func activate(delta):
	var activation_snap = 0.25
	if activation_distance > 0:
		is_activated = false
		activation_distance -= activation_speed * delta
		global_transform.origin = global_transform.origin.lerp(player.global_transform.origin, 1-activation_distance)
		$CollisionShape3D.disabled = true
	if activation_distance <= activation_snap:
		is_activated = true
		activation_distance = 0
		$CollisionShape3D.disabled = false


func deactivate():
	is_activated = false
	activation_distance = 1
	$CollisionShape3D.disabled = false
