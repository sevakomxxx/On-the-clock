extends Node
## Everything about the current playthrough that isn't the clock or hunger/sleep:
## money, groceries, location, how wary each heist place is, and the weekly debt.

signal money_changed(money: int)
signal location_changed(location_id: StringName)
signal groceries_changed(portions: int)
signal debt_changed

const START_MONEY := 20
const CURRENCY := "din"
const START_LOCATION := &"home"
## What the organization wants each Sunday at 20:00, one number per week.
## The game lasts as many weeks as there are numbers here.
const WEEKLY_QUOTAS: Array[int] = [350, 700, 1100, 1600]
const PAYDAY_WEEKDAY := 7 # Sunday
const PAYDAY_HOUR := 20

var money: int = START_MONEY
var location_id: StringName = START_LOCATION
## Grocery portions at home.
var groceries := 0
## Heist id -> how wary people at that place are. +1 per heist, -1 every new day.
var heist_runs: Dictionary = {}
var weeks_paid := 0
## Stats for the end screens.
var total_loot := 0
var heists_done := 0

var _last_day := 1


func _ready() -> void:
	GameClock.day_changed.connect(_on_day_changed)


func new_game() -> void:
	money = START_MONEY
	location_id = START_LOCATION
	groceries = 0
	heist_runs.clear()
	weeks_paid = 0
	total_loot = 0
	heists_done = 0
	GameClock.reset()
	Needs.reset()
	_last_day = GameClock.get_day()
	_emit_all()


func add_money(amount: int) -> void:
	if amount == 0:
		return
	money += amount
	money_changed.emit(money)


func can_afford(price: int) -> bool:
	return money >= price


func set_location(id: StringName) -> void:
	if id == location_id:
		return
	location_id = id
	location_changed.emit(location_id)


func add_groceries(portions: int) -> void:
	groceries = maxi(groceries + portions, 0)
	groceries_changed.emit(groceries)


func get_heist_runs(heist_id: StringName) -> int:
	return heist_runs.get(heist_id, 0)


func record_heist_run(heist_id: StringName, loot: int) -> void:
	heist_runs[heist_id] = get_heist_runs(heist_id) + 1
	total_loot += loot
	heists_done += 1


func get_total_weeks() -> int:
	return WEEKLY_QUOTAS.size()


func is_debt_paid_off() -> bool:
	return weeks_paid >= WEEKLY_QUOTAS.size()


func get_current_quota() -> int:
	return WEEKLY_QUOTAS[mini(weeks_paid, WEEKLY_QUOTAS.size() - 1)]


## When the next payment is due, in GameClock minutes.
func get_next_payday_minutes() -> int:
	return GameClock.minutes_at(weeks_paid * GameClock.WEEKDAYS.size() + PAYDAY_WEEKDAY, PAYDAY_HOUR)


func is_payday_due() -> bool:
	return not is_debt_paid_off() and GameClock.total_minutes >= get_next_payday_minutes()


## Pays this week's quota. Check that the player can afford it first.
func pay_quota() -> int:
	var amount := get_current_quota()
	money -= amount
	weeks_paid += 1
	money_changed.emit(money)
	debt_changed.emit()
	return amount


func format_money(amount: int) -> String:
	return "%d %s" % [amount, CURRENCY]


func get_save_data() -> Dictionary:
	var runs := {}
	for id in heist_runs:
		runs[String(id)] = heist_runs[id]
	return {
		"money": money,
		"location_id": String(location_id),
		"groceries": groceries,
		"heist_runs": runs,
		"weeks_paid": weeks_paid,
		"total_loot": total_loot,
		"heists_done": heists_done,
	}


## Call after GameClock.load_save_data().
func load_save_data(data: Dictionary) -> void:
	money = int(data.get("money", START_MONEY))
	location_id = StringName(str(data.get("location_id", START_LOCATION)))
	groceries = int(data.get("groceries", 0))
	heist_runs.clear()
	var runs: Dictionary = data.get("heist_runs", {})
	for id in runs:
		heist_runs[StringName(str(id))] = int(runs[id])
	weeks_paid = int(data.get("weeks_paid", 0))
	total_loot = int(data.get("total_loot", 0))
	heists_done = int(data.get("heists_done", 0))
	_last_day = GameClock.get_day()
	_emit_all()


func _emit_all() -> void:
	money_changed.emit(money)
	location_changed.emit(location_id)
	groceries_changed.emit(groceries)
	debt_changed.emit()


## Places calm down over time: every new day lowers each heist's wariness by 1.
func _on_day_changed(day: int) -> void:
	var days_passed := day - _last_day
	_last_day = day
	if days_passed <= 0:
		return
	for id in heist_runs.keys():
		heist_runs[id] = maxi(int(heist_runs[id]) - days_passed, 0)
