class_name ShipCard
extends RosterCard
## One ship in the fleet list, as last reported. Unless it is selected, only its name, what it
## is doing and anything wrong with it are shown.

## Lay the ship up, return it to service, or end its supply route.
signal service_toggled
## A frigate was chosen to escort this cargo transport, or null for none.
signal escort_picked(frigate: Ship)
## Start or stop exploring without orders.
signal explore_toggled
## An officer was chosen to command the ship, or null for none.
signal captain_picked(officer: Officer)
## Start or stop hunting raiders.
signal hunt_toggled
## Send the patrol planned for this frigate, or stop the one it is on.
signal patrol_pressed
## Throw away the patrol plan.
signal patrol_cleared
signal stance_picked(posture: Ship.Posture, withdraw: Ship.Withdraw)
## Fire on rival warships whatever the council's rules allow, or stop.
signal engage_toggled
## A frigate to sail with was chosen, or null for none.
signal formation_picked(option: Combat.Option)
## The Admiral names the fleet this ship leads.
signal fleet_named(name: String)
## Send the ship home for repairs, or tell it to carry on despite its damage.
signal repair_pressed
signal carry_on_pressed
## The ship's name was clicked: show where it is.
signal find_pressed
## Show the tab where frigates are grouped.
signal groups_pressed
## The Admiral puts the council's envoy aboard.
signal envoy_embarked
## Open the ship's service record.
signal record_pressed
## Send a cargo transport with fuel to the ship.
signal fuel_pressed
## Set a cargo transport to filling the fuel depots, or take it off that work.
signal haul_toggled

const POSTURE_TIPS: Array[String] = [
	"Avoids fights, and protects nobody", "Protects colonies and cargo transports", "Attacks raiders on sight",
]

var _service := Button.new()
var _fuel := Button.new()
var _haul := Button.new()
var _record := Button.new()
var _escort := OptionButton.new()
var _explore := Button.new()
# The frigates listed, after "No escort".
var _frigates: Array[Ship] = []
var _listed := ""
var _captain_line := Label.new()
var _captain := OptionButton.new()
var _tour := TourMark.new()
var _hunt := Button.new()
var _patrol := Button.new()
var _patrol_clear := Button.new()
var _engage := Button.new()
var _repair := Button.new()
var _carry_on := Button.new()
var _envoy := Button.new()
var _posture := OptionButton.new()
var _withdraw := OptionButton.new()
var _squadron := OptionButton.new()
# Why there is nobody to sail with, in place of the menu.
var _squadron_note := Button.new()
# The frigates listed, after "On its own".
var _options: Array[Combat.Option] = []
var _listed_options := ""
var _fleet_name := LineEdit.new()
# The officers listed, after "No captain".
var _choices: Array[Officer] = []
var _listed_captains := ""


func _init() -> void:
	super()
	mouse_exited.connect(func() -> void: _name.self_modulate = Color.WHITE)
	_service.pressed.connect(service_toggled.emit)
	_escort.fit_to_longest_item = false
	_escort.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	_escort.item_selected.connect(func(index: int) -> void:
		escort_picked.emit(_frigates[index - 1] if index else null))
	_captain_line.theme_type_variation = "Note"
	_captain.theme_type_variation = "NamePicker"
	_captain_line.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_captain_line.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_rows.add_child(_captain_line)
	_rows.move_child(_captain_line, _status.get_index() + 1)
	_rows.add_child(_tour)
	_rows.move_child(_tour, _captain_line.get_index() + 1)
	_ignore_mouse(_tour)
	_captain.fit_to_longest_item = false
	_captain.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	_captain.item_selected.connect(func(index: int) -> void:
		captain_picked.emit(_choices[index - 1] if index else null))
	_rows.add_child(_captain)
	for choice in Ship.POSTURE_NAMES:
		_posture.add_item(choice)
	for choice in Ship.WITHDRAW_NAMES:
		_withdraw.add_item(choice)
	for i in POSTURE_TIPS.size():
		_posture.set_item_tooltip(i, POSTURE_TIPS[i])
	for button: OptionButton in [_posture, _withdraw]:
		button.fit_to_longest_item = false
		button.item_selected.connect(func(_index: int) -> void:
			stance_picked.emit(_posture.selected as Ship.Posture, _withdraw.selected as Ship.Withdraw))
	_squadron.fit_to_longest_item = false
	_squadron.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	_squadron.item_selected.connect(func(index: int) -> void:
		formation_picked.emit(_options[index]))
	_squadron_note.theme_type_variation = "Link"
	_squadron_note.alignment = HORIZONTAL_ALIGNMENT_LEFT
	_squadron_note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_squadron_note.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	_squadron_note.tooltip_text = "Open the Groups tab"
	_squadron_note.pressed.connect(groups_pressed.emit)
	_fleet_name.placeholder_text = "Name this fleet"
	_fleet_name.tooltip_text = "The fleet's name, in reports and on its ships' cards"
	_fleet_name.text_submitted.connect(func(text: String) -> void:
		fleet_named.emit(text.strip_edges())
		_fleet_name.release_focus())
	_fleet_name.focus_exited.connect(func() -> void: fleet_named.emit(_fleet_name.text.strip_edges()))
	_hunt.pressed.connect(hunt_toggled.emit)
	_patrol.pressed.connect(patrol_pressed.emit)
	_patrol_clear.text = "Clear the patrol plan"
	_patrol_clear.pressed.connect(patrol_cleared.emit)
	_engage.pressed.connect(engage_toggled.emit)
	_repair.text = "Send home for repairs"
	_repair.pressed.connect(repair_pressed.emit)
	_carry_on.text = "Carry on"
	_carry_on.tooltip_text = "Refuse the request. The commanding officer will take it badly."
	_carry_on.pressed.connect(carry_on_pressed.emit)
	_fuel.pressed.connect(fuel_pressed.emit)
	_haul.pressed.connect(haul_toggled.emit)
	for control: Control in [_fuel, _haul, _repair, _carry_on, _squadron, _squadron_note, _fleet_name, _posture, _withdraw, _hunt, _patrol,
			_patrol_clear, _engage]:
		_rows.add_child(control)
	_rows.add_child(_escort)
	_explore.pressed.connect(explore_toggled.emit)
	_rows.add_child(_explore)
	_envoy.text = "Carry the envoy"
	_envoy.pressed.connect(envoy_embarked.emit)
	_rows.add_child(_envoy)
	_rows.add_child(_service)
	_record.text = "Service record"
	_record.tooltip_text = "What this ship has done, and who has commanded it"
	_record.pressed.connect(record_pressed.emit)
	_rows.add_child(_record)


func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouse:
		var on_name := _name.get_global_rect().has_point(event.global_position)
		_name.self_modulate = Color(1.6, 1.3, 1.3) if on_name else Color.WHITE
		if on_name and event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
			find_pressed.emit()
	super(event)


func _get_tooltip(at: Vector2) -> String:
	return "Show %s on the map" % _name.text if _name.get_global_rect().has_point(get_global_transform() * at) \
			else "Double-click to find it on the map"


func show_ship(sim: Simulation, ship: Ship) -> void:
	_name.text = ship.name
	_kind.text = "colony ship" if ship.role == "colony" else ship.role
	modulate.a = 0.6 if ship.laid_up and not selected else 1.0
	if not selected:
		_show_compact(true, brief(sim, ship),
				"" if ship.laid_up else "%d d" % roundi(sim.now - sim.last_known(ship).time), " · ".join(alerts(ship, sim)))
		_tour.show_tour(sim, ship)
		return
	_show_compact(false)
	_record.visible = sim.records != null
	if _record.visible:
		var flown := Streamers.of_ship(sim, ship).size()
		_record.text = "Service record" + (" · %d streamer%s" % [flown, "" if flown == 1 else "s"] if flown else "")
		var known := Awards.ship_reputation(sim, ship)
		_record.tooltip_text = "Reputation: %s%s" % [Awards.SHIP_REPUTATIONS[known].to_lower(),
				". Officers are proud to be given this ship." if known else ""]
	_show_service(sim, ship)
	_show_escort(sim, ship)
	_show_captain(sim, ship)
	_tour.show_tour(sim, ship)
	_show_frigate(sim, ship)
	_show_repairs(sim, ship)
	_show_fuel(sim, ship)
	_envoy.visible = selected and sim.diplomacy != null and sim.diplomacy.can_embark(sim, ship)
	if _envoy.visible:
		var envoy := sim.diplomacy.active_envoy()
		_envoy.tooltip_text = ("Take %s aboard, then send this ship to %s. Their rules: %s.%s" % [envoy.name,
				sim.stars[envoy.border].full_name(), envoy.rules_text(sim),
				" A frigate is safest, but %s is less likely to agree to meet." % envoy.rival.name
				if ship.role == "frigate" else
				" An envoy ship gives the best chance of a meeting, and usually gets away if attacked."
				if ship.role == "envoy" else " The cargo transport can't fight, and may not get away if attacked."])
	var alone := ship.captain < 0
	_explore.visible = selected and ship.role == "survey" and not ship.laid_up and not ship.damage_known
	_explore.text = ("Stop exploring" if ship.ordered_exploring
			else "Auto-explore without a CO" if alone else "Auto-explore")
	_explore.theme_type_variation = "Danger" if alone and not ship.ordered_exploring else ""
	_explore.tooltip_text = ("It finishes its current survey, then waits there for orders." if ship.ordered_exploring
			else "The commanding officer surveys one system after another, nearest first, and comes home when none are left.")
	_warn_of_tours(sim, ship, _explore, "Explore")
	_age.visible = not ship.laid_up
	_note.visible = false
	if ship.laid_up:
		_status.text = "Back in storage at Sol, in the council's reserve" if ship.reserve else "Laid up at Sol"
		return
	var known := sim.last_known(ship)
	_status.text = _describe(sim, known.state)
	_age.text = "Last report: %d days old" % roundi(sim.now - known.time)
	var notes: Array[String] = []
	if ship.reserve:
		notes.append(("Wanted back in storage since Day %d" if sim.now >= sim.reserve.until else "On loan from the reserve until Day %d")
				% roundi(sim.reserve.until))
	var carried := sim.diplomacy.carrier(sim) if sim.diplomacy else null
	if carried == ship:
		notes.append("Carrying the envoy %s" % sim.diplomacy.active_envoy().name)
	if ship.request_known:
		var why := sim.standing.why_not_repair(sim, ship) if sim.standing.repairs == StandingOrders.Repairs.GRANT else ""
		notes.append("Asks to come home for repairs" + (". The staff leave it to you: " + why if why else ""))
	if ship.known_needs_repair() and Roster.is_at_sol(sim, ship):
		notes.append(_repair_note(sim, ship))
	elif ship.damage_known:
		notes.append("Damaged: going %s for repairs" % sim.yard_name(ship.ordered_star) if ship.ordered_star >= 0
				else "Damaged: going for repairs")
	elif ship.ordered_duty:
		notes.append(_describe_duty(sim, ship))
	elif ship.ordered_exploring:
		notes.append("Exploring on its own")
	elif ship.ordered_hunting:
		notes.append("Hunting raiders")
	elif not ship.ordered_patrol.is_empty():
		notes.append("Patrolling " + SystemPanel.patrol_names(sim, ship.ordered_patrol))
	elif ship.ordered_join:
		notes.append(joining(sim, ship))
	elif ship.ordered_retaking >= 0:
		notes.append(("Sent to land at " if ship.role == "transport" else "Sent to attack " if sim.landings.at(ship.ordered_retaking) or OpenWar.is_home(sim, ship.ordered_retaking)
				else "Sent to retake ") + sim.stars[ship.ordered_retaking].short_name())
	elif ship.ordered_investigation >= 0:
		notes.append("Investigating %s: takes about %d days there" % [sim.stars[ship.ordered_investigation].short_name(),
				sim.investigation_days(ship)] if sim.investigation_days(ship) > 0
				else "Can't investigate without a commanding officer")
	elif ship.depot_run >= 0:
		notes.append("Taking the parts for a fuel depot to %s" % sim.stars[ship.depot_run].short_name())
	elif ship.corvette_run >= 0:
		notes.append(("Taking corvettes to %s" if not sim.corvettes.aboard(ship).is_empty() else "Fetching corvettes from %s")
				% sim.stars[ship.corvette_run].short_name())
	elif ship.fuel_run >= 0:
		notes.append("Taking fuel to %s" % sim.stars[ship.fuel_run].short_name())
	elif ship.aid_star >= 0:
		notes.append("Taking aid to %s" % sim.stars[ship.aid_star].short_name())
	elif ship.hauls:
		notes.append("Keeps the fuel depots filled: waits at Sol until one has room")
	elif ship.role == "cargo":
		notes.append("No route")
	elif Convoys.known_lead(sim, ship):
		notes.append("Sails in convoy with %s, which gives it its orders" % Convoys.known_lead(sim, ship).name)
	elif ship.role == "transport":
		notes.append("Unarmed, with a regiment of 600 aboard. It needs a frigate where there are warships")
	elif ship.role == "tanker":
		notes.append("Unarmed. Join it to a frigate, and it refuels the ships it sails with")
	elif ship.role == "envoy":
		var envoy := sim.diplomacy.active_envoy() if sim.diplomacy else null
		notes.append("Carrying the envoy %s" % envoy.name if envoy and envoy.ship == ship.id
				else "Unarmed: waits at Sol to carry an envoy")
	if not ship.patrol_draft.is_empty():
		notes.append("Patrol plan: " + SystemPanel.patrol_names(sim, ship.patrol_draft))
	if ship.role == "frigate":
		notes.append_array(_frigate_notes(sim, ship))
		var convoy := Convoys.known(sim, ship)
		if not convoy.is_empty():
			notes.append("Covers %s, and can cover %d more" % [Combat.names(convoy), maxi(0, Convoys.room(sim, ship))])
	if ship.known_hull < ship.full_hull() and not Roster.is_at_sol(sim, ship):
		notes.append("Hull at %d%%" % roundi(ship.known_hull / Ship.FULL_HULL * 100.0))
	if ship.role == "frigate":
		var harm: Array[String] = []
		if ship.known_drive_hit:
			harm.append("drive damaged")
		if ship.known_pdc_hit:
			harm.append("point defense out")
		if not harm.is_empty():
			var text := ", ".join(harm)
			notes.append(text.left(1).to_upper() + text.substr(1))
		if ship.known_salvos < Ship.FULL_SALVOS:
			notes.append("Torpedoes: %d of %d salvos" % [ship.known_salvos, Ship.FULL_SALVOS] if ship.known_salvos > 0
					else "Out of torpedoes")
	if sim.fuel:
		if sim.fuel.waiting(sim).has(ship):
			notes.append("Waits at Sol for " + sim.fuel.lacks(sim, ship))
		notes.append(fuel_text(sim, ship) + (". Too little to leave" if Fuel.known_dry(sim, ship) else ""))
	if sim.fuel and (ship.role == "tanker" or ship.hauls or ship.fuel_run >= 0):
		var load_known := Fuel.known_carried(sim, ship)
		if ship.role == "tanker" or load_known > 0.0:
			notes.append("Carries fuel for %d of %d crossings for others" % [floori(load_known + 0.01),
					roundi(Fuel.TANKER_LOAD if ship.role == "tanker" else Fuel.CARGO_TRANSPORT_LOAD)])
	if ship.unconfirmed_orders() > 0:
		notes.append("Orders in transit or unconfirmed: %d" % ship.unconfirmed_orders())
	_note.text = "\n".join(notes)
	_note.visible = not notes.is_empty()


## For example "Joining Resolute at Wolf 4877, about Day 240".
static func joining(sim: Simulation, ship: Ship) -> String:
	var text := "Joining " + sim.ships[ship.ordered_join.join].name
	if ship.ordered_star >= 0:
		text += " at " + sim.stars[ship.ordered_star].short_name()
	return text + (", about Day %d" % roundi(ship.ordered_join.join_day) if ship.ordered_join.join_day > sim.now
			else ". Waiting for word")


## What a ship is doing and where, in one line.
static func brief(sim: Simulation, ship: Ship) -> String:
	var doing := ShipList.status(sim, ship)
	if doing == ShipList.Status.LAID_UP:
		return "In reserve at Sol" if ship.reserve else "Laid up at Sol"
	var state := sim.last_known(ship).state
	var place := sim.stars[state.next_star()].short_name()
	if state.is_jumping():
		place = "%s → %s" % [sim.stars[state.from_star].short_name(), place]
	var head := ShipList.head_of(sim, ship)
	match doing:
		ShipList.Status.MISSION:
			var work := ShipList.mission(sim, head)
			return "%s · %s" % [work if work else "Surveying", place]
		ShipList.Status.UNDER_WAY:
			if head.ordered_star >= 0 and head.ordered_star != state.next_star():
				return "To %s · %s" % [sim.stars[head.ordered_star].short_name(), place]
			return "Arriving · " + place
		ShipList.Status.REPAIR:
			if Roster.is_at_sol(sim, ship):
				return _repair_note(sim, ship)
			return "Going for repairs · " + place
	return "%s · %s" % [ShipList.STATUS_NAMES[doing], place]


## What is wrong with a ship, as far as headquarters knows.
static func alerts(ship: Ship, sim: Simulation = null) -> Array[String]:
	var wrong: Array[String] = []
	if ship.laid_up:
		return wrong
	if Roster.needs_captain(ship) and ship.captain < 0:
		wrong.append("No commanding officer")
	if ship.known_hull < ship.full_hull():
		wrong.append("Hull %d%%" % roundi(ship.known_hull / Ship.FULL_HULL * 100.0))
	if ship.known_drive_hit:
		wrong.append("Drive damaged")
	if ship.known_pdc_hit:
		wrong.append("Point defense out")
	if ship.role == "frigate" and ship.known_salvos <= 0:
		wrong.append("Out of torpedoes")
	if sim and Fuel.known_dry(sim, ship):
		wrong.append("Too little fuel to leave")
	if sim and sim.fuel and ship.refuel_for > 0 and sim.fuel.waiting(sim).has(ship):
		wrong.append("Waits for " + sim.fuel.lacks(sim, ship))
	return wrong


## For example "Fuel: 7 of 12 crossings".
static func fuel_text(sim: Simulation, ship: Ship) -> String:
	return "Fuel: %d of %d crossings" % [floori(Fuel.known_left(sim, ship) + 0.01), roundi(Fuel.tank(ship))]


func _show_captain(sim: Simulation, ship: Ship) -> void:
	_captain_line.visible = Roster.needs_captain(ship)
	_captain.visible = selected and Roster.is_open(sim, ship)
	if not _captain_line.visible:
		return
	var captain := sim.roster.captain_of(ship)
	# How well an officer fits is shown on the officer cards only.
	_captain_line.text = captain.titled_name() if captain else "No commanding officer: the first officer commands"
	_captain_line.add_theme_color_override("font_color", ConsoleTheme.INK if captain else ConsoleTheme.HOSTILE)
	if not _captain.visible:
		return
	var choices := sim.roster.serving().filter(func(o: Officer) -> bool:
		return o == captain or sim.roster.can_assign(sim, o, ship))
	choices.sort_custom(func(a: Officer, b: Officer) -> bool:
		return [a.name, a.id] < [b.name, b.id])
	var labels: Array[String] = ["No commanding officer"]
	for officer: Officer in choices:
		var place := ("" if officer == captain or officer.ship < 0
				else " · leaves " + sim.ships[officer.ship].name)
		labels.append(officer.name + place)
	var listed := "\n".join(labels)
	if _captain.get_popup().visible:
		return
	if listed != _listed_captains:
		_listed_captains = listed
		_choices.assign(choices)
		_captain.clear()
		for label in labels:
			_captain.add_item(label)
	_captain.select(_choices.find(captain) + 1)


static func _frigate_notes(sim: Simulation, ship: Ship) -> Array[String]:
	var notes: Array[String] = []
	var members := Combat.known_squadron(sim, ship)
	if members.size() == 1:
		return notes
	var top := Combat.organize(sim, members, members[0])
	var squadron := top.holding(ship, 0)
	var group := top.holding(ship, 1)
	if ship.ordered_leader >= 0:
		var where := "Sails with " + members[0].name
		if top.parts.size() > 1 or top.tier == 2:
			where += ", in %s" % squadron.name()
		notes.append(where)
	elif members.size() <= 6:
		notes.append("Leads " + Combat.names(members.slice(1)))
	else:
		notes.append("Leads %d frigates" % (members.size() - 1))
	if ship.ordered_leader < 0 and top.whole().level != Combat.Level.SECTION:
		notes.append(_formation_text(top))
	var drill := Combat.drill(sim, ship, members, true)
	if drill:
		notes.append("%s drill: +%d%% to hit, +%d%% torpedoes stopped" % [
				"Group" if drill == Battle.GROUP_DRILL else "Squadron",
				roundi(drill * Battle.HIT_PER_SKILL * 100), roundi(drill * Battle.STOP_PER_SKILL * 100)])
	elif squadron.level == Combat.Level.SQUADRON and not Combat.well_led(sim, squadron):
		notes.append("No squadron drill: a Captain or above must lead %s" % squadron.name())
	elif squadron.level == Combat.Level.SQUADRON:
		notes.append("Squadron drill from Day %d" % GroupCard.drill_day(squadron.ships, ship))
	if drill and group.level == Combat.Level.GROUP and drill != Battle.GROUP_DRILL:
		notes.append("No group drill: a Commodore must lead %s" % group.name())
	return notes


# For example "Resolute's group: 3 squadrons, 10 frigates".
static func _formation_text(top: Combat.Unit) -> String:
	var squadrons := 0
	var groups := 0
	for group in Combat.groups_of(top):
		groups += int(group.level == Combat.Level.GROUP)
		for part in group.parts:
			squadrons += int(part.level == Combat.Level.SQUADRON)
	var parts: Array[String] = []
	if top.level == Combat.Level.FLEET:
		parts.append("%d groups" % groups)
	if squadrons > 1 or top.whole().level != Combat.Level.SQUADRON:
		parts.append("%d squadron%s" % [squadrons, "" if squadrons == 1 else "s"])
	parts.append("%d frigates" % top.ships.size())
	var name := top.whole().name() if top.whole().is_formal() else "Sailing together"
	return "%s: %s" % [name, ", ".join(parts)]


# For example "Under repair: hull 60%, ready in about 24 days".
static func _repair_note(sim: Simulation, ship: Ship) -> String:
	var hull := roundi(ship.known_hull / Ship.FULL_HULL * 100.0)
	if ship.repair_stalled:
		return "Under repair: hull %d%%, waiting for funds" % hull
	var days := sim.economy.repair_days_left(ship)
	return "Under repair: hull %d%%, ready in about %d day%s" % [hull, days, "" if days == 1 else "s"]


# A ship that can't leave where it is can be brought fuel.
func _show_fuel(sim: Simulation, ship: Ship) -> void:
	_haul.visible = selected and sim.depots != null and sim.depots.can_haul(sim, ship)
	_haul.text = "Stop filling depots" if ship.hauls else "Keep the fuel depots filled"
	_haul.tooltip_text = ("It finishes the trip it is on, then waits at Sol." if ship.hauls
			else "It waits at Sol and takes up to %d crossings of fuel to any depot with room for it, for as long as Sol has more than half a full store."
			% roundi(Fuel.CARGO_TRANSPORT_LOAD))
	_fuel.visible = selected and Fuel.known_dry(sim, ship)
	if not _fuel.visible:
		return
	var coming := sim.fuel.incoming(sim, sim.last_known(ship).state.star)
	_fuel.disabled = coming != null or sim.fuel.carrier(sim) == null
	_fuel.theme_type_variation = "" if _fuel.disabled else "Primary"
	_fuel.text = ("%s is bringing fuel" % coming.name if coming else "No cargo transport free at Sol to bring fuel" if _fuel.disabled
			else "Send %s with fuel" % sim.fuel.carrier(sim).name)
	_fuel.tooltip_text = "The cargo transport must be at Sol without a route. It carries up to three frigates' tanks, and comes home afterward."


func _show_repairs(sim: Simulation, ship: Ship) -> void:
	_repair.visible = selected and sim.can_send_home(ship)
	_repair.theme_type_variation = "Primary" if ship.request_known else ""
	_repair.tooltip_text = ("Grant the request." if ship.request_known
			else "The yard at Sol repairs it, which takes time and money.")
	_carry_on.visible = selected and ship.request_known


# How a frigate fights, whom it sails with and whether it hunts. Those that follow another
# only have a choice of squadron.
func _show_frigate(sim: Simulation, ship: Ship) -> void:
	var shown := selected and ship.role == "frigate" and not ship.laid_up
	var leads := shown and ship.ordered_leader < 0
	_posture.visible = leads
	_withdraw.visible = leads
	_hunt.visible = leads and not ship.damage_known
	_show_patrol(sim, ship, leads)
	_show_engage(sim, ship, leads)
	_squadron.visible = false
	_squadron_note.visible = false
	_fleet_name.visible = false
	if selected and ship.role in Convoys.ROLES and not ship.laid_up:
		_show_squadrons(sim, ship)
	if not shown:
		return
	if not _posture.get_popup().visible:
		_posture.select(ship.ordered_posture)
	if not _withdraw.get_popup().visible:
		_withdraw.select(ship.ordered_withdraw)
	var alone := ship.captain < 0 and not ship.ordered_hunting
	_hunt.text = ("Stop hunting" if ship.ordered_hunting else "Hunt without a CO" if alone else "Hunt raiders")
	_hunt.theme_type_variation = "Danger" if alone else ""
	_hunt.tooltip_text = ("It goes into orbit where it is and waits for orders." if ship.ordered_hunting
			else "Goes to the latest sighting, follows the trail and attacks, until you call it off.")
	_warn_of_tours(sim, ship, _hunt, "Hunt")
	_show_squadrons(sim, ship)


# Sends the planned patrol, or stops the patrol the frigate is on.
func _show_patrol(sim: Simulation, ship: Ship, leads: bool) -> void:
	var draft := ship.patrol_draft
	_patrol.visible = leads and sim.can_patrol(ship) and (not draft.is_empty() or not ship.ordered_patrol.is_empty())
	_patrol_clear.visible = leads and not draft.is_empty()
	if not _patrol.visible:
		return
	if draft.is_empty():
		_patrol.text = "Stop patrolling"
		_patrol.disabled = false
		_patrol.theme_type_variation = ""
		_patrol.tooltip_text = "It goes into orbit at its next stop and waits for orders."
		return
	var alone := ship.captain < 0
	_patrol.disabled = draft.size() < Simulation.PATROL_MIN
	_patrol.text = ("Pick at least %d systems" % Simulation.PATROL_MIN if _patrol.disabled
			else "Patrol without a CO" if alone else "Patrol %d systems" % draft.size())
	_patrol.theme_type_variation = "Danger" if alone else "Primary"
	_patrol.tooltip_text = ("Visits %s in a new random order each circuit, %d to %d days at each. Raiders and "
			+ "rivals learn how often it is at each system, but not when.") % [SystemPanel.patrol_names(sim, draft),
			roundi(Simulation.PATROL_STAY[0]), roundi(Simulation.PATROL_STAY[1])]
	if not _patrol.disabled:
		_warn_of_tours(sim, ship, _patrol, "Patrol")


# Marks a button that would send the ship out from Sol again under a captain whose tour is over.
# A ship without any captain has a graver warning on it already.
static func _warn_of_tours(sim: Simulation, ship: Ship, button: Button, what: String) -> void:
	var over := Roster.overdue_to_leave(sim, ship)
	if over.is_empty() or ship.captain < 0:
		return
	button.text = "%s with the same CO%s" % [what, "" if over.size() == 1 else "s"]
	button.theme_type_variation = "Danger"
	var names: Array[String] = []
	for one in over:
		names.append("%s's tour on %s is over, and this sends them out again." % [sim.roster.captain_of(one).titled_name(), one.name])
	button.tooltip_text = "\n".join(names) + "\n" + button.tooltip_text


# The order to fire on rival warships, which breaks the council's rules toward any rival
# whose rules are short of Engage.
func _show_engage(sim: Simulation, ship: Ship, leads: bool) -> void:
	var rivals := sim.rivals.list if sim.rivals else []
	_engage.visible = leads and not rivals.is_empty()
	if not _engage.visible:
		return
	var limited: Array[String] = []
	for rival: Rival in rivals:
		if rival.rules < Rival.Rules.ENGAGE:
			limited.append("%s (%s)" % [rival.name, Rival.RULES_NAMES[rival.rules].to_lower()])
	_engage.text = "Fire on rival warships: on" if ship.ordered_engage_rivals else "Fire on rival warships"
	_engage.theme_type_variation = "Danger" if ship.ordered_engage_rivals or not limited.is_empty() else ""
	if ship.ordered_engage_rivals:
		_engage.tooltip_text = "Click to keep to the council's rules again."
	elif limited.is_empty():
		_engage.tooltip_text = "On the hunt or aggressive, it attacks rival warships it identifies. The council's rules allow it."
	else:
		_engage.tooltip_text = ("On the hunt or aggressive, it attacks rival warships it identifies.\n"
				+ "This breaks the council's rules toward %s. The council judges a breach by how it turns out."
				% ", ".join(limited))


# The formation menu, and the fleet's name for the ship that leads one.
func _show_squadrons(sim: Simulation, ship: Ship) -> void:
	var leads_fleet := (ship.ordered_leader < 0
			and Combat.formation(sim, ship, true).level == Combat.Level.FLEET)
	_fleet_name.visible = leads_fleet
	if leads_fleet and not _fleet_name.has_focus():
		_fleet_name.text = ship.formation_name
	var options := sim.combat.options(sim, ship)
	_squadron.visible = options.size() > 1 or options.size() == 1 and not options[0].current
	_squadron_note.visible = not _squadron.visible and ship.role == "frigate"
	_squadron.tooltip_text = ("The frigate that covers it. Orders to the lead ship move the whole convoy. Each frigate covers %d troop transports or tankers." % Convoys.PER_FRIGATE
			if ship.role in Convoys.ROLES else "")
	_squadron_note.text = ("There is no other frigate free to sail with. See Groups." if sim.economy.can_lay_up(sim, ship)
			else "It takes no orders until it is repaired" if ship.damage_known
			else "It leads a group, which others can join. See Groups." if ship.ordered_leader < 0
			and Combat.known_squadron(sim, ship).size() > 1
			else "To join another, it must leave its group first. See Groups." if ship.ordered_leader >= 0
			else "There is no other frigate it can join now. See Groups.")
	if not _squadron.visible or _squadron.get_popup().visible:
		return
	var leads := ship.ordered_leader < 0 and Combat.known_squadron(sim, ship).size() > 1
	if leads:
		# The first line is how things stand: it leads.
		var stay := Combat.Option.new()
		stay.current = true
		stay.label = "Leads " + Combat.formation(sim, ship, true).whole().name()
		options.push_front(stay)
	var labels: Array[String] = []
	for option in options:
		labels.append(option.label)
	var listed := "\n".join(labels)
	if listed != _listed_options:
		_listed_options = listed
		_options.assign(options)
		_squadron.clear()
		for label in labels:
			_squadron.add_item(label)
	for i in _options.size():
		if _options[i].current:
			_squadron.select(i)


func _show_service(sim: Simulation, ship: Ship) -> void:
	var on_route := ship.role == "cargo" and ship.ordered_duty != null
	_service.visible = selected and not ship.reserve and (ship.laid_up or on_route or sim.economy.can_lay_up(sim, ship))
	_service.disabled = false
	_service.tooltip_text = ""
	if on_route:
		_service.text = "End route, return to Sol"
	elif ship.laid_up:
		_service.text = "Return to service · cost %d" % roundi(Economy.REACTIVATION_COST)
		_service.disabled = not sim.economy.can_reactivate(ship)
	else:
		_service.text = "Lay up"
		_service.tooltip_text = "Saves %d a year in upkeep. Returning to service costs %d." % [
				Economy.SHIP_TYPES[ship.role].upkeep, roundi(Economy.REACTIVATION_COST)]


# The list is only rebuilt when it changes, so a refresh can't disturb an open menu.
func _show_escort(sim: Simulation, ship: Ship) -> void:
	_escort.visible = selected and ship.role == "cargo" and ship.ordered_duty != null
	if not _escort.visible:
		return
	var frigates := sim.ships.filter(func(s: Ship) -> bool: return s.role == "frigate" and not s.laid_up and not s.gone)
	var labels: Array[String] = ["No escort"]
	for frigate: Ship in frigates:
		labels.append("Escort: %s · %s%s" % [frigate.name, _whereabouts(sim, frigate),
				"" if frigate.captain >= 0 else " · no CO"])
	var chosen := 0
	for i in frigates.size():
		if frigates[i].id == ship.ordered_duty.escort:
			chosen = i + 1
	var listed := "\n".join(labels)
	if listed != _listed and not _escort.get_popup().visible:
		_listed = listed
		_frigates.assign(frigates)
		_escort.clear()
		for label in labels:
			_escort.add_item(label)
	for i in _frigates.size():
		_escort.set_item_disabled(i + 1, not sim.freight.can_escort(sim, _frigates[i], ship))
	if not _escort.get_popup().visible and chosen < _escort.item_count:
		_escort.select(chosen)


static func _whereabouts(sim: Simulation, frigate: Ship) -> String:
	if frigate.ordered_duty:
		return "in convoy"
	if frigate.ordered_hunting:
		return "hunting"
	if not frigate.ordered_patrol.is_empty():
		return "patrolling"
	if frigate.ordered_star >= 0:
		var there := sim.last_known(frigate).state
		if there.is_jumping() or there.star != frigate.ordered_star:
			return "bound for " + sim.stars[frigate.ordered_star].short_name()
	return "at " + sim.stars[sim.last_known(frigate).state.next_star()].short_name()


static func _describe_duty(sim: Simulation, ship: Ship) -> String:
	var duty := ship.ordered_duty
	var route := sim.freight.route_name(sim, duty)
	if ship.role == "frigate":
		return "Escorts %s · %s" % [sim.freight.ship_names(sim, duty.convoy), route]
	if duty.escort < 0:
		return "Route: " + route
	return "Route: %s · with %s" % [route, sim.ships[duty.escort].name]


static func _describe(sim: Simulation, state: TrackState) -> String:
	if state.is_jumping():
		return "Jumping %s → %s" % [sim.stars[state.from_star].full_name(), sim.stars[state.to_star].full_name()]
	var place := sim.stars[state.star].full_name()
	if state.kind == Leg.Kind.CROSS:
		return ("Outbound to jump limit, %s" if state.heading == 1.0 else "Inbound to orbit, %s") % place
	return ("Holding at jump limit, %s" if state.f >= 1.0 else "In orbit, %s") % place
