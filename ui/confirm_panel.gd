class_name ConfirmPanel
extends ColorRect
## Asks before something that can't be taken back.

var _question := Label.new()
var _yes := Button.new()
var _no := Button.new()
var _then := Callable()


func _init() -> void:
	color = Color(ConsoleTheme.BACKGROUND, 0.7)
	visible = false
	set_anchors_preset(Control.PRESET_FULL_RECT)
	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(center)
	var frame := PanelContainer.new()
	center.add_child(frame)
	var rows := VBoxContainer.new()
	rows.add_theme_constant_override("separation", 14)
	frame.add_child(rows)
	_question.custom_minimum_size.x = 420
	_question.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	rows.add_child(_question)
	var buttons := HBoxContainer.new()
	buttons.alignment = BoxContainer.ALIGNMENT_END
	buttons.add_theme_constant_override("separation", 10)
	rows.add_child(buttons)
	_no.name = "No"
	_no.text = "Cancel"
	_no.pressed.connect(close)
	buttons.add_child(_no)
	_yes.name = "Yes"
	_yes.theme_type_variation = "Danger"
	_yes.pressed.connect(func() -> void:
		var then := _then
		close()
		then.call())
	buttons.add_child(_yes)


## Asks, with what the button to go ahead says and does.
func ask(question: String, yes: String, then: Callable) -> void:
	_question.text = question
	_yes.text = yes
	_then = then
	visible = true
	_no.grab_focus()


func close() -> void:
	_then = Callable()
	visible = false
