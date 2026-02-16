extends Node
## Persists user preferences to user://settings.cfg.

const SETTINGS_PATH := "user://settings.cfg"

var config := ConfigFile.new()

# Defaults
var master_volume: float = 1.0
var sfx_volume: float = 1.0
var bgm_volume: float = 0.8
var fullscreen: bool = true
var vsync: bool = true

func _ready() -> void:
	_load_settings()


func _load_settings() -> void:
	var err := config.load(SETTINGS_PATH)
	if err != OK:
		return  # Use defaults
	master_volume = config.get_value("audio", "master_volume", 1.0)
	sfx_volume = config.get_value("audio", "sfx_volume", 1.0)
	bgm_volume = config.get_value("audio", "bgm_volume", 0.8)
	fullscreen = config.get_value("display", "fullscreen", true)
	vsync = config.get_value("display", "vsync", true)
	_apply_settings()


func save_settings() -> void:
	config.set_value("audio", "master_volume", master_volume)
	config.set_value("audio", "sfx_volume", sfx_volume)
	config.set_value("audio", "bgm_volume", bgm_volume)
	config.set_value("display", "fullscreen", fullscreen)
	config.set_value("display", "vsync", vsync)
	config.save(SETTINGS_PATH)


func _apply_settings() -> void:
	# Apply audio levels via AudioServer when buses exist
	# Apply display settings
	if fullscreen:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
	else:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
	DisplayServer.window_set_vsync_mode(
		DisplayServer.VSYNC_ENABLED if vsync else DisplayServer.VSYNC_DISABLED
	)
