extends StaticBody3D


@export var house_exterior_path : NodePath
@export var house_interior_path : NodePath

var darkening = false
var brightening = false
var disappearing = false
var appearing = false
var door_disappearing = false
var door_appearing = false
var black_level = 0.0
var alpha_level = 1.0
var door_alpha = 1.0

@onready var cam_gimbal = get_viewport().get_camera_3d().get_parent() as CameraGimbal
@onready var house_exterior = get_node(house_exterior_path)
@onready var house_interior = get_node(house_interior_path)


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta):
	if darkening || brightening:
		if darkening:
			black_level += 0.025
			if black_level >= 1.0:
				black_level = 1.0
				darkening = false
		if brightening:
			black_level -= 0.025
			if black_level <= 0.0:
				black_level = 0.0
				brightening = false
		for n in get_all_children(get_tree().get_root()):
			if n.get("material"):
				var mat = n.material.next_pass
				if mat is ShaderMaterial:
					#n.material.set_shader_param("alpha", 1-black_level)
					mat.set_shader_param("mix_albedo", Color.BLACK)
					mat.set_shader_param("mix_level", black_level)
			if n.get("environment"):
				var mat = n.environment.sky.sky_material
				mat.set_shader_param("alpha", 1-black_level)
	
	if disappearing || appearing:
		if disappearing:
			alpha_level -= 0.025
			if alpha_level <= 0.0:
				alpha_level = 0.0
				disappearing = false
		if appearing:
			alpha_level += 0.025
			if alpha_level >= 1.0:
				alpha_level = 1.0
				appearing = false
		for n in get_all_children(get_tree().get_root()):
			if n.get("material"):
				var mat = n.material
				if mat is ShaderMaterial:
					mat.set_shader_param("alpha", alpha_level)
	
	if door_disappearing || door_appearing:
		if door_disappearing:
			door_alpha -= 0.025
			if door_alpha <= 0.5:
				door_alpha = 0.5
				door_disappearing = false
		if door_appearing:
			door_alpha += 0.025
			if door_alpha >= 1.0:
				door_alpha = 1.0
				door_appearing = false
		$MeshInstance3D.mesh.material.set_shader_param("alpha", door_alpha)


func interacted(interactor:Player):
	var interactor_trans = interactor.global_transform
	var door_trans = get_parent().global_transform
	var door_side = interactor_trans.origin.direction_to(door_trans.origin).dot(door_trans.basis.z)
	
	if door_side < 0.0:
		cam_gimbal.set_cam_angle(Vector2(-PI/12,PI/7))
		$CollisionShape3D.disabled = true
		interactor.move_toward_destination(door_trans.origin + door_trans.basis.z * 2)
		await interactor.finished_action
		interactor.look_toward_destination(door_trans.origin)
		await interactor.finished_action
		$AnimationPlayer.play("Open")
		house_interior.visible = true
		darkening = true
		await $AnimationPlayer.animation_finished
		interactor.move_toward_destination(door_trans.origin - door_trans.basis.z * 1)
		await interactor.finished_action
		disappearing = true
		#darkening = true #change this
		interactor.exit_auto()
		$AnimationPlayer.play("Close")
		$CollisionShape3D.disabled = false
		await $AnimationPlayer.animation_finished
		door_disappearing = true
	else:
		appearing = true
		#brightening = true #change this
		door_appearing = true
		$CollisionShape3D.disabled = true
		interactor.move_toward_destination(door_trans.origin - door_trans.basis.z * 1)
		await interactor.finished_action
		interactor.look_toward_destination(door_trans.origin)
		await interactor.finished_action
		$AnimationPlayer.play("Open")
		await $AnimationPlayer.animation_finished
		interactor.move_toward_destination(door_trans.origin + door_trans.basis.z * 2)
		await interactor.finished_action
		cam_gimbal.set_cam_angle()
		brightening = true
		interactor.exit_auto()
		$AnimationPlayer.play("Close")
		await $AnimationPlayer.animation_finished
		house_interior.visible = false
		$CollisionShape3D.disabled = false
		


func get_all_children(node):
	var nodes : Array = []
	for n in node.get_children():
		nodes.append(n)
		if n.get_child_count() > 0:
			nodes.append_array(get_all_children(n))
	return nodes
