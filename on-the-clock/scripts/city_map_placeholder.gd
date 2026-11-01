extends Control
## Placeholder for the top-down city background: streets, blocks and a river
## drawn in code. Swap this node for a TextureRect once the real city art exists.

const STREET_COLOR := Color(0.27, 0.26, 0.25)
const BLOCK_COLOR := Color(0.16, 0.17, 0.16)
const ROOF_COLORS: Array[Color] = [Color(0.24, 0.23, 0.22), Color(0.3, 0.21, 0.18), Color(0.21, 0.23, 0.25)]
const PARK_COLOR := Color(0.15, 0.23, 0.15)
const RIVER_COLOR := Color(0.16, 0.23, 0.3)
const BLOCK_SIZE := Vector2(170, 120)
const STREET_WIDTH := 30.0
## Same seed every time, so the city always looks the same.
const CITY_SEED := 1991


func _ready() -> void:
	resized.connect(queue_redraw)


func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), STREET_COLOR)
	var rng := RandomNumberGenerator.new()
	rng.seed = CITY_SEED
	var step := BLOCK_SIZE + Vector2(STREET_WIDTH, STREET_WIDTH)
	var columns := int(size.x / step.x) + 2
	var rows := int(size.y / step.y) + 2
	for row in rows:
		var row_offset := (row % 2) * step.x * 0.35
		for column in columns:
			var block := Rect2(Vector2(column * step.x - row_offset, row * step.y) + Vector2.ONE * STREET_WIDTH * 0.5, BLOCK_SIZE)
			if rng.randf() < 0.12:
				draw_rect(block, PARK_COLOR)
			else:
				draw_rect(block, BLOCK_COLOR)
				_draw_buildings(block, rng)
	_draw_river()


func _draw_buildings(block: Rect2, rng: RandomNumberGenerator) -> void:
	var lot := block.size / 2.0
	var margin := 6.0
	for i in 4:
		var lot_position := block.position + Vector2(i % 2, floori(i / 2.0)) * lot
		var building := Vector2(
			rng.randf_range(0.55, 0.95) * (lot.x - margin * 2.0),
			rng.randf_range(0.55, 0.95) * (lot.y - margin * 2.0)
		)
		draw_rect(Rect2(lot_position + Vector2(margin, margin), building), ROOF_COLORS[rng.randi() % ROOF_COLORS.size()])


func _draw_river() -> void:
	var points := PackedVector2Array()
	for i in 13:
		points.append(Vector2(size.x * i / 12.0, size.y * 0.84 + sin(i * 0.9) * 28.0))
	draw_polyline(points, RIVER_COLOR, 46.0, true)
