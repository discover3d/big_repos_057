class_name Player
extends CharacterBody3D

signal finished_action

@export var health = 500
@export var partner_path : NodePath

# Constants
const RUN_SPEED = 7.0
const RUN_ACCEL = 0.9
const RUN_DECEL = 0.75
const AIR_CONTROL = 0.5
const AIR_ACCEL = 0.4
const SWIM_SPEED = 4.0
const SWIM_ACCEL = 0.1
const SWIM_DECEL = 0.1
const JUMP_VELOCITY = 10.0
const GRAVITY = 40.0
const HOLD_GRAV = 20.0
const FALL_GRAV = 20.0
const MAX_VELOCITY = 14.0
const MASS = 2.0
const DAMAGE_BOOST = 2.0

var inventory := []

var is_damage_boosted = false
var is_underwater = false

# Vectors
var input_dir := Vector2.ZERO
var relative_input_dir := Vector2.ZERO
var facing := Vector2.DOWN

@onready var partner = get_node(partner_path) as Partner
@onready var cam_gimbal = get_viewport().get_camera_3d().get_parent() as CameraGimbal

@onready var state_machine = $StateMachine as StateMachine
@onready var sprite = $Sprite3D as Sprite3D
@onready var anim_tree = $AnimationTree as AnimationTree
@onready var interact_area = $InteractArea as Area3D


func _process(delta):
	
	if Input.is_action_just_pressed("swap_partner"):
		state_machine.get_node("Riding").partner = fmod(state_machine.get_node("Riding").partner+1, 5)
		var mat = partner.get_node("Sprite3D").material_override
		if mat is ShaderMaterial:
			match state_machine.get_node("Riding").partner:
				0.0: mat.set_shader_param("albedo", Color.GREEN)
				1.0: mat.set_shader_param("albedo", Color.YELLOW)
				2.0: mat.set_shader_param("albedo", Color.BLUE)
				3.0: mat.set_shader_param("albedo", Color.RED)
				4.0: mat.set_shader_param("albedo", Color.CYAN)
			
	
	# Get input direction
	input_dir = Input.get_vector("move_left", "move_right", "move_up", "move_down")
	input_dir = input_dir.normalized()
	
	# Get input direction relative to camera
	relative_input_dir = input_dir.rotated(-cam_gimbal.rotation.y)
	
	# Set animation based on facing relative to camera
	var relative_facing = facing.rotated(cam_gimbal.rotation.y)
	anim_tree.set("parameters/Idle/blend_position", Vector2(relative_facing.x, -relative_facing.y))
	
	# JUST FOR TESTING ATTACKS; SHOULD DECOUPLE ATTACKING TO A PLAYER STATE
	if Input.is_action_just_pressed("primary_attack"):
		var fireball_scene = load("res://Fireball.tscn")
		var fireball = fireball_scene.instantiate()
		if input_dir:
			facing = relative_input_dir
		fireball.direction = best_target()
		fireball.global_transform.origin = global_transform.origin
		fireball.get_node("Hitbox").caster = self
		get_tree().get_root().add_child(fireball)
	
	if Input.is_action_just_pressed("secondary_attack"):
		var missile_scene = load("res://Missile.tscn")
		var missile = missile_scene.instantiate()
		if input_dir:
			facing = relative_input_dir
		missile.direction = best_target()
		missile.global_transform.origin = global_transform.origin
		missile.get_node("Hitbox").caster = self
		get_tree().get_root().add_child(missile)
	
	# might need to move this to run within a state? that way it cant be done while in Auto
	if Input.is_action_just_pressed("interact"):
		var bodies = interact_area.get_overlapping_bodies()
		for b in bodies:
			if b == self:
				continue
			if b.has_method("interacted"):
				b.interacted(self)
				break


func _physics_process(delta):
	interact_area.rotation.y = -facing.angle() + PI/2


func move_toward_destination(destination:Vector3):
	$StateMachine.transition_to("Auto")
	$StateMachine/Auto.destination = destination
	$StateMachine/Auto.is_moving = true


func look_toward_destination(destination:Vector3):
	$StateMachine.transition_to("Auto")
	var current_pos = global_transform.origin
	var current_pos_2d = Vector2(current_pos.x, current_pos.z)
	var destination_2d = Vector2(destination.x, destination.z)
	$StateMachine/Auto.look_toward = current_pos_2d.direction_to(destination_2d)
	$StateMachine/Auto.is_looking = true


func exit_auto():
	$StateMachine.transition_to("Idle")


func best_target(aim_ahead = 0):
	var dist = 20
	var target_node = null
	var target_angle = Vector3(facing.x, 0, facing.y)
	for n in get_tree().get_nodes_in_group("enemies"):
		
		var ppos = global_transform.origin
		var ppos2d = Vector2(ppos.x, ppos.z)
		var npos = n.global_transform.origin
		var npos2d = Vector2(npos.x, npos.z)
		
		var param := PhysicsRayQueryParameters3D.new()
		param.from = ppos
		param.to = npos
		param.collision_mask = 0b0001 #Bit mask for the first layer
		var space_state = get_world_3d().direct_space_state
		var result := space_state.intersect_ray(param)
		if result:
			# collision at ray point
			pass
		elif abs(ppos2d.direction_to(npos2d).angle_to(facing)) < PI/4: # change to else to just target nearest enemy
			var current_dist = ppos.distance_to(npos)
			if current_dist < dist:
				dist = current_dist
				target_node = n
				target_angle = ppos.direction_to(npos + n.velocity * aim_ahead)
	
	return target_angle


# If hurt
func _on_hurtbox_area_entered(area):
	
	var hitbox = area as Hitbox
	if hitbox.caster == self || is_damage_boosted:
		return
	
	health -= hitbox.damage
	cam_gimbal.freeze_time = 10
	
	# Knockback
	var dir = hitbox.global_transform.origin.direction_to(global_transform.origin)
	var hor_kb = Vector2(dir.x, dir.z).normalized() * hitbox.knockback.x / MASS
	var vert_kb = hitbox.knockback.y / MASS
	
	# Set new velocity
	velocity += Vector3(hor_kb.x, vert_kb, hor_kb.y)
	if velocity.length() > JUMP_VELOCITY:
		velocity = velocity.normalized() * JUMP_VELOCITY
	
	state_machine.transition_to("Hurt")
	
	cam_gimbal.screenshake(0.2, 0.75)
	
	# Hit flash
	flash_color(Color.WHITE, 0.12)


func flash_color(color:Color, duration:float):
	sprite.set_shader_instance_uniform("color_overlay", color)
	await get_tree().create_timer(duration).timeout
	sprite.set_shader_instance_uniform("color_overlay", Color.TRANSPARENT)


func is_point_underwater(pos:Vector3):
	var param := PhysicsPointQueryParameters3D.new()
	param.collide_with_areas = true
	param.collide_with_bodies = false
	param.collision_mask = 1 << 6
	param.position = pos
	var space_state = get_world_3d().direct_space_state
	var results = space_state.intersect_point(param, 1)
	return results.size() != 0

