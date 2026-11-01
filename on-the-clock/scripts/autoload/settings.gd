extends Node
## Loads, applies and saves the player's settings in user://settings.cfg.

const PATH := "user://settings.cfg"
## Audio buses, set up in default_bus_layout.tres (Audio tab at the bottom of the editor).
const BUSES: Array[String] = ["Master", "Music", "SFX"]

## Bus name -> volume from 0.0 to 1.0.
var volumes: Dictionary = {"Master": 1.0, "Music": 0.8, "SFX": 0.8}
var fullscreen := false


func _ready() -> void:
	load_settings()
	for bus in BUSES:
		_apply_volume(bus)
	_apply_window_mode()


func set_volume(bus: String, value: float) -> void:
	volumes[bus] = clampf(value, 0.0, 1.0)
	_apply_volume(bus)


func set_fullscreen(enabled: bool) -> void:
	fullscreen = enabled
	_apply_window_mode()


func save_settings() -> void:
	var config := ConfigFile.new()
	for bus in BUSES:
		config.set_value("audio", bus, volumes[bus])
	config.set_value("display", "fullscreen", fullscreen)
	config.save(PATH)


func load_settings() -> void:
	var config := ConfigFile.new()
	if config.load(PATH) != OK:
		return
	for bus in BUSES:
		volumes[bus] = float(config.get_value("audio", bus, volumes[bus]))
	fullscreen = bool(config.get_value("display", "fullscreen", fullscreen))


func _apply_volume(bus: String) -> void:
	var index := AudioServer.get_bus_index(bus)
	if index == -1:
		return
	var volume: float = volumes[bus]
	AudioServer.set_bus_volume_db(index, linear_to_db(maxf(volume, 0.0001)))
	AudioServer.set_bus_mute(index, volume <= 0.0)


func _apply_window_mode() -> void:
	if fullscreen:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
	elif DisplayServer.window_get_mode() == DisplayServer.WINDOW_MODE_FULLSCREEN:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
