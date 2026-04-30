extends Node2D
class_name MapBox2

const MAP_ZOOM_TILE_GRID_SCENE : PackedScene = preload("res://scenes/map_zoom_tile_grid_2.tscn")
const MIN_ZOOM : float = 0.01
const MAX_ZOOM : float = 500.0

@export var starting_pan_speed : float = 600.0
@export var pan_speed_factor : float = 1.1
@export var starting_zoom_speed : float = 1.4
@export var zoom_factor : float = 1.1
@export var starting_camera_x : float = -4218.636
@export var starting_camera_y : float = -11812.164
@export var starting_camera_zoom : float = 0.016

@onready var camera : Camera2D = $Camera2D

# Called when the node enters the scene tree for the first time.
func _ready():
	_init_camera()
	_init_tile_grids()
	
func _init_camera():
	camera.zoom = Vector2(starting_camera_zoom, starting_camera_zoom)
	camera.position = Vector2(starting_camera_x, starting_camera_y)
	
func _init_tile_grids():
	for i in range(23):
		var mg = MAP_ZOOM_TILE_GRID_SCENE.instantiate()
		mg.camera = camera
		mg.zoom_level = i
		add_child(mg)

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta):
	var camera_x = camera.position.x
	var camera_y = camera.position.y
	var camera_zoom = camera.zoom.x
	var pan_speed = starting_pan_speed / (camera_zoom * pan_speed_factor)
	var zoom_speed = starting_zoom_speed * zoom_factor * camera_zoom
	var change_made = false
	
	if Input.is_action_just_pressed("Exit"):
		get_tree().quit()
	
	if Input.is_action_pressed("right"):
		camera_x += pan_speed * delta
		change_made = true
		
	if Input.is_action_pressed("left"):
		camera_x -= pan_speed * delta
		change_made = true
		
	if Input.is_action_pressed("up"):
		camera_y -= pan_speed * delta
		change_made = true
		
	if Input.is_action_pressed("down"):
		camera_y += pan_speed * delta
		change_made = true

	if Input.is_action_pressed("zoom_in"):
		camera_zoom += zoom_speed * delta
		camera_zoom = clampf(camera_zoom, MIN_ZOOM, MAX_ZOOM)
		change_made = abs(camera_zoom - camera.zoom.x) > 0.0

	if Input.is_action_pressed("zoom_out"):
		camera_zoom -= zoom_speed * delta
		camera_zoom = clampf(camera_zoom, MIN_ZOOM, MAX_ZOOM)
		change_made = abs(camera_zoom - camera.zoom.x) > 0.0

	if change_made:
		camera.position = Vector2(camera_x, camera_y)
		camera.zoom = Vector2(camera_zoom, camera_zoom)
