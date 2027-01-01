class_name ChiefStrip
extends HBoxContainer
## The Chief of Staff, at the head of the open inbox. They speak about the decision that is open, or about
## the list. One click shows what speaks for the other answers.

signal other_side_shown(is_shown: bool)

const FACE := 44

var _face := Portrait.new(FACE)
var _name := Label.new()
var _words := Label.new()
var _more := Button.new()
## For the inbox to place in its list, where there is room to scroll.
var _others := Label.new()
var _open := false
# What they spoke about last.
var _about: Variant = null
var _shown_name := ""


func _init() -> void:
	add_theme_constant_override("separation", 8)
	add_child(_face)
	var rows := VBoxContainer.new()
	rows.size_flags_horizontal = SIZE_EXPAND_FILL
	rows.add_theme_constant_override("separation", 1)
	add_child(rows)
	_name.theme_type_variation = "Note"
	_words.theme_type_variation = "Value"
	_others.theme_type_variation = "Note"
	_more.theme_type_variation = "Row"
	_more.alignment = HORIZONTAL_ALIGNMENT_LEFT
	_more.pressed.connect(func() -> void:
		_open = not _open
		_show_more()
		other_side_shown.emit(_open))
	for label: Label in [_words, _others]:
		label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		label.size_flags_horizontal = SIZE_EXPAND_FILL
	for part: Control in [_name, _words, _more]:
		rows.add_child(part)


## Speaks about a decision, or gives a word on the list if `advice` is null. `spoken` says what each answer
## is called.
func show_advice(sim: Simulation, about: Variant, advice: ChiefOfStaff.Advice, spoken: Dictionary, urgent: int, matters: int) -> void:
	var its_name := ChiefOfStaff.name_of(sim)
	if its_name != _shown_name:
		_shown_name = its_name
		_name.text = its_name + ", Chief of Staff"
		_face.texture = load(Portrait.FOLDER + Portrait.chief_face(sim) + ".jpg")
	if not is_same(about, _about):
		_about = about
		_open = false
	if advice == null:
		_words.text = ("I leave this one to you." if about != null else "Nothing here needs you yet." if matters == 0
				else "Nothing here is urgent." if urgent == 0 else "The top one can't wait." if urgent == 1 else "%d of these can't wait. Start at the top." % urgent)
		_others.text = ""
	else:
		_words.text = " ".join([spoken[advice.answer] + ".", advice.reason, advice.tone]).strip_edges()
		_others.text = "\n".join(advice.others.map(func(other: Array) -> String: return "%s: %s" % [spoken[other[0]], other[1]]))
	_show_more()


func _show_more() -> void:
	_more.visible = _others.text != ""
	_more.text = "– The other side" if _open else "+ The other side"
	_more.tooltip_text = "Hide it" if _open else "What speaks for the other answers"
	_others.visible = _open and _more.visible
