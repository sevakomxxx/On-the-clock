extends PanelContainer
## Top bar: time-of-day icon, clock, day and money.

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

@onready var time_icon: TextureRect = %TimeIcon
@onready var clock_label: Label = %ClockLabel
@onready var day_label: Label = %DayLabel
@onready var money_label: Label = %MoneyLabel

var _time_icons: Array[AtlasTexture] = []
var _shown_money := 0


func _ready() -> void:
	for region in TIME_ICON_REGIONS:
		var icon := AtlasTexture.new()
		icon.atlas = TIME_ICON_SHEET
		icon.region = region
		_time_icons.append(icon)
	GameClock.time_changed.connect(func(_total_minutes: int) -> void: _update_time())
	GameState.money_changed.connect(_on_money_changed)
	%WaitButton.pressed.connect(wait_pressed.emit)
	%MenuButton.pressed.connect(menu_pressed.emit)
	_update_time()
	_shown_money = GameState.money
	money_label.text = GameState.format_money(GameState.money)


func _update_time() -> void:
	clock_label.text = GameClock.get_time_text()
	day_label.text = "Day %d · %s · %s" % [GameClock.get_day(), GameClock.get_weekday_name(), GameClock.get_period_name()]
	time_icon.texture = _time_icons[GameClock.get_period()]


func _on_money_changed(money: int) -> void:
	var flash := Color(0.55, 1.0, 0.55) if money > _shown_money else Color(1.0, 0.5, 0.45)
	_shown_money = money
	money_label.text = GameState.format_money(money)
	money_label.modulate = flash
	create_tween().tween_property(money_label, "modulate", Color.WHITE, 0.8)
