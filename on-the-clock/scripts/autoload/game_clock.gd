extends Node
## The in-game clock. Time only moves when the player does something
## (walking, heists, eating, sleeping, waiting): call GameClock.advance(minutes).

## Emitted first, with how many minutes passed. Needs uses it for hunger and tiredness.
signal time_advanced(minutes: int)
signal time_changed(total_minutes: int)
signal day_changed(day: int)

const START_HOUR := 8
const MINUTES_PER_DAY := 24 * 60
const WEEKDAYS: Array[String] = ["Monday", "Tuesday", "Wednesday", "Thursday", "Friday", "Saturday", "Sunday"]
## Parts of the day, in order. Each one starts at the hour in PERIOD_START_HOURS.
## The HUD uses the same order to pick the time-of-day icon.
const PERIOD_NAMES: Array[String] = ["Dawn", "Day", "Evening", "Dusk", "Night", "Late night"]
const PERIOD_START_HOURS: Array[int] = [5, 8, 16, 19, 21, 0]

## Minutes since 00:00 on day 1.
var total_minutes: int = START_HOUR * 60


func reset() -> void:
	total_minutes = START_HOUR * 60
	time_changed.emit(total_minutes)


func advance(minutes: int) -> void:
	if minutes <= 0:
		return
	var old_day := get_day()
	total_minutes += minutes
	time_advanced.emit(minutes)
	time_changed.emit(total_minutes)
	if get_day() != old_day:
		day_changed.emit(get_day())


## Day number, starting at 1.
func get_day() -> int:
	return floori(total_minutes / float(MINUTES_PER_DAY)) + 1


## Week number, starting at 1 (days 1–7 are week 1).
func get_week() -> int:
	return floori((get_day() - 1) / 7.0) + 1


func get_hour() -> int:
	return floori((total_minutes % MINUTES_PER_DAY) / 60.0)


func get_minute() -> int:
	return total_minutes % 60


func get_weekday_name() -> String:
	return get_weekday_name_at(total_minutes)


## The weekday at a point in time (in minutes since the game started).
func get_weekday_name_at(minutes: int) -> String:
	return WEEKDAYS[floori(minutes / float(MINUTES_PER_DAY)) % WEEKDAYS.size()]


func get_time_text() -> String:
	return "%02d:%02d" % [get_hour(), get_minute()]


## The clock time it will be after some minutes, e.g. "06:30".
func get_time_text_after(minutes: int) -> String:
	var minute_of_day := (total_minutes + minutes) % MINUTES_PER_DAY
	return "%02d:%02d" % [floori(minute_of_day / 60.0), minute_of_day % 60]


## Index into PERIOD_NAMES for the current hour.
func get_period() -> int:
	var hour := get_hour()
	if hour < PERIOD_START_HOURS[0]:
		return PERIOD_NAMES.size() - 1
	for i in range(PERIOD_NAMES.size() - 2, -1, -1):
		if hour >= PERIOD_START_HOURS[i]:
			return i
	return 0


func get_period_name() -> String:
	return PERIOD_NAMES[get_period()]


## True if the current hour is in [from_hour, to_hour). Works across midnight, e.g. 22 -> 4.
func is_between(from_hour: int, to_hour: int) -> bool:
	var hour := get_hour()
	if from_hour <= to_hour:
		return hour >= from_hour and hour < to_hour
	return hour >= from_hour or hour < to_hour


## Minutes until the clock next shows hour:00.
func minutes_until(hour: int) -> int:
	var diff := hour * 60 - total_minutes % MINUTES_PER_DAY
	if diff < 0:
		diff += MINUTES_PER_DAY
	return diff


## Clock minutes for a given day and hour, e.g. minutes_at(7, 20) is Sunday 20:00 of week 1.
func minutes_at(day: int, hour: int) -> int:
	return (day - 1) * MINUTES_PER_DAY + hour * 60


## "45 min", "1 h", "2 h 30 min"
func format_duration(minutes: int) -> String:
	var hours := floori(minutes / 60.0)
	var rest := minutes % 60
	if hours == 0:
		return "%d min" % rest
	if rest == 0:
		return "%d h" % hours
	return "%d h %d min" % [hours, rest]


## Like format_duration, but counts days too: "2 days 4 h".
func format_long_duration(minutes: int) -> String:
	var days := floori(minutes / float(MINUTES_PER_DAY))
	if days == 0:
		return format_duration(minutes)
	var hours := floori((minutes % MINUTES_PER_DAY) / 60.0)
	return "%d day%s %d h" % [days, "" if days == 1 else "s", hours]


func get_save_data() -> Dictionary:
	return {"total_minutes": total_minutes}


func load_save_data(data: Dictionary) -> void:
	total_minutes = int(data.get("total_minutes", START_HOUR * 60))
	time_changed.emit(total_minutes)
