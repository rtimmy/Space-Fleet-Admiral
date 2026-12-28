class_name OfficerChip
extends PanelContainer
## An officer or a candidate on the personnel screen, who can be dragged to a ship, a course or
## ashore unless something keeps them where they are.

signal promote_pressed
## The officer's card is wanted.
signal opened

const FACE := 36

var officer: Officer
## Why they can't be dragged, or "".
var bar := ""

var _sim: Simulation
var _hovered := false


func _init(sim: Simulation, its_officer: Officer, note: String, note_color := ConsoleTheme.DIM, with_rank := true) -> void:
	_sim = sim
	officer = its_officer
	bar = PostingMoves.bar_to_leaving(sim, officer)
	# What it doesn't take, such as a drop, goes on to the column or ship behind it.
	mouse_filter = Control.MOUSE_FILTER_PASS
	mouse_default_cursor_shape = Control.CURSOR_ARROW if bar else Control.CURSOR_DRAG
	size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var sides := HBoxContainer.new()
	sides.add_theme_constant_override("separation", 8)
	add_child(sides)
	var face := Portrait.new(FACE)
	face.show_person(sim, officer)
	sides.add_child(face)
	var rows := VBoxContainer.new()
	rows.add_theme_constant_override("separation", 1)
	rows.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	sides.add_child(rows)
	var title := HBoxContainer.new()
	rows.add_child(title)
	var its_name := BudgetScreen._label(officer.name, "SystemEntry")
	its_name.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	its_name.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title.add_child(its_name)
	var candidate := sim.roster.candidates.has(officer)
	if with_rank:
		title.add_child(BudgetScreen._label("age %d" % officer.age if candidate else Officer.RANK_SHORT[officer.rank], "Note"))
	var strip := SkillStrip.new()
	strip.show_skills(officer)
	rows.add_child(strip)
	if note:
		var line := BudgetScreen._label(note, "Note")
		line.add_theme_color_override("font_color", note_color)
		line.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		rows.add_child(line)
	if not candidate and sim.roster.promotion_bar(sim, officer) == "":
		var promote := Button.new()
		promote.name = "Promote"
		promote.text = "Promote to " + Officer.RANK_NAMES[officer.rank + 1]
		promote.tooltip_text = "They will think better of you. Others who qualify and have served longer won't."
		promote.pressed.connect(promote_pressed.emit)
		rows.add_child(promote)
	_ignore_mouse(sides)
	var traits: Array[String] = []
	for i in officer.traits_known:
		traits.append(Officer.TRAIT_NAMES[officer.traits[i]])
	tooltip_text = "%s, age %d\n%s" % [officer.titled_name(), officer.age, OfficerCard._skills_text(officer).get_slice("\n", 0)]
	if not traits.is_empty():
		tooltip_text += "\n" + ", ".join(traits)
	if not candidate:
		tooltip_text += "\nRelationship: %s\nPromotion: %s" % [Councillor.BAND_NAMES[officer.band()],
				sim.roster.promotion_bar(sim, officer) if sim.roster.promotion_bar(sim, officer) else "ready"]
	tooltip_text += "\n%s" % (bar if bar else "Drag them to a ship, a course or ashore")
	if not candidate:
		tooltip_text += "\nDouble-click for their card"
	mouse_entered.connect(_set_hovered.bind(true))
	mouse_exited.connect(_set_hovered.bind(false))
	_restyle()


# Buttons still take clicks.
static func _ignore_mouse(control: Control) -> void:
	if control is Button:
		return
	control.mouse_filter = Control.MOUSE_FILTER_IGNORE
	for child in control.get_children():
		if child is Control:
			_ignore_mouse(child)


func _set_hovered(on: bool) -> void:
	_hovered = on
	_restyle()


func _restyle() -> void:
	var box := StyleBoxFlat.new()
	box.bg_color = ConsoleTheme.FIELD_COLORS[1]
	box.border_color = ConsoleTheme.CHROME if _hovered and not bar else ConsoleTheme.LINE
	box.set_border_width_all(1)
	box.set_corner_radius_all(4)
	box.set_content_margin_all(5)
	add_theme_stylebox_override("panel", box)


func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.double_click and event.button_index == MOUSE_BUTTON_LEFT \
			and not _sim.roster.candidates.has(officer):
		accept_event()
		opened.emit()


func _get_drag_data(_at: Vector2) -> Variant:
	if bar:
		return null
	var held := OfficerChip.new(_sim, officer, "")
	held.custom_minimum_size.x = size.x
	held.modulate.a = 0.85
	set_drag_preview(held)
	return officer


func _notification(what: int) -> void:
	if what == NOTIFICATION_DRAG_BEGIN and get_viewport().gui_get_drag_data() == officer:
		modulate.a = 0.35
	elif what == NOTIFICATION_DRAG_END:
		modulate.a = 1.0
