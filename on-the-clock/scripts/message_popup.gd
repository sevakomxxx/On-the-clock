extends Control
## A popup with a title, some text and one or more buttons.
## game.gd shows it with show_message() and waits for the chosen signal.

signal chosen(index: int)

@onready var title_label: Label = %Title
@onready var text_label: Label = %Text
@onready var buttons_box: HBoxContainer = %Buttons


func setup(title: String, text: String, buttons: Array[String]) -> void:
	title_label.text = title
	text_label.text = text
	for i in buttons.size():
		var button := Button.new()
		button.text = buttons[i]
		button.custom_minimum_size = Vector2(180, 44)
		button.pressed.connect(_choose.bind(i))
		buttons_box.add_child(button)
	buttons_box.get_child(0).grab_focus()


func _choose(index: int) -> void:
	chosen.emit(index)
	queue_free()
