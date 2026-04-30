extends Node2D
class_name MapZoomTileGrid

const INFINITY = 3.402823e+38
const MAP_BOX_TILE_SCENE : PackedScene = preload("res://scenes/map_box_tile.tscn")
const MIN_ZOOM : int = 0
const MAX_ZOOM : int = 22
const MAX_SCALE : float = 2.0
const TILE_DIMENSION : float = 512.0
const MAP_DIMENSION : float = TILE_DIMENSION * MAX_SCALE
const TOTAL_MAP_AREA : Rect2 = Rect2(0.0, 0.0, MAP_DIMENSION, MAP_DIMENSION)
const SCALE_POSITION_OFFSET : float = -(TILE_DIMENSION * MAX_SCALE) / 8.0

const SCALE_OFFSETS_BY_ZOOM : Dictionary = {
	0 : 0.0,
	1 : 0.0,
	2 : -128.0,
	3 : -256.0, # +128
	4 : -352.0, # +96
	5 : -416.0, # +64
	6 : -456.0, # +50
	7 : -480.0, # +24
	8 : -494.0, # +14
	9 : -502.0, # +8
	10 :-506.5, # +4.5
	11 : 0.0,
	12 : 0.0,
	13 : 0.0,
	14 : 0.0,
	15 : 0.0,
	16 : 0.0,
	17 : 0.0,
	18 : 0.0,
	19 : 0.0,
	20 : 0.0,
	21 : 0.0, 
	22 : 0.0
}

@export var zoom_level : int = 13
@export var center_latitude : float = 40.74858464242847
@export var center_longitude : float = -73.98597048446544
@export var pan_speed : float = 400.0
@export var zoom_speed : float = 1.4

@onready var tiles : Node2D = $Tiles

var tile_dict : Dictionary = {}
var tile_keys : Array = []
var camera : Camera2D
var scale_factor : float = 1.0
var grid_dimension_tile_count : int = 1
var tile_offset : float = 0.0
var camera_pos : Vector2 = Vector2(-1000000.0, -1000000.0)
var camera_zoom : float = -1000000.0
var camera_zoom_visibility_threshold_start : float = 0.0
var camera_zoom_visibility_threshold_end : float = INFINITY
var load_textures : bool = false

# Called when the node enters the scene tree for the first time.
func _ready():
	_calibrate_values()
	tiles.scale = Vector2(scale_factor, scale_factor)
	
	var pos_scale_offset = min(SCALE_POSITION_OFFSET * (zoom_level - 1), 0.0)
	pos_scale_offset = SCALE_OFFSETS_BY_ZOOM[zoom_level]
	tiles.position = Vector2(pos_scale_offset, pos_scale_offset)

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta):
	var changed = false
	
	if camera.position != camera_pos:
		camera_pos = camera.position
		changed = true
		
	if camera.zoom.x != camera_zoom:
		camera_zoom = camera.zoom.x
		changed = true

	if changed:
		if camera_zoom < camera_zoom_visibility_threshold_start || camera_zoom >camera_zoom_visibility_threshold_end:
			tiles.visible = false
		else:
			tiles.visible = true
			_update_tiles()
	
func _update_tiles():
	_fill_visible_area()
	_fill_the_whole_thing()
	
func _fill_visible_area():
	var viewable_rect = get_viewport_rect()
	viewable_rect.position += camera_pos
	viewable_rect.size *= scale_factor
	
	var x = 3;
	
func _fill_the_whole_thing():
	for x in range(grid_dimension_tile_count):
		for y in range(grid_dimension_tile_count):
#			if x != 0 && y != 0:
#				continue
			_create_and_place_tile(x, y)
	
func _create_and_place_tile(x : int, y : int):
	var tile_name = "tile_%02d_%07d_%07d" % [zoom_level, x, y]
	
	if tile_name in tile_dict:
		return
	
	var tile = MAP_BOX_TILE_SCENE.instantiate()
	tile.name = tile_name
	tile.x = x
	tile.y = y
	tile.zoom = zoom_level
	
	var tile_pos_x = tile_offset + (TILE_DIMENSION * x)
	var tile_pos_y = tile_offset + (TILE_DIMENSION * y)
	
	tiles.add_child(tile)
	tile.position = Vector2(tile_pos_x, tile_pos_y)
	
	if load_textures:
		tile.load_texture()

	tile_dict[tile_name] = tile
	
func _calibrate_values():
	scale_factor = _calc_scaling_level(zoom_level)
	grid_dimension_tile_count = _calc_grid_dimension_tile_count(zoom_level)
	tile_offset = _calc_tile_offset(zoom_level)
	camera_zoom_visibility_threshold_start = _calc_camera_zoom_visibility_threshold(zoom_level)
	camera_zoom_visibility_threshold_end = camera_zoom_visibility_threshold_start * 2.0

	if zoom_level == MIN_ZOOM:
		camera_zoom_visibility_threshold_start = 0.0

	if zoom_level == MAX_ZOOM:
		camera_zoom_visibility_threshold_end = INFINITY
	
func _calc_scaling_level(zoom : int):
	return MAX_SCALE / pow(2.0, float(zoom))
	
func _calc_grid_dimension_tile_count(zoom : int):
	return int(pow(2, zoom))
	
func _calc_tile_offset(zoom : int):
	if zoom == 0:
		return 0.0
	
	return float((TILE_DIMENSION / 2) * -zoom)
	
func _calc_camera_zoom_visibility_threshold(zoom : int):
	var viewport_height = get_viewport_rect().size.y
	var fill_ratio = viewport_height / (TILE_DIMENSION * MAX_SCALE)
	var threshold = pow(2.0, float(zoom)) * fill_ratio
	return threshold
	
# https://wiki.openstreetmap.org/wiki/Slippy_map_tilenames#Mathematics
# latitude and longitude are in degrees
func _location_to_tile_numbers(latitude : float, longitude : float, zoom : float) -> Array:
#	var latitude_radians = deg_to_rad(latitude)
	var n = float(pow(2, zoom))
	var x_tile = n * ((longitude + 180.0) / 360.0)
	var y_tile = (1.0 -  (log(tan(latitude * (PI / 180.0)) + (1.0 / cos(latitude * (PI / 180.0)))) / PI)  ) * pow(2, zoom_level - 1)
	return [x_tile, y_tile]
	
# https://wiki.openstreetmap.org/wiki/Slippy_map_tilenames#Mathematics
# latitude and longitude are in degrees
func _tile_numbers_to_location(x_tile : float, y_tile : float, zoom : float) -> Array:
	var n = float(pow(2, zoom))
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
	
func _input(event):
	if !tiles.visible:
		return
		
	if event is InputEventMouseButton:
		var pos = get_global_mouse_position()
		pos += Vector2(512.0, 512.0)
		print("Mouse Click/Unclick at: ", pos)
		
		var normalizing_factor = MAP_DIMENSION / pow(2.0, zoom_level)
		
		var normalized_pos = pos / Vector2(normalizing_factor, normalizing_factor)
		print("Norm pos: ", normalized_pos)
		
		var coords = _tile_numbers_to_location(normalized_pos.x, normalized_pos.y, zoom_level)
		print("Lat: %f, Lon: %f" % coords)
