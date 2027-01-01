class_name OrderDock
extends PanelContainer
## Holds the order form at the foot of the side panel, always in view: whose orders they are and for where,
## what the trip costs, and the buttons that send it. The middle scrolls when it is too long to fit, and in a
## very low window the buttons do too, so that it never pushes the screen out of shape.

## The share of the side panel it may take.
const MOST := 0.66
## And with many buttons, where the middle is already as low as it goes.
const MOST_EVER := 0.88
const LEAST_BODY := 64.0
const PULSES := 3

var _pulse: Tween

@onready var _title: Label = %OrderTitle
@onready var _who: Label = %OrderWho
@onready var _body: ScrollContainer = %OrderBody
@onready var _content: Control = %OrderContent
@onready var _buttons: ScrollContainer = %OrderFootScroll
@onready var _foot: Control = %OrderFoot


func _ready() -> void:
	_content.minimum_size_changed.connect(_fit)
	_foot.minimum_size_changed.connect(_fit)
	get_parent_control().resized.connect(_fit)
	_fit()


## Names the ship and where the form would send it. `star` is null while none is picked.
func show_subject(sim: Simulation, ship: Ship, star: StarSystem) -> void:
	var patrols := PatrolPlan.is_open(sim, ship)
	_title.text = ship.name if star == null or patrols else "%s → %s" % [ship.name, star.short_name()]
	var role: String = Ship.TYPE_NAMES.get(ship.role, ship.role)
	role = role.left(1).to_upper() + role.substr(1)
	var captain := sim.roster.captain_of(ship)
	_who.text = role if not Roster.needs_captain(ship) else "%s · %s" % [role, captain.titled_name() if captain else "no commanding officer"]


## Draws the eye to it, and shows it from the top, where the warnings are.
func point_out() -> void:
	_body.scroll_vertical = 0
	if not is_inside_tree():
		return
	if _pulse:
		_pulse.kill()
	modulate = Color.WHITE
	_pulse = create_tween().set_loops(PULSES)
	_pulse.tween_property(self, "modulate", Color(1.7, 1.7, 1.7), 0.15)
	_pulse.tween_property(self, "modulate", Color.WHITE, 0.25)


func _fit() -> void:
	var tall := _content.get_combined_minimum_size().y
	var head := get_combined_minimum_size().y - _body.custom_minimum_size.y - _buttons.custom_minimum_size.y
	var panel := get_parent_control().size.y
	var least := minf(tall, LEAST_BODY)
	var foot := minf(_foot.get_combined_minimum_size().y, maxf(0.0, panel * MOST_EVER - head - least))
	_buttons.custom_minimum_size.y = foot
	_body.custom_minimum_size.y = clampf(panel * MOST - head - foot, least, tall)
