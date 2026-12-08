extends Control
## Pause menu, opened with Esc or the Menu button. Keeps working while the game is paused.

const OPTIONS_SCENE := preload("res://options.tscn")


func _ready() -> void:
	hide()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		if visible:
			close()
		else:
			open()


func open() -> void:
	show()
	get_tree().paused = true
	%ResumeButton.grab_focus(true)


func close() -> void:
	hide()
	get_tree().paused = false


func _on_options_button_pressed() -> void:
	var options := OPTIONS_SCENE.instantiate()
	add_child(options)
	options.closed.connect(%OptionsButton.grab_focus.bind(true))


func _on_main_menu_button_pressed() -> void:
	get_tree().paused = false
	get_tree().change_scene_to_file("res://Main menu.tscn")
