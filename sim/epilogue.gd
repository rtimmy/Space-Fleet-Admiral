class_name Epilogue
extends RefCounted
## What the player leaves behind when the term ends or the office is abolished: how it ended, what
## the state has become and why, and what comes after. Every line is taken from the game itself.

enum Heading { ABOLISHED, CLOUD, HONOR, HANDS_OVER }

const HEADINGS: Array[String] = ["The office is abolished", "Leaves under a cloud", "Leaves with honor", "Hands over the fleet"]
const HONOR := 60.0
const CLOUD := 25.0
## An alignment this near another regime will cross into it.
const NEAR := 10.0
const LONG_TREATY := 3.0 * Economy.YEAR
const MOST_UNKNOWN := 4
const MOST_AFTER := 2

## The opening for each heading, by regime from Force to Diplomacy.
const OPENINGS := [
	["The council has no more use for an Admiral. {admiral} is not seen again.",
		"{admiral} is dismissed, and the office is struck from the lists by decree.",
		"{admiral} is removed, and the council votes to have no more Admirals.",
		"{admiral} is removed. After a long debate the council closes the office.",
		"The council thanks {admiral} and closes the office. The vote is unanimous."],
	["{admiral} leaves by a side door. The parade is for someone else.",
		"{admiral} hands over the fleet to an empty hall.",
		"{admiral} hands over the fleet, and the council does not thank them.",
		"{admiral} hands over the fleet after a long and unhappy hearing.",
		"{admiral} hands over the fleet. The council's letter is short and sad."],
	["{admiral} hands over the fleet before a parade that takes all day to pass.",
		"{admiral} hands over the fleet to massed bands, and a street is named after them.",
		"{admiral} hands over the fleet, and the council stands to applaud.",
		"{admiral} hands over the fleet at a dinner where every colony has a seat.",
		"{admiral} hands over the fleet. The council's letter of thanks is signed by every member."],
	["{admiral} hands over the fleet, salutes, and is dismissed.",
		"{admiral} hands over the fleet. The ceremony is short and on time.",
		"{admiral} hands over the fleet, and the council moves to the next item.",
		"{admiral} hands over the fleet, with a list of things still to be done.",
		"{admiral} hands over the fleet after tea with the council."],
]

## What moved the state, by RegimeDrift's name for it: said once, and said of several.
const CAUSES := {
	"held talks": ["Your envoys sat down to talk with a rival", "Your envoys held {n} rounds of talks"],
	"made peace": ["You made peace with an enemy", "You ended {n} wars by treaty"],
	"signed a treaty": ["You signed a treaty", "You signed {n} treaties"],
	"recognized claims": ["You recognized a rival's claims", "You recognized rivals' claims in {n} treaties"],
	"violated the treaty": ["The fleet was caught breaking a treaty", "The fleet was caught in {n} breaches of treaty"],
	"broke the treaty": ["The fleet's breaches ended a treaty", "The fleet's breaches ended {n} treaties"],
	"kept the treaty": ["You kept a treaty for a year", "You kept your treaties, for {n} years in all"],
	"recognized a colony that broke away": ["You recognized a colony that broke away", "You recognized {n} colonies that broke away"],
	"refused to recognize a colony that broke away": ["You refused to recognize a colony that broke away",
		"You refused to recognize {n} colonies that broke away"],
	"occupied a lost colony": ["You took a lost colony from its people", "You took {n} lost colonies from their people"],
	"sent aid to a lost colony": ["You sent aid to a lost colony", "You sent {n} loads of aid to lost colonies"],
	"made a pact": ["You made a pact with a lost colony", "You made {n} pacts with lost colonies"],
	"won over a lost colony": ["A lost colony chose to join you", "You won over {n} lost colonies"],
	"refused a Hawk order": ["You refused an order from the Hawks", "You refused {n} orders from the Hawks"],
	"refused a Dove order": ["You refused an order from the Doves", "You refused {n} orders from the Doves"],
	"fought to win back a colony": ["You fought to win back a colony", "You fought {n} actions to win back colonies"],
	"attacked a rival against the council's will": ["You attacked a rival against the council's will",
		"You made {n} attacks against the council's will"],
	"took a world": ["You took a world from a rival", "You took {n} worlds from rivals"],
	"gave a world back": ["You gave a rival its world back", "You gave {n} worlds back to rivals"],
	"sent frigates": ["You sent frigates into a rival's space", "You made {n} incursions into rivals' space"],
	"fired first": ["Your frigates fired first on a rival", "Your frigates fired first in {n} clashes"],
	"gave a colony a charter": ["You gave a colony a charter", "You gave {n} charters to colonies"],
	"crushed an uprising": ["You crushed an uprising", "You crushed {n} uprisings"],
	"went to war": ["The council voted for a war", "The council voted for {n} wars"],
	"chose open war": ["The council chose open war", "The council chose open war {n} times"],
	"attacked a home": ["The fleet attacked a rival's home", "The fleet attacked rivals' homes in {n} wars"],
	"took a colony": ["You took a colony from a beaten rival", "You took {n} colonies from beaten rivals"],
	"turned down peace": ["You spoke against a peace, and the war went on", "You spoke against peace {n} times, and the wars went on"],
	"made an armistice": ["You ended a war with an armistice", "You ended {n} wars with armistices"],
	"voted down war": ["The council voted down a war", "The council voted down {n} wars"],
	"showed the flag": ["Your frigates showed the flag in a rival's claims", "Your frigates showed the flag on {n} occasions"],
}
const NUMBERS: Array[String] = ["no", "one", "two", "three", "four", "five", "six", "seven", "eight", "nine", "ten", "eleven", "twelve"]
## By Rival.Intention: what it was really after.
const WANTED: Array[String] = ["It wanted room to grow", "It was waiting for you to look weak", "It was only afraid of you",
	"It wanted your worlds"]
## How the next twenty years go, by regime.
const AFTER: Array[String] = [
	"The Hegemony doesn't hold elections again. Its borders are quiet, and nobody asks why.",
	"The Directorate keeps the peace in its own way, with a fleet that is always a little larger than last year's.",
	"The Republic argues, votes and carries on. The next Admiral finds your notes and keeps some of them.",
	"The Commonwealth grows by asking first. It takes longer, and most of what it builds stays built.",
	"The Concord opens its archives and its borders. Schoolchildren learn the names of the envoys before those of the ships.",
]


## One part: its title, and its lines.
class Part:
	var title := ""
	var lines: Array[String] = []


var heading := Heading.HANDS_OVER
var opening := ""
var parts: Array[Part] = []


static func write(sim: Simulation) -> Epilogue:
	var result := Epilogue.new()
	var gov := sim.government
	var record := sim.chronicle
	var who := gov.title() + " " + gov.admiral
	# Someone who took over at the last review has nothing to answer for.
	var dismissed := (gov.ending == "" and not record.admirals.is_empty() and record.admirals[-1].until >= roundf(sim.now)
			and record.admirals[-1].left == Chronicle.Left.REMOVED)
	if dismissed:
		who = record.admirals[-1].title + " " + record.admirals[-1].name
	if gov.ending:
		result.heading = Heading.ABOLISHED
	elif dismissed or gov.confidence < CLOUD or sim.economy.condition == Economy.Condition.CRISIS:
		result.heading = Heading.CLOUD
	elif gov.confidence >= HONOR:
		result.heading = Heading.HONOR
	result.opening = OPENINGS[result.heading][gov.regime()].format({"admiral": who})
	result._add("The state", _state(sim) + _tired(sim))
	result._add("What made it so", _causes(sim))
	result._add("The worlds", _worlds(sim))
	result._add("The neighbors", _neighbors(sim))
	result._add("The Admirals", _admirals(sim))
	result._add("The years", _years(sim))
	result._add("What you never knew", _unknown(sim))
	result._add("After", _after(sim))
	return result


func _add(title: String, lines: Array[String]) -> void:
	if lines.is_empty():
		return
	var part := Part.new()
	part.title = title
	part.lines = lines
	parts.append(part)


func part(title: String) -> Part:
	for it in parts:
		if it.title == title:
			return it
	return null


func text() -> String:
	var result := HEADINGS[heading] + "\n" + opening
	for it in parts:
		result += "\n\n" + it.title + "\n" + "\n".join(it.lines)
	return result


# ---------- The state ----------

static func _state(sim: Simulation) -> Array[String]:
	var gov := sim.government
	var crossings := gov.drift.crossings
	var first := RegimeDrift.government_name(sim.starting_regime)
	if crossings.is_empty():
		var moved := gov.alignment - Government.REGIME_ALIGNMENTS[sim.starting_regime]
		return ["It began as %s, and it is one still.%s" % [first, "" if absf(moved) < 5.0 else
				" But it leans further toward %s than it did." % ("Diplomacy" if moved > 0.0 else "Force")]]
	var steps: Array[String] = []
	for crossing: Array in crossings:
		steps.append("%s in Year %d" % [RegimeDrift.government_name(crossing[2]), Chronicle.year_of(crossing[0])])
	return ["It began as %s. It became %s." % [first, ", then ".join(steps)]]


static func _tired(sim: Simulation) -> Array[String]:
	if sim.weariness.stage != Weariness.Stage.EXHAUSTED:
		return []
	return ["Sol was worn out by war when the term ended%s." % (", after " + sim.weariness.because() if sim.weariness.because() else "")]


# The two causes that moved it most the way it went, and the largest that pulled the other way.
static func _causes(sim: Simulation) -> Array[String]:
	var totals := sim.government.drift.totals
	var moved := sim.government.alignment - Government.REGIME_ALIGNMENTS[sim.starting_regime]
	var names := totals.keys()
	names.sort_custom(func(a: String, b: String) -> bool:
		return absf(totals[a]) > absf(totals[b]) if absf(totals[a]) != absf(totals[b]) else a < b)
	var along: Array[String] = []
	var against := ""
	for cause: String in names:
		if totals[cause] * moved > 0.0:
			if along.size() < 2:
				along.append(_said(sim, cause))
		elif against == "" and totals[cause] != 0.0:
			against = _said(sim, cause)
	var result: Array[String] = []
	if along.is_empty() and against == "":
		result.append("Little the fleet did changed how it was governed.")
	if not along.is_empty():
		result.append(". ".join(along) + ".")
	if against:
		result.append("Against that: %s." % (against.left(1).to_lower() + against.substr(1)))
	return result


static func _said(sim: Simulation, cause: String) -> String:
	var count: int = sim.government.drift.counts.get(cause, 0)
	var said: Array = CAUSES.get(cause, [cause.left(1).to_upper() + cause.substr(1)])
	# A game saved before there was a record has a total for each cause but no full count.
	if sim.chronicle.began > 0.0:
		return said[-1].format({"n": "some"})
	return said[0] if count == 1 else said[-1].format({"n": _number(count)})


static func _number(count: int) -> String:
	return NUMBERS[count] if count < NUMBERS.size() else str(count)


# ---------- What it holds, and who is next to it ----------

static func _worlds(sim: Simulation) -> Array[String]:
	var ours := sim.economy.known_colonies(sim.now)
	var result: Array[String] = []
	if ours.is_empty():
		result.append("No colony flies the flag of Sol.")
	else:
		var people := 0.0
		var largest := ours[0]
		for colony in ours:
			var count := colony.last_known(sim.now).population
			people += count
			if count > largest.last_known(sim.now).population:
				largest = colony
		result.append("%s, with %s people.%s" % ["One colony, " + largest.name if ours.size() == 1 else
				_number(ours.size()).capitalize() + " colonies", Colony.people_text(people),
				"" if ours.size() == 1 else " The largest is %s." % largest.name])
	var gone: Array[String] = []
	for event in sim.chronicle.events:
		if (event.kind == Chronicle.Kind.COLONY and event.place and not gone.has(event.place)
				and not ours.any(func(c: Colony) -> bool: return c.name == event.place)):
			gone.append(event.place)
	if not gone.is_empty():
		result.append("Lost along the way: %s." % _joined(gone))
	if sim.lost_colonies:
		for lost in sim.lost_colonies.list:
			if lost.heard < 0.0:
				continue
			var known := lost.fate if lost.over else LostColonies.Fate.NONE
			match known:
				LostColonies.Fate.OCCUPIED:
					result.append("%s was taken by force." % lost.name)
				LostColonies.Fate.JOINED:
					result.append("%s joined of its own accord." % lost.name)
				LostColonies.Fate.TAKEN:
					result.append("%s was taken by a rival." % lost.name)
				_:
					result.append("%s %s." % [lost.name, "is bound to Sol by a pact" if lost.pact_heard >= 0.0 else "still lives on its own"])
	return result


static func _neighbors(sim: Simulation) -> Array[String]:
	var at_war: Array[String] = []
	var bound: Array[String] = []
	var truce: Array[String] = []
	var trust: Array = [[], [], [], []]
	for rival in sim.rivals.list:
		if rival.at_war:
			at_war.append(rival.name)
		elif _treaty(sim, rival):
			bound.append(rival.name)
		elif sim.war.armistice_with(rival):
			truce.append(rival.name)
		else:
			trust[Rival.trust_band(rival.trust)].append(rival.name)
	var result: Array[String] = []
	if not at_war.is_empty():
		result.append("At war with %s." % _joined(at_war))
	if not truce.is_empty():
		result.append("Under an armistice with %s." % _joined(truce))
	if not bound.is_empty():
		result.append("Under a treaty with %s." % _joined(bound))
	for band in trust.size():
		if not trust[band].is_empty():
			var names: Array[String] = []
			names.assign(trust[band])
			result.append("%s %s %s." % [Rivals._capitalized(_joined(names)), "is" if names.size() == 1 else "are",
					Rival.TRUST_WORDS[band] + (" of Sol" if band < 2 else " toward Sol" if band == 2 else "")])
	return result


# The treaty in force with a rival that headquarters has heard of.
static func _treaty(sim: Simulation, rival: Rival) -> Diplomacy.Treaty:
	var treaty := sim.diplomacy.treaty_with(rival)
	return treaty if treaty and treaty.heard >= 0.0 else null


static func _joined(names: Array[String]) -> String:
	if names.size() < 2:
		return "".join(names)
	return ", ".join(names.slice(0, -1)) + " and " + names[-1]


# ---------- Who served, and what happened ----------

static func _admirals(sim: Simulation) -> Array[String]:
	var record := sim.chronicle
	var result: Array[String] = []
	if record.began > 0.0:
		result.append("Any before Day %d are not on record." % roundi(record.began))
	for service in record.admirals:
		result.append(_service(sim, service.title + " " + service.name, service.since, service.until,
				"removed" if service.left == Chronicle.Left.REMOVED else "retired with honor"))
	if sim.government.ending == "" and record.since < roundf(sim.now):
		result.append(_service(sim, sim.government.title() + " " + sim.government.admiral, record.since, roundf(sim.now), "served to the end"))
	return result


static func _service(sim: Simulation, who: String, since: float, until: float, how: String) -> String:
	var first := Chronicle.year_of(since + 1.0)
	var last := Chronicle.year_of(until)
	var total := 0
	var count := 0
	for review in sim.government.reviews:
		var day := review.year * Economy.YEAR
		if day > since and day <= until:
			total += review.grade
			count += 1
	return "%s, %s%s, %s." % [who, "Year %d" % first if first >= last else "Years %d to %d" % [first, last],
			", average grade " + Review.GRADES[roundi(float(total) / count)] if count else "", how]


static func _years(sim: Simulation) -> Array[String]:
	var result: Array[String] = []
	for event in sim.chronicle.chosen():
		var said := event.text
		if event.star >= 0 and sim.economy.colony_at(event.star):
			said = Chronicle.FIRST_COLONY % sim.economy.colony_at(event.star).name
		result.append("Year %d. %s" % [Chronicle.year_of(event.day), said])
	return result


# ---------- What headquarters had wrong ----------

static func _unknown(sim: Simulation) -> Array[String]:
	var result: Array[String] = []
	for rival in sim.rivals.list:
		if sim.overtures.was_close(sim, rival):
			result.append("%s was close to asking for peace." % Rivals._capitalized(rival.name))
			break
	if not sim.intel.assessments.is_empty():
		for estimate in sim.intel.assessments[-1].estimates:
			var rival := estimate.rival
			# Wrong when it was written, and still wrong.
			if estimate.intention >= 0 and estimate.intention != estimate.truth and rival.intention == estimate.truth and result.size() < 2:
				result.append("Your staff called %s %s. %s." % [rival.name, Rival.INTENTION_NAMES[estimate.intention], WANTED[rival.intention]])
	var secret := sim.readiness.never_found_out()
	if secret:
		result.append("Nobody found out that %s." % secret)
	if sim.lost_colonies:
		for lost in sim.lost_colonies.list:
			if lost.heard < 0.0:
				result.append(("At %s, %s people of the Rush %s. You never heard of them.") % [sim.stars[lost.star].name,
						Colony.people_text(lost.people), "were taken by a rival" if lost.fate == LostColonies.Fate.TAKEN else "are still waiting for a ship"])
				break
	var coming := sim.news_to_come()
	if coming:
		result.append("Still on its way when the term ended: “%s”" % coming)
	return result.slice(0, MOST_UNKNOWN)


# ---------- The next twenty years ----------

static func _after(sim: Simulation) -> Array[String]:
	var gov := sim.government
	var regime := gov.regime()
	var result: Array[String] = []
	if gov.ending:
		result.append("The fleet goes to an officer the Hawks have picked, who sends no reports." if regime < Government.Regime.REPUBLIC
				else "A committee runs the fleet, and meets when it can." if regime > Government.Regime.REPUBLIC
				else "The council runs the fleet itself, and learns how old the news always is.")
	result.append(AFTER[regime])
	var more: Array[String] = []
	var ours := sim.economy.known_colonies(sim.now)
	var leaving: Colony
	for colony in ours:
		if colony.loyalty < 25.0:
			leaving = colony
			more.append("%s leaves within a few years, and few on Sol are surprised." % colony.name)
			break
	for colony in ours:
		if colony.occupied > -INF and colony != leaving:
			more.append("At %s, children are taught what the fleet did." % colony.name)
			break
	if sim.lost_colonies:
		for lost in sim.lost_colonies.list:
			if lost.over and lost.fate == LostColonies.Fate.JOINED or not lost.over and lost.pact_heard >= 0.0:
				more.append("Word of how Sol treated %s goes from star to star, and others come forward." % lost.name)
				break
	for rival in sim.rivals.list:
		if rival.at_war:
			more.append("The war with %s outlives those who began it." % rival.name)
			break
	for rival in sim.rivals.list:
		var treaty := _treaty(sim, rival)
		if treaty and sim.now - treaty.heard >= LONG_TREATY:
			more.append("The treaty with %s is renewed, and then renewed again." % rival.name)
			break
	var next := _next_regime(sim)
	if next >= 0:
		more.append("Within a few years it is %s." % RegimeDrift.government_name(next))
	if sim.economy.condition <= Economy.Condition.SHORTAGES:
		more.append("At home the money goes to bread, and ships are laid up.")
	result.append_array(more.slice(0, MOST_AFTER))
	return result


# The regime the state is about to cross into, if it has been moving that way, or -1.
static func _next_regime(sim: Simulation) -> int:
	var gov := sim.government
	var regime := gov.regime()
	var moved := gov.alignment - Government.REGIME_ALIGNMENTS[sim.starting_regime]
	if moved < 0.0 and regime > 0 and gov.alignment - Government.REGIME_FLOORS[regime] <= NEAR:
		return regime - 1
	if moved > 0.0 and regime < Government.Regime.CONCORD and Government.REGIME_FLOORS[regime + 1] - gov.alignment <= NEAR:
		return regime + 1
	return -1
