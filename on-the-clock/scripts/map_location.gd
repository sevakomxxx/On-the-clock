class_name MapLocation
extends Control
## A place on the city map. To add a location, duplicate one in Game.tscn
## (under Map/Locations), move it, and change these fields in the Inspector.

signal selected(location: MapLocation)

@export var id: StringName
@export var display_name := "Location"
@export_multiline var description := ""
@export var icon: Texture2D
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


## Center of the icon, in the same coordinates as the other locations.
func get_map_point() -> Vector2:
	return position + button.position + button.size / 2.0


func set_status(is_here: bool, walk_minutes: int) -> void:
	here_marker.visible = is_here
	status_label.text = "You are here" if is_here else "%s walk" % GameClock.format_duration(walk_minutes)
