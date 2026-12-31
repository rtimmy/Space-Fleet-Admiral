class_name MandatesPanel
extends PanelContainer
## A strip over the corner of the map: how much the council trusts the Admiral, and the ways to the reports.
## It opens to show the mandates.

signal star_picked(star_id: int)
signal council_requested
signal battles_requested
signal readiness_requested
signal budget_requested
signal threats_requested
## The Admiral refused to carry out an order.
signal mandate_refused(mandate: Mandate)
signal opened

## Kept clear at the bottom of the map, for the zoom buttons and the inbox.
const CLEAR_BELOW := 106.0
const EDGE := 10.0

# The cards scroll when there are too many to fit above the zoom buttons.
var _scroll := ScrollContainer.new()
var _content := VBoxContainer.new()
var _list := VBoxContainer.new()
# Only the strip is shown.
var _folded := true
var _top := HFlowContainer.new()
var _fold := Button.new()
var _cards: Array[MandateCard] = []
var _confidence := Label.new()
var _bar := ProgressBar.new()
var _battles := Button.new()
var _readiness := Button.new()


func _init() -> void:
	theme_type_variation = "Overlay"
	var rows := VBoxContainer.new()
	rows.add_theme_constant_override("separation", 6)
	add_child(rows)
	rows.add_child(_top)
	var titles := VBoxContainer.new()
	titles.custom_minimum_size.x = 104
	titles.add_theme_constant_override("separation", 4)
	_top.add_child(titles)
	_confidence.theme_type_variation = "Value"
	titles.add_child(_confidence)
	_bar.custom_minimum_size.y = 8
	_bar.show_percentage = false
	titles.add_child(_bar)
	_fold.name = "Fold"
	_fold.theme_type_variation = "Tab"
	_fold.toggle_mode = true
	_fold.pressed.connect(toggle_fold)
	_top.add_child(_fold)
	var button := Button.new()
	button.name = "Council"
	button.text = "Council"
	button.tooltip_text = "Meet the council and see the latest review"
	button.pressed.connect(council_requested.emit)
	_top.add_child(button)
	_battles.name = "Battles"
	_battles.text = "Battles"
	_battles.tooltip_text = "Read battle reports and watch the battles"
	_battles.pressed.connect(battles_requested.emit)
	_top.add_child(_battles)
	_readiness.name = "Readiness"
	_readiness.text = "Readiness"
	_readiness.tooltip_text = "Read the latest quarterly readiness report"
	_readiness.pressed.connect(readiness_requested.emit)
	_top.add_child(_readiness)
	var budget := Button.new()
	budget.name = "Budget"
	budget.text = "Budget"
	budget.tooltip_text = "Where the fleet's money comes from and goes, this year and ahead"
	budget.pressed.connect(budget_requested.emit)
	_top.add_child(budget)
	var threats := Button.new()
	threats.name = "Threats"
	threats.text = "Threats"
	threats.tooltip_text = "Read the Director of Fleet Intelligence's yearly threat assessment"
	threats.pressed.connect(threats_requested.emit)
	_top.add_child(threats)
	_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_scroll.follow_focus = true
	rows.add_child(_scroll)
	_content.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_content.add_theme_constant_override("separation", 6)
	_content.minimum_size_changed.connect(_fit)
	_scroll.add_child(_content)
	_list.add_theme_constant_override("separation", 5)
	_content.add_child(_list)


func _ready() -> void:
	get_parent_control().resized.connect(_fit)
	_fit()


# Makes the cards as tall as they need, up to the room there is on the map. The strip takes one row if the
# map is wide enough.
func _fit() -> void:
	if not is_inside_tree():
		return
	var wide := 0.0
	for part: Control in _top.get_children():
		if part.visible:
			wide += part.get_combined_minimum_size().x + _top.get_theme_constant("h_separation")
	_top.custom_minimum_size.x = minf(wide, get_parent_control().size.x - 4.0 * EDGE)
	var room := get_parent_control().size.y - position.y - CLEAR_BELOW - (get_combined_minimum_size().y - _scroll.custom_minimum_size.y)
	_scroll.custom_minimum_size.y = minf(_content.get_combined_minimum_size().y, maxf(room, 0.0))
	reset_size.call_deferred()


func show_mandates(sim: Simulation) -> void:
	var government := sim.government
	_confidence.text = "Confidence %d%s" % [
			roundi(government.confidence),
			" · relieved" if government.ending else " · term over" if sim.term_over else " · on probation" if government.on_probation() else ""]
	_bar.value = government.confidence
	_battles.visible = not sim.combat.battles.is_empty()
	_readiness.visible = not sim.readiness.reports.is_empty()
	_readiness.theme_type_variation = "Primary" if sim.readiness.draft() else ""
	_bar.modulate = confidence_color(government.confidence, government.probation_line())
	while _cards.size() < government.mandates.size():
		var card := MandateCard.new()
		card.offers_refusal = true
		card.picked.connect(_pick.bind(card))
		card.refused.connect(mandate_refused.emit)
		_list.add_child(card)
		_cards.append(card)
	for i in _cards.size():
		_cards[i].visible = i < government.mandates.size()
		if _cards[i].visible:
			_cards[i].show_mandate(sim, government.mandates[i])
	show_fold()
	_fit()


## Forgets the last game.
func clear() -> void:
	for card in _list.get_children():
		card.get_parent().remove_child(card)
		card.queue_free()
	_cards.clear()


## Shows the mandates, or folds them away to see the map.
func toggle_fold() -> void:
	_folded = not _folded
	show_fold()
	if not _folded:
		opened.emit()


func fold() -> void:
	_folded = true
	show_fold()


func is_open() -> bool:
	return not _folded


func show_fold() -> void:
	_scroll.visible = not _folded
	_fold.text = "Mandates (%d)" % _cards.filter(func(c: MandateCard) -> bool: return c.visible).size()
	_fold.set_pressed_no_signal(not _folded)
	_fold.tooltip_text = "%s (%s)" % ["Fold the mandates away" if not _folded else "What the council wants of you",
			KeyBindings.label(KeyBindings.Action.FOLD)]
	# Shrink again when there are fewer.
	reset_size.call_deferred()


## Flashes the card of a mandate, so the eye finds it.
func point_to(item: Mandate) -> void:
	if _folded:
		toggle_fold()
	var card: Control
	for shown in _cards:
		if shown.visible and shown.mandate == item:
			card = shown
	if card == null or not is_inside_tree():
		return
	_scroll_to(card)
	var tween := card.create_tween().set_loops(3)
	tween.tween_property(card, "modulate", Color(1.9, 1.9, 1.9), 0.15)
	tween.tween_property(card, "modulate", Color.WHITE, 0.25)


# The cards are laid out a frame or two after they change.
func _scroll_to(card: Control) -> void:
	for i in 2:
		if not is_inside_tree():
			return
		await get_tree().process_frame
	if is_instance_valid(card) and card.is_inside_tree():
		_scroll.ensure_control_visible(card)


func _pick(card: MandateCard) -> void:
	if card.mandate.star >= 0:
		star_picked.emit(card.mandate.star)


static func confidence_color(confidence: float, probation := Government.PROBATION) -> Color:
	if confidence < probation:
		return ConsoleTheme.HOSTILE
	return ConsoleTheme.STALE if confidence < 40.0 else Color.WHITE
