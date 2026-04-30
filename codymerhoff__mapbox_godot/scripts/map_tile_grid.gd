extends Node2D
class_name MapTileGrid

const MAP_BOX_TILE_SCENE : PackedScene = preload("res://scenes/map_box_tile.tscn")
const MIN_ZOOM : int = 0
const MAX_ZOOM : int = 22
const TILE_DIMENSION : float = 512.0
const VIEWPORT_WIDTH : float = 1920.0
const VIEWPORT_HEIGHT : float = 1080.0

@export var zoom_level : int = 13
@export var center_latitude : float = 40.74858464242847
@export var center_longitude : float = -73.98597048446544
@export var pan_speed : float = 400.0
@export var zoom_speed : float = 1.4

@onready var tiles : Node2D = $Tiles

var tile_dict : Dictionary = {}
var camera : Camera2D

# Called when the node enters the scene tree for the first time.
func _ready():
	check_tiles()
	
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
	
func _create_tiles_for_rect(visible_rect : Rect2, zoom : float):
	var end_x = visible_rect.end.x
	var end_y = visible_rect.end.y
	
	var current_x = visible_rect.position.x
	
	while current_x < end_x:
		var actual_x = clampf(current_x, -180.0, 180.0)
		
		var current_y = visible_rect.position.y
		
		while current_y < end_y:
			var actual_y = clampf(current_y, -90.0, 90.0)

			var tile_coords = _location_to_tile_numbers(actual_y, actual_x, zoom)
			var tile_x = int(tile_coords[0])
			var tile_y = int(tile_coords[1])
			var tile_name = "tile_%02d_%07d_%07d" % [zoom_level, tile_x, tile_y]
			
			if tile_name not in tile_dict:
				var t = MAP_BOX_TILE_SCENE.instantiate()
				t.name = tile_name
				t.x = tile_x
				t.y = tile_y
				t.zoom = zoom
				tiles.add_child(t)
				t.global_position = Vector2(current_x, current_y)
				t.load_texture()
				tile_dict[tile_name] = t
			
			current_y += TILE_DIMENSION
		
		current_x += TILE_DIMENSION
	
#func _create_tiles():
#	var camera_position = camera.position
#	var camera_viewport_rect = camera.get_viewport_rect()
#	var camera_zoom = camera.zoom.x
#
#	print(camera_position)
#	print(camera_zoom)
#
#	var left = camera_position.x - ((camera_viewport_rect.size.x / 2.0) / camera_zoom)
#	var right = camera_position.x + ((camera_viewport_rect.size.x / 2.0) / camera_zoom)
#	var top = camera_position.y - ((camera_viewport_rect.size.y / 2.0) / camera_zoom)
#	var bottom = camera_position.y + ((camera_viewport_rect.size.y / 2.0) / camera_zoom)
#
#	var visible_width = right - left
#	var visible_height = bottom - top
#
#	var visible_rect = Rect2(left, top, visible_width, visible_height)
#	_create_tiles_for_rect(visible_rect, camera_zoom)
#
##	var tile_coords = _location_to_tile_numbers(camera_position.x, camera_position.y)
##	var tile_x = int(tile_coords[0])
##	var tile_y = int(tile_coords[1])
##	var tile_name = "tile_%02d_%07d_%07d" % [zoom_level, tile_x, tile_y]
##
##	var l_tile = MAP_BOX_TILE_SCENE.instantiate()
##	l_tile.x = tile_x
##	l_tile.y = tile_y
##	l_tile.zoom = zoom_level
##	tiles.add_child(l_tile)
##	l_tile.global_position = Vector2(left, top + (visible_height / 2.0))
##
##	var x = 3
	
func _create_tiles():
	var camera_position = camera.position
	var camera_viewport_rect = camera.get_viewport_rect()
	var camera_zoom = camera.zoom.x - 1.0
	var scaling_factor = camera_viewport_rect.size.y / TILE_DIMENSION
	
	var tile_x = 0
	var tile_y = 0
	var tile_zoom = 0
	var tile_name = "tile_%02d_%07d_%07d" % [tile_zoom, tile_x, tile_y]
	
	if tile_name in tile_dict:
		return
	
	var tile = MAP_BOX_TILE_SCENE.instantiate()
	tile.name = tile_name
	tile.x = tile_x
	tile.y = tile_y
	tile.zoom = tile_zoom

	tiles.add_child(tile)
	tile.position = camera_position
#	tile.scale = Vector2(scaling_factor, scaling_factor)
	tile.load_texture()

	tile_dict[tile_name] = tile
	
	
	
func check_tiles():
	_create_tiles()
#	var p = camera.position
#	var vp = camera.get_viewport_rect()
#	var tile_coords = _location_to_tile_numbers(p.x, p.y)
#	var tile_x = int(tile_coords[0])
#	var tile_y = int(tile_coords[1])
#	var tile_name = "tile_%02d_%07d_%07d" % [zoom_level, tile_x, tile_y]
#
#	if tile_name in tile_dict:
#		return
#
#	var tile = MAP_BOX_TILE_SCENE.instantiate()
#	tile.name = tile_name
#	tile.x = tile_x
#	tile.y = tile_y
#	tile.zoom = zoom_level
#
#	tiles.add_child(tile)
#	tile.position = p
#	tile.load_texture()
#
#	tile_dict[tile_name] = tile
