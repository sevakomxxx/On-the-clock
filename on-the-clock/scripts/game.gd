extends Control
## The main game screen: city map, HUD, location panel and heists.

const MINIGAME_SCENE := preload("res://scenes/heists/timing_bar_minigame.tscn")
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
	return maxi(minutes, MIN_WALK_MINUTES)


func wait(minutes: int) -> void:
	GameClock.advance(minutes)
	show_toast("You wait %s." % GameClock.format_duration(minutes))


func show_toast(text: String) -> void:
	toast_label.text = text
	if _toast_tween:
		_toast_tween.kill()
	toast.modulate.a = 1.0
	_toast_tween = create_tween()
	_toast_tween.tween_interval(2.5)
	_toast_tween.tween_property(toast, "modulate:a", 0.0, 0.6)


func _on_location_selected(location: MapLocation) -> void:
	if location.id != GameState.location_id:
		var minutes := walk_minutes_to(location)
		GameClock.advance(minutes)
		GameState.set_location(location.id)
		show_toast("Walked to %s in %s." % [location.display_name, GameClock.format_duration(minutes)])
	location_panel.open(location)


func _on_heist_chosen(heist: HeistData) -> void:
	location_panel.hide()
	var minigame := MINIGAME_SCENE.instantiate()
	overlay.add_child(minigame)
	minigame.finished.connect(_on_heist_finished.bind(heist))
	minigame.start(heist, GameState.get_heist_runs(heist.id))


func _on_heist_finished(loot: int, minutes: int, heist: HeistData) -> void:
	GameState.record_heist_run(heist.id)
	GameState.add_money(loot)
	GameClock.advance(minutes)
	if loot > 0:
		show_toast("%s: +%s in %s." % [heist.display_name, GameState.format_money(loot), GameClock.format_duration(minutes)])
	else:
		show_toast("%s: nothing this time. (%s)" % [heist.display_name, GameClock.format_duration(minutes)])
	location_panel.open(get_location(GameState.location_id))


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
