extends Node
## Hunger and tiredness. Both change only when in-game time passes:
## hunger rises 1 per hour and eating lowers it; sleeping changes the sleep debt.

signal needs_changed

const HUNGER_NAMES: Array[String] = ["Full", "Okay", "Hungry I", "Hungry II", "Hungry III"]
## Hunger hours where Okay, Hungry I, Hungry II and Hungry III start.
const HUNGER_THRESHOLDS: Array[float] = [4.0, 7.0, 10.0, 14.0]
const TIRED_NAMES: Array[String] = ["Rested", "Okay", "Tired I", "Tired II", "Tired III"]
## Sleep debt where Tired I, II and III start. Any debt above 0 is "Okay", none is "Rested".
const TIRED_THRESHOLDS: Array[float] = [2.0, 4.0, 6.0]
const START_HUNGER_HOURS := 3.0
## Each sleep adds (8 - hours slept) to the sleep debt, so sleeping longer pays it back.
const NORMAL_SLEEP_HOURS := 8.0
## After this many hours awake, every extra hour adds 1 h of sleep debt.
const AWAKE_HOURS_BEFORE_DEBT := 16.0
## 4 h past Tired III (6 h of debt) the player collapses...
const COLLAPSE_DEBT := 10.0
## ...and sleeps this long wherever they are.
const COLLAPSE_SLEEP_HOURS := 10
## Each hungry level (I, II, III) makes the green zone this much smaller.
const ZONE_PENALTY_PER_HUNGER_LEVEL := 0.12
## Each tired level (I, II, III) makes the needle this much faster...
const SPEED_PENALTY_PER_TIRED_LEVEL := 0.1
## ...and every action take this much longer.
const TIME_PENALTY_PER_TIRED_LEVEL := 0.15

var hunger_hours := START_HUNGER_HOURS
var sleep_debt := 0.0
var awake_hours := 0.0
var sleeping := false


func _ready() -> void:
	GameClock.time_advanced.connect(_on_time_advanced)


func reset() -> void:
	hunger_hours = START_HUNGER_HOURS
	sleep_debt = 0.0
	awake_hours = 0.0
	sleeping = false
	needs_changed.emit()


## 0 = Full ... 4 = Hungry III
func get_hunger_level() -> int:
	var level := 0
	for threshold in HUNGER_THRESHOLDS:
		if hunger_hours >= threshold:
			level += 1
	return level


## 0 = Rested ... 4 = Tired III
func get_tired_level() -> int:
	if sleep_debt <= 0.0:
		return 0
	var level := 1
	for threshold in TIRED_THRESHOLDS:
		if sleep_debt >= threshold:
			level += 1
	return level


func get_hunger_name() -> String:
	return HUNGER_NAMES[get_hunger_level()]


func get_tired_name() -> String:
	return TIRED_NAMES[get_tired_level()]


## 0 when fine, 1–3 for Hungry I–III.
func get_hungry_steps() -> int:
	return maxi(get_hunger_level() - 1, 0)


## 0 when fine, 1–3 for Tired I–III.
func get_tired_steps() -> int:
	return maxi(get_tired_level() - 1, 0)


## Hunger shrinks the green zone of minigames.
func get_zone_multiplier() -> float:
	return 1.0 - ZONE_PENALTY_PER_HUNGER_LEVEL * get_hungry_steps()


## Tiredness speeds up the needle.
func get_speed_multiplier() -> float:
	return 1.0 + SPEED_PENALTY_PER_TIRED_LEVEL * get_tired_steps()


## How long an action really takes when tired, rounded to 5 minutes.
func scale_time(minutes: int) -> int:
	if minutes <= 0:
		return 0
	var scaled := minutes * (1.0 + TIME_PENALTY_PER_TIRED_LEVEL * get_tired_steps())
	return maxi(roundi(scaled / 5.0) * 5, 5)


func eat(size: Food.Size) -> void:
	hunger_hours = maxf(hunger_hours - Food.HUNGER_REMOVED[size], 0.0)
	needs_changed.emit()


## Sleeps for some hours: time passes (you still get hungry), then the sleep debt changes.
func sleep(hours: int) -> void:
	sleeping = true
	GameClock.advance(hours * 60)
	sleeping = false
	sleep_debt = maxf(sleep_debt + NORMAL_SLEEP_HOURS - hours, 0.0)
	awake_hours = 0.0
	needs_changed.emit()


func should_collapse() -> bool:
	return sleep_debt >= COLLAPSE_DEBT


func get_save_data() -> Dictionary:
	return {"hunger_hours": hunger_hours, "sleep_debt": sleep_debt, "awake_hours": awake_hours}


func load_save_data(data: Dictionary) -> void:
	hunger_hours = float(data.get("hunger_hours", START_HUNGER_HOURS))
	sleep_debt = float(data.get("sleep_debt", 0.0))
	awake_hours = float(data.get("awake_hours", 0.0))
	sleeping = false
	needs_changed.emit()


func _on_time_advanced(minutes: int) -> void:
	var hours := minutes / 60.0
	hunger_hours += hours
	if not sleeping:
		var extra_before := maxf(awake_hours - AWAKE_HOURS_BEFORE_DEBT, 0.0)
		awake_hours += hours
		sleep_debt += maxf(awake_hours - AWAKE_HOURS_BEFORE_DEBT, 0.0) - extra_before
	needs_changed.emit()
