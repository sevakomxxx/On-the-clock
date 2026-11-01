extends Node
## Everything about the current playthrough except the clock:
## money, where the player is, and how often each heist has been done.

signal money_changed(money: int)
signal location_changed(location_id: StringName)

const START_MONEY := 20
const CURRENCY := "din"
const START_LOCATION := &"home"

var money: int = START_MONEY
var location_id: StringName = START_LOCATION
## Heist id -> how many times it has been done. Easy heists get harder each time.
var heist_runs: Dictionary = {}


func new_game() -> void:
	money = START_MONEY
	location_id = START_LOCATION
	heist_runs.clear()
	GameClock.reset()
	money_changed.emit(money)
	location_changed.emit(location_id)


func add_money(amount: int) -> void:
	if amount == 0:
		return
	money += amount
	money_changed.emit(money)


func set_location(id: StringName) -> void:
	if id == location_id:
		return
	location_id = id
	location_changed.emit(location_id)


func get_heist_runs(heist_id: StringName) -> int:
	return heist_runs.get(heist_id, 0)


func record_heist_run(heist_id: StringName) -> void:
	heist_runs[heist_id] = get_heist_runs(heist_id) + 1


func format_money(amount: int) -> String:
	return "%d %s" % [amount, CURRENCY]
