class_name MedalBar
extends Control
## Medals as service ribbons, side by side, the greatest first. Each has its own stripes, so that
## color is never the only sign.

const RIBBON := Vector2(26, 10)
const GAP := 4.0
## A ship's citation, which comes after the medals in these lists.
const UNIT := 6
## Ground and stripe, by Awards.Medal.
const COLORS: Array[Array] = [
	[Color("6d7f92"), Color("c3cfdb")], [Color("1f7a8c"), Color("e0f2f7")], [Color("8c2f39"), Color("f2d5d8")],
	[Color("2f7d4f"), Color("e8d48b")], [Color("4b3f8f"), Color("e8d48b")], [Color("d9a520"), Color("5a1a1a")],
	[Color("2b4c8c"), Color("d9a520")],
]
## Where the stripes run, as shares of the width: from and to.
const STRIPES: Array[Array] = [
	[], [[0.44, 0.56]], [[0.2, 0.32], [0.68, 0.8]], [[0.36, 0.64]], [[0.1, 0.2], [0.44, 0.56], [0.8, 0.9]],
	[[0.0, 0.14], [0.3, 0.42], [0.58, 0.7], [0.86, 1.0]],
	[[0.0, 0.08], [0.92, 1.0]],
]

var _medals: Array[int] = []


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	custom_minimum_size = RIBBON
	resized.connect(_fit)


func show_awards(officer: Officer) -> void:
	_medals.assign(officer.awards.map(func(a: Awards.Award) -> int: return a.medal))
	_medals.sort()
	_medals.reverse()
	_fit()
	queue_redraw()


func show_medal(medal: int) -> void:
	_medals.assign([medal])
	queue_redraw()


func _per_row() -> int:
	return maxi(1, floori((size.x + GAP) / (RIBBON.x + GAP)))


func _fit() -> void:
	var rows := ceili(_medals.size() / float(_per_row()))
	custom_minimum_size.y = maxf(1.0, rows) * (RIBBON.y + GAP) - GAP


func _draw() -> void:
	for i in _medals.size():
		var at := Vector2((i % _per_row()) * (RIBBON.x + GAP), floorf(i / float(_per_row())) * (RIBBON.y + GAP))
		var colors: Array = COLORS[_medals[i]]
		draw_rect(Rect2(at, RIBBON), colors[0])
		for stripe: Array in STRIPES[_medals[i]]:
			draw_rect(Rect2(at + Vector2(RIBBON.x * stripe[0], 0.0), Vector2(RIBBON.x * (stripe[1] - stripe[0]), RIBBON.y)), colors[1])
