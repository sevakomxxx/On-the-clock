class_name HeistData
extends Resource
## One heist. To make a new one: FileSystem dock -> right click -> New Resource -> HeistData,
## fill in the fields, then add it to a location's "heists" list in Game.tscn.

@export var id: StringName
@export var display_name := "Heist"
@export_multiline var description := ""

@export_group("Time")
## The heist can only be started from this hour...
@export_range(0, 23) var open_from_hour := 8
## ...until this hour (not included). Can wrap past midnight, e.g. 22 -> 4.
@export_range(0, 24) var open_to_hour := 20
## In-game minutes each round takes.
@export var minutes_per_round := 30
@export var max_rounds := 3

@export_group("Loot")
@export var loot_min := 15
@export var loot_max := 40
## A perfect hit gives loot times this.
@export var perfect_multiplier := 1.5

@export_group("Timing bar")
## Needle speed the first time, in bar widths per second.
@export var base_speed := 0.6
## Green zone size the first time, as a fraction of the bar.
@export_range(0.05, 0.8) var base_zone_width := 0.3
## Every earlier run makes the needle this much faster (0.1 = +10 %).
@export var speed_increase_per_run := 0.1
## Every earlier run makes the zone this much smaller (0.08 = -8 %).
@export var zone_shrink_per_run := 0.08
@export var max_speed := 1.4
@export var min_zone_width := 0.1

@export_group("Texts")
## What one round is called: "Mark" shows as "Mark 1 of 3".
@export var round_name := "Mark"
@export var hit_text := "Got the wallet."
@export var perfect_text := "Perfect lift!"
@export var miss_text := "He felt your hand! You slip away into the crowd."


func is_open(hour: int) -> bool:
	if open_from_hour <= open_to_hour:
		return hour >= open_from_hour and hour < open_to_hour
	return hour >= open_from_hour or hour < open_to_hour


func get_duration_text() -> String:
	var shortest := GameClock.format_duration(minutes_per_round)
	var longest := GameClock.format_duration(minutes_per_round * max_rounds)
	return shortest if max_rounds == 1 else "%s–%s" % [shortest, longest]


func get_hours_text() -> String:
	return "%02d:00–%02d:00" % [open_from_hour, open_to_hour % 24]


func get_speed(runs_before: int) -> float:
	return minf(base_speed * (1.0 + speed_increase_per_run * runs_before), max_speed)


func get_zone_width(runs_before: int) -> float:
	return maxf(base_zone_width * pow(1.0 - zone_shrink_per_run, runs_before), min_zone_width)


func roll_loot() -> int:
	return randi_range(loot_min, loot_max)
