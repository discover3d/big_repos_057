class_name CameraGimbal
extends Node3D


@onready var target = owner.get_node("Player") as Player
@onready var cam = $Camera3D as Camera3D

var is_following = true
var target_y = 0
var recorrect_rate = 5

var default_rot = Vector2(-PI/6, 0)
var target_rot = default_rot
var unfiltered_rot = default_rot
var last_rot = default_rot
var rot_rate = 0.025
var rot_phase = 1
var ease_curve = -2

var shake_magnitude = 0
var shake_decay = 0
var shake_restrain = 1
var shake_scale = Vector2.ONE
var offset = Vector2.ZERO
var freeze_time = 0
var rng = RandomNumberGenerator.new()


func _ready():
	#rotation = Vector3(default_rot.x, default_rot.y, 0)
	# 24 is the game resolution width (480) times the sprite pixel size (0.05)
	# 12 is half that
	cam.set_fov(2*rad2deg(atan(12/cam.transform.origin.z)))


func _physics_process(delta):
	
	if freeze_time > 0:
		if get_tree().paused:
			freeze_time -= 1
		else:
			get_tree().paused = true
			
		if freeze_time <= 0:
			get_tree().paused = false
	
	# Orbit the camera (for debugging)
	var ui_hor = Input.get_action_strength("ui_right") - Input.get_action_strength("ui_left")
	rotation.y += ui_hor * delta
	
	var ui_vert = Input.get_action_strength("ui_down") - Input.get_action_strength("ui_up")
	if ui_vert != 0:
		cam.transform.origin.z += ui_vert * delta * 15
	else:
		cam.transform.origin.z = lerp(cam.transform.origin.z, 40, 0.1)
	
	
	# Lerp camera to target rotation
	if rot_phase < 1:
		rot_phase += rot_rate * delta
		rot_phase = clamp(rot_phase + rot_rate, 0, 1)
		rotation.y = lerp_angle(last_rot.y, target_rot.y, ease(rot_phase, ease_curve))
		rotation.x = lerp_angle(last_rot.x, target_rot.x, ease(rot_phase, ease_curve))
	transform = transform.orthonormalized()
	
	# Adjust camera 
	var clamp_region = 120
	if is_following:
		if target is Player:
			if target.is_on_floor() or target.get_node("StateMachine/Swimming").hit_water:
				target_y = target.global_transform.origin.y
			
			target_y = clamp(target_y, target.global_transform.origin.y-4, target.global_transform.origin.y+4)
			global_transform.origin = Vector3(
				clamp(target.global_transform.origin.x, -clamp_region, clamp_region),
				snapped(lerp(global_transform.origin.y, target_y, recorrect_rate * delta), 0.0025),
				clamp(target.global_transform.origin.z, -clamp_region, clamp_region)
			)
			
			# Set upper and lower bounds for camera range
			if global_transform.origin.y > target.global_transform.origin.y + 8:
				global_transform.origin.y = target.global_transform.origin.y + 8
				target_y = global_transform.origin.y
			if global_transform.origin.y < target.global_transform.origin.y - 6:
				global_transform.origin.y = target.global_transform.origin.y - 6
				target_y = global_transform.origin.y
	
	
	if shake_magnitude > 0:
		rng.randomize()
		offset.x = lerp(offset.x, rng.randf_range(-shake_magnitude, shake_magnitude), shake_restrain)
		offset.y = lerp(offset.y, rng.randf_range(-shake_magnitude, shake_magnitude), shake_restrain)
		offset *= shake_scale
		shake_magnitude *= shake_decay
		if shake_magnitude < 0.005:
			shake_magnitude = 0
	else:
		offset = Vector2.ZERO
		shake_magnitude = 0
		shake_decay = 0
	
	cam.h_offset = offset.x
	cam.v_offset = offset.y


func set_cam_angle(angle = default_rot):
	rot_phase = 0
	last_rot = Vector2(rotation.x, rotation.y)
	target_rot = angle


func screenshake(magnitude : float, decay : float, scale_vec = Vector2.ONE):
	shake_magnitude = magnitude
	shake_decay = decay
	shake_scale = scale_vec
