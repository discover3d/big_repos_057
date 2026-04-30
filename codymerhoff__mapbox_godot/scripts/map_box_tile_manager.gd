extends Node
class_name MapBoxTileManager

const BASE_URL : String = "https://api.mapbox.com/styles/v1"
const URL_FORMAT_STRING = "%s/%s/%s/tiles/%d/%d/%d/%d?access_token=%s"

@onready var http_request : HTTPRequest = $HTTPRequest

var mapbox_token : String = "pk.eyJ1IjoibWVyZnRlY2giLCJhIjoiY2xvdnRzZ3VhMHJ0ZjJpbnZtd2xoeWNpMCJ9.itAL_MDoAPa-vgz26vLWqw"
var username : String = "mapbox"
var style_id : String = "satellite-v9"
var tile_size : int = 512
var cache : Dictionary = {}

# Called when the node enters the scene tree for the first time.
func _ready():
	http_request.request_completed.connect(_on_request_completed)
	
func _on_request_completed(result, response_code, headers, body):
	print(response_code)

func get_tile(zoom : int, x : int, y : int):
	var url = URL_FORMAT_STRING % [BASE_URL, username, style_id, tile_size, zoom, x, y]
	$HTTPRequest.request(url)
