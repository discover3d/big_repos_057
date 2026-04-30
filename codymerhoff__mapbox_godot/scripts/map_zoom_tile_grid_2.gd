extends Node2D
class_name MapZoomTileGrid2

const INFINITY = 3.402823e+38
const MAP_BOX_TILE_SCENE : PackedScene = preload("res://scenes/map_box_tile.tscn")
const MIN_ZOOM : int = 1
const MAX_ZOOM : int = 22
const MAX_SCALE : float = 256.0
const TILE_DIMENSION : float = 512.0
const MAP_DIMENSION : float = TILE_DIMENSION * MAX_SCALE
const TOTAL_MAP_AREA : Rect2 = Rect2(-MAP_DIMENSION / 2.0, -MAP_DIMENSION / 2.0, MAP_DIMENSION, MAP_DIMENSION)

@export var zoom_level : int = 13

var tile_dict : Dictionary = {}
var tile_keys : Array = []
var camera : Camera2D
var scale_factor : float = 1.0
var grid_dimension_tile_count : int = 1
var tile_offset : float = 0.0
var local_tile_dimension : float = TILE_DIMENSION
var camera_pos : Vector2 = Vector2(-1000000.0, -1000000.0)
var camera_zoom : float = -1000000.0
var camera_zoom_visibility_threshold_start : float = 0.0
var camera_zoom_visibility_threshold_end : float = INFINITY
var load_textures : bool = true

# Called when the node enters the scene tree for the first time.
func _ready():
	_calibrate_values()

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta):
	var changed = false
	
	if camera.position != camera_pos:
		camera_pos = camera.position
		changed = true
		
	if camera.zoom.x != camera_zoom:
		camera_zoom = camera.zoom.x
		changed = true

#	if changed:
#		_update_tiles()

	if changed:
		if camera_zoom < camera_zoom_visibility_threshold_start || camera_zoom >camera_zoom_visibility_threshold_end:
			visible = false
		else:
			visible = true
			_update_tiles()
	
func _update_tiles():
	_fill_visible_area()
#	_fill_the_whole_thing()
	
func _fill_visible_area():
	var camera_view = _get_camera_view_in_global_coordinates()
	var intersect = TOTAL_MAP_AREA.intersection(camera_view)
	var visible_map_rect = Rect2(intersect.position + Vector2(MAP_DIMENSION / 2.0, MAP_DIMENSION / 2.0), intersect.size)
	_load_tiles_for_rect(visible_map_rect)
	
func _load_tiles_for_rect(visible_map_rect : Rect2):
	var scaled_start_for_zoom = visible_map_rect.position / Vector2(local_tile_dimension, local_tile_dimension)
	var scaled_end_for_zoom = visible_map_rect.end / Vector2(local_tile_dimension, local_tile_dimension)
	
	var start_x = int(scaled_start_for_zoom.x)
	var start_y = int(scaled_start_for_zoom.y)
	var end_x = int(scaled_end_for_zoom.x) + 1
	var end_y = int(scaled_end_for_zoom.y) + 1
	
	end_x = min(end_x, grid_dimension_tile_count)
	end_y = min(end_y, grid_dimension_tile_count)
	
	for x in range(start_x, end_x, 1):
		for y in range(start_y, end_y, 1):
			_create_and_place_tile(x, y)
	
	var x = 3
	
func _get_camera_view_in_global_coordinates() -> Rect2:
	# Get the screen dimensions
	var viewable_rect = get_viewport_rect()
	
	# Translate by the position of the camera
	viewable_rect.position += camera.global_position
	
	# Scale the view rectange with respect to camera zoom
	viewable_rect.size /= camera.zoom.x
	
	# Offset the "position" (top-left corner) of the view rectangle
	viewable_rect.position -= viewable_rect.size / 2.0
	return viewable_rect
	
func _fill_the_whole_thing():
	for x in range(grid_dimension_tile_count):
		for y in range(grid_dimension_tile_count):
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
	
#	var tile_pos_x = tile_offset + (TILE_DIMENSION * x)
#	var tile_pos_y = tile_offset + (TILE_DIMENSION * y)

	var tile_pos_x = tile_offset + (local_tile_dimension * x)
	var tile_pos_y = tile_offset + (local_tile_dimension * y)

	add_child(tile)
	tile.position = Vector2(tile_pos_x, tile_pos_y)
	tile.scale = Vector2(scale_factor, scale_factor)
	
	if load_textures:
		tile.load_texture()

	tile_dict[tile_name] = tile
	
func _calibrate_values():
	scale_factor = _calc_scaling_level(zoom_level)
	local_tile_dimension = _calc_local_tile_dimension(scale_factor)
	grid_dimension_tile_count = _calc_grid_dimension_tile_count(zoom_level)
	tile_offset = _calc_tile_offset(zoom_level, local_tile_dimension)
	camera_zoom_visibility_threshold_start = _calc_camera_zoom_visibility_threshold(zoom_level)
	camera_zoom_visibility_threshold_end = camera_zoom_visibility_threshold_start * 2.0

	if zoom_level == MIN_ZOOM:
		camera_zoom_visibility_threshold_start = 0.0

	if zoom_level == MAX_ZOOM:
		camera_zoom_visibility_threshold_end = INFINITY
	
func _calc_local_tile_dimension(scaling : float):
	return TILE_DIMENSION * scaling
	
func _calc_scaling_level(zoom : int):
	return MAX_SCALE / pow(2.0, float(zoom))
	
func _calc_grid_dimension_tile_count(zoom : int):
	return int(pow(2, zoom))
	
func _calc_tile_offset(zoom : int, tile_dimension : float):
	if zoom == 0:
		return 0.0
	
	return (-MAP_DIMENSION / 2.0) + (tile_dimension / 2.0)
	
func _calc_camera_zoom_visibility_threshold(zoom : int):
	var viewport_height = get_viewport_rect().size.y
	var fill_ratio = viewport_height / (TILE_DIMENSION * MAX_SCALE)
	var threshold = pow(2.0, float(zoom - 2)) * fill_ratio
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
	if !visible:
		return
		
	if event is InputEventMouseButton:
		var pos = get_global_mouse_position()
		print("Mouse Click/Unclick at: ", pos)
		
		pos += Vector2(MAP_DIMENSION / 2.0, MAP_DIMENSION / 2.0)
		print("Adjusted pos: ", pos)
		
		var normalizing_factor = MAP_DIMENSION / pow(2.0, zoom_level)
		
		var normalized_pos = pos / Vector2(normalizing_factor, normalizing_factor)
		print("Norm pos: ", normalized_pos)
		
		var coords = _tile_numbers_to_location(normalized_pos.x, normalized_pos.y, zoom_level)
		print("Lat: %f, Lon: %f" % coords)
