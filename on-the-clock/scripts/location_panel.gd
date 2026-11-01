class_name LocationPanel
extends PanelContainer
## Side panel showing what you can do at the location you're at.

signal heist_chosen(heist: HeistData)
signal wait_requested(minutes: int)

const MUTED_COLOR := Color(0.65, 0.62, 0.56)
const WARNING_COLOR := Color(0.93, 0.6, 0.4)

@onready var title_label: Label = %Title
@onready var description_label: Label = %Description
@onready var actions: VBoxContainer = %Actions

var _location: MapLocation


func _ready() -> void:
	%CloseButton.pressed.connect(hide)


func open(location: MapLocation) -> void:
	_location = location
	refresh()
	show()


## Rebuilds the action list, e.g. after time has passed and opening hours changed.
func refresh() -> void:
	if _location == null:
		return
	title_label.text = _location.display_name
	description_label.text = _location.description
	for child in actions.get_children():
		child.queue_free()
	if _location.heists.is_empty():
		_add_label("Nothing to do here yet.", MUTED_COLOR)
	for heist in _location.heists:
		_add_heist(heist)


func _add_heist(heist: HeistData) -> void:
	var button := Button.new()
	button.text = "%s  (%s)" % [heist.display_name, heist.get_duration_text()]
	button.tooltip_text = heist.description
	button.custom_minimum_size.y = 44
	actions.add_child(button)
	_add_label(heist.description, MUTED_COLOR)

	var runs := GameState.get_heist_runs(heist.id)
	if runs > 0:
		_add_label("Done %d× here. People are getting wary, so it will be harder." % runs, WARNING_COLOR)

	if heist.is_open(GameClock.get_hour()):
		button.pressed.connect(func() -> void: heist_chosen.emit(heist))
		return
	button.disabled = true
	_add_label("Only possible %s." % heist.get_hours_text(), WARNING_COLOR)
	var wait_minutes := GameClock.minutes_until(heist.open_from_hour)
	var wait_button := Button.new()
	wait_button.text = "Wait until %02d:00  (%s)" % [heist.open_from_hour, GameClock.format_duration(wait_minutes)]
	wait_button.pressed.connect(func() -> void: wait_requested.emit(wait_minutes))
	actions.add_child(wait_button)


func _add_label(text: String, color: Color) -> void:
	var label := Label.new()
	label.text = text
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.add_theme_color_override("font_color", color)
	label.add_theme_font_size_override("font_size", 15)
	actions.add_child(label)
