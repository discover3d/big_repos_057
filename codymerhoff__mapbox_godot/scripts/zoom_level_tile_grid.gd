extends Node2D
class_name ZoomLevelTileGrid

const MAP_BOX_TILE_SCENE : PackedScene = preload("res://scenes/map_box_tile.tscn")
const MIN_ZOOM : int = 0
const MAX_ZOOM : int = 22
const TILE_DIMENSION : float = 512.0
const VIEWPORT_WIDTH : float = 1920.0
const VIEWPORT_HEIGHT : float = 1080.0

@export var zoom_level : int = 13
@export var center_latitude : float = 40.74858464242847
@export var center_longitude : float = -73.98597048446544
@export var rows : int = 2
@export var columns : int = 3
@export var pan_speed : float = 400.0
@export var zoom_speed : float = 1.4

@onready var tiles : Node2D = $Tiles
@onready var tile_area_shape : CollisionShape2D = $Tiles/TileArea/TileAreaShape
@onready var camera : Camera2D = $Camera2D

var total_grid_width : float = 0.0
var total_grid_height : float = 0.0

# Called when the node enters the scene tree for the first time.
func _ready():
	_init_tiles()

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta):
	var camera_x = camera.position.x
	var camera_y = camera.position.y
	var camera_zoom = camera.zoom.x
	
	if Input.is_action_pressed("right"):
		camera_x += pan_speed * delta
		
	if Input.is_action_pressed("left"):
		camera_x -= pan_speed * delta
		
	if Input.is_action_pressed("up"):
		camera_y -= pan_speed * delta
		
	if Input.is_action_pressed("down"):
		camera_y += pan_speed * delta
		
	if Input.is_action_pressed("zoom_in"):
		camera_zoom += zoom_speed * delta
		
	if Input.is_action_pressed("zoom_out"):
		camera_zoom -= zoom_speed * delta

	camera.position = Vector2(camera_x, camera_y)
	camera.zoom = Vector2(camera_zoom, camera_zoom)

## Called every frame. 'delta' is the elapsed time since the previous frame.
#func _process(delta):
#	var tiles_x = tile_area_shape.position.x
#	var tiles_y = tile_area_shape.position.y
#	var tiles_scale = tile_area_shape.scale.x
#	var zoom_adjusted = false
#
#	if Input.is_action_pressed("right"):
#		tiles_x -= pan_speed * delta
#
#	if Input.is_action_pressed("left"):
#		tiles_x += pan_speed * delta
#
#	if Input.is_action_pressed("up"):
#		tiles_y += pan_speed * delta
#
#	if Input.is_action_pressed("down"):
#		tiles_y -= pan_speed * delta
#
#	if Input.is_action_pressed("zoom_in"):
#		tiles_scale += zoom_speed * delta
#		zoom_adjusted = true
#
#	if Input.is_action_pressed("zoom_out"):
#		tiles_scale -= zoom_speed * delta
#		zoom_adjusted = true
#
##	if zoom_adjusted:
##		var x_offset = (1.0 - tiles_scale) * total_grid_width
##		var y_offset = (1.0 - tiles_scale) * total_grid_height
##
##		tiles_x += x_offset
##		tiles_y += y_offset
##		print("tiles_scale: %f, x_offset: %f, y_offset: %f, tiles_x: %f, tiles_y: %f" % [tiles_scale, x_offset, y_offset, tiles_x, tiles_y])
#
#	tile_area_shape.position = Vector2(tiles_x, tiles_y)
#	tile_area_shape.scale = Vector2(tiles_scale, tiles_scale)
	
func _init_tiles():
	total_grid_width = TILE_DIMENSION * columns
	total_grid_height = TILE_DIMENSION * rows
	
	var center_tile_numbers = _location_to_tile_numbers(center_latitude, center_longitude)
	var center_tile_x = int(center_tile_numbers[0])
	var center_tile_y = int(center_tile_numbers[1])
	
	var x_offset = (total_grid_width - VIEWPORT_WIDTH) / 2.0
	var y_offset = (total_grid_height - VIEWPORT_HEIGHT) / 2.0
	
	var upper_left_x = center_tile_x - int(columns / 2)
	var upper_left_y = center_tile_y - int(rows / 2)
	
	var current_x = (-total_grid_width / 2.0) + (TILE_DIMENSION / 2.0)

	for x in range(columns):
		var current_y = (-total_grid_height / 2.0) + (TILE_DIMENSION / 2.0)
		
		for y in range(rows):
			var tile : MapBoxTile = MAP_BOX_TILE_SCENE.instantiate()
			tile.zoom = zoom_level
			tile.x = upper_left_x + x
			tile.y = upper_left_y + y
			tile.name = "tile_%02d_%07d_%07d" % [zoom_level, tile.x, tile.y]
			tile_area_shape.add_child(tile)
#			tile.position = Vector2(TILE_DIMENSION * x - x_offset, TILE_DIMENSION * y - y_offset)
#			tile.position = Vector2(TILE_DIMENSION * x, TILE_DIMENSION * y)
			tile.position = Vector2(current_x, current_y)
			current_y += TILE_DIMENSION
			tile.load_texture()
		
		current_x += TILE_DIMENSION

# https://wiki.openstreetmap.org/wiki/Slippy_map_tilenames#Mathematics
# latitude and longitude are in degrees
func _location_to_tile_numbers(latitude : float, longitude : float) -> Array:
#	var latitude_radians = deg_to_rad(latitude)
	var n = float(pow(2, zoom_level))
	var x_tile = n * ((longitude + 180.0) / 360.0)
	var y_tile = (1.0 -  (log(tan(latitude * (PI / 180.0)) + (1.0 / cos(latitude * (PI / 180.0)))) / PI)  ) * pow(2, zoom_level - 1)
	return [x_tile, y_tile]
	
# https://wiki.openstreetmap.org/wiki/Slippy_map_tilenames#Mathematics
# latitude and longitude are in degrees
func _tile_numbers_to_location(x_tile : float, y_tile : float) -> Array:
	var n = float(pow(2, zoom_level))
	var longitude = ((x_tile / n) * 360.0) - 180.0
	var latitude = atan(sinh(PI - ((y_tile / n) * 2 * PI))) * (180.0 / PI)
	return [latitude, longitude]
	
func _max_tiles_for_zoom_level(zoom : int) -> int:
	assert(zoom >= MIN_ZOOM && zoom <= MAX_ZOOM)
	return pow(pow(2, 2 * zoom), 2)
	
func _asinh(x : float):
	return log(x + sqrt(pow(x, 2.0) + 1))
	
func _sec(x : float):
	return 1.0 / cos(x)
