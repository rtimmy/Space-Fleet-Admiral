class_name SkillStrip
extends Control
## An officer's skills: short bars side by side on a compact card, where there is no room to
## count pips, and rows of pips with full names when there is. The weakest are red and the
## strongest green; the officer's best skills have brighter names.

const FULL_CELL := Vector2(12, 9)
const FONT_SIZE := 11
const ROW := 16.0
const NAME_WIDTH := 78.0

var full := false:
	set(value):
		full = value
		custom_minimum_size.y = ROW * Officer.SKILL_NAMES.size() if full else ROW
		queue_redraw()

var _skills: Array[int] = []


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	full = false


func show_skills(officer: Officer) -> void:
	_skills.assign(officer.skills)
	queue_redraw()


static func color_of(skill: int) -> Color:
	if skill <= 1:
		return ConsoleTheme.HOSTILE
	return ConsoleTheme.SURVEYED if skill >= Officer.MAX_SKILL else ConsoleTheme.CHROME


func _draw() -> void:
	var font := get_theme_default_font()
	var best: int = _skills.max() if not _skills.is_empty() else 0
	for i in _skills.size():
		var color := color_of(_skills[i])
		var ink := ConsoleTheme.INK if _skills[i] == best else ConsoleTheme.DIM
		var at := Vector2(0.0, i * ROW) if full else Vector2(i * size.x / _skills.size(), 0.0)
		var its_name := Officer.SKILL_NAMES[i] if full else Officer.SKILL_NAMES[i].left(2)
		draw_string(font, at + Vector2(0.0, 12.0), its_name, HORIZONTAL_ALIGNMENT_LEFT, -1, FONT_SIZE, ink)
		if full:
			Pips.draw_row(self, at + Vector2(NAME_WIDTH, 4.0), Officer.MAX_SKILL, _skills[i], color, FULL_CELL)
			continue
		var bar := Rect2(at + Vector2(15.0, 5.0), Vector2(size.x / _skills.size() - 20.0, 7.0))
		draw_rect(bar, ConsoleTheme.FIELD_COLORS[1])
		draw_rect(Rect2(bar.position, Vector2(bar.size.x * _skills[i] / Officer.MAX_SKILL, bar.size.y)), color)
		draw_rect(bar.grow(0.5), ConsoleTheme.LINE, false, 1.0)
