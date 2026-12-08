extends Control
## Options screen. It opens on top of the main menu or the pause menu,
## and frees itself when closed.

signal closed

@onready var master_slider: HSlider = %MasterSlider
@onready var music_slider: HSlider = %MusicSlider
@onready var sfx_slider: HSlider = %SfxSlider
@onready var fullscreen_check: CheckButton = %FullscreenCheck


func _ready() -> void:
	master_slider.set_value_no_signal(Settings.volumes["Master"])
	music_slider.set_value_no_signal(Settings.volumes["Music"])
	sfx_slider.set_value_no_signal(Settings.volumes["SFX"])
	fullscreen_check.set_pressed_no_signal(Settings.fullscreen)
	%Back.grab_focus(true)


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		_on_back_pressed()


func _on_master_slider_value_changed(value: float) -> void:
	Settings.set_volume("Master", value)


func _on_music_slider_value_changed(value: float) -> void:
	Settings.set_volume("Music", value)


func _on_sfx_slider_value_changed(value: float) -> void:
	Settings.set_volume("SFX", value)


func _on_fullscreen_check_toggled(toggled_on: bool) -> void:
	Settings.set_fullscreen(toggled_on)


func _on_back_pressed() -> void:
	Settings.save_settings()
	closed.emit()
	queue_free()
