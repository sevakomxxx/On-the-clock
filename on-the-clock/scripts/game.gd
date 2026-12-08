extends Control
## The main game screen: city map, HUD and location panel.
## Every action (walking, heists, food, sleep, waiting) ends with _after_action(),
## which handles collapsing from exhaustion, the Sunday payday and saving after sleep.

const MINIGAME_SCENE := preload("res://scenes/heists/timing_bar_minigame.tscn")
const MESSAGE_SCENE := preload("res://scenes/ui/message_popup.tscn")
const SAVE_SLOTS_SCENE := preload("res://scenes/ui/save_slots.tscn")
## Map pixels walked per in-game minute.
const WALK_PIXELS_PER_MINUTE := 15.0
const MIN_WALK_MINUTES := 10
## Map tint for each part of the day, in the same order as GameClock.PERIOD_NAMES.
const MAP_TINTS: Array[Color] = [
	Color(0.95, 0.85, 0.82), # Dawn
	Color(1, 1, 1), # Day
	Color(1, 0.88, 0.74), # Evening
	Color(0.78, 0.68, 0.74), # Dusk
	Color(0.52, 0.57, 0.78), # Night
	Color(0.42, 0.46, 0.66), # Late night
]

@onready var map: Control = $Map
@onready var locations: Control = $Map/Locations
@onready var location_panel: LocationPanel = $LocationPanel
@onready var overlay: Control = $Overlay
@onready var toast: PanelContainer = $Toast
@onready var toast_label: Label = $Toast/ToastLabel

var _toast_tween: Tween


func _ready() -> void:
	for location in get_locations():
		location.selected.connect(_on_location_selected)
	location_panel.heist_chosen.connect(_on_heist_chosen)
	location_panel.wait_requested.connect(wait)
	location_panel.sleep_requested.connect(_on_sleep_requested)
	location_panel.cook_requested.connect(_on_cook_requested)
	location_panel.groceries_requested.connect(_on_groceries_requested)
	location_panel.meal_requested.connect(_on_meal_requested)
	$HUD.wait_pressed.connect(wait.bind(60))
	$HUD.menu_pressed.connect($PauseMenu.open)
	map.gui_input.connect(_on_map_gui_input)
	GameClock.time_changed.connect(_on_time_changed)
	GameState.location_changed.connect(func(_id: StringName) -> void: _refresh_locations())
	location_panel.hide()
	_refresh_locations()
	map.modulate = MAP_TINTS[GameClock.get_period()]


func get_locations() -> Array[MapLocation]:
	var result: Array[MapLocation] = []
	for child in locations.get_children():
		if child is MapLocation:
			result.append(child)
	return result


func get_location(id: StringName) -> MapLocation:
	for location in get_locations():
		if location.id == id:
			return location
	return null


func walk_minutes_to(target: MapLocation) -> int:
	var here := get_location(GameState.location_id)
	if here == null or here == target:
		return 0
	var distance := here.get_map_point().distance_to(target.get_map_point())
	var minutes := roundi(distance / WALK_PIXELS_PER_MINUTE / 5.0) * 5
	return Needs.scale_time(maxi(minutes, MIN_WALK_MINUTES))


func wait(minutes: int) -> void:
	GameClock.advance(minutes)
	show_toast("You wait %s." % GameClock.format_duration(minutes))
	_after_action()


func show_toast(text: String) -> void:
	toast_label.text = text
	if _toast_tween:
		_toast_tween.kill()
	toast.modulate.a = 1.0
	_toast_tween = create_tween()
	_toast_tween.tween_interval(3.0)
	_toast_tween.tween_property(toast, "modulate:a", 0.0, 0.6)


## Shows a popup and waits until the player presses one of its buttons. Returns that button's index.
func show_message(title: String, text: String, buttons: Array[String] = ["OK"]) -> int:
	var popup := MESSAGE_SCENE.instantiate()
	overlay.add_child(popup)
	popup.setup(title, text, buttons)
	var choice: int = await popup.chosen
	return choice


func _on_location_selected(location: MapLocation) -> void:
	if location.id == GameState.location_id:
		location_panel.open(location)
		return
	var minutes := walk_minutes_to(location)
	GameClock.advance(minutes)
	GameState.set_location(location.id)
	show_toast("Walked to %s in %s." % [location.display_name, GameClock.format_duration(minutes)])
	location_panel.open(location)
	_after_action()


func _on_heist_chosen(heist: HeistData) -> void:
	location_panel.hide()
	var minigame := MINIGAME_SCENE.instantiate()
	overlay.add_child(minigame)
	minigame.finished.connect(_on_heist_finished.bind(heist))
	minigame.start(heist, GameState.get_heist_runs(heist.id))


func _on_heist_finished(loot: int, minutes: int, heist: HeistData) -> void:
	GameState.record_heist_run(heist.id, loot)
	GameState.add_money(loot)
	GameClock.advance(minutes)
	if loot > 0:
		show_toast("%s: +%s in %s." % [heist.display_name, GameState.format_money(loot), GameClock.format_duration(minutes)])
	else:
		show_toast("%s: nothing this time. (%s)" % [heist.display_name, GameClock.format_duration(minutes)])
	location_panel.open(get_location(GameState.location_id))
	_after_action()


func _on_sleep_requested(hours: int) -> void:
	location_panel.hide()
	Needs.sleep(hours)
	show_toast("You slept %d h and woke up at %s. Sleep: %s." % [hours, GameClock.get_time_text(), Needs.get_tired_name()])
	_after_action(true)


func _on_cook_requested(size: Food.Size) -> void:
	var minutes := Needs.scale_time(Food.COOK_MINUTES[size])
	GameState.add_groceries(-Food.PORTIONS_NEEDED[size])
	GameClock.advance(minutes)
	Needs.eat(size)
	show_toast("You cook and eat a %s (%s). Hunger: %s." % [Food.SIZE_NAMES[size].to_lower(), GameClock.format_duration(minutes), Needs.get_hunger_name()])
	_after_action()


func _on_groceries_requested(portions: int) -> void:
	var minutes := Needs.scale_time(Food.SHOPPING_MINUTES)
	GameState.add_money(-portions * Food.PORTION_PRICE)
	GameState.add_groceries(portions)
	GameClock.advance(minutes)
	show_toast("You buy %d portion%s of groceries and bring them home. (%s)" % [portions, "" if portions == 1 else "s", GameClock.format_duration(minutes)])
	_after_action()


func _on_meal_requested(size: Food.Size) -> void:
	var minutes := Needs.scale_time(Food.STAND_MINUTES[size])
	GameState.add_money(-Food.STAND_PRICES[size])
	GameClock.advance(minutes)
	Needs.eat(size)
	show_toast("You eat a %s (%s). Hunger: %s." % [Food.STAND_FOOD_NAMES[size].to_lower(), GameClock.format_duration(minutes), Needs.get_hunger_name()])
	_after_action()


## Runs after every action: collapsing from exhaustion, paying the weekly debt, saving after sleep.
func _after_action(slept := false) -> void:
	if Needs.should_collapse():
		location_panel.hide()
		await show_message("You collapsed", "You've been awake far too long. Your legs give way and everything goes black.\n\nYou sleep %d hours right where you fell." % Needs.COLLAPSE_SLEEP_HOURS)
		Needs.sleep(Needs.COLLAPSE_SLEEP_HOURS)
		slept = true
	var still_playing: bool = await _handle_paydays()
	if not still_playing:
		return
	if slept:
		await _offer_save()
	if location_panel.visible:
		location_panel.refresh()
	_refresh_locations()


## Pays every weekly quota that is due. Returns false if the game ended.
func _handle_paydays() -> bool:
	while GameState.is_payday_due():
		var quota := GameState.get_current_quota()
		if GameState.money < quota:
			await _end_game("Game over", "Sunday, 20:00. The collectors came for %s, but you only had %s.\n\nThey don't give second chances." % [GameState.format_money(quota), GameState.format_money(GameState.money)])
			return false
		GameState.pay_quota()
		if GameState.is_debt_paid_off():
			await _end_game("You made it", "Four Sundays, four payments. This month's debt is paid, and you and your sister still have a roof over your heads.\n\n(The real endings, based on your choices, come in a later version.)")
			return false
		await show_message("Payday", "Sunday, 20:00. The collectors came and took %s.\n\nNext Sunday they want %s." % [GameState.format_money(quota), GameState.format_money(GameState.get_current_quota())])
	return true


func _end_game(title: String, text: String) -> void:
	location_panel.hide()
	var stats := "Days: %d   ·   Heists: %d   ·   Stolen in total: %s" % [GameClock.get_day(), GameState.heists_done, GameState.format_money(GameState.total_loot)]
	await show_message(title, "%s\n\n%s" % [text, stats], ["Main menu"])
	get_tree().change_scene_to_file("res://Main menu.tscn")


func _offer_save() -> void:
	var save_slots := SAVE_SLOTS_SCENE.instantiate()
	overlay.add_child(save_slots)
	save_slots.open_for_saving()
	var slot: int = await save_slots.finished
	if slot == 0:
		return
	if SaveSystem.save_to_slot(slot):
		show_toast("Game saved in slot %d." % slot)
	else:
		show_toast("Could not save the game.")


func _on_time_changed(_total_minutes: int) -> void:
	_refresh_locations()
	if location_panel.visible:
		location_panel.refresh()
	create_tween().tween_property(map, "modulate", MAP_TINTS[GameClock.get_period()], 0.8)


func _refresh_locations() -> void:
	for location in get_locations():
		location.set_status(location.id == GameState.location_id, walk_minutes_to(location))


func _on_map_gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		location_panel.hide()
