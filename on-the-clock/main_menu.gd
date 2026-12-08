extends Control

const OPTIONS_SCENE := preload("res://options.tscn")
const SAVE_SLOTS_SCENE := preload("res://scenes/ui/save_slots.tscn")


func _ready() -> void:
	%Continue.disabled = not SaveSystem.has_saves()
	if %Continue.disabled:
		%NewGame.grab_focus()
	else:
		%Continue.grab_focus()


func _on_new_game_pressed() -> void:
	GameState.new_game()
	get_tree().change_scene_to_file("res://Game.tscn")


## Shows all saves, newest first. Picking one loads it.
func _on_continue_pressed() -> void:
	var save_slots := SAVE_SLOTS_SCENE.instantiate()
	add_child(save_slots)
	save_slots.open_for_loading()
	var slot: int = await save_slots.finished
	if slot > 0 and SaveSystem.load_slot(slot):
		get_tree().change_scene_to_file("res://Game.tscn")
	else:
		%Continue.grab_focus()


func _on_option_pressed() -> void:
	var options := OPTIONS_SCENE.instantiate()
	add_child(options)
	options.closed.connect(%Option.grab_focus)


func _on_quit_pressed() -> void:
	get_tree().quit()
