class_name Mandate
extends RefCounted
## Something the government, or one councillor, wants done. Progress is judged only
## by what headquarters has heard.

enum Kind {
	SURVEY_COUNT, SURVEY_STAR, SETTLE_WORLD, SETTLE_RICH, SETTLE_STAR, GROW, DELIVER, GUARD, SAFE_SHIPPING,
	FRIGATES, CALM, DESTROY_CLAN, FRONTIER, WATCH, CONTACT, TREATY, ENVOY_SHIP, SHOW_FLAG,
	FLEET_REVIEW, READINESS, DRILL, RED_LINE, BASING, UPRISING, RETAKE,
	LOST_COLONY, TAKE_COLONY,
	FUEL_MINE, FUEL_DEPOT, FUEL_RESERVE,
}
enum State { OPEN, MET, FAILED }

## What the council calls each kind, the faction that pushes for it and how much it
## counts in a review.
const INFO := {
	Kind.SURVEY_COUNT: ["Exploration", Councillor.Faction.DOVES, 1.0],
	Kind.SURVEY_STAR: ["Exploration", Councillor.Faction.DOVES, 1.0],
	Kind.SETTLE_WORLD: ["Living space", Councillor.Faction.DOVES, 2.0],
	Kind.GROW: ["Living space", Councillor.Faction.DOVES, 2.0],
	Kind.CALM: ["Stability", Councillor.Faction.DOVES, 2.0],
	Kind.SETTLE_RICH: ["Resources", Councillor.Faction.INDUSTRIALISTS, 2.0],
	Kind.DELIVER: ["Resources", Councillor.Faction.INDUSTRIALISTS, 1.5],
	Kind.SETTLE_STAR: ["Expansion", Councillor.Faction.INDUSTRIALISTS, 2.0],
	Kind.GUARD: ["Security", Councillor.Faction.HAWKS, 1.0],
	Kind.SAFE_SHIPPING: ["Security", Councillor.Faction.HAWKS, 1.5],
	Kind.FRIGATES: ["Prestige", Councillor.Faction.HAWKS, 1.0],
	Kind.DESTROY_CLAN: ["Security", Councillor.Faction.HAWKS, 2.0],
	Kind.FRONTIER: ["Deterrence", Councillor.Faction.HAWKS, 1.0],
	Kind.WATCH: ["Intelligence", Councillor.Faction.HAWKS, 1.0],
	Kind.CONTACT: ["Diplomacy", Councillor.Faction.DOVES, 1.5],
	Kind.TREATY: ["Diplomacy", Councillor.Faction.DOVES, 2.0],
	Kind.ENVOY_SHIP: ["Diplomacy", Councillor.Faction.DOVES, 1.0],
	Kind.SHOW_FLAG: ["Deterrence", Councillor.Faction.HAWKS, 1.0],
	Kind.FLEET_REVIEW: ["Prestige", Councillor.Faction.HAWKS, 1.0],
	Kind.READINESS: ["Readiness", Councillor.Faction.HAWKS, 1.5],
	Kind.DRILL: ["Training", Councillor.Faction.HAWKS, 1.5],
	Kind.RED_LINE: ["Deterrence", Councillor.Faction.HAWKS, 1.5],
	Kind.BASING: ["Basing", Councillor.Faction.HAWKS, 2.0],
	Kind.UPRISING: ["Stability", Councillor.Faction.DOVES, 2.0],
	Kind.RETAKE: ["Security", Councillor.Faction.HAWKS, 2.0],
	Kind.LOST_COLONY: ["Lost colonies", Councillor.Faction.DOVES, 2.0],
	Kind.TAKE_COLONY: ["Conquest", Councillor.Faction.HAWKS, 2.0],
	Kind.FUEL_MINE: ["Fuel", Councillor.Faction.INDUSTRIALISTS, 2.0],
	Kind.FUEL_DEPOT: ["Fuel", Councillor.Faction.INDUSTRIALISTS, 1.5],
	Kind.FUEL_RESERVE: ["Fuel", Councillor.Faction.INDUSTRIALISTS, 1.0],
}
## Reports in a row that must rate every frigate this well or better for a readiness mandate.
## Ships in the yard don't count: they are being fixed.
const READINESS_RATING := 3
const READINESS_REPORTS := 2
## Days a red line must be drawn within, for a red-line mandate.
const RED_LINE_DAYS := 60.0
## What the council wants done about people of the Rush, in each tone.
const LOST_TEXT: Array[String] = [
	"Bring %s under the rule of the state", "Bring %s under Sol's rule", "Win over the people of %s", "Win over the people of %s",
	"Offer the people of %s a place among us",
]
## What the council wants done about an uprising, in each tone.
const UPRISING_TEXT: Array[String] = [
	"Pacify %s", "Restore order at %s and reopen the port", "End the uprising at %s", "Settle the dispute at %s",
	"Carry an offer to %s and hear its people",
]

var kind: Kind
## The system it is about, or -1.
var star := -1
## How many are wanted (systems, frigates, materials), or the colony stage for GROW.
var goal := 1.0
## What had already been done when it was issued.
var baseline := 0.0
var issued := 0.0
## Judged at the review that ends this year. 0 means there is no deadline.
var deadline_year := 0
var state := State.OPEN
## When it was met or failed.
var settled := -1.0
## The Admiral refused it.
var refused := false
## How near the colony a frigate must be for a frontier mandate.
const FRONTIER_JUMPS := 1

## For a mandate about a rival: its id.
var rival_id := -1
## A diplomatic mandate to make peace rather than open contact.
var peace := false
## Days that count toward a mandate measured in days.
var days_done := 0.0
## The day of a fleet review, or the last day to draw a red line.
var due_day := -1.0
## For a drill mandate: the formation level wanted, and the ships being drilled (empty until
## a formation is found).
var level := Combat.Level.SQUADRON
var members: Array[int] = []
## For a readiness mandate: approved reports in a row that rated every frigate well enough.
var in_a_row := 0
## For a red-line mandate: whether headquarters has seen the line drawn.
var drawn := false
## For an uprising or a lost colony: how the council put it when it gave the mandate.
var tone := CouncilVoice.Tone.PLAIN


func _init(p_kind := Kind.SURVEY_COUNT, p_star := -1, p_goal := 1.0) -> void:
	kind = p_kind
	star = p_star
	goal = p_goal


func type_name() -> String:
	return INFO[kind][0]


func sponsor() -> Councillor.Faction:
	# A state that gives orders wants an uprising put down, or a lost colony taken; one that asks
	# wants its people won over.
	if kind in [Kind.UPRISING, Kind.LOST_COLONY] and tone <= CouncilVoice.Tone.ORDER:
		return Councillor.Faction.HAWKS
	# A depot near a rival's space is for warships.
	if kind == Kind.FUEL_DEPOT and rival_id >= 0:
		return Councillor.Faction.HAWKS
	return INFO[kind][1]


func weight() -> float:
	return INFO[kind][2]


func is_same_as(other: Mandate) -> bool:
	return kind == other.kind and star == other.star


## Notes the starting point, so that only what happens from now on counts.
func start(sim: Simulation) -> void:
	issued = sim.now
	if kind in [Kind.UPRISING, Kind.LOST_COLONY]:
		tone = CouncilVoice.tone(sim.government.alignment)
	if kind in [Kind.SURVEY_COUNT, Kind.SETTLE_WORLD, Kind.SETTLE_RICH, Kind.DELIVER, Kind.DESTROY_CLAN,
			Kind.FUEL_MINE]:
		baseline = _tally(sim)


func describe(sim: Simulation) -> String:
	var place := sim.stars[star].short_name() if star >= 0 else ""
	match kind:
		Kind.SURVEY_COUNT:
			return "Survey %d more systems" % goal
		Kind.SURVEY_STAR:
			return ("Find out what became of %s" if sim.stars[star].claim else "Survey %s") % place
		Kind.SETTLE_WORLD:
			return "Found a colony on a livable world"
		Kind.SETTLE_RICH:
			return "Found a colony on a planet or belt with exotic resources"
		Kind.SETTLE_STAR:
			return "Settle %s" % place
		Kind.GROW:
			return "Help %s grow into a %s" % [place, Colony.STAGE_NAMES[int(goal)].to_lower()]
		Kind.DELIVER:
			return "Bring %d materials home" % goal
		Kind.GUARD:
			return "Put a frigate or two corvettes on guard at %s" % place
		Kind.SAFE_SHIPPING:
			if goal < 1.0:
				return "Lose no shipments to raiders"
			return "Lose no more than %d shipment%s to raiders" % [goal, "" if goal == 1.0 else "s"]
		Kind.FRIGATES:
			return "Have %d frigates in service" % goal
		Kind.ENVOY_SHIP:
			return "Have an envoy ship in service"
		Kind.DESTROY_CLAN:
			return "Destroy a raider clan"
		Kind.FRONTIER:
			return "Keep a frigate at or next to %s for %d days" % [place, goal]
		Kind.SHOW_FLAG:
			return "Show the flag at %s, which %s claims, for %d days" % [place, sim.rivals.by_id(rival_id).name, goal]
		Kind.WATCH:
			return "Watch the space of %s for %d days" % [sim.rivals.by_id(rival_id).name, goal]
		Kind.CONTACT:
			return "Get the envoy to %s to %s %s" % [place, "sue for peace with" if peace else "open contact with",
					sim.rivals.by_id(rival_id).name]
		Kind.TREATY:
			return "%s %s" % ["Make peace with" if peace else "Conclude a treaty with", sim.rivals.by_id(rival_id).name]
		Kind.FLEET_REVIEW:
			return "Assemble %d frigates at Sol for a review of the fleet on Day %d" % [goal, roundi(due_day)]
		Kind.READINESS:
			return "Have every frigate rated C%d or better in %d readiness reports in a row" % [
					READINESS_RATING, READINESS_REPORTS]
		Kind.DRILL:
			return "Keep the same frigates together as a %s for %d days" % [Combat.LEVEL_NAMES[level], goal]
		Kind.RED_LINE:
			return "Draw a red line around %s by Day %d and hold it until the review" % [place, roundi(due_day)]
		Kind.BASING:
			return "Build a forward shipyard at %s" % place
		Kind.UPRISING:
			return UPRISING_TEXT[tone] % place
		Kind.LOST_COLONY:
			return LOST_TEXT[tone] % place
		Kind.RETAKE:
			return "Retake %s from %s" % [place, sim.rivals.by_id(rival_id).name]
		Kind.TAKE_COLONY:
			return "Take %s%s from %s" % [place, " and its iridium" if sim.stars[star].known_rich_belt() else "",
					sim.rivals.by_id(rival_id).name]
		Kind.FUEL_MINE:
			return "Open a mine on a belt rich in iridium"
		Kind.FUEL_DEPOT:
			return "Build a fuel depot at %s or next to it" % place
		Kind.FUEL_RESERVE:
			return "Hold a year's iridium in reserve at Sol: %d at the review" % goal
	return "Restore calm at %s" % place


## What it takes, where the wording leaves that open, or "".
func needs_text() -> String:
	if kind == Kind.RETAKE:
		return "Select frigates, then the system, and press Retake"
	if kind == Kind.TAKE_COLONY:
		return "Send frigates to attack it, then troop transports to land"
	if kind == Kind.FUEL_MINE:
		return "Send a colony ship to settle the belt itself"
	if kind == Kind.FUEL_DEPOT:
		return "Select the system and press Build a fuel depot here"
	if kind == Kind.LOST_COLONY:
		return "Select the system to choose how"
	return "Takes a survey ship, or a frigate sent to investigate" if kind in [Kind.SURVEY_COUNT, Kind.SURVEY_STAR] else ""


## How it is going, in a few words.
func progress_text(sim: Simulation) -> String:
	if state == State.MET:
		return "Done"
	if state == State.FAILED:
		return "Refused" if refused else "Failed"
	var done := _tally(sim) - baseline
	match kind:
		Kind.SURVEY_COUNT, Kind.FRIGATES:
			return "%d of %d" % [done, goal]
		Kind.FRONTIER, Kind.WATCH, Kind.SHOW_FLAG:
			return "%d of %d days" % [done, goal]
		Kind.DELIVER:
			return "%.1f of %d" % [done, goal]
		Kind.SAFE_SHIPPING:
			return "%d lost so far" % done
		Kind.FUEL_RESERVE:
			return "%d of %d in store" % [maxf(0.0, done), goal]
		Kind.FUEL_DEPOT:
			for place in depot_places(sim):
				var depot := sim.depots.at(place)
				if depot:
					return "Being built, ready about Day %d" % depot.ready_day
				if sim.depots.builder(sim, place):
					return "The parts are on their way"
			return "Not begun"
		Kind.GROW:
			return "%s of %s people" % [
					Colony.people_text(done), Colony.people_text(Colony.STAGE_POPULATION[int(goal)])]
		Kind.CALM:
			return "Unrest is still high"
		Kind.UPRISING:
			return "The port is shut"
		Kind.DRILL:
			return "%d of %d days" % [days_done, goal]
		Kind.READINESS:
			return "%d of %d reports" % [in_a_row, READINESS_REPORTS]
		Kind.RED_LINE:
			return "The line holds" if drawn else "No line yet"
		Kind.BASING:
			var yard: Economy.Shipyard = sim.economy.shipyards.get(star)
			return "Being built, ready about Day %d" % yard.ready_day if yard else "Not begun"
	return "Not yet"


## Whether it is done bit by bit, so that a bar can show how far along it is.
func is_counted() -> bool:
	return kind in [Kind.SURVEY_COUNT, Kind.FRIGATES, Kind.DELIVER, Kind.FRONTIER, Kind.WATCH, Kind.SHOW_FLAG,
			Kind.GROW, Kind.DRILL, Kind.READINESS, Kind.FUEL_RESERVE]


## How many separate things it asks for, or 1 if it is measured in days, materials or people.
func steps() -> int:
	match kind:
		Kind.SURVEY_COUNT, Kind.FRIGATES:
			return maxi(1, roundi(goal))
		Kind.READINESS:
			return READINESS_REPORTS
	return 1


## From 0 to 1.
func progress(sim: Simulation) -> float:
	if state == State.MET:
		return 1.0
	match kind:
		Kind.SURVEY_COUNT, Kind.FRIGATES, Kind.DELIVER, Kind.FRONTIER, Kind.WATCH, Kind.SHOW_FLAG, Kind.FUEL_RESERVE:
			return clampf((_tally(sim) - baseline) / goal, 0.0, 1.0)
		Kind.GROW:
			return clampf(_tally(sim) / Colony.STAGE_POPULATION[int(goal)], 0.0, 1.0)
		Kind.DRILL:
			return clampf(days_done / goal, 0.0, 1.0)
		Kind.READINESS:
			return float(in_a_row) / READINESS_REPORTS
		Kind.RED_LINE:
			return 0.5 if drawn else 0.0
	return 0.0


## Looks at the latest news and settles the matter if it can. At the deadline it
## always does.
func check(sim: Simulation, at_deadline: bool) -> void:
	if state != State.OPEN:
		return
	_settle(sim, at_deadline)
	if state != State.OPEN:
		settled = sim.now


func _settle(sim: Simulation, at_deadline: bool) -> void:
	match kind:
		Kind.FLEET_REVIEW:
			# Sol sees its own orbit: no courier needed.
			if sim.now >= due_day:
				state = State.MET if frigates_at_sol(sim) >= goal else State.FAILED
			elif at_deadline:
				state = State.FAILED
			return
		Kind.READINESS:
			if sim.readiness.misreports(issued, sim.now) > 0:
				state = State.FAILED
			elif in_a_row >= READINESS_REPORTS:
				state = State.MET
			elif at_deadline:
				state = State.FAILED
			return
		Kind.RED_LINE:
			var cred := sim.credibility
			var line := cred.line_at(star)
			if line:
				drawn = true
			if drawn and line == null:
				state = State.FAILED
			elif not drawn and sim.now > due_day:
				state = State.FAILED
			elif cred.crossings.any(func(c: Credibility.Crossing) -> bool:
					return c.star == star and c.failed and c.heard >= issued):
				state = State.FAILED
			elif at_deadline:
				state = State.MET if drawn else State.FAILED
			return
	var done := _tally(sim) - baseline
	if kind == Kind.SAFE_SHIPPING:
		if done > goal:
			state = State.FAILED
		elif at_deadline:
			state = State.MET
		return
	# A reserve is counted at the review: what is in store before then may be spent.
	var met := done >= goal and (kind != Kind.FUEL_RESERVE or at_deadline)
	if kind == Kind.GROW:
		var colony := _colony(sim)
		met = colony != null and colony.last_known(sim.now).stage >= int(goal)
	if met:
		state = State.MET
	elif at_deadline:
		state = State.FAILED


# The number this mandate is about, as far as headquarters knows.
func _tally(sim: Simulation) -> float:
	var economy := sim.economy
	match kind:
		Kind.SURVEY_COUNT:
			return sim.stars.filter(func(s: StarSystem) -> bool: return s.survey_known).size()
		Kind.SURVEY_STAR:
			return float(sim.stars[star].survey_known)
		Kind.SETTLE_WORLD:
			return economy.known_colonies(sim.now).filter(
					func(c: Colony) -> bool: return c.body.world != "none").size()
		Kind.SETTLE_RICH:
			return economy.known_colonies(sim.now).filter(
					func(c: Colony) -> bool: return c.body.resources == "exotic").size()
		Kind.SETTLE_STAR, Kind.RETAKE, Kind.TAKE_COLONY:
			return float(sim.stars[star].outpost_known)
		Kind.GROW:
			var growing := _colony(sim)
			return growing.last_known(sim.now).population if growing else 0.0
		Kind.DELIVER:
			return economy.total_delivered
		Kind.GUARD:
			return float(is_guarded(sim, star))
		Kind.SAFE_SHIPPING:
			return economy.raids_heard(issued, sim.now)
		Kind.FRIGATES:
			return own_frigates(sim)
		Kind.ENVOY_SHIP:
			return envoy_ships(sim)
		Kind.DESTROY_CLAN:
			return sim.combat.clans_beaten(0.0, INF)
		Kind.FRONTIER, Kind.WATCH, Kind.SHOW_FLAG, Kind.DRILL:
			return days_done
		Kind.BASING:
			return 1.0 if economy.known_shipyard(sim, star) else 0.0
		Kind.FUEL_MINE:
			return Fuel.known_mines(sim)
		Kind.FUEL_DEPOT:
			return float(depot_places(sim).any(func(place: int) -> bool: return sim.depots.known_open(sim, place) != null))
		Kind.FUEL_RESERVE:
			return sim.fuel.iridium
		Kind.LOST_COLONY:
			# Ours by any means will do, and for those who want them won over, a pact is enough.
			var lost := sim.lost_colonies.known_at(star)
			return float(sim.stars[star].outpost_known or (lost != null and lost.pact_heard >= 0.0
					and sponsor() == Councillor.Faction.DOVES))
		Kind.UPRISING:
			return float(sim.economy.colony_at(star) != null and sim.uprisings.known_at(sim, star) == null)
		Kind.CALM:
			var restless := _colony(sim)
			return 1.0 if restless and restless.last_known(sim.now).unrest < 10.0 else 0.0
	return 0.0


## Where a depot would answer a mandate for one: the system named, and those next to it.
func depot_places(sim: Simulation) -> Array[int]:
	var result: Array[int] = [star]
	result.append_array(sim.lanes[star])
	return result


## Counts days toward a mandate measured in days, by what headquarters knows.
func tick(sim: Simulation, days: float) -> void:
	match kind:
		Kind.FRONTIER:
			# A frigate in orbit at the colony or one jump from it. One at home doesn't count.
			var near := sim.count_hops([star])
			for ship in sim.ships:
				if ship.role == "frigate" and not ship.laid_up and not ship.gone:
					var state := sim.last_known(ship).state
					if not state.is_jumping() and state.star != 0 and near[state.star] <= FRONTIER_JUMPS:
						days_done += days
						return
		Kind.WATCH:
			var rival := sim.rivals.by_id(rival_id)
			if rival and Intel.watching(sim, rival):
				days_done += days
		Kind.DRILL:
			_tick_drill(sim, days)
		Kind.SHOW_FLAG:
			# A frigate in orbit at the claimed system itself.
			for ship in sim.ships:
				if ship.role == "frigate" and not ship.laid_up and not ship.gone:
					var state := sim.last_known(ship).state
					if not state.is_jumping() and state.star == star:
						days_done += days
						return


# Days count while the same frigates are formed together at the level wanted, as headquarters
# ordered them. The first such formation found is the one drilled. A ship lost drops out; one
# that leaves the formation, or a formation that breaks up, starts the count again.
func _tick_drill(sim: Simulation, days: float) -> void:
	members = members.filter(func(id: int) -> bool: return not sim.ships[id].gone)
	var units: Array[Combat.Unit] = []
	for ship in sim.ships:
		if ship.role == "frigate" and not ship.gone and ship.ordered_leader < 0:
			for unit in Combat.formation(sim, ship, true).formal_units():
				if unit.level == level:
					units.append(unit)
	if not members.is_empty():
		for unit in units:
			var ids := unit.ships.map(func(s: Ship) -> int: return s.id)
			if members.all(func(id: int) -> bool: return ids.has(id)):
				days_done += days
				return
		# Still together after a loss, but too few to count: the clock waits.
		var together := false
		for ship in sim.ships:
			if ship.role == "frigate" and not ship.gone and ship.ordered_leader < 0:
				var ids := Combat.known_squadron(sim, ship).map(func(s: Ship) -> int: return s.id)
				if members.all(func(id: int) -> bool: return ids.has(id)):
					together = true
		if together and members.size() < Combat.SQUADRON_SIZE * (1 if level == Combat.Level.SQUADRON else Combat.GROUP_SIZE):
			return
		members.clear()
		days_done = 0.0
	if not units.is_empty():
		members.assign(units[0].ships.map(func(s: Ship) -> int: return s.id))
		days_done += days


## Frigates in orbit at Sol, not laid up.
static func frigates_at_sol(sim: Simulation) -> int:
	return sim.ships.filter(func(s: Ship) -> bool:
		return s.role == "frigate" and s.alive and not s.laid_up and sim.economy.system_of(s, sim.now) == 0).size()


## A readiness mandate counts an approved report: every frigate in service rated well enough,
## by what the Admiral reported, or the count starts again. A ship in the yard doesn't count.
func count_report(sim: Simulation, report: Readiness.Report) -> void:
	if kind != Kind.READINESS or state != State.OPEN:
		return
	var good := true
	for entry in report.entries:
		if entry.is_formation():
			continue
		var ship := sim.ships[entry.ship]
		if ship.role != "frigate" or ship.laid_up or ship.gone:
			continue
		var rating := entry.reported if entry.reported > 0 else entry.staff_overall()
		if rating != Readiness.IN_YARD and (rating <= 0 or rating > READINESS_RATING):
			good = false
	in_a_row = in_a_row + 1 if good else 0


func _colony(sim: Simulation) -> Colony:
	var colony := sim.economy.colony_at(star)
	return colony if colony and colony.is_known(sim.now) else null


## Frigates in service.
static func envoy_ships(sim: Simulation) -> int:
	return sim.ships.filter(func(s: Ship) -> bool: return s.role == "envoy" and not s.laid_up and not s.gone).size()


## Those on loan from the reserve don't count toward a bigger fleet.
static func own_frigates(sim: Simulation) -> int:
	return sim.ships.filter(func(s: Ship) -> bool: return s.role == "frigate" and not s.laid_up and not s.gone and not s.reserve).size()


static func frigates(sim: Simulation) -> int:
	return sim.ships.filter(func(s: Ship) -> bool: return s.role == "frigate" and not s.laid_up and not s.gone).size()


## Has headquarters heard that a frigate is standing guard in a system, or two corvettes? One ship can be
## left out, to see if it would be missed.
static func is_guarded(sim: Simulation, star_id: int, except: Ship = null) -> bool:
	if sim.corvettes.known_guard(sim, star_id).size() >= Corvettes.PAIR:
		return true
	for ship in sim.ships:
		if ship != except and ship.role == "frigate" and not ship.laid_up and not ship.gone and ship.ordered_duty == null and not ship.ordered_hunting:
			var state := sim.last_known(ship).state
			if (not state.is_jumping() and state.star == star_id
					and (ship.ordered_star < 0 or ship.ordered_star == star_id)):
				return true
	return false
