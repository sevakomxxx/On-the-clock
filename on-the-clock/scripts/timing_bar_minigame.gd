extends Control
## The timing-bar heist: stop the needle in the green zone. Used by every easy heist;
## the numbers and texts come from the HeistData.
## A heist is up to max_rounds rounds. A miss means you were noticed and the heist ends.
## Hunger makes the green zone smaller, tiredness makes the needle faster and the heist slower.

signal finished(loot: int, minutes: int)

enum State { RUNNING, BETWEEN_ROUNDS, DONE }

const GOOD_COLOR := Color(0.55, 0.85, 0.42)
const BAD_COLOR := Color(0.93, 0.45, 0.38)
const MUTED_COLOR := Color(0.65, 0.62, 0.56)

@onready var title_label: Label = %Title
@onready var wariness_label: Label = %Wariness
@onready var condition_label: Label = %Condition
@onready var info_label: Label = %Info
@onready var timing_bar: TimingBar = %TimingBar
@onready var result_label: Label = %Result
@onready var summary_label: Label = %Summary
@onready var next_button: Button = %NextButton
@onready var leave_button: Button = %LeaveButton

var heist: HeistData
var runs_before := 0
var rounds_played := 0
var loot := 0
var state := State.DONE


func start(new_heist: HeistData, new_runs_before: int) -> void:
	heist = new_heist
	runs_before = new_runs_before
	title_label.text = heist.display_name
	if runs_before == 0:
		wariness_label.text = "People here aren't expecting anything."
	else:
		wariness_label.text = "People here are wary (%d recent heist%s), so it's harder." % [runs_before, "" if runs_before == 1 else "s"]
	_show_condition()
	_start_round()


func _input(event: InputEvent) -> void:
	if state != State.RUNNING or event.is_echo():
		return
	var mouse_button := event as InputEventMouseButton
	var clicked := mouse_button != null and mouse_button.pressed and mouse_button.button_index == MOUSE_BUTTON_LEFT
	if clicked or event.is_action_pressed("ui_accept"):
		get_viewport().set_input_as_handled()
		_resolve(timing_bar.stop())


func _show_condition() -> void:
	var effects: Array[String] = []
	if Needs.get_hungry_steps() > 0:
		effects.append("%s: green zone %d%% smaller" % [Needs.get_hunger_name(), roundi((1.0 - Needs.get_zone_multiplier()) * 100.0)])
	if Needs.get_tired_steps() > 0:
		effects.append("%s: needle %d%% faster, everything takes longer" % [Needs.get_tired_name(), roundi((Needs.get_speed_multiplier() - 1.0) * 100.0)])
	if effects.is_empty():
		condition_label.text = "You feel fine."
		condition_label.add_theme_color_override("font_color", MUTED_COLOR)
	else:
		condition_label.text = "  ·  ".join(effects)
		condition_label.add_theme_color_override("font_color", BAD_COLOR)


func _start_round() -> void:
	rounds_played += 1
	info_label.text = "%s %d of %d: press SPACE or click when the needle is in the green." % [heist.round_name, rounds_played, heist.max_rounds]
	result_label.text = ""
	next_button.hide()
	leave_button.hide()
	var speed := heist.get_speed(runs_before) * Needs.get_speed_multiplier()
	var zone_width := heist.get_zone_width(runs_before) * Needs.get_zone_multiplier()
	timing_bar.start(speed, zone_width)
	state = State.RUNNING
	_update_summary()


func _resolve(result: TimingBar.Result) -> void:
	if result == TimingBar.Result.MISS:
		_show_result(heist.miss_text, BAD_COLOR)
		_end_heist()
		return
	var amount := heist.roll_loot()
	if result == TimingBar.Result.PERFECT:
		amount = roundi(amount * heist.perfect_multiplier)
		_show_result("%s +%s" % [heist.perfect_text, GameState.format_money(amount)], GOOD_COLOR)
	else:
		_show_result("%s +%s" % [heist.hit_text, GameState.format_money(amount)], GOOD_COLOR)
	loot += amount
	if rounds_played >= heist.max_rounds:
		_end_heist()
		return
	state = State.BETWEEN_ROUNDS
	next_button.text = "Next %s" % heist.round_name.to_lower()
	next_button.show()
	leave_button.text = "Walk away"
	leave_button.show()
	next_button.grab_focus(true)
	_update_summary()


func _end_heist() -> void:
	state = State.DONE
	info_label.text = "That's enough for now."
	next_button.hide()
	leave_button.text = "Leave"
	leave_button.show()
	leave_button.grab_focus(true)
	_update_summary()


func _show_result(text: String, color: Color) -> void:
	result_label.text = text
	result_label.add_theme_color_override("font_color", color)


func _minutes_spent() -> int:
	return Needs.scale_time(rounds_played * heist.minutes_per_round)


func _update_summary() -> void:
	summary_label.text = "Loot: %s   ·   Time spent: %s" % [
		GameState.format_money(loot),
		GameClock.format_duration(_minutes_spent()),
	]


func _on_next_button_pressed() -> void:
	_start_round()


func _on_leave_button_pressed() -> void:
	finished.emit(loot, _minutes_spent())
	queue_free()
