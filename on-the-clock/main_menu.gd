extends Control

const OPTIONS_SCENE := preload("res://options.tscn")
const SAVE_SLOTS_SCENE := preload("res://scenes/ui/save_slots.tscn")
const MESSAGE_SCENE := preload("res://scenes/ui/message_popup.tscn")


func _ready() -> void:
	%Continue.disabled = not SaveSystem.has_saves()
	# hide_focus: Enter still works, but no gold outline until the player uses the keyboard.
	if %Continue.disabled:
		%NewGame.grab_focus(true)
	else:
		%Continue.grab_focus(true)


## Starts over. If there are saves, asks first, because a new game deletes all of them.
func _on_new_game_pressed() -> void:
	if SaveSystem.has_saves():
		var popup := MESSAGE_SCENE.instantiate()
		add_child(popup)
		var buttons: Array[String] = ["Start new game", "Cancel"]
		popup.setup("Start a new game?", "This deletes all your saved games. You can't get them back.", buttons, 1)
		var choice: int = await popup.chosen
		if choice != 0:
			%NewGame.grab_focus(true)
			return
		SaveSystem.delete_all_saves()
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
		%Continue.grab_focus(true)


func _on_option_pressed() -> void:
	var options := OPTIONS_SCENE.instantiate()
	add_child(options)
	options.closed.connect(%Option.grab_focus.bind(true))


func _on_quit_pressed() -> void:
	get_tree().quit()
