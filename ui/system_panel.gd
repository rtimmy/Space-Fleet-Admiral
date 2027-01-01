class_name SystemPanel
extends VBoxContainer
## Details for the selected star, and the order form for the selected ship, which sits in its own dock below.

signal order_requested
signal view_requested
signal body_picked(body: SystemBody)
signal route_start_picked
## Send the selected frigate to survey the system.
signal investigate_requested
## Send the ship without letting it stop for fuel.
signal press_on_requested
signal return_requested
signal retake_requested
## What to do about people of the Rush who live here.
signal lost_colony_ordered(order: LostColonies.Order)
signal aid_requested
## Draw a red line around the selected colony, or withdraw the one there.
signal red_line_toggled
## Begin a forward shipyard at the selected colony.
signal shipyard_requested
## Send a cargo transport to build a fuel depot in the selected system.
signal depot_requested
## Station two corvettes at the selected colony, or bring them home.
signal corvettes_requested
signal corvettes_recalled
## Build a ship of this kind at the selected colony's forward shipyard.
signal forward_build_requested(role: String)

const TYPE_NAMES := {
	"M": "Red dwarf", "K": "Orange dwarf", "G": "Yellow dwarf", "F": "Yellow-white", "A": "White", "D": "White dwarf",
}

const KIND_NAMES := {
	SystemBody.Kind.ROCKY: "Rocky", SystemBody.Kind.ICE: "Icy", SystemBody.Kind.GAS_GIANT: "Gas giant",
	SystemBody.Kind.ICE_GIANT: "Ice giant", SystemBody.Kind.BELT: "Asteroid belt",
}

## Where the selected cargo transport's new route would start, or -1 if there is no route.
var route_start := -1
## The selected ship can be sent to the selected star without a word: the form has nothing to warn of or to ask.
var sends_at_once := false

var _listed: Array[SystemBody] = []
var _starts: Array[int] = []
# What sending this ship risks, when it has no captain or one whose tour is over or soon will be.
var _warning := Label.new()
## What the order would break: a treaty, a promise, or the envoy's talks.
var _breaks := Label.new()
# The ship and star the start was chosen for.
var _start_for := Vector2i(-1, -1)

@onready var _prompt: Label = %Prompt
@onready var _details: Control = %Details
@onready var _name: Label = %SystemName
@onready var _claim: Label = %ClaimNote
@onready var _facts: GridContainer = %Facts
@onready var _colony_box: Control = %ColonyBox
@onready var _colony_name: Label = %ColonyName
@onready var _colony_facts: GridContainer = %ColonyFacts
@onready var _open: Button = %OpenSystem
@onready var _worlds: VBoxContainer = %Worlds
@onready var _body_box: Control = %BodyBox
@onready var _body_name: Label = %BodyName
@onready var _body_facts: GridContainer = %BodyFacts
@onready var _order_note: Label = %OrderNote
@onready var _start_row: Control = %StartRow
@onready var _start: OptionButton = %RouteStart
@onready var _estimate_box: Control = %EstimateBox
@onready var _estimate: GridContainer = %Estimate
@onready var _send: Button = %SendButton
@onready var _dock: OrderDock = %Orders
## The frigate's patrol, planned and sent here too.
var patrol := PatrolPlan.new()
# The legs of the trip, folded under what matters most.
var _legs := GridContainer.new()
var _legs_toggle := Button.new()
var _legs_open := false
var _red_line := Button.new()
# Chooses the richest place to mine where nothing is livable.
var _site := Button.new()
var _investigate := Button.new()
var _press_on := Button.new()
var _return := Button.new()
var _retake := Button.new()
var _site_body: SystemBody
var _lost := VBoxContainer.new()
var _lost_note := Label.new()
var _aid := Button.new()
var _lost_orders: Array[Button] = []
var _shipyard := VBoxContainer.new()
var _shipyard_note := Label.new()
var _shipyard_build := Button.new()
var _depot := Button.new()
var _corvettes := Button.new()
var _corvettes_home := Button.new()
# One above the other, so they fit the panel.
var _forward_builds := VBoxContainer.new()


func _ready() -> void:
	_send.pressed.connect(order_requested.emit)
	_red_line.name = "RedLineButton"
	_red_line.pressed.connect(red_line_toggled.emit)
	_colony_facts.add_sibling(_red_line)
	_shipyard.name = "ShipyardBox"
	_shipyard_note.theme_type_variation = "Value"
	_shipyard_note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_shipyard.add_child(_shipyard_note)
	_shipyard_build.name = "ShipyardButton"
	_shipyard_build.pressed.connect(shipyard_requested.emit)
	_shipyard.add_child(_shipyard_build)
	_forward_builds.name = "ForwardBuilds"
	for role in Economy.FORWARD_ROLES:
		var button := Button.new()
		button.name = "Build_" + role
		button.pressed.connect(forward_build_requested.emit.bind(role))
		_forward_builds.add_child(button)
	_shipyard.add_child(_forward_builds)
	_red_line.add_sibling(_shipyard)
	_depot.name = "DepotButton"
	_depot.pressed.connect(depot_requested.emit)
	_open.add_sibling(_depot)
	_corvettes.name = "CorvettesButton"
	_corvettes.pressed.connect(corvettes_requested.emit)
	_corvettes_home.name = "CorvettesHomeButton"
	_corvettes_home.text = "Bring the corvettes home"
	_corvettes_home.tooltip_text = "A cargo transport at Sol without a route fetches them. They then wait at Sol, and can be sent to another colony."
	_corvettes_home.pressed.connect(corvettes_recalled.emit)
	_red_line.add_sibling(_corvettes_home)
	_red_line.add_sibling(_corvettes)
	_lost.name = "LostColonyBox"
	_lost_note.theme_type_variation = "Value"
	_lost_note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_lost.add_child(_lost_note)
	_aid.name = "AidButton"
	_aid.pressed.connect(aid_requested.emit)
	_lost.add_child(_aid)
	for order: LostColonies.Order in [LostColonies.Order.PACT, LostColonies.Order.JOIN, LostColonies.Order.OCCUPY, LostColonies.Order.NONE]:
		var button := Button.new()
		button.name = "LostOrder%d" % order
		button.pressed.connect(lost_colony_ordered.emit.bind(order))
		_lost_orders.append(button)
		_lost.add_child(button)
	# Not in the colony's box: the fleet has no colony there.
	_facts.add_sibling(_lost)
	_site.name = "SiteButton"
	_site.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	_site.pressed.connect(func() -> void: body_picked.emit(_site_body))
	_send.add_sibling(patrol)
	_legs_toggle.theme_type_variation = "Row"
	_legs_toggle.alignment = HORIZONTAL_ALIGNMENT_LEFT
	_legs_toggle.pressed.connect(func() -> void:
		_legs_open = not _legs_open
		_show_legs())
	_legs.columns = 2
	_legs.add_theme_constant_override("v_separation", 1)
	_estimate.add_sibling(_legs)
	_estimate.add_sibling(_legs_toggle)
	_show_legs()
	_investigate.name = "InvestigateButton"
	_investigate.pressed.connect(investigate_requested.emit)
	_send.add_sibling(_investigate)
	_press_on.name = "PressOnButton"
	_press_on.theme_type_variation = "Danger"
	_press_on.pressed.connect(press_on_requested.emit)
	_send.add_sibling(_press_on)
	_retake.name = "RetakeButton"
	_retake.pressed.connect(retake_requested.emit)
	_send.add_sibling(_retake)
	_return.name = "ReturnButton"
	_return.pressed.connect(return_requested.emit)
	_send.add_sibling(_return)
	_warning.name = "Warning"
	_warning.theme_type_variation = "Value"
	_warning.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_warning.add_theme_color_override("font_color", ConsoleTheme.STALE)
	_order_note.add_sibling(_warning)
	_breaks.name = "Breaks"
	_breaks.theme_type_variation = "Value"
	_breaks.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_breaks.add_theme_color_override("font_color", ConsoleTheme.HOSTILE)
	# What could stop the Admiral comes before what it costs.
	_order_note.add_sibling(_breaks)
	_order_note.add_sibling(_site)
	_open.pressed.connect(view_requested.emit)
	_start.item_selected.connect(func(index: int) -> void:
		route_start = _starts[index]
		route_start_picked.emit())


## Forgets where the last game's route would have started.
func clear() -> void:
	_start_for = Vector2i(-1, -1)
	_listed = []
	patrol.clear()


## Draws the eye to the order form.
func show_orders() -> void:
	# It has to take its new height first.
	await get_tree().process_frame
	_dock.point_out()


func _show_legs() -> void:
	_legs_toggle.text = "– Leg by leg" if _legs_open else "+ Leg by leg"
	_legs.visible = _legs_open


func show_system(sim: Simulation, star_id: int, ship: Ship, in_system: bool, body: SystemBody) -> void:
	_prompt.visible = star_id < 0
	_details.visible = star_id >= 0
	_site.visible = false
	_update_start(sim, star_id, ship)
	_dock.show_subject(sim, ship, sim.stars[star_id] if star_id >= 0 else null)
	patrol.show_plan(sim, ship, sim.stars[star_id] if star_id >= 0 else null)
	if star_id < 0:
		_show_no_star(sim, ship)
		_show_patrol(sim, ship)
		return
	var star := sim.stars[star_id]
	_name.text = star.short_name()
	_claim.visible = star.short_name() != star.name
	_claim.text = "%s · %s" % [star.name, "named by its settlers" if star.settled_name else "Rush-era claim name"]

	var from_sol := sqrt(star.x * star.x + star.y * star.y + star.z * star.z)
	var facts: Array[Array] = [
		["Star", "%s (%s)" % [TYPE_NAMES[star.type], star.type]],
		["From Sol", "%.1f ly · %s" % [from_sol, _jumps(sim.hops[star.id])]],
		["Planets", str(star.planets) if star.survey_known else "Unknown: send a survey ship, or a frigate to investigate"],
	]
	if star.survey_known:
		facts.append(["Best world", star.best_world()])
		facts.append(["Resources", star.resources])
		if star.rich_belt():
			facts.append(["Iridium", "Rich: a colony on %s would mine it" % star.rich_belt().name])
		for settled in star.bodies:
			if settled.home_people > 0.0:
				facts.append([settled.name, "Settled: about %s people, governed from Earth" % Colony.people_text(settled.home_people)])
		if star.find:
			facts.append(["Found", star.find])
	var colony := sim.economy.colony_at(star.id)
	if colony and not colony.is_known(sim.now):
		colony = null
	if colony == null:
		facts.append(["Status", _status(star)])
	if sim.rivals:
		var holder := sim.rivals.by_id(star.rival)
		var claimant := sim.rivals.by_id(star.rival_claim_known)
		if holder:
			facts.append(["Held by", "%s%s" % [holder.name, " (its home)" if star.id == holder.home else ""]])
			var occupation := sim.retaking.at(star.id) if sim.retaking else null
			if occupation:
				facts.append_array(_occupied(sim, occupation))
			var enemy := sim.open_war.home_of(sim, star.id)
			if enemy:
				facts.append(["To beat it", sim.open_war.text(sim, enemy)])
			var world := sim.landings.target_at(star.id)
			if world and not occupation:
				facts.append_array(_target(sim, world))
		elif claimant:
			facts.append(["Claimed by", "%s · %s" % [claimant.name, "settlers won't land" if sim.rivals.bars_claim(sim, star.id, true)
					else "at war, so settlers may land"]])
		if colony or sim.depots and sim.depots.at(star.id):
			var near := sim.rivals.list.filter(func(r: Rival) -> bool: return Rivals.in_range(r, star.id)).map(func(r: Rival) -> String:
				return "%s (%s)" % [r.name, _jumps(r.reach[star.id])])
			if not near.is_empty():
				facts.append(["Warships in reach", ", ".join(near)])
		for rival in sim.rivals.list:
			if rival.pullback_until > sim.now and rival.reach[star.id] <= Rivals.NEAR and star.id != 0 and not holder:
				facts.append(["Promised", "No frigates here from Day %d to Day %d (agreed with %s)" % [
						roundi(rival.pullback_from), roundi(rival.pullback_until), rival.name]])
		var treaty := sim.diplomacy.demilitarized(star.id) if sim.diplomacy else null
		if treaty and treaty.heard >= 0.0:
			facts.append(["Treaty", "Demilitarized by the treaty with %s: no warships of either side, from Day %d" % [
					treaty.rival.name, roundi(treaty.bind_day())]])
		var theirs := sim.diplomacy.recognized_theirs(star.id) if sim.diplomacy else null
		if theirs and theirs.heard >= 0.0:
			facts.append(["Treaty", "The council recognizes %s's claim: our warships keep out" % theirs.rival.name])
		var ours := sim.diplomacy.recognized_ours(star.id) if sim.diplomacy else null
		if ours and ours.heard >= 0.0:
			facts.append(["Treaty", "Recognized as ours by %s, which may not claim it" % ours.rival.name])
	if star.id == 0 and sim.corvettes and not sim.corvettes.idle(sim).is_empty():
		facts.append(["Corvettes", "%d at Sol, waiting for a post" % sim.corvettes.idle(sim).size()])
	if star.id != 0:
		facts.append(["Reach", _reach(sim, star)])
	var fuel := fuel_text(sim, star)
	if fuel:
		facts.append(["Fuel", fuel])
	_fill(_facts, facts, "Dim", "Value", false)
	_show_colony(sim, colony)
	_show_red_line(sim, star, colony)
	_show_shipyard(sim, star, colony)
	_show_lost(sim, star)
	_show_depot(sim, star)
	_show_corvettes(sim, star, colony)
	_open.visible = not in_system
	_list_worlds(star.known_bodies() if in_system else ([] as Array[SystemBody]), body)
	_show_body(body)
	_show_order_form(sim, star, ship, body)
	_show_patrol(sim, ship)


## Whether ships can refuel at a system, as far as headquarters knows, or "" where there is nothing to say.
static func fuel_text(sim: Simulation, star: StarSystem) -> String:
	if sim.fuel == null:
		return ""
	if star.id == 0:
		return "Ships refuel here"
	if Fuel.is_known_port(sim, star.id):
		return "Our ships may refuel here, by treaty"
	var depot := sim.depots.at(star.id) if sim.depots else null
	if Fuel.refines(sim, star.id):
		var known := sim.economy.colony_at(star.id).last_known(sim.now)
		return "Ships refuel here: %d in store, in a frigate's crossings" % floori(known.fuel + (depot.known_fuel(sim) if depot and depot.is_known(sim) else 0.0))
	if depot and depot.is_known_wrecked(sim):
		return "Depot wrecked by warships, mended about Day %d" % roundi(depot.closed_until)
	if depot and not depot.is_known(sim):
		return "Depot being built, ready about Day %d" % depot.ready_day
	if depot:
		return "Depot: %d of %d crossings in store%s" % [floori(depot.known_fuel(sim) + 0.01), roundi(Depots.CAPACITY),
				", cut off by a blockade" if sim.depots.known_open(sim, star.id) == null else ""]
	if not Fuel.has_giant(star) or not star.survey_known:
		return ""
	var colony := sim.economy.colony_at(star.id)
	if colony == null or not colony.is_known(sim.now):
		return "None yet: a colony could refine it from the giant" if star.rival < 0 else ""
	return "None while the colony is %s" % ("blockaded" if sim.rivals.blockades.known_at(star.id) else "in revolt")


# Drawing a red line around a colony, or withdrawing it.
func _show_red_line(sim: Simulation, star: StarSystem, colony: Colony) -> void:
	var cred := sim.credibility
	var line := cred.line_at(star.id) if cred else null
	_red_line.visible = cred != null and colony != null and star.id != 0 and (line != null or not sim.rivals.list.is_empty())
	if not _red_line.visible:
		return
	_red_line.disabled = line == null and not cred.can_declare(sim, star.id)
	_red_line.theme_type_variation = "Danger"
	if line:
		_red_line.text = "Withdraw the red line"
		_red_line.tooltip_text = ("Take back your word that an attack here will be answered. Every rival thinks "
				+ "%d less of your resolve.") % absi(roundi(Credibility.LINE_WITHDRAWN))
	elif _red_line.disabled:
		_red_line.text = "Red lines: at most %d" % Credibility.MOST_LINES
		_red_line.tooltip_text = "Withdraw one of your red lines to draw another."
	else:
		_red_line.text = "Draw a red line here"
		_red_line.tooltip_text = ("Declare that an attack on %s will be answered. Every rival hears of it by courier. "
				+ "Those that believe you mostly keep away; those that doubt you test it more often. If one stops a cargo transport, fires "
				+ "on the fleet or attacks here, you have %d days to fight its warships or ask the council for war: "
				+ "+%d credibility with it if you do, %d and the Hawks' anger if you don't. The Doves dislike it (%d).") % [
				star.short_name(), roundi(Credibility.ANSWER_DAYS), roundi(Credibility.LINE_HELD),
				roundi(Credibility.LINE_FAILED), roundi(Credibility.LINE_DOVES)]


# People of the Rush: aid, a pact, an offer to join, or an occupation.
func _show_lost(sim: Simulation, star: StarSystem) -> void:
	var part := sim.lost_colonies
	var lost := part.known_at(star.id) if part else null
	_lost.visible = lost != null
	if lost == null:
		return
	_lost_note.text = part.text(sim, lost)
	var ship := part.aid_ship(sim)
	_aid.disabled = ship == null or not part.wants_load(sim, lost)
	_aid.text = "Send aid with %s" % ship.name if ship else "Send aid: no cargo transport at Sol"
	if ship and _aid.disabled:
		_aid.text = "Enough aid for this year"
	_aid.tooltip_text = "A cargo transport load from Sol raises their goodwill by %d, up to %d loads a year.%s" % [roundi(LostColonies.AID),
			LostColonies.LOADS_A_YEAR, " This takes %s off its supply route." % ship.name if ship and ship.ordered_duty else ""]
	for i in _lost_orders.size():
		var order: LostColonies.Order = [LostColonies.Order.PACT, LostColonies.Order.JOIN, LostColonies.Order.OCCUPY,
				LostColonies.Order.NONE][i]
		var button := _lost_orders[i]
		button.disabled = not part.can_choose(sim, lost, order)
		match order:
			LostColonies.Order.PACT:
				button.visible = lost.pact_heard < 0.0 and lost.order != order
				button.text = "Offer a pact" if not button.disabled else "Offer a pact: needs goodwill %d" % roundi(LostColonies.PACT_AT)
				button.tooltip_text = ("An envoy ship or a frigate carries the offer from Sol, and talks take %d days. It pays half of what "
						+ "a colony that size would, costs no upkeep, and keeps rivals away. It needs a load of supplies each year.") % LostColonies.TALKS_DAYS
			LostColonies.Order.JOIN:
				button.visible = lost.pact_heard >= 0.0 and lost.order != order
				button.text = ("Ask it to join" if not button.disabled
						else "Ask it to join: needs goodwill %d and a year of the pact" % roundi(LostColonies.JOIN_AT))
				button.tooltip_text = "An envoy ship or a frigate carries the offer from Sol. It becomes a loyal colony that keeps half of what it makes."
			LostColonies.Order.OCCUPY:
				button.visible = lost.order != order
				button.theme_type_variation = "Danger"
				button.text = "Occupy it: %d frigates for %d days" % [LostColonies.FRIGATES[lost.size()], LostColonies.DAYS[lost.size()]]
				button.tooltip_text = ("Send the frigates yourself. With %d troop transport%s and one frigate it takes %d days, and fewer die. " % [
						LostColonies.REGIMENTS[lost.size()], "" if LostColonies.REGIMENTS[lost.size()] == 1 else "s", LostColonies.TROOP_DAYS]
						+ "Some officers may refuse. People will die, and those who live will hate Sol "
						+ "for ten years. Hawks approve, Doves object, and every rival trusts you less.%s") % (
						" This breaks the pact." if lost.pact_heard >= 0.0 else "")
			LostColonies.Order.NONE:
				button.visible = lost.order != order
				button.text = "Call that off"


func _show_corvettes(sim: Simulation, star: StarSystem, colony: Colony) -> void:
	_corvettes.visible = sim.corvettes != null and colony != null and star.id != 0
	_corvettes_home.visible = _corvettes.visible and sim.corvettes.can_recall(sim, star.id)
	if not _corvettes.visible:
		return
	var problem := sim.corvettes.problem(sim, star.id)
	var cost := sim.corvettes.price(sim)
	_corvettes.disabled = problem != ""
	_corvettes.text = "Corvettes: " + problem if problem else "Station two corvettes here (%s)" % (String.num(cost, 1) if cost > 0.0 else "from Sol")
	_corvettes.tooltip_text = ("Small warships that stay here and guard the colony. Raiders count two as one frigate, and two answer a mandate to guard it. "
			+ "They are no match for a rival's warships. Each costs %d and %.1f a year. They take %d days to build, and then a cargo transport brings them: "
			+ "one that supplies this colony from Sol, in place of a load, or one at Sol without a route.") % [
			roundi(Corvettes.COST), Corvettes.UPKEEP, Corvettes.BUILD_DAYS]


# Ordering a fuel depot, where one can stand.
func _show_depot(sim: Simulation, star: StarSystem) -> void:
	_depot.visible = sim.depots != null and sim.depots.fits(sim, star)
	if not _depot.visible:
		return
	var builder := sim.depots.builder(sim, star.id)
	var problem := sim.depots.problem(sim)
	_depot.disabled = builder != null or problem != ""
	_depot.text = ("%s is on its way to build a depot" % builder.name if builder else "Build a fuel depot here (%d)" % roundi(Depots.COST) if problem == ""
			else "Fuel depot: " + problem)
	_depot.tooltip_text = ("Costs %d from the building funds and %.1f a year. A cargo transport at Sol without a route takes the parts, and it opens %d days after they arrive. "
			+ "Ships can then refuel here. It holds %d crossings for a frigate, and opens empty: set a cargo transport to keeping the depots filled, on the cargo transport's card.") % [
			roundi(Depots.COST), Depots.UPKEEP, Depots.BUILD_DAYS, roundi(Depots.CAPACITY)]


# A forward shipyard: begin one at a Colony-stage world, or build ships at one that is open.
func _show_shipyard(sim: Simulation, star: StarSystem, colony: Colony) -> void:
	var eco := sim.economy
	var yard: Economy.Shipyard = eco.shipyards.get(star.id)
	var stage := colony.last_known(sim.now).stage if colony else -1
	_shipyard.visible = star.id != 0 and colony != null and (yard != null or stage >= Colony.Stage.COLONY)
	if not _shipyard.visible:
		return
	var open := eco.known_shipyard(sim, star.id) != null
	_shipyard_build.visible = yard == null
	_forward_builds.visible = open
	if yard == null:
		_shipyard_note.text = ("Forward shipyard: none. One costs %d from the building funds, takes a year, and adds %d "
				+ "a year to upkeep.") % [roundi(Economy.SHIPYARD_COST), roundi(Economy.SHIPYARD_UPKEEP)]
		var barred := sim.rivals.shipyard_barred_until(star.id, sim.now) if sim.rivals else -1.0
		if barred >= 0.0:
			_shipyard_note.text = "Forward shipyard: none. You promised a rival not to build one here before Day %d." % ceili(barred)
		_shipyard_build.text = "Build a forward shipyard here"
		_shipyard_build.disabled = not eco.can_build_shipyard(sim, star.id)
		_shipyard_build.tooltip_text = ("Builds frigates, cargo transports and envoy ships here at %d%% of Sol's speed, and "
				+ "repairs at Sol's full speed whatever home's condition. A new ship still needs a commanding officer sent from Sol. "
				+ "The Industrialists like one at a world with exotic resources; the Doves dislike one within %d jumps of "
				+ "a rival, which is stirred as by an incursion. A hostile or opportunist rival may raid it if no frigate is on guard, and "
				+ "a rival that near may demand it be dismantled.") % [roundi(Economy.FORWARD_BUILD_SPEED * 100),
				Economy.SHIPYARD_PROVOKES]
	elif not open:
		_shipyard_note.text = "Forward shipyard: being built, ready about Day %d." % yard.ready_day
	else:
		_shipyard_note.text = "Forward shipyard: open. Builds at %d%% of Sol's speed; repairs at full speed." % roundi(
				Economy.FORWARD_BUILD_SPEED * 100)
		if sim.rivals and sim.rivals.blockades.known_at(star.id):
			_shipyard_note.text = "Forward shipyard: cut off. No work until the blockade is broken."
		elif sim.now < yard.known_closed_until:
			_shipyard_note.text = "Forward shipyard: raided. No work until Day %d. A frigate on guard would protect it." % (
					yard.known_closed_until)
		for i in Economy.FORWARD_ROLES.size():
			var role := Economy.FORWARD_ROLES[i]
			var button: Button = _forward_builds.get_child(i)
			button.text = "Build %s (%s)" % ["envoy ship" if role == "envoy" else role, String.num(eco.cost(role), 1)]
			button.disabled = not eco.can_build_at(sim, role, star.id)
			button.tooltip_text = "Ready in about %d days, here." % ceili(eco.build_days(role, star.id) / Economy.FORWARD_BUILD_SPEED)


func _show_colony(sim: Simulation, colony: Colony) -> void:
	_colony_box.visible = colony != null
	if colony == null:
		return
	var known := colony.last_known(sim.now)
	_colony_name.text = colony.name
	var facts: Array[Array] = []
	var blockade := sim.rivals.blockades.known_at(colony.star.id) if sim.rivals else null
	if blockade:
		facts.append(["Blockade", "%s, falls on Day %d" % [blockade.rival.tag, roundi(blockade.falls)]])
	facts.append_array([
		["Stage", Colony.STAGE_NAMES[known.stage]],
		["People", Colony.people_text(known.population)],
	])
	if known.stage < Colony.Stage.COLONY:
		var ends := roundi(known.day + known.supplies)
		var full := sim.economy.full_supplies()
		var left := maxf(0.0, known.day + known.supplies - sim.now) / full
		facts.append(["Supplies", "To Day %d" % ends if known.supplies > 0.0 else "None",
				_level(left, [0.25], ConsoleTheme.HOSTILE if left <= 0.0 else ConsoleTheme.STALE if left < 0.25 else ConsoleTheme.CHROME),
				"About %d%% of a full store, if nothing has come since the last report. The line marks where they run low." % roundi(left * 100.0)])
	else:
		facts.append(["Supplies", "Supports itself"])
	if known.stage >= Colony.Stage.COLONY:
		facts.append(["Repairs", "Orbital repair yard"])
	facts.append(["Yields", "%.1f a year, %.1f waiting to ship" % [known.output, known.stock]])
	facts.append(["Mood", "Calm" if known.unrest < 10.0 else "Restless" if known.unrest < 25.0 else "Angry",
			_level(1.0 - known.unrest / 100.0, [0.75], ConsoleTheme.CHROME if known.unrest < 10.0 else ConsoleTheme.STALE
					if known.unrest < 25.0 else ConsoleTheme.HOSTILE),
			"Unrest is %d of 100. Left of the line the people are angry." % roundi(known.unrest)])
	facts.append(["Loyalty", Separatism.word(known.loyalty),
			_level(known.loyalty / 100.0, [Separatism.DISLOYAL / 100.0, Separatism.LOYAL / 100.0], ConsoleTheme.HOSTILE
					if known.loyalty < Separatism.DISLOYAL else ConsoleTheme.STALE if known.loyalty < Separatism.LOYAL else ConsoleTheme.CHROME),
			"Loyalty to Sol is %d of 100. Left of the first line they are disloyal, and right of the second loyal." % roundi(known.loyalty)])
	if not known.complaints.is_empty():
		facts.append(["Complaints", ", ".join(known.complaints)])
	var serving := sim.freight.cargo_transports_serving(sim, colony.star.id).size()
	var wanted := sim.freight.cargo_transports_wanted(sim, colony)
	facts.append(["Freight", ColonyCard.supply(sim, colony).trim_prefix("Supplied by "), {}, "",
			StatusMark.State.PARTLY if serving > 0 and serving < wanted else StatusMark.State.PRESENT if serving > 0
			else StatusMark.State.MISSING if wanted > 0 else StatusMark.State.NONE])
	var guard := ColonyCard.guard(sim, colony.star.id)
	facts.append(["Guard", guard.trim_prefix("Guarded by "), {}, "",
			StatusMark.State.PRESENT if guard.begins_with("Guarded by") else StatusMark.State.WANTED
			if guard == "No frigate on guard" else StatusMark.State.PARTLY])
	facts.append(["News", "%d days old" % roundi(sim.now - known.day)])
	_fill_marked(_colony_facts, facts)


static func _level(share: float, limits: Array[float], color: Color) -> Dictionary:
	return {"share": share, "limits": limits, "color": color}


# Rows of a name and a value, where a value may come with a bar (from _level), a tooltip and a mark.
static func _fill_marked(grid: GridContainer, rows: Array[Array]) -> void:
	while grid.get_child_count() < rows.size() * 2:
		var title := Label.new()
		title.theme_type_variation = "Dim"
		title.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
		grid.add_child(title)
		var cell := HBoxContainer.new()
		cell.add_theme_constant_override("separation", 8)
		cell.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		cell.add_child(StatusMark.new())
		var bar := Gauge.new()
		bar.custom_minimum_size.x = 76
		bar.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
		bar.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		cell.add_child(bar)
		var value := Label.new()
		value.theme_type_variation = "Value"
		value.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		value.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		cell.add_child(value)
		grid.add_child(cell)
	for i in floori(grid.get_child_count() / 2.0):
		var title: Label = grid.get_child(i * 2)
		var cell: Control = grid.get_child(i * 2 + 1)
		title.visible = i < rows.size()
		cell.visible = title.visible
		if not title.visible:
			continue
		var row := rows[i]
		title.text = row[0]
		(cell.get_child(2) as Label).text = row[1]
		var level: Dictionary = row[2] if row.size() > 2 else {}
		var bar: Gauge = cell.get_child(1)
		bar.visible = not level.is_empty()
		if bar.visible:
			bar.fill = level.color
			bar.limits.assign(level.limits)
			bar.show_value(level.share)
		cell.tooltip_text = row[3] if row.size() > 3 else ""
		(cell.get_child(0) as StatusMark).state = row[4] if row.size() > 4 else StatusMark.State.NONE


static func _reach(sim: Simulation, star: StarSystem) -> String:
	var jumps := sim.economy.hub_jumps[star.id]
	if jumps >= Simulation.UNREACHABLE:
		return "No route"
	if jumps == 0:
		return "A hub for nearby worlds"
	return "%s, %s from a hub" % ["In reach" if jumps <= Economy.REACH else "Out of reach", _jumps(jumps)]


# One button per planet or belt. Only rebuilt when the list changes, so a refresh
# can't swallow a click.
func _list_worlds(bodies: Array[SystemBody], selected: SystemBody) -> void:
	if bodies != _listed:
		_listed = bodies.duplicate()
		for child in _worlds.get_children():
			_worlds.remove_child(child)
			child.queue_free()
		for body in bodies:
			var button := Button.new()
			button.theme_type_variation = "NameRow"
			button.alignment = HORIZONTAL_ALIGNMENT_LEFT
			button.toggle_mode = true
			button.text = body.label if body.is_belt() else "%s · %s" % [body.label, KIND_NAMES[body.kind].to_lower()]
			if body.world != "none":
				button.text += " · %s world" % body.world
			if body.home_people > 0.0:
				button.text += " · settled"
			if body.resources != "common":
				button.text += " · " + body.resources
			button.pressed.connect(body_picked.emit.bind(body))
			_worlds.add_child(button)
	for i in bodies.size():
		var button: Button = _worlds.get_child(i)
		button.set_pressed_no_signal(bodies[i] == selected)


func _show_body(body: SystemBody) -> void:
	_body_box.visible = body != null
	if body == null:
		return
	_body_name.text = body.name
	var facts: Array[Array] = [
		["Type", KIND_NAMES[body.kind]],
		["Orbit", "%s AU · %s" % [_short_number(body.orbit_au), _year(body.year_days)]],
	]
	if not body.is_belt():
		facts.append(["Size", "%.1f × Earth" % body.radius])
		facts.append(["Livable", {"none": "No", "marginal": "Marginal", "good": "Good"}[body.world]])
		if body.moons:
			facts.append(["Moons", str(body.moons)])
	facts.append(["Resources", "%s · output %d of 10" % [body.resources.capitalize(), body.output]])
	if body.iridium:
		facts.append(["Iridium", "Rich: a colony here mines it for the jump drives"])
	if body.home_people > 0.0:
		facts.append(["People", "About %s" % Colony.people_text(body.home_people)])
		facts.append(["Governed", "From Earth, as part of the home world. What it makes and needs is counted there, "
				+ "so it takes no colony ships."])
	else:
		facts.append(["Room for", _people(body)])
	_fill(_body_facts, facts, "Dim", "Value", false)


# The planet or belt that would yield the most materials.
static func _best_site(star: StarSystem) -> SystemBody:
	var best := star.bodies[0]
	for body in star.bodies:
		if body.output * Economy.TIER_VALUE[body.resources] > best.output * Economy.TIER_VALUE[best.resources]:
			best = body
	return best


# What a colony ship will do at a star when no world has been chosen for it.
func _show_landing(sim: Simulation, star: StarSystem, ship: Ship) -> void:
	_order_note.text = "%s will settle the most livable world. To choose one, pick it in the system view." % ship.name
	if not star.survey_known:
		_order_note.text = ("%s will settle the most livable world. This system hasn't been surveyed: if nothing is "
				+ "livable, the ship will wait there for orders.") % ship.name
	elif _lost.visible:
		_order_note.text = "People who came in the Rush already live here, and settlers won't land among them. Pick another star for %s." % ship.name
	elif star.bodies.is_empty():
		_order_note.text = "There is nothing here to settle."
	elif star.world == "none":
		_site_body = star.rich_belt() if star.rich_belt() else _best_site(star)
		_order_note.text = ("Nothing here is livable, so %s won't land unless you choose a site. Miners can live in sealed "
				+ "habitats, but will always need supplies. The %s is %s: %s resources, output %d of 10.") % [
				ship.name, "belt rich in iridium" if _site_body.iridium else "site that yields most", _site_body.name, _site_body.resources, _site_body.output]
		_site.text = "Choose %s" % _site_body.name
		_site.visible = not star.outpost_known and star.rival < 0 and not sim.rivals.bars_claim(sim, star.id, true)
	elif star.rich_belt() and not star.outpost_known:
		_order_note.text += " It could mine iridium on the belt instead."


# Why the fleet founds no colonies in the home system.
static func _why_not_sol(sol: StarSystem, body: SystemBody) -> String:
	for settled in sol.bodies:
		if settled.home_people > 0.0 and (body == null or body == settled):
			return "%s is already settled: about %s people live there, governed from Earth. The fleet founds no colonies at Sol." % [
					settled.name, Colony.people_text(settled.home_people)]
	return "%s is part of the home system, which is governed from Earth. The fleet founds no colonies here." % body.name


static func _people(body: SystemBody) -> String:
	if body.capacity <= 0.0:
		return "Home world, already full"
	if body.capacity >= 1.0:
		return "%s million settlers" % _short_number(body.capacity)
	var thousands := roundi(body.capacity * 1000.0)
	return "%d,000 %s" % [thousands, "settlers" if body.world != "none" else "in sealed habitats"]


static func _year(days: float) -> String:
	return "%d-day year" % roundi(days) if days < 700.0 else "%s-year orbit" % _short_number(days / 365.25)


static func _short_number(value: float) -> String:
	if value >= 10.0:
		return str(roundi(value))
	return "%.1f" % value if value >= 1.0 else "%.2f" % value


# Keeps the list of places a route could start from, and the player's choice among
# them while the same ship and star stay selected.
func _update_start(sim: Simulation, star_id: int, ship: Ship) -> void:
	var starts: Array[int] = []
	if star_id >= 0 and ship.role == "cargo" and not ship.laid_up and not (sim.diplomacy and sim.diplomacy.carrier(sim) == ship):
		starts = sim.freight.starts(sim, ship, star_id)
	var subject := Vector2i(ship.id, star_id)
	if subject != _start_for or not starts.has(route_start):
		route_start = starts[0] if not starts.is_empty() else -1
		_start_for = subject
	_start_row.visible = not starts.is_empty()
	if _start.get_popup().visible:
		return
	# The natural choice comes first but moves about with the ship, so list in a fixed order.
	starts.sort()
	if starts != _starts:
		_starts = starts
		_start.clear()
		for id in starts:
			_start.add_item(sim.stars[id].short_name())
	if route_start >= 0:
		_start.select(_starts.find(route_start))


func _show_route_form(sim: Simulation, star: StarSystem, ship: Ship) -> void:
	var duty := sim.freight.plan(sim, route_start, star.id) if route_start >= 0 else null
	_estimate_box.visible = duty != null
	_send.visible = duty != null
	if duty == null and sim.depots and sim.depots.at(star.id):
		_order_note.text = "To take fuel to the depot here, use “Keep the fuel depots filled” on the card of a cargo transport at Sol."
		return
	if duty == null:
		_order_note.text = ("To give %s a supply route, pick a system with a colony." % ship.name
				if sim.economy.colony_at(star.id) == null or not star.outpost_known
				else "No route here: one end must be Sol or a world grown to Colony size.")
		return
	var name := sim.freight.route_name(sim, duty)
	var running := duty.is_same_route(ship.ordered_duty)
	_send.disabled = running
	_send.text = "Run supplies: " + name
	_order_note.text = "%s will carry supplies out and materials back until you change its route." % ship.name
	if running:
		_order_note.text = "%s already runs this route." % ship.name
	elif ship.ordered_duty and ship.ordered_duty.escort >= 0:
		_order_note.text = "This takes %s out of the convoy with %s." % [
				ship.name, sim.ships[ship.ordered_duty.escort].name]
	var days := roundi(sim.freight.trip_days(sim, duty.from, duty.to))
	var colony := sim.economy.colony_at(duty.to)
	var raider := sim.freight.raider_on_route(sim, duty)
	_fill(_estimate, [
		["Courier to ship", "~%d d" % roundi(sim.report_delay(sim.last_known(ship).state))],
		["Round trip · " + _jumps(sim.find_route(duty.from, duty.to).size() - 1), "%d d" % (days * 2)],
		["One load lasts", "%d d" % roundi(sim.economy.full_supplies())],
		["Iridium a round trip", str(2 * (sim.find_route(duty.from, duty.to).size() - 1))],
		["Cargo transports on it", "%d of %d" % [sim.freight.cargo_transports_serving(sim, duty.to).size(),
				sim.freight.cargo_transports_needed(sim, colony, duty.from)]],
		["Raiders seen", "None lately" if raider == null else "%d d ago" % roundi(sim.now - raider.known_day)],
	] as Array[Array], "Data", "Data", true)


# What it means to send a ship under its first officer, and what waiting could bring.
func _show_warning(sim: Simulation, ship: Ship) -> void:
	var roster := sim.roster
	var chance := roster.risk(ship, true)
	var lines: Array[String] = ["NO COMMANDING OFFICER ABOARD"]
	if ship.role == "frigate":
		lines.append("In a fight the first officer shoots worse, may panic or hang on too long, and is unlikely to "
				+ "bring a crippled ship home.")
	else:
		lines.append("%d%% risk of losing the ship and %s." % [roundi(chance * roster.loss_share * 100.0),
				"all its settlers" if ship.role == "colony" else "everyone aboard"])
		lines.append("%d%% risk that %s." % [
				roundi(chance * (1.0 - roster.loss_share) * 100.0), Roster.MISHAPS[ship.role]])
	if not Roster.is_at_sol(sim, ship):
		lines.append("A commanding officer can only join at Sol.")
		_warning.text = "\n".join(lines)
		return
	var waiting := roster.best_for(ship, Officer.Status.IDLE)
	var studying := roster.best_for(ship, Officer.Status.TRAINING)
	if waiting:
		lines.append("Waiting at Sol: %s, %s." % [waiting.name, _fit_and_risk(waiting, ship)])
		var offended := roster.who_would_resent(ship).size()
		if offended:
			lines.append("%d officer%s at Sol will resent being left behind." % [offended, "" if offended == 1 else "s"])
	if studying:
		lines.append("Back from a course on Day %d: %s, %s." % [
				studying.back_from_course, studying.name, _fit_and_risk(studying, ship)])
	if waiting == null:
		lines.append("Recruit one of this year's candidates, or wait." if roster.can_recruit(sim)
				else "Nobody at Sol can take it. New candidates apply on Day %d."
				% ((floori(sim.now / Economy.YEAR) + 1) * Economy.YEAR))
	_warning.text = "\n".join(lines)


func _show_tours(sim: Simulation, ship: Ship, plan: Simulation.Estimate) -> void:
	var over := Roster.overdue_to_leave(sim, ship)
	if over.is_empty():
		_note_tours_ending(sim, ship, plan)
		return
	var lines: Array[String] = ["TOUR OVER"]
	for one in over:
		lines.append("%s's tour on %s is over, and this sends them out again." % [
				sim.roster.captain_of(one).titled_name(), one.name])
	var waiting := sim.roster.best_for(over[0], Officer.Status.IDLE)
	lines.append("Nobody is waiting at Sol to take over." if waiting == null
			else "Waiting at Sol: %s, %s. Change commanding officers on the ship's card." % [waiting.name, _fit_and_risk(waiting, over[0])])
	_warning.text = "\n".join(lines)
	_warning.visible = true
	_send.theme_type_variation = "Danger"
	_send.text = "Send with the same CO" if over.size() == 1 else "Send with the same COs"


# Tours that end before the ship could be back, if it turned around on arrival. A colony ship is
# taken apart where it settles, so its captain doesn't bring it home.
func _note_tours_ending(sim: Simulation, ship: Ship, plan: Simulation.Estimate) -> void:
	if ship.role == "colony":
		return
	var back := plan.arrival_day + plan.in_days + plan.jumps * Simulation.JUMP_DAYS + plan.out_days
	var lines: Array[String] = []
	for one in Roster.overdue_to_leave(sim, ship, back):
		var captain := sim.roster.captain_of(one)
		var days := ceili(captain.tour_end() - sim.now)
		lines.append("%s's tour%s ends in %d day%s, before they could be back." % [captain.titled_name(),
				"" if one == ship else " on " + one.name, days, "" if days == 1 else "s"])
	if lines.is_empty():
		return
	lines.append("The earliest return is about Day %d." % roundi(back))
	_warning.text = "\n".join(lines)
	_warning.visible = true


static func _fit_and_risk(officer: Officer, ship: Ship) -> String:
	var fit := officer.fit(ship.role, true)
	if ship.role == "frigate":
		return "%s fit" % Officer.FIT_NAMES[fit].to_lower()
	return "%s fit, %d%% risk" % [Officer.FIT_NAMES[fit].to_lower(), roundi(Roster.RISKS[fit] * 100.0)]


# While a patrol is being planned the form is about that alone.
func _show_patrol(sim: Simulation, ship: Ship) -> void:
	if not PatrolPlan.is_open(sim, ship):
		return
	sends_at_once = false
	for part: Control in [_estimate_box, _start_row, _site, _send, _investigate, _press_on, _retake, _return]:
		part.visible = false
	# Short when there is a warning, which has to stay in sight.
	_order_note.text = "Right-click a star to add it." if patrol.breaks or patrol.tours else ("It visits the systems in a new random order each circuit, %d to %d days at each. Click a star to add it, or right-click to add it at once."
			% [roundi(Simulation.PATROL_STAY[0]), roundi(Simulation.PATROL_STAY[1])])
	_breaks.visible = patrol.breaks != ""
	_breaks.text = patrol.breaks
	_warning.visible = patrol.tours != ""
	_warning.text = patrol.tours


# With no star picked, all it can do is call the ship home or see to its patrol.
func _show_no_star(sim: Simulation, ship: Ship) -> void:
	sends_at_once = false
	for part: Control in [_warning, _breaks, _estimate_box, _send, _investigate, _press_on, _retake]:
		part.visible = false
	_order_note.text = "Pick a star on the map to send it there."
	_show_return(sim, null, ship)


func _show_order_form(sim: Simulation, star: StarSystem, ship: Ship, body: SystemBody) -> void:
	sends_at_once = false
	_warning.visible = false
	_breaks.visible = false
	_send.theme_type_variation = "Primary"
	_investigate.visible = false
	_press_on.visible = false
	_retake.visible = false
	_show_return(sim, star, ship)
	_legs_toggle.visible = false
	_legs.visible = false
	var carries_envoy := sim.diplomacy != null and sim.diplomacy.carrier(sim) == ship
	if ship.role == "cargo" and not ship.laid_up and not carries_envoy:
		_show_route_form(sim, star, ship)
		return
	var plan: Simulation.Estimate = null if ship.gone or ship.laid_up else sim.estimate(ship, star.id)
	_estimate_box.visible = plan != null
	_send.visible = not ship.gone
	_send.disabled = plan == null
	_send.text = "Send %s to %s" % [ship.name, star.short_name()]
	if ship.role == "colony" and body != null and star.id != 0:
		_send.text = "Settle %s" % body.name
	if ship.laid_up:
		_order_note.text = ("%s is in storage, in the council's reserve." if ship.reserve
				else "%s is laid up. Return it to service to give orders.") % ship.name
		return
	if ship.damage_known:
		_order_note.text = "%s %s and takes no orders until it has been repaired." % [ship.name,
				"is being repaired" if Roster.is_at_sol(sim, ship) else "is going for repairs"]
		_estimate_box.visible = false
		_send.disabled = true
		return
	if ship.gone:
		_order_note.text = "Select a ship in the fleet list to give orders."
		return
	var settlers_home := ship.role == "colony" and star.id == 0
	# A colony ship waiting at Sol has nowhere to go here, unless it is to take back an order.
	if settlers_home and Roster.is_at_sol(sim, ship) and ship.ordered_star <= 0:
		_order_note.text = "%s Pick another star for %s." % [_why_not_sol(star, body), ship.name]
		_estimate_box.visible = false
		_send.disabled = true
		return
	if plan == null:
		_order_note.text = "No jump route from this ship's last known position."
		return
	var usual := "Planned from its last reported position."
	_order_note.text = usual
	if settlers_home:
		_order_note.text = "%s %s would come home with its settlers still aboard." % [_why_not_sol(star, body), ship.name]
	if ship.role == "colony" and body == null and star.id != 0:
		_show_landing(sim, star, ship)
	if ship.ordered_exploring:
		_order_note.text = "%s is exploring on its own. Sending it here ends that." % ship.name
	if ship.ordered_duty and ship.role == "cargo":
		_order_note.text = "This takes %s off its supply route to carry the envoy." % ship.name
	elif ship.ordered_duty:
		_order_note.text = "This ends %s's escort. %s will go on alone." % [
				ship.name, sim.freight.ship_names(sim, ship.ordered_duty.convoy)]
	if ship.ordered_investigation >= 0 and ship.ordered_investigation != star.id:
		_order_note.text = "%s is investigating %s. Sending it here ends that." % [ship.name, sim.stars[ship.ordered_investigation].short_name()]
	if ship.ordered_hunting:
		_order_note.text = "%s is hunting raiders. Sending it here ends that." % ship.name
	if not ship.ordered_patrol.is_empty():
		_order_note.text = "%s is patrolling %s. Sending it here ends that." % [
				ship.name, patrol_names(sim, ship.ordered_patrol)]
	if ship.ordered_join:
		_order_note.text = "%s is on its way to join %s. Sending it here ends that." % [
				ship.name, sim.ships[ship.ordered_join.join].name]
	if ship.request_known:
		_order_note.text = ("%s has asked to come home for repairs. Sending it here refuses the request, "
				+ "and its commanding officer will take that badly.") % ship.name
	if ship.ordered_leader >= 0:
		_order_note.text = "%s sails with %s. Sending it here takes it out of the squadron." % [
				ship.name, sim.ships[ship.ordered_leader].name]
	var convoy := Convoys.known(sim, ship)
	if not convoy.is_empty():
		_order_note.text += " %s sail%s with it." % [Combat.names(convoy), "s" if convoy.size() == 1 else ""]
	elif Convoys.known_lead(sim, ship):
		_order_note.text = "%s sails in convoy with %s. Sending it here takes it out of the convoy, with no frigate to cover it." % [
				ship.name, Convoys.known_lead(sim, ship).name]
	if Roster.needs_captain(ship) and ship.captain < 0:
		_warning.visible = true
		_show_warning(sim, ship)
		_send.theme_type_variation = "Danger"
		_send.text = "Send without a CO"
	elif star.id != 0:
		_show_tours(sim, ship, plan)
	var breaks := sim.diplomacy.order_warnings(sim, ship, star.id) if sim.diplomacy else ([] as Array[String])
	var left := Convoys.lifts_troops(sim, ship, star.id)
	if left:
		breaks.append("This takes the troops off %s, which won't stay quiet without them." % left.name)
	if not breaks.is_empty():
		_breaks.visible = true
		_breaks.text = "\n".join(breaks)
		_send.theme_type_variation = "Danger"
		_send.text = "Send anyway"
	_show_investigate(sim, star, ship)
	_show_retake(sim, star, ship)
	_show_press_on(sim, star, ship, plan)
	var rows: Array[Array] = [
		["Arrival about", "Day %d" % roundi(plan.arrival_day)],
		["You hear of it about", "Day %d" % (roundi(plan.arrival_day) + plan.report_days)],
	]
	_legs_toggle.visible = true
	_show_legs()
	_fill(_legs, [
		["Courier to ship", "~%d d" % plan.courier_days],
		["Out to jump limit", "%d d" % roundi(plan.out_days)],
		["%s × %d d" % [_jumps(plan.jumps), Simulation.JUMP_DAYS], "%d d" % (plan.jumps * Simulation.JUMP_DAYS)],
		["In to orbit", "%d d" % roundi(plan.in_days)],
		["Report to HQ", "%d d" % plan.report_days],
	] as Array[Array], "Data", "Data", true)
	if plan.fuel:
		if plan.fuel.via >= 0:
			rows.insert(0, ["Refuel first at %s" % sim.stars[plan.fuel.via].short_name(), "+%d d" % roundi(plan.refuel_days)])
		rows.append(["Fuel on arrival", "Waits for more at Sol" if plan.fuel.stuck and plan.fuel.waits else "Too little to go" if plan.fuel.stuck else "%d of %d" % [
				floori(plan.fuel.left + 0.01), floori(Fuel.known_tank(sim, ship) + 0.01)]])
		if plan.fuel.iridium > 0.0:
			rows.append(["Iridium%s" % ("" if ship.role == "colony" else ", there and back"), "%s of %d" % [
					str(snappedf(plan.fuel.iridium, 0.1)).trim_suffix(".0"), roundi(sim.fuel.iridium)]])
		if plan.fuel.waits:
			_breaks.text = (_breaks.text + "\n" if _breaks.visible else "") + ("There isn't enough %s for this now. The ship will wait at Sol, and leave when there is."
					% ("deuterium" if plan.fuel.stuck else "iridium"))
			_breaks.visible = true
	var world := sim.landings.target_at(star.id) if sim.landings else null
	if ship.role == "frigate":
		var occupation := sim.retaking.at(star.id) if sim.retaking else null
		var enemy := sim.open_war.home_of(sim, star.id) if sim.open_war else null
		if enemy:
			rows.append_array(_home_odds(sim, enemy, ship))
		elif occupation:
			rows.append_array(_garrison_odds(sim, occupation.rival, occupation.known_ships, ship))
		elif world:
			rows.append_array(_garrison_odds(sim, world.rival, world.known_guard, ship))
			var convoy_size := Convoys.known(sim, ship).filter(func(s: Ship) -> bool: return s.role == "transport").size()
			if convoy_size:
				rows.append(["Odds of the landing", ""])
				rows.append(["  %d regiment%s" % [convoy_size, "" if convoy_size == 1 else "s"], "%d%%" % roundi(Landings.chance(convoy_size) * 100.0)])
		else:
			rows.append_array(_odds(sim, star, ship))
	elif ship.role == "transport" and world:
		var going := _landing_force(sim, star, ship)
		rows.append(["Odds of a landing", ""])
		for count in range(1, Landings.CHANCE.size() + 1):
			rows.append(["  %d regiment%s%s" % [count, "" if count == 1 else "s", " (with this one)" if count == going else ""],
					"%d%%" % roundi(Landings.chance(count) * 100.0)])
	elif ship.captain >= 0:
		rows.append(["Risk of a mishap", "%d%%" % roundi(sim.roster.risk(ship, true) * 100.0)])
	_fill(_estimate, rows, "Data", "Data", true)
	# A colony ship is used up where it lands, and a fight or a landing is for the Admiral to choose.
	sends_at_once = (ship.role != "colony" and _order_note.text.begins_with(usual) and not _send.disabled
			and _send.theme_type_variation == &"Primary" and not _warning.visible and not _breaks.visible
			and not _retake.visible and not _is_outmatched(sim, star, ship))


# What headquarters knows of a colony a rival took by force.
static func _occupied(sim: Simulation, occupation: Retaking.Occupation) -> Array[Array]:
	var facts: Array[Array] = [["Occupied", "%s fell on Day %d" % [occupation.name(), roundi(occupation.began)]]]
	facts.append(["Garrison", "%s, as of Day %d" % ["%d warship%s" % [occupation.known_ships, "" if occupation.known_ships == 1 else "s"]
			if occupation.known_ships > 0 else "None left", roundi(occupation.known_day)]])
	facts.append(["To free it", "Hold it until about Day %d" % roundi(occupation.known_safe) if occupation.known_safe >= 0.0
			else "Beat the garrison, then hold the system %d days" % occupation.hold])
	var leave := sim.retaking.leave_text(sim, occupation)
	facts.append(["Council's leave", leave + (". Ask on the Council screen" if sim.retaking.can_ask(sim, occupation) else "")])
	return facts


# What headquarters knows of a rival's colony, and what it takes to win it.
static func _target(sim: Simulation, world: Landings.World) -> Array[Array]:
	var facts: Array[Array] = [["Colony", "About %s people" % Colony.people_text(world.people)]]
	if world.rival.at_war:
		facts.append(["Guard", "Unknown: expect one warship" if world.known_guard < 0 else "%s, as of Day %d" % [
				"%d warship%s" % [world.known_guard, "" if world.known_guard == 1 else "s"] if world.known_guard else "None left", roundi(world.known_day)]])
		facts.append(["To take it", sim.landings.text(sim, world)])
	return facts


# Transports headquarters has sent to land at a system, counting this one.
static func _landing_force(sim: Simulation, star: StarSystem, ship: Ship) -> int:
	return 1 + sim.ships.filter(func(s: Ship) -> bool:
		return s != ship and s.role == "transport" and not s.gone and s.ordered_retaking == star.id).size()


# The chances of a frigate and its squadron against a garrison, and against the counterattack to expect.
static func _garrison_odds(sim: Simulation, rival: Rival, known: int, ship: Ship) -> Array[Array]:
	var squadron := Combat.known_squadron(sim, ship) if ship.ordered_leader < 0 else ([ship] as Array[Ship])
	var rows: Array[Array] = [["In a fight", "win/lose ship"]]
	for count: int in range(1, Blockades.MOST_SHIPS + 1):
		var odds := sim.combat.forecast(sim, squadron, count, rival)
		rows.append(["  %d warship%s%s" % [count, "" if count == 1 else "s", " (last seen)" if count == known else ""],
				"%d%% / %d%%" % [roundi(odds.x * 100.0), roundi(odds.y * 100.0)]])
	return rows


# The chances against a rival's home: the warships the staff think it has, and its yard defenses.
static func _home_odds(sim: Simulation, rival: Rival, ship: Ship) -> Array[Array]:
	var squadron := Combat.known_squadron(sim, ship) if ship.ordered_leader < 0 else ([ship] as Array[Ship])
	var fleet := sim.intel.fleet_estimate(rival, roundi(sim.now))
	var rows: Array[Array] = [["At its home", "win/lose ship"]]
	for count: int in range(mini(OpenWar.DEFENDERS, fleet.fleet_low), mini(OpenWar.DEFENDERS, fleet.fleet_high) + 1):
		var odds := sim.combat.forecast(sim, squadron, count + 1, rival)
		rows.append(["  %d warship%s and the yards" % [count, "" if count == 1 else "s"], "%d%% / %d%%" % [roundi(odds.x * 100.0), roundi(odds.y * 100.0)]])
	return rows


# Sending frigates to win back a colony a rival took, with the council's leave or without it.
func _show_retake(sim: Simulation, star: StarSystem, ship: Ship) -> void:
	var occupation := sim.retaking.at(star.id) if sim.retaking else null
	if occupation == null and sim.landings and sim.landings.can_order(sim, ship, star.id):
		_show_attack(sim, star, ship)
		return
	if sim.open_war and sim.open_war.can_order(sim, ship, star.id):
		_show_home(sim, star, ship)
		return
	_retake.visible = occupation != null and sim.retaking.can_order(sim, ship, star.id)
	if not _retake.visible:
		return
	var under_way := ship.ordered_retaking == star.id
	var allowed := Retaking.has_leave(occupation, sim.now)
	_retake.disabled = under_way
	_retake.theme_type_variation = &"" if under_way else &"Primary" if allowed else &"Danger"
	_retake.text = ("Already sent to retake it" if under_way else "Retake %s" % star.short_name() if allowed
			else "Retake %s without leave" % star.short_name())
	_retake.tooltip_text = ("The garrison fires as soon as the frigates arrive. Once it is beaten, at least one frigate must stay "
			+ "%d days. %s is likely to try once to take it back, with up to %d warships.") % [
			occupation.hold, occupation.rival.name, Blockades.MOST_SHIPS]
	if not allowed:
		var share := Retaking.DEFIED_SHARE[sim.government.regime()]
		_retake.tooltip_text += (" The council hasn't agreed to this. When it hears, you lose about %d Confidence, your next review "
				+ "suffers, the Doves are furious and the state moves toward Force.") % roundi(Retaking.DEFIED_CONFIDENCE * share)
	if allowed and not under_way and _send.theme_type_variation == &"Primary":
		_send.theme_type_variation = &""


# In open war: frigates attack a rival's home.
func _show_home(sim: Simulation, star: StarSystem, ship: Ship) -> void:
	var enemy := sim.open_war.home_of(sim, star.id)
	var under_way := ship.ordered_retaking == star.id
	_retake.visible = true
	_retake.disabled = under_way
	_retake.theme_type_variation = &"" if under_way else &"Danger"
	_retake.text = "Already sent to attack" if under_way else "Attack the home of %s" % enemy.name
	_retake.tooltip_text = ("Up to %d of its warships fight at once, and its yard defenses count as one more. Beaten warships come out again every %d days. "
			+ "While a frigate holds orbit it builds nothing, and after %d days it asks for terms. Troops can't land. The first attack moves the state "
			+ "toward Force, and every other rival trusts you less.") % [OpenWar.DEFENDERS, OpenWar.REFIT_DAYS, OpenWar.BREAK_DAYS]
	if not under_way and _send.theme_type_variation == &"Primary":
		_send.theme_type_variation = &""


# In a war: frigates attack a rival's colony, and transports land there.
func _show_attack(sim: Simulation, star: StarSystem, ship: Ship) -> void:
	var world := sim.landings.target_at(star.id)
	var lands := ship.role == "transport"
	var under_way := ship.ordered_retaking == star.id
	_retake.visible = true
	_retake.disabled = under_way
	_retake.theme_type_variation = &"" if under_way else &"Danger"
	if lands:
		_retake.text = "Already sent to land" if under_way else "Land troops at %s" % star.short_name()
		_retake.tooltip_text = ("The troops go in together once every troop transport you have sent has arrived and a frigate has held orbit "
				+ "%d days. If they fail, half the troop transports are lost with everyone aboard. With no frigate there, warships will "
				+ "destroy them. Taking a world pushes the state hard toward Force, angers the Doves and frightens every other rival.") % Landings.ORBIT_DAYS
	elif Convoys.known(sim, ship).any(func(s: Ship) -> bool: return s.role == "transport"):
		_retake.text = "Already sent to attack and land" if under_way else "Attack and land at %s" % star.short_name()
		_retake.tooltip_text = ("The frigates fight the warships that guard it while the troop transports stand off. After %d days in orbit the troops "
				+ "land together. If the frigates are beaten, the transports go home with them. If a world is taken, %s is likely to try once "
				+ "to take it back, with up to %d warships.") % [Landings.ORBIT_DAYS, world.rival.name, Blockades.MOST_SHIPS]
	else:
		_retake.text = "Already sent to attack" if under_way else "Attack %s" % star.short_name()
		_retake.tooltip_text = ("Fight the warships that guard it, then hold orbit so that troops can land after %d days. If a world is "
				+ "taken, %s is likely to try once to take it back, with up to %d warships.") % [Landings.ORBIT_DAYS, world.rival.name, Blockades.MOST_SHIPS]
	if not under_way and _send.theme_type_variation == &"Primary":
		_send.theme_type_variation = &""


# A quick way home from wherever the ship is, whichever system is picked. With Sol picked, the button above does it.
func _show_return(sim: Simulation, star: StarSystem, ship: Ship) -> void:
	# A cargo transport ends its route on its card, and a captain who asks to come home for repairs is answered there.
	_return.visible = not (star != null and star.id == 0 or ship.gone or ship.laid_up or ship.damage_known or ship.request_known
			or ship.role == "cargo" or Roster.is_at_sol(sim, ship))
	var plan := sim.estimate(ship, 0) if _return.visible else null
	_return.visible = plan != null
	if plan == null:
		return
	_return.disabled = true
	_return.theme_type_variation = &""
	_return.tooltip_text = ""
	if ship.ordered_star == 0:
		_return.text = "Already returning to Sol"
		return
	if plan.fuel and plan.fuel.stuck:
		_return.text = "Too little fuel to return to Sol"
		return
	_return.disabled = false
	_return.text = "Return to Sol"
	var lines: Array[String] = ["%s would be home about Day %d." % [ship.name, roundi(plan.arrival_day)]]
	if plan.fuel and plan.fuel.via >= 0:
		lines.append("It will refuel at %s first." % sim.stars[plan.fuel.via].short_name())
	if ship.ordered_leader >= 0:
		lines.append("This takes it out of the squadron led by %s." % sim.ships[ship.ordered_leader].name)
	var risks := sim.diplomacy.order_warnings(sim, ship, 0) if sim.diplomacy else ([] as Array[String])
	var left := Convoys.lifts_troops(sim, ship, 0)
	if left:
		risks.append("This takes the troops off %s, which won't stay quiet without them." % left.name)
	if not risks.is_empty():
		_return.text = "Return to Sol anyway"
		_return.theme_type_variation = &"Danger"
	_return.tooltip_text = "\n".join(lines + risks)


# A ship that would stop for fuel can be told not to, and one without enough to leave says so.
func _show_press_on(sim: Simulation, star: StarSystem, ship: Ship, plan: Simulation.Estimate) -> void:
	if plan.fuel == null:
		return
	if plan.fuel.waits:
		return
	if plan.fuel.stuck:
		_send.disabled = true
		_send.text = "Too little fuel to go"
		_investigate.disabled = true
		_retake.disabled = true
		return
	if plan.fuel.via < 0:
		return
	var direct := sim.estimate(ship, star.id, true)
	if direct.fuel.stuck:
		return
	_press_on.visible = true
	_press_on.text = "Press on without refueling"
	_press_on.tooltip_text = ("It would be there about Day %d, %d days sooner, with %d of %d crossings left. That is too little to leave "
			+ "again until another ship brings some.") % [roundi(direct.arrival_day), roundi(plan.refuel_days),
			floori(direct.fuel.left + 0.01), floori(Fuel.known_tank(sim, ship) + 0.01)]


# A frigate can survey a system too, if it stays long enough.
func _show_investigate(sim: Simulation, star: StarSystem, ship: Ship) -> void:
	_investigate.visible = ship.role == "frigate" and star.id != 0 and not star.survey_known
	if not _investigate.visible:
		return
	var days := sim.investigation_days(ship)
	var under_way := ship.ordered_investigation == star.id
	_investigate.disabled = under_way or not sim.can_investigate(ship, star.id)
	_investigate.theme_type_variation = "Danger" if _send.theme_type_variation == &"Danger" and not _investigate.disabled else ""
	_investigate.tooltip_text = ("It stays and surveys the system, which takes %d days, less %d for each point of its "
			+ "commanding officer's Exploration. In a squadron the best explorer counts. A survey ship does it on arrival. "
			+ "Sending the frigate anywhere else ends the work.") % [Simulation.INVESTIGATE_DAYS, Simulation.INVESTIGATE_SKILL_DAYS]
	if under_way:
		_investigate.text = "Already sent to investigate"
	elif days == 0:
		_investigate.text = "Can't investigate without a CO"
	else:
		_investigate.text = "Investigate%s · %d days there" % [" anyway" if _breaks.visible else "", days]


## For example "Halcyon, Wolf 359 and GJ 1061", with short names.
static func patrol_names(sim: Simulation, systems: Array[int]) -> String:
	var names: Array[String] = []
	for id in systems:
		names.append(sim.stars[id].short_name())
	if names.size() < 2:
		return "".join(names)
	return ", ".join(names.slice(0, -1)) + " and " + names[-1]


# Were raiders last seen there that would more likely than not beat the frigate and its squadron?
static func _is_outmatched(sim: Simulation, star: StarSystem, ship: Ship) -> bool:
	if ship.role != "frigate":
		return false
	return sim.raiders.any(func(raider: Raider) -> bool:
		return (raider.is_known() and raider.known_star == star.id
				and sim.combat.forecast(sim, Combat.known_squadron(sim, ship), raider.known_count).x < 0.5))


# How a squadron would fare against raiders, as far as headquarters can tell.
static func _odds(sim: Simulation, star: StarSystem, ship: Ship) -> Array[Array]:
	var rows: Array[Array] = []
	for raider in sim.raiders:
		if raider.is_known() and raider.known_star == star.id:
			rows.append(["Raiders seen", "%d, %d d ago" % [raider.known_count, roundi(sim.now - raider.known_day)]])
	var squadron := Combat.known_squadron(sim, ship) if ship.ordered_leader < 0 else ([ship] as Array[Ship])
	rows.append(["In a fight", "win/lose ship"])
	# Bigger bands too, once one is known to be about.
	var largest := 3
	for raider in sim.raiders:
		if raider.is_known():
			largest = maxi(largest, raider.known_count)
	for count: int in range(1, mini(largest, Raider.MAX_BAND) + 1):
		var odds := sim.combat.forecast(sim, squadron, count)
		rows.append(["  %d raider%s" % [count, "" if count == 1 else "s"],
				"%d%% / %d%%" % [roundi(odds.x * 100.0), roundi(odds.y * 100.0)]])
	return rows


static func _status(star: StarSystem) -> String:
	if star.id == 0:
		return "Headquarters"
	return "Surveyed" if star.survey_known else "Unsurveyed"


static func _jumps(count: int) -> String:
	return "%d jump%s" % [count, "" if count == 1 else "s"]


# Shows rows of label and value in a two-column grid, reusing the grid's labels.
static func _fill(grid: GridContainer, rows: Array[Array], label_style: String, value_style: String,
		align_right: bool) -> void:
	while grid.get_child_count() < rows.size() * 2:
		var label := Label.new()
		if grid.get_child_count() % 2 == 1:
			label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			label.theme_type_variation = value_style
			if align_right:
				label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		else:
			label.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
			label.theme_type_variation = label_style
		grid.add_child(label)
	for i in grid.get_child_count():
		var label: Label = grid.get_child(i)
		label.visible = i < rows.size() * 2
		if label.visible:
			label.text = rows[floori(i / 2.0)][i % 2]
