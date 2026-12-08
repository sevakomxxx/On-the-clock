class_name LocationPanel
extends PanelContainer
## Side panel showing what you can do at the location you're at.
## It only shows buttons and sends signals; game.gd does the actions.

signal heist_chosen(heist: HeistData)
signal wait_requested(minutes: int)
signal sleep_requested(hours: int)
signal cook_requested(size: Food.Size)
signal groceries_requested(portions: int)
signal meal_requested(size: Food.Size)

const MUTED_COLOR := Color(0.65, 0.62, 0.56)
const WARNING_COLOR := Color(0.93, 0.6, 0.4)
const HEADING_COLOR := Color(0.93, 0.74, 0.38)
const SLEEP_OPTIONS: Array[int] = [4, 6, 8, 10, 12]
const GROCERY_OPTIONS: Array[int] = [1, 3, 6]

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
		actions.remove_child(child)
		child.queue_free()

	if not _location.is_open(GameClock.get_hour()):
		_add_label("Closed. Open %s." % _location.get_hours_text(), WARNING_COLOR)
		_add_wait_button(_location.open_from_hour)
		return
	match _location.kind:
		MapLocation.Kind.HOME:
			_add_home_actions()
		MapLocation.Kind.GROCERY:
			_add_grocery_actions()
		MapLocation.Kind.FOOD_STAND:
			_add_food_stand_actions()
	for heist in _location.heists:
		_add_heist(heist)
	if _location.kind == MapLocation.Kind.PLACE and _location.heists.is_empty():
		_add_label("Nothing to do here yet.", MUTED_COLOR)


func _add_home_actions() -> void:
	_add_heading("Kitchen")
	_add_label("Groceries at home: %s." % _portions_text(GameState.groceries), MUTED_COLOR)
	for size: int in Food.Size.values():
		var portions := Food.PORTIONS_NEEDED[size]
		var minutes := Needs.scale_time(Food.COOK_MINUTES[size])
		var button := _add_button("Cook a %s  (%s, %s)" % [Food.SIZE_NAMES[size].to_lower(), _portions_text(portions), GameClock.format_duration(minutes)])
		if GameState.groceries < portions:
			_make_unavailable(button, "Not enough groceries")
		button.pressed.connect(func() -> void: cook_requested.emit(size))

	_add_heading("Bed")
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 6)
	actions.add_child(row)
	for hours in SLEEP_OPTIONS:
		var button := Button.new()
		button.text = "%d h" % hours
		button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		button.tooltip_text = "Sleep %d hours and wake up at %s." % [hours, GameClock.get_time_text_after(hours * 60)]
		button.pressed.connect(func() -> void: sleep_requested.emit(hours))
		row.add_child(button)
	_add_label("Sleeping more than 8 h pays back sleep debt. After sleeping you can save the game.", MUTED_COLOR)


func _add_grocery_actions() -> void:
	_add_heading("Groceries")
	_add_label("Cheap, but you have to cook them at home. At home now: %s." % _portions_text(GameState.groceries), MUTED_COLOR)
	for portions in GROCERY_OPTIONS:
		var price := portions * Food.PORTION_PRICE
		var button := _add_button("Buy %s  (%s)" % [_portions_text(portions), GameState.format_money(price)])
		if not GameState.can_afford(price):
			_make_unavailable(button, "Not enough money")
		button.pressed.connect(func() -> void: groceries_requested.emit(portions))


func _add_food_stand_actions() -> void:
	_add_heading("Ready-made food")
	_add_label("Faster than cooking, but more expensive.", MUTED_COLOR)
	for size: int in Food.Size.values():
		var price := Food.STAND_PRICES[size]
		var minutes := Needs.scale_time(Food.STAND_MINUTES[size])
		var button := _add_button("%s, %s  (%s, %s)" % [Food.STAND_FOOD_NAMES[size], Food.SIZE_NAMES[size].to_lower(), GameState.format_money(price), GameClock.format_duration(minutes)])
		if not GameState.can_afford(price):
			_make_unavailable(button, "Not enough money")
		button.pressed.connect(func() -> void: meal_requested.emit(size))


func _add_heist(heist: HeistData) -> void:
	_add_heading("Heist")
	var button := _add_button("%s  (%s)" % [heist.display_name, heist.get_duration_text()])
	button.tooltip_text = heist.description
	_add_label(heist.description, MUTED_COLOR)

	var runs := GameState.get_heist_runs(heist.id)
	if runs > 0:
		_add_label("People here are wary (%d recent heist%s), so it's harder. They calm down a bit every day." % [runs, "" if runs == 1 else "s"], WARNING_COLOR)

	if heist.is_open(GameClock.get_hour()):
		button.pressed.connect(func() -> void: heist_chosen.emit(heist))
		return
	button.disabled = true
	_add_label("Only possible %s." % heist.get_hours_text(), WARNING_COLOR)
	_add_wait_button(heist.open_from_hour)


func _add_wait_button(hour: int) -> void:
	var wait_minutes := GameClock.minutes_until(hour)
	var button := _add_button("Wait until %02d:00  (%s)" % [hour, GameClock.format_duration(wait_minutes)])
	button.pressed.connect(func() -> void: wait_requested.emit(wait_minutes))


func _add_button(text: String) -> Button:
	var button := Button.new()
	button.text = text
	button.custom_minimum_size.y = 40
	button.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	button.add_theme_font_size_override("font_size", 16)
	actions.add_child(button)
	return button


## Greys out a button and says why, so it doesn't look broken.
func _make_unavailable(button: Button, reason: String) -> void:
	button.disabled = true
	button.text += "\n" + reason


func _add_heading(text: String) -> void:
	var label := Label.new()
	label.text = text
	label.add_theme_color_override("font_color", HEADING_COLOR)
	label.add_theme_font_size_override("font_size", 17)
	actions.add_child(label)


func _add_label(text: String, color: Color) -> void:
	var label := Label.new()
	label.text = text
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.add_theme_color_override("font_color", color)
	label.add_theme_font_size_override("font_size", 15)
	actions.add_child(label)


func _portions_text(portions: int) -> String:
	return "%d portion%s" % [portions, "" if portions == 1 else "s"]
