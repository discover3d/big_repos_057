class_name Enemy
extends PathfindingEntity


@export var health = 0.0
@export var weight = 2.0

var player : Player
var rng = RandomNumberGenerator.new()

@onready var cam_gimbal = get_viewport().get_camera_3d().get_parent() as CameraGimbal


func _ready():
	super()
	player = get_parent().get_node("Player") as Player


func _process(delta):
	if health <= 0:
		queue_free()
	attacking(player)


func _physics_process(delta):
	
	gravity = 40
	ai_move(delta, player.global_transform.origin, 2.0, false, true, false, 2.0)


func attacking(target):

	var dist = 20
	var aim_ahead = 0.35

	var can_shoot = false
	var ppos = global_transform.origin
	var npos = target.global_transform.origin
	
	var target_angle = ppos.direction_to(npos)
	
	var param := PhysicsRayQueryParameters3D.new()
	param.from = ppos
	param.to = npos
	param.collision_mask = 0b0001 #Bit mask for the first layer
	var space_state = get_world_3d().direct_space_state
	var result := space_state.intersect_ray(param)
	if result:
		# collision at ray point
		pass
	else:
		can_shoot = true
		#target_angle = ppos.direction_to(npos + target.velocity * aim_ahead * ppos.distance_to(npos) * 0.08)
		target_angle = ppos.direction_to(npos)
	
	if can_shoot:
		rng.randomize()
		var my_random_number = rng.randi_range(0, 100)
		if my_random_number < 1:
			shoot(target_angle)


func shoot(target_angle):
	var missile_scene = load("res://Fireball.tscn")
	var missile = missile_scene.instantiate()
	missile.direction = target_angle
	missile.global_transform.origin = global_transform.origin
	
	get_tree().get_root().add_child(missile)
	missile.get_node("Hitbox").caster = self


func _on_hurtbox_area_entered(area):
	
	var hitbox = area as Hitbox
	if hitbox.caster != player:
		return
	
	health -= hitbox.damage
	cam_gimbal.freeze_time = 5
	
	# Knockback
	var dir = hitbox.global_transform.origin.direction_to(global_transform.origin)
	var hor_kb = Vector2(dir.x, dir.z).normalized() * hitbox.knockback.x / weight
	var vert_kb = hitbox.knockback.y / weight
	
	# Set new velocity
	velocity += Vector3(hor_kb.x, vert_kb, hor_kb.y)
	
	cam_gimbal.screenshake(0.2, 0.75)
	flash_color(Color.WHITE, 0.12)


func flash_color(color:Color, duration:float):
	$Sprite3D.set_shader_instance_uniform("color_overlay", color)
	await get_tree().create_timer(duration).timeout
	$Sprite3D.set_shader_instance_uniform("color_overlay", Color.TRANSPARENT)
