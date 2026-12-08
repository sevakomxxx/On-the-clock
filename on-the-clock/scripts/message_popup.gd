extends Control
## A popup with a title, some text and one or more buttons.
## game.gd shows it with show_message() and waits for the chosen signal.

signal chosen(index: int)

@onready var title_label: Label = %Title
@onready var text_label: Label = %Text
@onready var buttons_box: HBoxContainer = %Buttons


## focus_index is the button that Enter presses (for a risky choice, make it the safe one).
func setup(title: String, text: String, buttons: Array[String], focus_index := 0) -> void:
	title_label.text = title
	text_label.text = text
	for i in buttons.size():
		var button := Button.new()
		button.text = buttons[i]
		button.custom_minimum_size = Vector2(180, 44)
		button.pressed.connect(_choose.bind(i))
		buttons_box.add_child(button)
	# hide_focus: no gold outline until the player uses the keyboard.
	buttons_box.get_child(focus_index).grab_focus(true)


func _choose(index: int) -> void:
	chosen.emit(index)
	queue_free()
