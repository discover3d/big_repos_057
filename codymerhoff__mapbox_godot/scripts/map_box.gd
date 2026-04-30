extends Node2D
class_name MapBox

const VIEWPORT_WIDTH : float = 1920.0
const VIEWPORT_HEIGHT : float = 1080.0
const MAP_TILE_GRID_SCENE : PackedScene = preload("res://scenes/map_tile_grid.tscn")
const MAP_ZOOM_TILE_GRID_SCENE : PackedScene = preload("res://scenes/map_zoom_tile_grid.tscn")
const MIN_ZOOM : float = VIEWPORT_HEIGHT / 1024.0
const MAX_ZOOM : float = 22.0

@export var starting_pan_speed : float = 600.0
@export var pan_speed_factor : float = 1.1
@export var starting_zoom_speed : float = 1.4
@export var zoom_factor : float = 1.1

@onready var camera : Camera2D = $Camera2D
@onready var tile_grids : Node2D = $ZoomTileGrids

var map_tile_grid : MapTileGrid
var map_zoom_tile_grid : MapZoomTileGrid

# Called when the node enters the scene tree for the first time.
func _ready():
	camera.zoom = Vector2(MIN_ZOOM, MIN_ZOOM)
	_init_tile_grids()

func _init_tile_grids():
	
	for i in range(23):
		if  i == 0 || i == 1 || i == 2 || i == 3:
			var m = MAP_ZOOM_TILE_GRID_SCENE.instantiate()
			m.camera = camera
			m.zoom_level = i
			m.name = "grid_zoom_%d" % i
			tile_grids.add_child(m)
	
#	map_zoom_tile_grid = MAP_ZOOM_TILE_GRID_SCENE.instantiate()
#	map_zoom_tile_grid.camera = camera
#	map_zoom_tile_grid.zoom_level = 0
#	map_zoom_tile_grid.name = "grid_zoom_%d" % 0
#	tile_grids.add_child(map_zoom_tile_grid)
	
#	map_zoom_tile_grid = MAP_ZOOM_TILE_GRID_SCENE.instantiate()
#	map_zoom_tile_grid.camera = camera
#	map_zoom_tile_grid.zoom_level = 1
#	map_zoom_tile_grid.name = "grid_zoom_%d" % 1
#	tile_grids.add_child(map_zoom_tile_grid)
#
#	map_zoom_tile_grid = MAP_ZOOM_TILE_GRID_SCENE.instantiate()
#	map_zoom_tile_grid.camera = camera
#	map_zoom_tile_grid.zoom_level = 2
#	map_zoom_tile_grid.name = "grid_zoom_%d" % 2
#	tile_grids.add_child(map_zoom_tile_grid)
##
#	map_zoom_tile_grid = MAP_ZOOM_TILE_GRID_SCENE.instantiate()
#	map_zoom_tile_grid.camera = camera
#	map_zoom_tile_grid.zoom_level = 3
#	map_zoom_tile_grid.name = "grid_zoom_%d" % 3
#	tile_grids.add_child(map_zoom_tile_grid)
#
#	map_zoom_tile_grid = MAP_ZOOM_TILE_GRID_SCENE.instantiate()
#	map_zoom_tile_grid.camera = camera
#	map_zoom_tile_grid.zoom_level = 4
#	map_zoom_tile_grid.name = "grid_zoom_%d" % 4
#	tile_grids.add_child(map_zoom_tile_grid)
#
#	map_zoom_tile_grid = MAP_ZOOM_TILE_GRID_SCENE.instantiate()
#	map_zoom_tile_grid.camera = camera
#	map_zoom_tile_grid.zoom_level = 5
#	map_zoom_tile_grid.name = "grid_zoom_%d" % 5
#	tile_grids.add_child(map_zoom_tile_grid)
	
#	map_zoom_tile_grid = MAP_ZOOM_TILE_GRID_SCENE.instantiate()
#	map_zoom_tile_grid.camera = camera
#	map_zoom_tile_grid.zoom_level = 6
#	map_zoom_tile_grid.name = "grid_zoom_%d" % 6
#	tile_grids.add_child(map_zoom_tile_grid)

#	map_zoom_tile_grid = MAP_ZOOM_TILE_GRID_SCENE.instantiate()
#	map_zoom_tile_grid.camera = camera
#	map_zoom_tile_grid.zoom_level = 7
#	map_zoom_tile_grid.name = "grid_zoom_%d" % 7
#	tile_grids.add_child(map_zoom_tile_grid)

#	map_zoom_tile_grid = MAP_ZOOM_TILE_GRID_SCENE.instantiate()
#	map_zoom_tile_grid.camera = camera
#	map_zoom_tile_grid.zoom_level = 8
#	map_zoom_tile_grid.name = "grid_zoom_%d" % 8
#	tile_grids.add_child(map_zoom_tile_grid)

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta):
	var camera_x = camera.position.x
	var camera_y = camera.position.y
	var camera_zoom = camera.zoom.x
	var pan_speed = starting_pan_speed / (camera_zoom * pan_speed_factor)
	var zoom_speed = starting_zoom_speed * zoom_factor * camera_zoom
	var change_made = false
	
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
