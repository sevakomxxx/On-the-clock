extends Node
## 50 save slots in user://saves/. After sleeping, the player picks a slot to save in
## (an empty one, or overwrite an old one). Continue in the main menu lists the saves, newest first.

const SLOT_COUNT := 50
const SAVE_DIR := "user://saves"
const SAVE_VERSION := 1
const MONTHS: Array[String] = ["Jan", "Feb", "Mar", "Apr", "May", "Jun", "Jul", "Aug", "Sep", "Oct", "Nov", "Dec"]


func get_slot_path(slot: int) -> String:
	return "%s/slot_%02d.json" % [SAVE_DIR, slot]


func save_to_slot(slot: int) -> bool:
	DirAccess.make_dir_recursive_absolute(SAVE_DIR)
	var file := FileAccess.open(get_slot_path(slot), FileAccess.WRITE)
	if file == null:
		push_error("Could not save to slot %d: %s" % [slot, error_string(FileAccess.get_open_error())])
		return false
	var data := {
		"version": SAVE_VERSION,
		"saved_at": int(Time.get_unix_time_from_system()),
		"summary": {
			"day": GameClock.get_day(),
			"weekday": GameClock.get_weekday_name(),
			"time": GameClock.get_time_text(),
			"week": GameClock.get_week(),
			"money": GameState.money,
		},
		"clock": GameClock.get_save_data(),
		"state": GameState.get_save_data(),
		"needs": Needs.get_save_data(),
	}
	file.store_string(JSON.stringify(data, "\t"))
	return true


## The save in a slot, or an empty Dictionary if the slot is empty or the file is broken.
func read_slot(slot: int) -> Dictionary:
	var path := get_slot_path(slot)
	if not FileAccess.file_exists(path):
		return {}
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
	if parsed is Dictionary and parsed.has("clock") and parsed.has("state") and parsed.has("needs"):
		return parsed
	return {}


func load_slot(slot: int) -> bool:
	var data := read_slot(slot)
	if data.is_empty():
		return false
	GameClock.load_save_data(data["clock"])
	Needs.load_save_data(data["needs"])
	GameState.load_save_data(data["state"])
	return true


## Slots that hold a save, newest first.
func get_used_slots() -> Array[int]:
	var used: Array[int] = []
	var saved_at := {}
	for slot in range(1, SLOT_COUNT + 1):
		var data := read_slot(slot)
		if not data.is_empty():
			used.append(slot)
			saved_at[slot] = int(data.get("saved_at", 0))
	used.sort_custom(func(a: int, b: int) -> bool: return saved_at[a] > saved_at[b])
	return used


func has_saves() -> bool:
	return not get_used_slots().is_empty()


## One line about a save, e.g. "Day 3 (Wednesday) 08:00 · Week 1 · saved 8 Dec 18:22".
func describe(data: Dictionary) -> String:
	var summary: Dictionary = data.get("summary", {})
	return "Day %d (%s) %s  ·  Week %d  ·  saved %s" % [
		int(summary.get("day", 1)),
		str(summary.get("weekday", "")),
		str(summary.get("time", "")),
		int(summary.get("week", 1)),
		_format_saved_at(int(data.get("saved_at", 0))),
	]


## Deletes every save. Used when the player starts a new game.
func delete_all_saves() -> void:
	for slot in range(1, SLOT_COUNT + 1):
		var path := get_slot_path(slot)
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(path)


func _format_saved_at(unix_time: int) -> String:
	var bias_minutes := int(Time.get_time_zone_from_system().get("bias", 0))
	var date := Time.get_datetime_dict_from_unix_time(unix_time + bias_minutes * 60)
	return "%d %s %02d:%02d" % [int(date["day"]), MONTHS[int(date["month"]) - 1], int(date["hour"]), int(date["minute"])]
