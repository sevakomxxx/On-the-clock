class_name TimingBar
extends Control
## The timing bar from the design doc: a needle sweeps left and right,
## and the player tries to stop it inside the green zone.
## Faster speed and a smaller zone make it harder (later also hunger and tiredness).

enum Result { MISS, GOOD, PERFECT }

const BACKGROUND_COLOR := Color(0.13, 0.13, 0.15)
const ZONE_COLOR := Color(0.3, 0.55, 0.32)
const PERFECT_COLOR := Color(0.55, 0.85, 0.42)
const BORDER_COLOR := Color(0.55, 0.5, 0.4)
const NEEDLE_COLOR := Color(0.97, 0.93, 0.85)
const MISS_COLOR := Color(0.9, 0.35, 0.3)

## Bar widths per second.
var speed := 0.6
## Size of the green zone as a fraction of the bar.
var zone_width := 0.3
## The bright "perfect" part, as a fraction of the green zone.
var perfect_ratio := 0.25
var zone_center := 0.5
## Needle position, 0 = left edge, 1 = right edge.
var needle := 0.0
var running := false

var _direction := 1.0
var _last_result := Result.GOOD


func start(new_speed: float, new_zone_width: float) -> void:
	speed = new_speed
	zone_width = new_zone_width
	var edge := zone_width / 2.0 + 0.05
	zone_center = randf_range(edge, 1.0 - edge)
	needle = 0.0
	_direction = 1.0
	running = true
	queue_redraw()


func stop() -> Result:
	running = false
	var distance := absf(needle - zone_center)
	if distance <= zone_width * perfect_ratio / 2.0:
		_last_result = Result.PERFECT
	elif distance <= zone_width / 2.0:
		_last_result = Result.GOOD
	else:
		_last_result = Result.MISS
	queue_redraw()
	return _last_result


func _process(delta: float) -> void:
	if not running:
		return
	needle += _direction * speed * delta
	if needle >= 1.0:
		needle = 2.0 - needle
		_direction = -1.0
	elif needle <= 0.0:
		needle = -needle
		_direction = 1.0
	queue_redraw()


func _draw() -> void:
	var bar := Rect2(Vector2.ZERO, size)
	draw_rect(bar, BACKGROUND_COLOR)
	draw_rect(Rect2((zone_center - zone_width / 2.0) * size.x, 0.0, zone_width * size.x, size.y), ZONE_COLOR)
	var perfect_width := zone_width * perfect_ratio
	draw_rect(Rect2((zone_center - perfect_width / 2.0) * size.x, 0.0, perfect_width * size.x, size.y), PERFECT_COLOR)
	draw_rect(bar, BORDER_COLOR, false, 2.0)
	var needle_color := NEEDLE_COLOR
	if not running and _last_result == Result.MISS:
		needle_color = MISS_COLOR
	draw_rect(Rect2(needle * size.x - 3.0, -8.0, 6.0, size.y + 16.0), needle_color)
