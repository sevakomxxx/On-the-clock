extends Control
## The list of save slots.
## Saving (after sleeping): all 50 slots, pick an empty one or overwrite an old one.
## Loading (Continue): only the used slots, newest first.

## The slot the player picked, or 0 if they closed the list.
signal finished(slot: int)

@onready var title_label: Label = %Title
@onready var hint_label: Label = %Hint
@onready var list: VBoxContainer = %List
@onready var close_button: Button = %CloseButton


func _ready() -> void:
	close_button.pressed.connect(_finish.bind(0))


func open_for_saving() -> void:
	title_label.text = "Save game"
	hint_label.text = "You slept. Pick a slot to save in. A used slot will be overwritten."
	close_button.text = "Don't save"
	var first_empty: Button = null
	for slot in range(1, SaveSystem.SLOT_COUNT + 1):
		var data := SaveSystem.read_slot(slot)
		var text := "Slot %d  ·  Empty" % slot
		if not data.is_empty():
			text = "Slot %d  ·  %s  (overwrite)" % [slot, SaveSystem.describe(data)]
		var button := _add_slot_button(text, slot)
		if data.is_empty() and first_empty == null:
			first_empty = button
	# hide_focus: keyboard still works, but no gold outline until the player uses the keyboard.
	if first_empty:
		first_empty.grab_focus(true)
	else:
		close_button.grab_focus(true)


func open_for_loading() -> void:
	title_label.text = "Continue"
	close_button.text = "Back"
	var used := SaveSystem.get_used_slots()
	if used.is_empty():
		hint_label.text = "No saves yet. The game saves when you sleep."
		close_button.grab_focus(true)
		return
	hint_label.text = "Your saves, newest first."
	for i in used.size():
		var slot := used[i]
		var button := _add_slot_button("Slot %d  ·  %s" % [slot, SaveSystem.describe(SaveSystem.read_slot(slot))], slot)
		if i == 0:
			button.grab_focus(true)


func _add_slot_button(text: String, slot: int) -> Button:
	var button := Button.new()
	button.text = text
	button.alignment = HORIZONTAL_ALIGNMENT_LEFT
	button.custom_minimum_size.y = 40
	button.add_theme_font_size_override("font_size", 16)
	button.pressed.connect(_finish.bind(slot))
	list.add_child(button)
	return button


func _finish(slot: int) -> void:
	finished.emit(slot)
	queue_free()
