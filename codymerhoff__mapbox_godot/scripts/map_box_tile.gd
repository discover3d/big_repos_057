extends Node2D
class_name MapBoxTile

const BASE_URL : String = "https://api.mapbox.com/styles/v1"
const URL_FORMAT_STRING : String = "%s/%s/%s/tiles/%d/%d/%d/%d?access_token=%s"
const TILE_SIZE : int = 512
const TYPE_PNG : String = "png"
const TYPE_JPG : String = "jpg"
const STYLE_IMG_TYPES : Dictionary = {
	"streets-v12": TYPE_PNG,
	"outdoors-v12": TYPE_PNG,
	"light-v11": TYPE_PNG,
	"dark-v11": TYPE_PNG,
	"satellite-v9": TYPE_JPG,
	"satellite-streets-v12": TYPE_JPG,
	"navigation-day-v1": TYPE_PNG,
	"navigation-night-v1": TYPE_PNG
}

signal on_screen(tile : MapBoxTile)
signal off_screen(tile : MapBoxTile)

@export var local_image_cache_dir = "user://"

@onready var http_request : HTTPRequest = $HTTPRequest
@onready var tile : Sprite2D = $Tile
@onready var coordinate_label : Label = $CoordinateLabel
@onready var on_screen_notifier : VisibleOnScreenNotifier2D = $VisibleOnScreenNotifier2D

var mapbox_token : String = "pk.eyJ1IjoibWVyZnRlY2giLCJhIjoiY2xvdnRzZ3VhMHJ0ZjJpbnZtd2xoeWNpMCJ9.itAL_MDoAPa-vgz26vLWqw"
var username : String = "mapbox"
#var style_id : String = "satellite-v9"
#var style_id : String = "satellite-streets-v12"
var style_id : String = "streets-v12"
var zoom : int = 0
var x : int = 0
var y : int = 0
var url : String = ""
var image_type : String = TYPE_PNG

# Called when the node enters the scene tree for the first time.
func _ready():
	http_request.request_completed.connect(_on_request_completed)
	on_screen_notifier.screen_entered.connect(_on_screen_entered)
	on_screen_notifier.screen_exited.connect(_on_screen_exited)
	coordinate_label.text = "%d, %d, %d" % [zoom, x, y]
	
	if style_id in STYLE_IMG_TYPES:
		image_type = STYLE_IMG_TYPES[style_id]
	
func _load_tile_from_map_box():
	var url = URL_FORMAT_STRING % [BASE_URL, username, style_id, TILE_SIZE, zoom, x, y, mapbox_token]
	http_request.request(url)
	
func _on_request_completed(result : int, response_code : int, headers : PackedStringArray, body : PackedByteArray):
	print("Request completed")
	print("result: %d, response_code: %d" % [result, response_code])
	
	var img = Image.new()
	
	match image_type:
		TYPE_JPG:
			img.load_jpg_from_buffer(body)
		TYPE_PNG:
			img.load_png_from_buffer(body)
			
	img.generate_mipmaps()
	
	_cache_image_to_local(body)
	GlobalInfo.tile_cache[url] = ImageTexture.create_from_image(img)
	
	tile.texture = GlobalInfo.tile_cache[url]
	
func _cache_image_to_local(data : PackedByteArray):
	var dir_path = "/".join([local_image_cache_dir, username, style_id, str(TILE_SIZE), str(zoom), str(x)])
	var file_path = "/".join([dir_path, "%d.jpg" % y])
	
	if !DirAccess.dir_exists_absolute(dir_path):
		DirAccess.make_dir_recursive_absolute(dir_path)
	
	var file = FileAccess.open(file_path, FileAccess.WRITE)
	file.store_buffer(data)
	file.close()
	
func _load_image_from_local():
	var file_name = "%d.%s" % [y, image_type]
	var file_path = "/".join([local_image_cache_dir, username, style_id, str(TILE_SIZE), str(zoom), str(x), file_name])
	var array = FileAccess.get_file_as_bytes(file_path)
	
	var img = Image.new()
	img.load_jpg_from_buffer(array)
	img.generate_mipmaps()
	
	GlobalInfo.tile_cache[url] = ImageTexture.create_from_image(img)
	
func _image_exists_in_local() -> bool:
	var file_name = "%d.%s" % [y, image_type]
	var file_path = "\\".join([local_image_cache_dir, username, style_id, str(TILE_SIZE), str(zoom), str(x), file_name])
	return FileAccess.file_exists(file_path)
	
func _on_screen_entered():
#	print("%s ENTERED SCREEN" % name)
	on_screen.emit(self)
	
func _on_screen_exited():
#	print("%s EXITED SCREEN" % name)
	off_screen.emit(self)
	
func is_on_screen() -> bool:
	return on_screen_notifier.is_on_screen()
	
func load_texture():
	url = URL_FORMAT_STRING % [BASE_URL, username, style_id, TILE_SIZE, zoom, x, y, mapbox_token]
	
	if GlobalInfo.tile_cache.has(url):
		print("Loading from in-memory cache")
		tile.texture = GlobalInfo.tile_cache[url]
	elif _image_exists_in_local():
		print("Loading from local storage")
		_load_image_from_local()
		tile.texture = GlobalInfo.tile_cache[url]
	else:
		print("Loading from MapBox")
		_load_tile_from_map_box()
