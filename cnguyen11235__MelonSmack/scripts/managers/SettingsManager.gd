extends Node

# Settings manager for game configuration and player preferences
signal settings_changed(setting_name: String, value)

var settings: Dictionary = {
	"master_volume": 1.0,
	"music_volume": 0.7,
	"sfx_volume": 0.8,
	"fullscreen": false,
	"vsync": true,
	"auto_save": true,
	"auto_save_interval": 60.0,
	"notification_duration": 3.0,
	"game_speed": 1.0,
	"show_tutorials": true,
	"colorblind_mode": false
}

const SETTINGS_FILE = "user://settings.cfg"

func _ready():
	load_settings()
	apply_settings()
	print("SettingsManager initialized")

func load_settings():
	var config = ConfigFile.new()
	if config.load(SETTINGS_FILE) == OK:
		for setting_name in settings:
			if config.has_section_key("settings", setting_name):
				settings[setting_name] = config.get_value("settings", setting_name)

func save_settings():
	var config = ConfigFile.new()
	for setting_name in settings:
		config.set_value("settings", setting_name, settings[setting_name])
	config.save(SETTINGS_FILE)

func apply_settings():
	# Audio settings
	if has_node("/root/AudioManager"):
		AudioManager.set_music_volume(settings["music_volume"])
		AudioManager.set_sfx_volume(settings["sfx_volume"])
	
	# Display settings
	if settings["fullscreen"]:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
	else:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
	
	if settings["vsync"]:
		DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_ENABLED)
	else:
		DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	
	# Game settings
	if has_node("/root/GameStateManager"):
		GameStateManager.set_game_speed(settings["game_speed"])

func set_setting(setting_name: String, value):
	if setting_name in settings:
		settings[setting_name] = value
		settings_changed.emit(setting_name, value)
		_apply_individual_setting(setting_name, value)
		save_settings()

func get_setting(setting_name: String):
	return settings.get(setting_name, null)

func _apply_individual_setting(setting_name: String, value):
	match setting_name:
		"master_volume":
			AudioServer.set_bus_volume_db(0, linear_to_db(value))
		"music_volume":
			if has_node("/root/AudioManager"):
				AudioManager.set_music_volume(value)
		"sfx_volume":
			if has_node("/root/AudioManager"):
				AudioManager.set_sfx_volume(value)
		"fullscreen":
			if value:
				DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
			else:
				DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
		"vsync":
			if value:
				DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_ENABLED)
			else:
				DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
		"game_speed":
			if has_node("/root/GameStateManager"):
				GameStateManager.set_game_speed(value)

func reset_to_defaults():
	settings = {
		"master_volume": 1.0,
		"music_volume": 0.7,
		"sfx_volume": 0.8,
		"fullscreen": false,
		"vsync": true,
		"auto_save": true,
		"auto_save_interval": 60.0,
		"notification_duration": 3.0,
		"game_speed": 1.0,
		"show_tutorials": true,
		"colorblind_mode": false
	}
	apply_settings()
	save_settings()

func get_all_settings() -> Dictionary:
	return settings.duplicate()

# Convenience methods for common settings
func toggle_fullscreen():
	set_setting("fullscreen", not settings["fullscreen"])

func toggle_vsync():
	set_setting("vsync", not settings["vsync"])

func toggle_auto_save():
	set_setting("auto_save", not settings["auto_save"])

func is_auto_save_enabled() -> bool:
	return settings["auto_save"]

func get_auto_save_interval() -> float:
	return settings["auto_save_interval"]