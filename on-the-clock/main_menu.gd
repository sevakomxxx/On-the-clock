extends Control

const OPTIONS_SCENE := preload("res://options.tscn")


func _ready() -> void:
	%Start.grab_focus()


func _on_start_pressed() -> void:
	GameState.new_game()
	get_tree().change_scene_to_file("res://Game.tscn")


func _on_option_pressed() -> void:
	var options := OPTIONS_SCENE.instantiate()
	add_child(options)
	options.closed.connect(%Option.grab_focus)


func _on_quit_pressed() -> void:
	get_tree().quit()
