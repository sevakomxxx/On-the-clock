class_name MapLocation
extends Control
## A place on the city map. To add a location, duplicate one in Game.tscn
## (under Map/Locations), move it, and change these fields in the Inspector.

signal selected(location: MapLocation)

## What you can do here besides heists.
enum Kind { PLACE, HOME, GROCERY, FOOD_STAND }

@export var id: StringName
@export var display_name := "Location"
@export_multiline var description := ""
@export var icon: Texture2D
@export var kind := Kind.PLACE
## Opening hours of the place (0 to 24 = always open). Can wrap past midnight.
@export_range(0, 23) var open_from_hour := 0
@export_range(0, 24) var open_to_hour := 24
@export var heists: Array[HeistData] = []

@onready var button: TextureButton = $Button
@onready var name_label: Label = $NameLabel
@onready var status_label: Label = $StatusLabel
@onready var here_marker: TextureRect = $HereMarker


func _ready() -> void:
	if icon:
		button.texture_normal = icon
	name_label.text = display_name
	button.tooltip_text = display_name
	button.pressed.connect(func() -> void: selected.emit(self))
	button.mouse_entered.connect(func() -> void: button.modulate = Color(1.25, 1.2, 1.05))
	button.mouse_exited.connect(func() -> void: button.modulate = Color.WHITE)


func is_open(hour: int) -> bool:
	if open_from_hour == 0 and open_to_hour >= 24:
		return true
	if open_from_hour <= open_to_hour:
		return hour >= open_from_hour and hour < open_to_hour
	return hour >= open_from_hour or hour < open_to_hour


func get_hours_text() -> String:
	return "%02d:00–%02d:00" % [open_from_hour, open_to_hour % 24]


## Center of the icon, in the same coordinates as the other locations.
func get_map_point() -> Vector2:
	return position + button.position + button.size / 2.0


func set_status(is_here: bool, walk_minutes: int) -> void:
	here_marker.visible = is_here
	var text := "You are here" if is_here else "%s walk" % GameClock.format_duration(walk_minutes)
	if not is_open(GameClock.get_hour()):
		text += " · closed"
	status_label.text = text
