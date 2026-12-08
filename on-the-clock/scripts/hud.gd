extends PanelContainer
## Top bar: time of day, clock, weekly debt, hunger, tiredness and money.

signal wait_pressed
signal menu_pressed

const TIME_ICON_SHEET := preload("res://assets/ui/time_of_day.png")
## Where each icon is on the sheet, in the same order as GameClock.PERIOD_NAMES.
const TIME_ICON_REGIONS: Array[Rect2] = [
	Rect2(176, 64, 48, 48), # Dawn
	Rect2(224, 64, 48, 48), # Day
	Rect2(272, 64, 48, 48), # Evening
	Rect2(176, 112, 48, 48), # Dusk
	Rect2(224, 112, 48, 48), # Night
	Rect2(272, 112, 48, 48), # Late night
]
## Text color for need levels 0–4 (Full/Rested ... Hungry III/Tired III).
const LEVEL_COLORS: Array[Color] = [
	Color(0.62, 0.86, 0.5),
	Color(0.92, 0.88, 0.8),
	Color(0.95, 0.78, 0.4),
	Color(0.95, 0.56, 0.32),
	Color(0.95, 0.36, 0.3),
]
const NORMAL_COLOR := Color(0.92, 0.88, 0.8)
const DANGER_COLOR := Color(0.95, 0.42, 0.35)

@onready var time_icon: TextureRect = %TimeIcon
@onready var clock_label: Label = %ClockLabel
@onready var day_label: Label = %DayLabel
@onready var debt_label: Label = %DebtLabel
@onready var due_label: Label = %DueLabel
@onready var hunger_label: Label = %HungerLabel
@onready var tired_label: Label = %TiredLabel
@onready var money_label: Label = %MoneyLabel

var _time_icons: Array[AtlasTexture] = []
var _shown_money := 0


func _ready() -> void:
	for region in TIME_ICON_REGIONS:
		var icon := AtlasTexture.new()
		icon.atlas = TIME_ICON_SHEET
		icon.region = region
		_time_icons.append(icon)
	GameClock.time_changed.connect(_on_time_changed)
	GameState.money_changed.connect(_on_money_changed)
	GameState.debt_changed.connect(_update_debt)
	Needs.needs_changed.connect(_update_needs)
	%WaitButton.pressed.connect(wait_pressed.emit)
	%MenuButton.pressed.connect(menu_pressed.emit)
	_shown_money = GameState.money
	money_label.text = GameState.format_money(GameState.money)
	_update_time()
	_update_debt()
	_update_needs()


func _on_time_changed(_total_minutes: int) -> void:
	_update_time()
	_update_debt()


func _update_time() -> void:
	clock_label.text = GameClock.get_time_text()
	day_label.text = "Day %d · %s · %s" % [GameClock.get_day(), GameClock.get_weekday_name(), GameClock.get_period_name()]
	time_icon.texture = _time_icons[GameClock.get_period()]


func _update_debt() -> void:
	if GameState.is_debt_paid_off():
		debt_label.text = "Debt paid off"
		due_label.text = ""
		return
	var quota := GameState.get_current_quota()
	debt_label.text = "Week %d of %d: pay %s" % [GameState.weeks_paid + 1, GameState.get_total_weeks(), GameState.format_money(quota)]
	debt_label.add_theme_color_override("font_color", NORMAL_COLOR if GameState.money >= quota else DANGER_COLOR)
	var minutes_left := maxi(GameState.get_next_payday_minutes() - GameClock.total_minutes, 0)
	due_label.text = "Sunday 20:00 · in %s" % GameClock.format_long_duration(minutes_left)


func _update_needs() -> void:
	hunger_label.text = "Hunger: %s" % Needs.get_hunger_name()
	hunger_label.add_theme_color_override("font_color", LEVEL_COLORS[Needs.get_hunger_level()])
	tired_label.text = "Sleep: %s" % Needs.get_tired_name()
	tired_label.add_theme_color_override("font_color", LEVEL_COLORS[Needs.get_tired_level()])


func _on_money_changed(money: int) -> void:
	var flash := Color(0.55, 1.0, 0.55) if money > _shown_money else Color(1.0, 0.5, 0.45)
	_shown_money = money
	money_label.text = GameState.format_money(money)
	money_label.modulate = flash
	create_tween().tween_property(money_label, "modulate", Color.WHITE, 0.8)
	_update_debt()
