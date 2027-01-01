class_name Readiness
extends RefCounted
## Quarterly readiness reports. Four times a year headquarters staff draft a report from
## what headquarters knows, the Admiral approves it and briefs the council. The Admiral
## can make the fleet look readier than it is; the council finds out when the news
## contradicts the report. A report never moves Confidence itself: what is found out
## counts at the annual review.

enum Area { PERSONNEL, SUPPLY, EQUIPMENT, TRAINING }
enum Problem { REPAIRS, STALLED, TORPEDOES, NO_CAPTAIN, UNGUARDED, FRIGATES, UNTRAINED, DRY, NO_DEPOT, DEUTERIUM, IRIDIUM }
enum Kept { OPEN, MET, MISSED }

const AREA_NAMES: Array[String] = ["Personnel", "Supply", "Equipment", "Training"]
## Ratings run from C1 (fully ready) to C4 (not ready). C5 is a ship in a yard or laid
## up, and 0 means headquarters hasn't heard for too long to say.
const UNKNOWN := 0
const IN_YARD := 5
const RATING_NAMES: Array[String] = [
	"Unknown", "Fully ready", "Mostly ready", "Partly ready", "Not ready", "In the yard or laid up",
]
## Days of the year on which a report is drafted. The fourth comes with the annual review.
const QUARTER_DAYS: Array[int] = [91, 182, 273]
## A rating older than this is stale, and older still it is unknown.
const STALE_DAYS := 90.0
const UNKNOWN_DAYS := 180.0
## How long after a report news can show it was wrong.
const WATCH_DAYS := 90.0
## A post with a frigate on guard should have fuel within fewer jumps than this.
const FUEL_GAP := 3
## What a misreport found out costs with each councillor, and with a Hardliner.
const COUNCIL_FEELING := 3.0
const HARDLINER_FEELING := 6.0
## What overruling a captain's own rating costs with that captain.
const OVERRULE_FEELING := 5.0
## Points off the annual review for each misreport found out, and the most in a year.
const MISREPORT_POINTS := 5.0
const MISREPORT_LIMIT := 15.0
## Points at the annual review for each fix delivered by its due date, and the most in a year.
const KEPT_POINTS := 2.0
const KEPT_LIMIT := 8.0
## Points off for each fix not delivered by its due date, and the most in a year.
## Industrialists mind it twice as much.
const BROKEN_POINTS := 3.0
const BROKEN_LIMIT := 12.0
## How a councillor leans on a request for funds: for it above 0. Every request starts
## with this much in its favor, since it is backed by a reported problem.
const REQUEST_BASE := 5.0
## Each point of relationship above or below neutral moves the lean this much.
const REQUEST_LIKING := 0.5
const HAWK_LEAN := 15.0
## Doves lean toward fixes that protect colonies and crews.
const DOVE_LEAN := 10.0
## Industrialists lean against anything, and more against what costs more.
const INDUSTRIALIST_LEAN := 5.0
const INDUSTRIALIST_PER_COST := 4.0
const HARDLINER_LEAN := 5.0
## Each misreport found out in the last year, and each request already granted this year,
## counts against a new one.
const DOUBT_LEAN := 10.0
const GRANTED_LEAN := 3.0
## Days the staff allow for news of a fix to reach headquarters, beyond the courier's own time.
const NEWS_MARGIN := 5.0
## Damage kills this share of the crew for the share of the hull lost.
const CASUALTY_SHARE := 0.5
## Frigates sailing together make a squadron from this many on. Fewer are a section,
## rated ship by ship.
const SQUADRON_SIZE := Combat.SQUADRON_SIZE
## A squadron led by a captain of lower rank is no better than C2 in personnel.
const LEADER_RANK := Combat.SQUADRON_RANK
# How the cause of damage begins.
const DAMAGED := "It was damaged "
## Days of true ratings kept for each ship, so a captain's rating can be as of their last report.
const HISTORY_DAYS := 400
## How a captain explains a change in the area that moved most, made worse or better, when the ship
## has really changed. Damage they put down to what caused it, if headquarters has heard.
const LOWERED_BECAUSE: Array[String] = [
	"I'm not the right officer for this ship", "Our stores are running low", "We have taken damage", "The crew needs drill",
]
const RAISED_BECAUSE: Array[String] = [
	"The command has settled", "Our stores are full again", "The repairs are done", "Drill is paying off",
]
## The same when nothing has changed but their opinion.
const DOUBTS: Array[String] = [
	"Nothing has happened, but I have doubts about my command", "We have all we need, but I'd like more in reserve",
	"There's no damage to report, but I'd like the equipment looked over", "Nothing has happened, but I expect more from the crew at drill",
]
const SECOND_THOUGHTS: Array[String] = [
	"Nothing has changed, but I'm surer of my command", "On reflection, our stores are enough",
	"On reflection, the equipment is sound", "On reflection, the crew is well enough drilled",
]


## A ship's rating in each area, from 1 to 4. An area that doesn't apply to the ship is 0.
class Rating:
	var areas := PackedInt32Array([0, 0, 0, 0])
	var in_yard := false

	func overall() -> int:
		if in_yard:
			return IN_YARD
		var worst := 1
		for value in areas:
			worst = maxi(worst, value)
		return worst

	func copy() -> Rating:
		var other := Rating.new()
		other.areas = areas.duplicate()
		other.in_yard = in_yard
		return other

	func text() -> String:
		var parts: Array[String] = []
		for area in AREA_NAMES.size():
			if areas[area] > 0:
				parts.append("%s %d" % [AREA_NAMES[area].left(1), areas[area]])
		return " · ".join(parts)


## One force element in a report: a ship, or a squadron, group or fleet listed just above
## what it is made of.
class Entry:
	## The ship, or the ship that leads the formation.
	var ship: int
	## 0 for a ship, otherwise the formation's Combat.Level.
	var level := 0
	## How many formations it is listed under.
	var depth := 0
	## A formation's ships, its lead ship first. Empty for a ship.
	var members := PackedInt32Array()
	## A formation's name, such as "Resolute's squadron".
	var name := ""
	## The staff's rating, from what headquarters knows.
	var staff: Rating
	## Days since headquarters last heard from the ship.
	var age := 0.0
	## The captain's own rating and who sent it, or null and -1.
	var captain: Rating
	var captain_id := -1
	## How the captain's rating moved since their last one: down (worse) is positive.
	var change := 0
	## The captain's reason for the change, in their words.
	var reason := ""
	## What the Admiral reports to the council.
	var reported := 0
	## It wasn't below C2 on the last report, and is now.
	var is_new := false

	func staff_overall() -> int:
		return UNKNOWN if age > UNKNOWN_DAYS else staff.overall()

	## What the staff would report: the worse of the two ratings, so approving the draft as
	## written never overrules a captain.
	func drafted() -> int:
		return maxi(staff_overall(), captain.overall()) if captain else staff_overall()

	## Below C2, or not heard from. A ship in the yard is where it should be.
	func is_low() -> bool:
		var rating := drafted()
		return rating != 1 and rating != 2 and staff_overall() != IN_YARD

	## Worth the Admiral's eye: it is low, the captain disagrees with the staff, or the Admiral has changed it.
	func is_exception() -> bool:
		return (is_low() or reported != drafted()
				or captain != null and staff_overall() != IN_YARD and captain.overall() != staff_overall())

	func is_stale() -> bool:
		return age > STALE_DAYS

	func is_formation() -> bool:
		return level > 0


## A readiness problem and what led to it.
class Issue:
	var kind: Problem
	var ship := -1
	var star := -1
	var text: String
	var cause: String
	## It wasn't on the last report.
	var is_new := false
	## The Admiral leaves it out of the report.
	var left_out := false
	## The staff's fix: what to do, how many days until headquarters can hear it is done,
	## and what it costs.
	var fix := ""
	var estimate := 0
	var cost := 0.0
	## Frigates the fleet must have, for a FRIGATES problem.
	var goal := 0
	## The day the Admiral commits to have it fixed by, or 0 for no commitment.
	var due := 0
	## The commitment already made to fix it, from an earlier report, or null.
	var commitment: Commitment
	## The Admiral asks the council for the cost of the fix.
	var ask := false
	## The council's answer to a request for funds for it, made now or on an earlier report, or null.
	var grant: Grant


## Whether two problems are the same one, as listed on different reports.
static func same_problem(kind: Problem, ship: int, star: int, issue: Issue) -> bool:
	var repairs := [Problem.REPAIRS, Problem.STALLED]
	return ((kind == issue.kind or kind in repairs and issue.kind in repairs)
			and ship == issue.ship and star == issue.star)


## The Admiral asked the council for money to fix a problem.
class Grant:
	var kind: Problem
	var ship := -1
	var star := -1
	var fix: String
	var amount: float
	var day: float
	## How each councillor voted, in council order.
	var votes: Array[bool] = []
	var granted := false

	func tally() -> String:
		var yes := votes.count(true)
		return "%d–%d" % [yes, votes.size() - yes]


## A fix the Admiral promised the council. Like a mandate, it is judged only on news
## that has reached headquarters.
class Commitment:
	var kind: Problem
	var ship := -1
	var star := -1
	var goal := 0
	var fix: String
	var made: float
	var due: int
	var state := Kept.OPEN
	## The day it was met or missed.
	var settled := -1.0
	## Why it was missed, or "".
	var why := ""

	func covers(issue: Issue) -> bool:
		return Readiness.same_problem(kind, ship, star, issue)


class Report:
	var year: int
	## 1 to 4.
	var quarter: int
	var day: int
	var entries: Array[Entry] = []
	var issues: Array[Issue] = []
	var support: Array[String] = []
	## Ships destroyed or damaged since the last report, and the crew killed.
	var losses: Array[String] = []
	var crew_killed := 0
	## Commitments open when the report was drafted, or met or missed since the last report.
	var commitments: Array[Commitment] = []
	## For a fourth-quarter report once approved: the council's answer to the annual request.
	var answer: Government.Answer
	var approved := false
	## The staff filed it themselves, since it held nothing new.
	var filed := false

	func title() -> String:
		return "Year %d, Quarter %d" % [year, quarter]

	## How many problems are new since the last report, and ships newly below C2 for any other reason.
	func count_new() -> int:
		var fresh := issues.filter(func(i: Issue) -> bool: return i.is_new)
		return fresh.size() + entries.filter(func(e: Entry) -> bool:
			return e.is_new and not e.is_formation() and not fresh.any(func(i: Issue) -> bool: return i.ship == e.ship)).size()

	## The fleet in a line, such as "11 ships C1 or C2 · 2 below C2 · 1 in the yard or laid up".
	func summary() -> String:
		var ready := 0
		var low := 0
		var in_yard := 0
		for entry in entries:
			if entry.is_formation():
				continue
			if entry.staff_overall() == IN_YARD:
				in_yard += 1
			elif entry.is_low():
				low += 1
			else:
				ready += 1
		var parts: Array[String] = ["%d ship%s C1 or C2" % [ready, "" if ready == 1 else "s"]]
		if low:
			parts.append("%d below C2 or not heard from" % low)
		if in_yard:
			parts.append("%d in the yard or laid up" % in_yard)
		return " · ".join(parts)

	## A ship's own entry.
	func entry_for(ship_id: int) -> Entry:
		for entry in entries:
			if entry.ship == ship_id and not entry.is_formation():
				return entry
		return null

	## The squadron a ship leads, or null.
	func squadron_led_by(ship_id: int) -> Entry:
		return led_by(ship_id, Combat.Level.SQUADRON)

	## The formation of a level that a ship leads, or null.
	func led_by(ship_id: int, level: Combat.Level) -> Entry:
		for entry in entries:
			if entry.ship == ship_id and entry.level == level:
				return entry
		return null


# Something in an approved report that news may yet contradict.
class Watch:
	## Ships whose loss, or forced return, shows the report was wrong.
	var ships := PackedInt32Array()
	## A mandate whose failure would show the report was wrong, and the system it is about.
	var mandate_kinds: Array[Mandate.Kind] = []
	var star := -1
	var since: float
	var until: float
	var what: String


## Oldest first. The last one waits for approval until approved is true.
var reports: Array[Report] = []
## Every fix the Admiral has committed to, oldest first.
var commitments: Array[Commitment] = []
## Every request for funds, oldest first.
var grants: Array[Grant] = []
## Whether the staff file a quarterly report with nothing new in it themselves. The player's
## choice, set by the interface.
var staff_file := false

var _rng: SimRng
# For each ship id, its true ratings by day: [day, personnel, supply, equipment, training, in yard].
var _history := {}
# Each captain's last rating of their ship or squadron, by ship id or "squadron <leader id>":
# [captain id, Rating].
var _captain_last := {}
var _watches: Array[Watch] = []
# Days on which a misreport was found out.
var _misreports: Array[float] = []
# The last thing a report got wrong on purpose that nobody found out in time.
var _secret := ""
# Losses and damage headquarters has heard of: [day, text, crew killed].
var _events: Array[Array] = []
# Why each ship is damaged, as headquarters heard it.
var _causes := {}


func _init(sim: Simulation = null) -> void:
	if sim == null:
		return
	_rng = SimRng.new(sim.seed_value * 31 + 7)


## The report waiting for the Admiral's approval, or null.
func draft() -> Report:
	return reports.back() if not reports.is_empty() and not reports.back().approved else null


## The latest approved report, or null.
func latest() -> Report:
	for i in range(reports.size() - 1, -1, -1):
		if reports[i].approved:
			return reports[i]
	return null


## Misreports found out after one day and up to another.
func misreports(after: float, until: float) -> int:
	return _misreports.filter(func(t: float) -> bool: return t > after and t <= until).size()


static func misreport_points(count: int) -> float:
	return minf(MISREPORT_LIMIT, MISREPORT_POINTS * count)


## Commitments met, or missed, after one day and up to another.
func commitments_settled(state: Kept, after: float, until: float) -> int:
	return commitments.filter(func(c: Commitment) -> bool:
		return c.state == state and c.settled > after and c.settled <= until).size()


static func kept_points(count: int) -> float:
	return minf(KEPT_LIMIT, KEPT_POINTS * count)


static func broken_points(count: int) -> float:
	return minf(BROKEN_LIMIT, BROKEN_POINTS * count)


func run_day(sim: Simulation, day: int) -> void:
	if sim.government.ending:
		return
	_remember(sim, day)
	_check_watches(sim, day)
	_check_commitments(sim, day)
	var in_year := day % Economy.YEAR
	if QUARTER_DAYS.has(in_year) or in_year == 0 and day > 0:
		_draft(sim, day)


# ---------- Ratings ----------

## A ship's readiness. With as_known, as headquarters sees it; otherwise as it really is.
static func rate(sim: Simulation, ship: Ship, as_known: bool) -> Rating:
	var rating := Rating.new()
	rating.in_yard = ship.laid_up or (ship.damage_known if as_known else ship.damaged)
	var captain := sim.roster.captain_of(ship)
	if Officer.ROLE_SKILLS.has(ship.role):
		if captain:
			var fit := captain.fit(ship.role, as_known)
			rating.areas[Area.PERSONNEL] = 1 if fit >= Officer.Fit.GOOD else 2 if fit == Officer.Fit.FAIR else 3
			var skill: int = captain.skills[Officer.ROLE_SKILLS[ship.role][0]]
			rating.areas[Area.TRAINING] = clampi(5 - skill, 1, 4)
		else:
			rating.areas[Area.PERSONNEL] = 4
			rating.areas[Area.TRAINING] = 4
	if ship.role == "frigate":
		var salvos := ship.known_salvos if as_known else ship.salvos
		rating.areas[Area.SUPPLY] = torpedo_rating(salvos)
	if sim.fuel:
		rating.areas[Area.SUPPLY] = maxi(rating.areas[Area.SUPPLY],
				_known_fuel_rating(sim, ship) if as_known else fuel_rating(ship, Fuel.left(ship, sim.now), sim.now))
	var hull := (ship.known_hull if as_known else ship.hull) / ship.full_hull()
	var system_out := (ship.known_drive_hit or ship.known_pdc_hit) if as_known else (ship.drive_hit or ship.pdc_hit)
	rating.areas[Area.EQUIPMENT] = (4 if hull < 0.5 else 3 if hull < 0.7 or system_out
			else 2 if hull < 0.9 else 1)
	return rating


static func torpedo_rating(salvos: int) -> int:
	return 1 if salvos >= 6 else 2 if salvos >= 4 else 3 if salvos >= 2 else 4


## By the crossings left in the tank: half full, a third, enough to reach fuel, or less.
static func fuel_rating(ship: Ship, crossings: float, t := INF) -> int:
	var share := (crossings + Fuel.EPS) / Fuel.tank(ship, t)
	return 1 if share >= 0.5 else 2 if share >= 1.0 / 3.0 else 3 if crossings >= Fuel.RESERVE - Fuel.EPS else 4


static func _known_fuel_rating(sim: Simulation, ship: Ship) -> int:
	return fuel_rating(ship, Fuel.known_left(sim, ship), sim.last_known(ship).time)


## A squadron's rating from its ships'. In each area it is the best rating that at least
## two-thirds of them meet, but never more than one step better than the worst.
static func combine(ratings: Array[Rating]) -> Rating:
	var result := Rating.new()
	for area in AREA_NAMES.size():
		var values: Array[int] = []
		for rating in ratings:
			if rating.areas[area] > 0:
				values.append(rating.areas[area])
		if values.is_empty():
			continue
		values.sort()
		var meeting := ceili(values.size() * 2.0 / 3.0)
		result.areas[area] = maxi(values[meeting - 1], values.back() - 1)
	return result


static func rating_name(value: int) -> String:
	return "C%d" % value if value > 0 else "C?"


# Keeps each ship's true ratings, once a day.
func _remember(sim: Simulation, day: int) -> void:
	for ship in sim.ships:
		if not ship.alive:
			continue
		var rating := rate(sim, ship, false)
		var row := PackedInt32Array([day])
		row.append_array(rating.areas)
		row.append(int(rating.in_yard))
		var rows: Array = _history.get_or_add(ship.id, [])
		rows.append(row)
		if rows.size() > HISTORY_DAYS:
			rows.pop_front()


# The ship's true rating on a day, as near as the history has it.
func _truth_on(sim: Simulation, ship: Ship, day: float) -> Rating:
	var rows: Array = _history.get(ship.id, [])
	for i in range(rows.size() - 1, -1, -1):
		var row: PackedInt32Array = rows[i]
		if row[0] <= day:
			var rating := Rating.new()
			rating.areas = row.slice(1, 5)
			rating.in_yard = row[5] == 1
			return rating
	return rate(sim, ship, false)


# What a captain says about their own ship: the truth as of their last report, colored
# by their character.
func _captain_rating(sim: Simulation, ship: Ship, captain: Officer) -> Rating:
	return _bias(sim, _truth_on(sim, ship, sim.last_known(ship).time).copy(), captain)


func _bias(sim: Simulation, rating: Rating, captain: Officer) -> Rating:
	if rating.in_yard:
		return rating
	var counted: Array[int] = []
	for area in AREA_NAMES.size():
		if rating.areas[area] > 0:
			counted.append(area)
	var traits := captain.traits
	if traits.has(Officer.Trait.BY_THE_BOOK) or counted.is_empty():
		return rating
	if traits.has(Officer.Trait.CAUTIOUS):
		var weakest := counted[0]
		for area in counted:
			if rating.areas[area] > rating.areas[weakest]:
				weakest = area
		rating.areas[weakest] = mini(4, rating.areas[weakest] + 1)
	elif traits.has(Officer.Trait.BOLD) or traits.has(Officer.Trait.GLORY_SEEKER):
		for area: int in [Area.EQUIPMENT, Area.SUPPLY]:
			if rating.areas[area] > 0:
				rating.areas[area] = maxi(1, rating.areas[area] - 1)
	elif traits.has(Officer.Trait.POLITICAL) and sim.government.confidence < 50.0:
		for area in counted:
			rating.areas[area] = maxi(1, rating.areas[area] - 1)
	else:
		var area := counted[_rng.index(counted.size())]
		rating.areas[area] = clampi(rating.areas[area] + _rng.index(3) - 1, 1, 4)
	return rating


# ---------- Drafting ----------

func _draft(sim: Simulation, day: int) -> void:
	var waiting := draft()
	if waiting:
		# Nobody approved it in time, so it goes to the council as the staff wrote it.
		approve(sim)
	var report := Report.new()
	var in_year := day % Economy.YEAR
	report.year = ceili(float(day) / Economy.YEAR)
	report.quarter = 4 if in_year == 0 else QUARTER_DAYS.find(in_year) + 1
	report.day = day
	var listed := {}
	for ship in sim.ships:
		if ship.gone or listed.has(ship.id) or ship.role != "frigate" or ship.ordered_leader >= 0:
			continue
		var members: Array[Ship] = []
		members.assign(Combat.known_squadron(sim, ship).filter(func(s: Ship) -> bool:
			return not s.laid_up and not s.damage_known))
		if members.is_empty():
			continue
		var top := Combat.organize(sim, members, ship)
		if not top.formal_units().is_empty():
			_list_unit(sim, report, top, 0, listed)
	for ship in sim.ships:
		if not ship.gone and not listed.has(ship.id):
			report.entries.append(_entry(sim, ship))
	_find_problems(sim, report)
	var since: int = reports.back().day if not reports.is_empty() else 0
	for issue in report.issues:
		_plan_fix(sim, issue, day)
		for commitment in commitments:
			if commitment.state == Kept.OPEN and commitment.covers(issue):
				issue.commitment = commitment
		for grant in grants:
			if grant.granted and same_problem(grant.kind, grant.ship, grant.star, issue):
				issue.grant = grant
	report.commitments.assign(commitments.filter(func(c: Commitment) -> bool:
		return c.state == Kept.OPEN or c.settled > since))
	_describe_support(sim, report)
	for event in _events:
		if event[0] > since and event[0] <= day:
			report.losses.append(event[1])
			report.crew_killed += event[2]
	_mark_new(report, reports.back() if not reports.is_empty() else null)
	reports.append(report)
	if staff_file and not _needs_admiral(sim, report):
		report.filed = true
		approve(sim)
		return
	sim.send_report(day, "READINESS: the staff have drafted the readiness report for %s. It waits for your approval."
			% report.title(), "rep", true)


# Notes what wasn't on the last report.
static func _mark_new(report: Report, last: Report) -> void:
	for entry in report.entries:
		var before: Entry = null
		if last:
			before = last.led_by(entry.ship, entry.level) if entry.is_formation() else last.entry_for(entry.ship)
		entry.is_new = entry.is_low() and (before == null or not before.is_low())
	for issue in report.issues:
		issue.is_new = last == null or not last.issues.any(func(i: Issue) -> bool:
			return same_problem(issue.kind, issue.ship, issue.star, i))


# The annual report carries the budget request, and a rival's breaches need the Admiral's word.
# Otherwise only something new does, so every problem is put to the Admiral once.
static func _needs_admiral(sim: Simulation, report: Report) -> bool:
	return (report.quarter == 4 or report.count_new() > 0
			or report.entries.any(func(e: Entry) -> bool: return e.is_new)
			or sim.diplomacy != null and sim.diplomacy.treaties.any(func(t: Diplomacy.Treaty) -> bool:
				return not t.heard_as(Diplomacy.Heard.PENDING).is_empty()))


func _entry(sim: Simulation, ship: Ship) -> Entry:
	var entry := Entry.new()
	entry.ship = ship.id
	entry.staff = rate(sim, ship, true)
	entry.age = maxf(0.0, sim.now - sim.last_known(ship).time)
	entry.reported = entry.staff_overall()
	var captain := sim.roster.captain_of(ship)
	if captain and not ship.laid_up:
		entry.captain = _captain_rating(sim, ship, captain)
		entry.captain_id = captain.id
		# The draft takes the worse of the two, so approving it as written never overrules a captain.
		entry.reported = maxi(entry.reported, entry.captain.overall())
		_note_change(entry, ship.id, captain, _truth_on(sim, ship, sim.last_known(ship).time), [ship] as Array[Ship], sim)
	return entry


# Lists a part of a formation: a squadron, group or fleet above what it is made of, and
# ships under the formation they are in. Gives back what stands for the part in the
# formation above it, as [staff rating, true rating, age]: the formation's own, or its
# ships' if it is no formation of its own.
func _list_unit(sim: Simulation, report: Report, unit: Combat.Unit, depth: int, listed: Dictionary) -> Array:
	var entry: Entry
	if unit.is_formal():
		entry = Entry.new()
		report.entries.append(entry)
	var inner := depth + int(entry != null)
	var parts: Array = []
	if unit.parts.is_empty():
		for ship in unit.ships:
			var ship_entry := _entry(sim, ship)
			ship_entry.depth = inner
			report.entries.append(ship_entry)
			listed[ship.id] = true
			parts.append([ship_entry.staff, _truth_on(sim, ship, sim.last_known(ship).time), ship_entry.age])
	else:
		for part in unit.parts:
			parts.append_array(_list_unit(sim, report, part, inner, listed))
	if entry == null:
		return parts
	var lead := unit.lead()
	entry.ship = lead.id
	entry.level = unit.level
	entry.depth = depth
	entry.name = unit.name()
	for ship in unit.ships:
		entry.members.append(ship.id)
	var staff: Array[Rating] = []
	var truth: Array[Rating] = []
	for part: Array in parts:
		staff.append(part[0])
		truth.append(part[1])
		entry.age = maxf(entry.age, part[2])
	var leader := sim.roster.captain_of(lead)
	var rank := LEADER_RANK if unit.level == Combat.Level.SQUADRON else Combat.GROUP_RANK
	entry.staff = _led_by(combine(staff), leader, rank)
	var true_rating := _led_by(combine(truth), leader, rank)
	entry.reported = entry.staff_overall()
	if leader:
		entry.captain = _bias(sim, true_rating.copy(), leader)
		entry.captain_id = leader.id
		entry.reported = maxi(entry.reported, entry.captain.overall())
		_note_change(entry, "%s %d" % [Combat.LEVEL_NAMES[unit.level], lead.id], leader, true_rating, unit.ships, sim)
	return [[entry.staff, true_rating, entry.age]]


# Without a leader of high enough rank, a formation is no better than C2 in personnel: a
# Captain for a squadron, a Commodore for a group or fleet.
static func _led_by(rating: Rating, leader: Officer, rank := LEADER_RANK) -> Rating:
	if leader == null or leader.rank < rank:
		rating.areas[Area.PERSONNEL] = maxi(2, rating.areas[Area.PERSONNEL])
	return rating


func _note_change(entry: Entry, key: Variant, captain: Officer, truth: Rating, ships: Array[Ship], sim: Simulation = null) -> void:
	var last: Array = _captain_last.get(key, [])
	if not last.is_empty() and last[0] == captain.id:
		# Older saves don't have the true rating of last time.
		_explain_change(entry, last[1], truth, last[2] if last.size() > 2 else truth, ships, sim)
	_captain_last[key] = [captain.id, entry.captain, truth.copy()]


# The captain says why their rating went up or down, by the area that moved most, and of those
# by one where something really happened. They never make up an event.
func _explain_change(entry: Entry, before: Rating, truth: Rating, truth_before: Rating, ships: Array[Ship], sim: Simulation = null) -> void:
	entry.change = entry.captain.overall() - before.overall()
	if entry.change == 0:
		return
	if entry.captain.in_yard or before.in_yard:
		entry.reason = "In the yard." if entry.captain.in_yard else "Out of the yard."
		return
	var moved := 0
	var most := 0
	var is_real := false
	for area in AREA_NAMES.size():
		var shift := (entry.captain.areas[area] - before.areas[area]) * signi(entry.change)
		var happened := (truth.areas[area] - truth_before.areas[area]) * signi(entry.change) > 0
		if shift > most or shift == most and shift > 0 and happened and not is_real:
			moved = area
			most = shift
			is_real = happened
	if entry.change > 0:
		entry.reason = (LOWERED_BECAUSE if is_real else DOUBTS)[moved] + "."
		if is_real and moved == Area.EQUIPMENT:
			for ship in ships:
				var cause: String = _causes.get(ship.id, "")
				if cause.begins_with(DAMAGED):
					entry.reason = cause.replace(DAMAGED, ("We were damaged " if ships.size() == 1 else ship.name + " was damaged "))
					break
		if is_real and moved == Area.SUPPLY and sim and sim.fuel:
			entry.reason = _short_of(sim, ships) + "."
	else:
		entry.reason = (RAISED_BECAUSE if is_real else SECOND_THOUGHTS)[moved] + "."


# What the ships are really short of, by their last report.
static func _short_of(sim: Simulation, ships: Array[Ship]) -> String:
	var fuel := 0
	var torpedoes := 0
	for ship in ships:
		fuel = maxi(fuel, _known_fuel_rating(sim, ship))
		if ship.role == "frigate":
			torpedoes = maxi(torpedoes, torpedo_rating(ship.known_salvos))
	return "Fuel is running low" if fuel > torpedoes else "Torpedoes are running low" if torpedoes > fuel else LOWERED_BECAUSE[Area.SUPPLY]


func _find_problems(sim: Simulation, report: Report) -> void:
	for ship in sim.ships:
		if ship.gone or ship.laid_up:
			continue
		var cause: String = _causes.get(ship.id, "")
		if ship.repair_stalled and ship.known_needs_repair():
			_add_issue(report, Problem.STALLED, ship.id, "Repairs to %s have stopped." % ship.name,
					"The O&M money has run out.")
		elif ship.known_needs_repair():
			var damage: Array[String] = ["hull at %d%%" % roundi(ship.known_hull / Ship.FULL_HULL * 100.0)]
			if ship.known_drive_hit:
				damage.append("drive knocked out")
			if ship.known_pdc_hit:
				damage.append("point defense knocked out")
			var text := "%s needs repairs: %s." % [ship.name, ", ".join(damage)]
			if ship.request_known:
				text += " Its commanding officer has asked to come home."
			_add_issue(report, Problem.REPAIRS, ship.id, text, _repair_cause(sim, ship, cause))
		if ship.role == "frigate" and ship.known_salvos <= 3:
			var restock := Ship.FULL_SALVOS - ship.known_salvos
			_add_issue(report, Problem.TORPEDOES, ship.id, "%s has %d of %d torpedo salvos." % [
					ship.name, ship.known_salvos, Ship.FULL_SALVOS],
					"There is no O&M money to restock them." if sim.economy.om_funds < restock * Economy.SALVO_COST
					else cause if cause else "They were fired in battle.")
		if Roster.needs_captain(ship) and ship.captain < 0:
			var why := "No officer is free."
			if not sim.roster.idle().is_empty():
				why = ("An officer is free at Sol but hasn't been given the ship." if Roster.is_at_sol(sim, ship)
						else "It sailed without one.")
			_add_issue(report, Problem.NO_CAPTAIN, ship.id,
					"%s has no commanding officer; its first officer is in command." % ship.name, why)
		elif is_untrained(sim, ship):
			var captain := sim.roster.captain_of(ship)
			_add_issue(report, Problem.UNTRAINED, ship.id, "%s's commanding officer is undertrained: %s has %s 1." % [
					ship.name, captain.name, Officer.SKILL_NAMES[Officer.ROLE_SKILLS[ship.role][0]]],
					_training_advice(sim, ship, captain))
	_find_unguarded(sim, report)
	if sim.fuel and sim.depots:
		_find_fuel_problems(sim, report)
	for mandate in sim.government.mandates:
		if mandate.kind == Mandate.Kind.FRIGATES and mandate.state == Mandate.State.OPEN:
			var have := Mandate.own_frigates(sim)
			if have < mandate.goal:
				var building := sim.economy.construction.filter(
						func(c: Economy.Construction) -> bool: return c.role == "frigate").size()
				var issue := _add_issue(report, Problem.FRIGATES, -1,
						"The council wants %d frigates in service; the fleet has %d." % [mandate.goal, have],
						("%d %s being built." % [building, "is" if building == 1 else "are"]) if building
						else "The budget can't pay for another." if not sim.economy.can_build("frigate")
						else "None is being built.")
				issue.goal = mandate.goal


# Ships that can't leave for want of fuel, posts too far from any, and stocks at Sol that won't last a year.
func _find_fuel_problems(sim: Simulation, report: Report) -> void:
	for ship in sim.ships:
		if Fuel.known_dry(sim, ship):
			var star := sim.last_known(ship).state.star
			var bringing := sim.fuel.incoming(sim, star)
			_add_issue(report, Problem.DRY, ship.id, "%s has too little fuel to leave %s." % [ship.name, sim.stars[star].full_name()],
					"%s is bringing some." % bringing.name if bringing else "No ship has been sent with any.")
	var sources: Array[int] = []
	for star in sim.stars:
		if Fuel.is_known_source(sim, star.id):
			sources.append(star.id)
	var gap := sim.count_hops(sources)
	var furthest := -1
	for star in sim.stars:
		if (gap[star.id] >= FUEL_GAP and gap[star.id] < Simulation.UNREACHABLE and (furthest < 0 or gap[star.id] > gap[furthest])
				and sim.depots.fits(sim, star) and Mandate.is_guarded(sim, star.id)):
			furthest = star.id
	if furthest >= 0:
		var issue := _add_issue(report, Problem.NO_DEPOT, -1, "The frigates at %s are %d jumps from the nearest fuel." % [
				sim.stars[furthest].full_name(), gap[furthest]],
				"The parts for a depot are on their way." if sim.depots.builder(sim, furthest) else "There is no depot there.")
		issue.star = furthest
	for of_iridium: bool in [false, true]:
		var years := sim.fuel.years_left(sim, of_iridium)
		if years < Fuel.LOW_YEARS:
			var issue := _add_issue(report, Problem.IRIDIUM if of_iridium else Problem.DEUTERIUM, -1, "Sol's %s will last about %s at this rate." % [
					"iridium" if of_iridium else "deuterium", Fuel.duration(years)],
					"The fleet burns more than Sol %s." % ("and its mines bring in" if of_iridium else "refines"))
			issue.goal = Fuel.known_mines(sim) + 1 if of_iridium else 0


## Is the ship rated T4 because its captain is a beginner in the skill it calls for most?
static func is_untrained(sim: Simulation, ship: Ship) -> bool:
	var captain := sim.roster.captain_of(ship)
	return captain != null and Officer.ROLE_SKILLS.has(ship.role) and captain.skills[Officer.ROLE_SKILLS[ship.role][0]] <= 1


# What the staff suggest for a captain who is a beginner: someone who is waiting, an exchange with
# another captain that leaves neither ship worse off, or a course.
func _training_advice(sim: Simulation, ship: Ship, captain: Officer) -> String:
	var skill: int = Officer.ROLE_SKILLS[ship.role][0]
	var its_name := Officer.SKILL_NAMES[skill]
	var best: Officer
	for officer in sim.roster.idle():
		if officer.skills[skill] > 1 and (best == null or officer.skills[skill] > best.skills[skill]):
			best = officer
	if best:
		return "The staff suggest %s, who is waiting at Sol with %s %d." % [best.titled_name(), its_name, best.skills[skill]]
	var swap: Ship
	for other in sim.ships:
		if other == ship or not Roster.needs_captain(other) or other.captain < 0:
			continue
		var theirs := sim.roster.captain_of(other)
		var main: int = Officer.ROLE_SKILLS[other.role][0]
		if (theirs.skills[skill] > 1 and captain.skills[main] >= theirs.skills[main]
				and (best == null or theirs.skills[skill] > best.skills[skill])):
			best = theirs
			swap = other
	if best:
		return "The staff suggest an exchange with %s of %s, who has %s %d, when both ships are at Sol." % [
				best.titled_name(), swap.name, its_name, best.skills[skill]]
	return "Nobody better is free. A course in %s at Sol takes %d days; in command they will learn it in %d." % [
			its_name.to_lower(), Roster.COURSE_DAYS, captain.learning_left(ship.role)]


func _repair_cause(sim: Simulation, ship: Ship, cause: String) -> String:
	var text := cause if cause else "Damage was reported."
	var star := sim.last_known(ship).state.next_star()
	var yard := sim.nearest_yard(star, true)
	var jumps := sim.jumps(star, yard)
	if jumps > 2 and jumps <= 20:
		text += " The nearest yard, at %s, is %d jumps away." % ["Sol" if yard == 0 else sim.stars[yard].full_name(), jumps]
	return text


# Colonies with no frigate on guard while raiders have been seen nearby in the last half year.
func _find_unguarded(sim: Simulation, report: Report) -> void:
	var free := sim.ships.any(func(s: Ship) -> bool:
		return (s.role == "frigate" and not s.laid_up and not s.gone and s.ordered_duty == null
				and not s.ordered_hunting and s.ordered_leader < 0 and not s.damage_known
				and sim.economy.colony_at(sim.last_known(s).state.star) == null))
	for colony in sim.economy.known_colonies(sim.now):
		var star := colony.star.id
		if Mandate.is_guarded(sim, star):
			continue
		for raider in sim.raiders:
			if (raider.is_known() and sim.now - raider.known_day < 180.0
					and sim.jumps(raider.known_star, star) <= 2):
				var issue := _add_issue(report, Problem.UNGUARDED, -1,
						"%s has no frigate on guard, with raiders seen at %s." % [
						colony.star.full_name(), sim.stars[raider.known_star].full_name()],
						"None has been sent." if free else "No frigate is free.")
				issue.star = star
				break


func _add_issue(report: Report, kind: Problem, ship_id: int, text: String, cause: String) -> Issue:
	var issue := Issue.new()
	issue.kind = kind
	issue.ship = ship_id
	issue.text = text
	issue.cause = cause
	report.issues.append(issue)
	return issue


func _describe_support(sim: Simulation, report: Report) -> void:
	var economy := sim.economy
	report.support.append("Sol's yard works at %d%% speed; home is %s." % [
			roundi(Economy.YARD_SPEED[economy.condition] * 100.0), Economy.CONDITION_NAMES[economy.condition]])
	var yards: Array[String] = []
	for colony in economy.known_colonies(sim.now):
		if sim.is_known_yard(colony.star.id):
			yards.append(colony.star.full_name())
	if not yards.is_empty():
		report.support.append("Orbital repair yards at %s, at %d%% of Sol's usual speed." % [
				", ".join(yards), roundi(Economy.FIELD_YARD_SPEED * 100.0)])
	var active := sim.ships.filter(func(s: Ship) -> bool: return not s.gone and not s.laid_up)
	var cargo_transports := active.filter(func(s: Ship) -> bool: return s.role == "cargo")
	var on_routes := cargo_transports.filter(func(s: Ship) -> bool: return s.ordered_duty != null).size()
	var escorted := cargo_transports.filter(func(s: Ship) -> bool:
		return s.ordered_duty != null and s.ordered_duty.escort >= 0).size()
	report.support.append("Cargo transports: %d on supply routes, %d without one; %d sail in convoys." % [
			on_routes, cargo_transports.size() - on_routes, escorted])
	var colony_ships := active.filter(func(s: Ship) -> bool: return s.role == "colony" and s.ordered_star < 0).size()
	report.support.append("Colony ships ready for orders: %d." % colony_ships)
	if not economy.construction.is_empty():
		var building: Array[String] = []
		for order in economy.construction:
			building.append("%s (%s, Day %d)" % [order.ship_name, Ship.type_name(order.role), order.ready_day])
		report.support.append("Being built: %s." % ", ".join(building))
	var idle := sim.roster.idle().size()
	report.support.append("Officers ashore without a ship: %d." % idle)
	report.support.append("Money left this year: %.1f to build with, %.1f of O&M for repairs and torpedoes." % [
			economy.funds, economy.om_funds])


# ---------- Approval ----------

## The Admiral approves the draft, with any ratings changed and problems left out, and
## briefs the council. Overruling a captain costs their goodwill, and some captains
## tell the council.
func approve(sim: Simulation) -> void:
	var report := draft()
	if report == null:
		return
	report.approved = true
	var day := sim.now
	if sim.government:
		sim.government.report_approved(sim, report)
	for entry in report.entries:
		var name := entry.name if entry.is_formation() else sim.ships[entry.ship].name
		var staff := entry.staff_overall()
		var inflated := entry.reported > 0 and staff > 0 and entry.reported < staff
		if inflated and entry.reported <= 2:
			_watch_ships(entry.members if entry.is_formation() else PackedInt32Array([entry.ship]), day,
					"%s was reported %s but was %s" % [name, rating_name(entry.reported), rating_name(staff)])
		if entry.captain and entry.reported > 0 and entry.reported < entry.captain.overall():
			_overrule(sim, entry, name)
	for issue in report.issues:
		if issue.left_out:
			_watch_issue(issue, day)
		elif issue.due > 0 and issue.commitment == null:
			_commit(sim, issue, day)
	for issue in report.issues:
		if issue.ask and can_ask(issue):
			_request_funds(sim, issue, day)
	# The Admiral's report of a rival's breaches goes in with any quarterly report.
	if sim.diplomacy:
		sim.diplomacy.council_decides(sim, day)
	# The annual readiness request goes in with the fourth-quarter report.
	if report.quarter == 4:
		# The threat assessment goes in first: it pulls the council's split and earns a supplement.
		if sim.intel:
			sim.intel.approve(sim)
		report.answer = sim.government.answer_request(sim, report.day)
		if sim.intel:
			sim.intel.respond(sim)
			# After the supplement, which may help to pay for them.
			report.answer.agents_cost = sim.intel.pay_agents(sim)
			report.answer.agents = sim.intel.effort
			report.answer.agents_target = sim.intel.asked_rival(sim) if sim.intel.effort > Intel.Effort.NONE else null
		if sim.diplomacy:
			sim.diplomacy.consider_mandate(sim, sim.intel.latest_sent())
	var text := "Admiral %s briefs the council on the readiness report for %s." % [
			sim.government.admiral, report.title()]
	if report.filed:
		text = "READINESS: nothing new in the report for %s, so the staff filed it as drafted. %s." % [report.title(), report.summary()]
	sim.add_log(day, text, "cmd")


# ---------- Evidence for the annual request ----------

## For each Economy.Priority: whether the reports approved after one day and up to another
## listed a problem that the priority fixes. Nothing counts once misreporting has been
## found out in that time.
func evidence(after: float, until: float) -> Array[bool]:
	var result: Array[bool] = [false, false, false]
	if misreports(after, until) > 0:
		return result
	for report in reports:
		if not report.approved or report.day <= after or report.day > until:
			continue
		for issue in report.issues:
			if issue.left_out:
				continue
			var priority := _priority_for(issue.kind)
			if priority >= 0:
				result[priority] = true
	return result


## Problems listed on approved reports after one day and up to another, by priority.
func problems_backing(after: float, until: float) -> Array[int]:
	var result: Array[int] = [0, 0, 0]
	for report in reports:
		if not report.approved or report.day <= after or report.day > until:
			continue
		for issue in report.issues:
			if issue.left_out:
				continue
			var priority := _priority_for(issue.kind)
			if priority >= 0:
				result[priority] += 1
	return result


# The Economy.Priority whose money fixes a kind of problem, or -1.
static func _priority_for(kind: Problem) -> int:
	match kind:
		Problem.REPAIRS, Problem.STALLED, Problem.TORPEDOES, Problem.DRY, Problem.DEUTERIUM:
			return Economy.Priority.OM
		Problem.NO_CAPTAIN, Problem.UNTRAINED:
			return Economy.Priority.PERSONNEL
		Problem.FRIGATES, Problem.NO_DEPOT, Problem.IRIDIUM:
			return Economy.Priority.PROCUREMENT
	return -1


# ---------- Requests for funds ----------

## Can the Admiral ask the council to pay for fixing this problem?
static func can_ask(issue: Issue) -> bool:
	return issue.cost > 0.0 and not issue.left_out and issue.grant == null


## How a councillor leans on paying for a fix: for it above 0.
func lean(sim: Simulation, member: Councillor, issue: Issue) -> float:
	var liking := REQUEST_LIKING * (1.5 if member.character == Councillor.Trait.CORRUPT else 1.0)
	var result := REQUEST_BASE + (member.relationship - Councillor.NEUTRAL) * liking
	match member.faction:
		Councillor.Faction.HAWKS:
			result += HAWK_LEAN
		Councillor.Faction.DOVES:
			if issue.kind in [Problem.UNGUARDED, Problem.NO_CAPTAIN]:
				result += DOVE_LEAN
		Councillor.Faction.INDUSTRIALISTS:
			result -= INDUSTRIALIST_LEAN + INDUSTRIALIST_PER_COST * issue.cost
	if member.character == Councillor.Trait.HARDLINER:
		result -= HARDLINER_LEAN
	result -= DOUBT_LEAN * misreports(sim.now - Economy.YEAR, sim.now)
	result -= GRANTED_LEAN * _granted_this_year(sim.now)
	return result


## How each councillor would vote on paying for a fix now, in council order.
func votes(sim: Simulation, issue: Issue) -> Array[bool]:
	var result: Array[bool] = []
	for member in sim.government.councillors:
		result.append(lean(sim, member, issue) > 0.0)
	return result


func _granted_this_year(day: float) -> int:
	var year_start := floorf((day - 1.0) / Economy.YEAR) * Economy.YEAR
	return grants.filter(func(g: Grant) -> bool: return g.granted and g.day > year_start).size()


# The council votes at the briefing. Granted money comes out of next year's budget, like
# an advance, but costs no Confidence. A refusal costs nothing.
func _request_funds(sim: Simulation, issue: Issue, day: float) -> void:
	var grant := Grant.new()
	grant.kind = issue.kind
	grant.ship = issue.ship
	grant.star = issue.star
	grant.fix = issue.fix
	grant.amount = issue.cost
	grant.day = day
	grant.votes = votes(sim, issue)
	grant.granted = grant.votes.count(true) * 2 > grant.votes.size()
	grants.append(grant)
	issue.grant = grant
	if grant.granted:
		sim.economy.grant(grant.amount, _priority_for(grant.kind) == Economy.Priority.PROCUREMENT)
		sim.add_log(day, "The council grants %.1f, %s: %s It comes out of next year's budget." % [
				grant.amount, grant.tally(), grant.fix], "rep")
	else:
		sim.add_log(day, "The council refuses %.1f, %s: %s" % [grant.amount, grant.tally(), grant.fix], "hos")


# ---------- Commitments ----------

## The days the Admiral can commit to have a problem fixed by: the first report day by
## which the staff expect headquarters to hear it is done, and the one after.
static func due_choices(report: Report, issue: Issue) -> Array[int]:
	var first := next_report_day(report.day + maxi(1, issue.estimate))
	return [first, next_report_day(first + 1)]


## The first day on or after this one when a report is drafted.
static func next_report_day(day: int) -> int:
	var year := floori(float(day - 1) / Economy.YEAR)
	for in_year in QUARTER_DAYS + [Economy.YEAR]:
		if year * Economy.YEAR + in_year >= day:
			return year * Economy.YEAR + in_year
	return (year + 1) * Economy.YEAR + QUARTER_DAYS[0]


# What the staff would do about a problem, how long until headquarters hears it is done,
# and what it costs.
func _plan_fix(sim: Simulation, issue: Issue, day: int) -> void:
	var ship: Ship = sim.ships[issue.ship] if issue.ship >= 0 else null
	var to_year_end := Economy.YEAR - day % Economy.YEAR
	match issue.kind:
		Problem.REPAIRS, Problem.STALLED:
			var yard := sim.nearest_yard(sim.last_known(ship).state.next_star(), true)
			var damage := maxf(0.0, ship.full_hull() - ship.known_hull) + (Ship.FULL_HULL * 0.25
					if ship.known_drive_hit or ship.known_pdc_hit else 0.0)
			var rate := sim.economy.repair_rate(ship, yard)
			issue.cost = (damage / Ship.FULL_HULL * Economy.SHIP_TYPES[ship.role].cost * Economy.REPAIR_COST_SHARE
					* RegimeRules.REPAIR_COST[sim.economy.regime])
			issue.estimate = _days_to(sim, ship, yard, day) + ceili(damage / rate)
			if issue.kind == Problem.STALLED:
				issue.fix = "Find the money to finish repairs to %s." % ship.name
				if sim.economy.om_funds < issue.cost:
					issue.estimate += to_year_end
			else:
				issue.fix = "Repair %s at %s." % [ship.name, _yard_name(sim, yard)]
		Problem.TORPEDOES:
			var yard := sim.nearest_yard(sim.last_known(ship).state.next_star(), true)
			issue.fix = "Restock %s's torpedoes at %s." % [ship.name, _yard_name(sim, yard)]
			issue.cost = (Ship.FULL_SALVOS - ship.known_salvos) * Economy.SALVO_COST
			issue.estimate = _days_to(sim, ship, yard, day)
		Problem.NO_CAPTAIN:
			issue.fix = "Give %s a commanding officer." % ship.name
			issue.estimate = _days_to(sim, ship, 0, day)
			if sim.roster.idle().is_empty():
				issue.estimate = maxi(issue.estimate, to_year_end + roundi(NEWS_MARGIN))
		Problem.UNTRAINED:
			issue.fix = "Raise %s above T4 in training." % ship.name
			var home := _days_to(sim, ship, 0, day)
			var skill: int = Officer.ROLE_SKILLS[ship.role][0]
			var free := sim.roster.idle().any(func(o: Officer) -> bool: return o.skills[skill] > 1)
			issue.estimate = home if free else mini(home + Roster.COURSE_DAYS,
					sim.roster.captain_of(ship).learning_left(ship.role) + roundi(NEWS_MARGIN))
		Problem.UNGUARDED:
			issue.fix = "Post a frigate on guard at %s." % sim.stars[issue.star].full_name()
			issue.estimate = roundi(2.0 * sim.courier_delay(issue.star, 1.0) + NEWS_MARGIN)
		Problem.FRIGATES:
			issue.fix = "Bring the fleet up to %d frigates." % issue.goal
			var frigate: Dictionary = Economy.SHIP_TYPES["frigate"]
			var short := issue.goal - Mandate.own_frigates(sim)
			var building := sim.economy.construction.filter(
					func(c: Economy.Construction) -> bool: return c.role == "frigate")
			issue.cost = maxi(0, short - building.size()) * frigate.cost
			issue.estimate = roundi(frigate.days)
			if short <= building.size():
				issue.estimate = building[short - 1].ready_day - day
			elif sim.economy.funds < issue.cost:
				issue.estimate += to_year_end
		Problem.DRY:
			var star := sim.last_known(ship).state.star
			issue.fix = "Bring %s fuel." % ship.name
			issue.estimate = _days_from_sol(sim, star)
		Problem.NO_DEPOT:
			issue.fix = "Build a fuel depot at %s." % sim.stars[issue.star].full_name()
			issue.cost = 0.0 if sim.depots.builder(sim, issue.star) else Depots.COST
			issue.estimate = _days_from_sol(sim, issue.star) + Depots.BUILD_DAYS
			if sim.economy.funds < issue.cost:
				issue.estimate += to_year_end
		Problem.DEUTERIUM:
			issue.fix = "Get Sol's deuterium to last a year or more: %s." % Fuel.remedy(sim, false)
			issue.estimate = Economy.YEAR / 2
		Problem.IRIDIUM:
			var best: StarSystem
			for star in Fuel.free_belts(sim):
				if best == null or sim.hops[star.id] < sim.hops[best.id]:
					best = star
			if best == null:
				issue.fix = "Get Sol's iridium to last a year or more: %s." % Fuel.remedy(sim, true)
				issue.estimate = Economy.YEAR
				return
			issue.fix = "Open a mine at %s." % best.full_name()
			issue.estimate = _days_from_sol(sim, best.id)
			var settlers := sim.ships.any(func(s: Ship) -> bool: return s.role == "colony" and not s.gone and not s.laid_up)
			var on_order := sim.economy.construction.any(func(c: Economy.Construction) -> bool: return c.role == "colony")
			if not settlers:
				issue.estimate += roundi(sim.economy.build_days("colony"))
				if not on_order:
					issue.cost = sim.economy.cost("colony")
					if sim.economy.funds < issue.cost:
						issue.estimate += to_year_end


# Days for a ship to get there from Sol and for headquarters to hear.
static func _days_from_sol(sim: Simulation, star: int) -> int:
	return ceili(sim.crossing_days(0) + sim.hops[star] * Simulation.JUMP_DAYS + sim.crossing_days(star)
			+ sim.courier_delay(star, 0.0) + NEWS_MARGIN)


# Days until headquarters could hear a ship reached a star, if it were ordered there now.
func _days_to(sim: Simulation, ship: Ship, star: int, day: int) -> int:
	var estimate := sim.estimate(ship, star)
	if estimate == null:
		return Economy.YEAR
	return maxi(1, ceili(estimate.arrival_day - day + estimate.report_days + NEWS_MARGIN))


static func _yard_name(sim: Simulation, star: int) -> String:
	return "Sol" if star == 0 else sim.stars[star].full_name()


func _commit(sim: Simulation, issue: Issue, day: float) -> void:
	var commitment := Commitment.new()
	commitment.kind = issue.kind
	commitment.ship = issue.ship
	commitment.star = issue.star
	commitment.goal = issue.goal
	commitment.fix = issue.fix
	commitment.made = day
	commitment.due = issue.due
	commitments.append(commitment)
	issue.commitment = commitment
	sim.add_log(day, "The Admiral commits to the council: %s By Day %d." % [commitment.fix, commitment.due], "cmd")


func _check_commitments(sim: Simulation, day: int) -> void:
	for commitment in commitments:
		if commitment.state != Kept.OPEN:
			continue
		if _delivered(sim, commitment):
			_settle(sim, commitment, Kept.MET, day, "")
		elif day >= commitment.due:
			_settle(sim, commitment, Kept.MISSED, day, "not done by Day %d" % commitment.due)


# Has headquarters heard that the fix is done?
func _delivered(sim: Simulation, commitment: Commitment) -> bool:
	var ship: Ship = sim.ships[commitment.ship] if commitment.ship >= 0 else null
	if ship and (ship.gone or ship.laid_up):
		return false
	match commitment.kind:
		Problem.REPAIRS, Problem.STALLED:
			return not ship.known_needs_repair()
		Problem.TORPEDOES:
			return ship.known_salvos > 3
		Problem.NO_CAPTAIN:
			return ship.captain >= 0
		Problem.UNTRAINED:
			return ship.captain >= 0 and not is_untrained(sim, ship)
		Problem.UNGUARDED:
			return Mandate.is_guarded(sim, commitment.star)
		Problem.FRIGATES:
			return Mandate.own_frigates(sim) >= commitment.goal
		Problem.DRY:
			return not Fuel.known_dry(sim, ship)
		Problem.NO_DEPOT:
			return Fuel.is_known_source(sim, commitment.star)
		Problem.DEUTERIUM:
			return sim.fuel.years_left(sim, false) >= Fuel.LOW_YEARS
		Problem.IRIDIUM:
			return Fuel.known_mines(sim) >= commitment.goal or sim.fuel.years_left(sim, true) >= Fuel.LOW_YEARS
	return false


func _settle(sim: Simulation, commitment: Commitment, state: Kept, day: float, why: String) -> void:
	commitment.state = state
	commitment.settled = day
	commitment.why = why
	if state == Kept.MET:
		sim.send_report(day, "COMMITMENT MET: %s The council counts it at the annual review." % commitment.fix,
				"rep", false)
	else:
		sim.send_report(day, "COMMITMENT MISSED: %s (%s). The council counts it at the annual review." % [
				commitment.fix.trim_suffix("."), why], "hos", true)


func _overrule(sim: Simulation, entry: Entry, name: String) -> void:
	if entry.captain_id < 0:
		return
	var captain := sim.roster.officers[entry.captain_id]
	if captain.status == Officer.Status.GONE:
		return
	captain.feel(-OVERRULE_FEELING)
	if captain.traits.has(Officer.Trait.BY_THE_BOOK) or captain.band() <= 1:
		_found_out(sim, sim.now, "%s tells the council that %s is %s, not %s as reported." % [
				captain.titled_name(), name, rating_name(entry.captain.overall()), rating_name(entry.reported)])


func _watch_ships(ships: PackedInt32Array, day: float, what: String) -> void:
	var watch := Watch.new()
	watch.ships = ships
	watch.since = day
	watch.until = day + WATCH_DAYS
	watch.what = what
	_watches.append(watch)


func _watch_issue(issue: Issue, day: float) -> void:
	var watch := Watch.new()
	if issue.ship >= 0:
		watch.ships.append(issue.ship)
	watch.star = issue.star
	watch.since = day
	watch.until = day + WATCH_DAYS
	watch.what = "the report left out that " + issue.text.left(1).to_lower() + issue.text.substr(1).trim_suffix(".")
	match issue.kind:
		Problem.FRIGATES:
			watch.mandate_kinds.assign([Mandate.Kind.FRIGATES])
		Problem.UNGUARDED:
			watch.mandate_kinds.assign([Mandate.Kind.GUARD, Mandate.Kind.SAFE_SHIPPING])
	_watches.append(watch)


func _check_watches(sim: Simulation, day: int) -> void:
	for watch in _watches.duplicate():
		if day > watch.until:
			_secret = watch.what
			_watches.erase(watch)
		elif not watch.mandate_kinds.is_empty() and _mandate_failed(sim, watch):
			_watches.erase(watch)
			_found_out(sim, day, "A mandate failed, and " + watch.what + ".")


func _mandate_failed(sim: Simulation, watch: Watch) -> bool:
	var settled: Array[Mandate] = sim.government.mandates.duplicate()
	if not sim.government.reviews.is_empty():
		settled.append_array(sim.government.reviews.back().settled)
	return settled.any(func(m: Mandate) -> bool:
		return (m.kind in watch.mandate_kinds and m.state == Mandate.State.FAILED and not m.refused
				and m.settled > watch.since and m.settled <= watch.until
				and (m.star < 0 or watch.star < 0 or m.star == watch.star)))


## Something the Admiral misreported that the council never learned of, or "".
func never_found_out() -> String:
	return _watches.back().what if not _watches.is_empty() else _secret


# News about a ship that a report got wrong.
func _ship_news(sim: Simulation, ship: Ship, day: float, what_happened: String) -> void:
	var found: Array[Watch] = _watches.filter(func(w: Watch) -> bool:
		return w.ships.has(ship.id) and day > w.since and day <= w.until)
	for watch in found:
		_watches.erase(watch)
	if not found.is_empty():
		# One piece of news shows the report was wrong once.
		_found_out(sim, day, "%s %s, and %s." % [ship.name, what_happened, found[0].what])


## The council finds out that the Admiral misled it about something outside a readiness report.
func misled(sim: Simulation, day: float, text: String) -> void:
	_found_out(sim, day, text)


func _found_out(sim: Simulation, day: float, text: String) -> void:
	_misreports.append(day)
	for member in sim.government.councillors:
		member.feel(-(HARDLINER_FEELING if member.character == Councillor.Trait.HARDLINER else COUNCIL_FEELING))
	sim.send_report(day, "MISREPORTED: %s The council now doubts your readiness reports." % text, "hos", true)


# ---------- News at headquarters ----------

## A ship was destroyed, with its crew.
func heard_of_loss(sim: Simulation, ship: Ship, day: float, where: String) -> void:
	Chronicle.note(sim, Chronicle.Kind.SHIP, "%s was lost %s." % [ship.name, where.get_slice(" on Day ", 0)])
	var crew: int = Economy.SHIP_TYPES[ship.role].crew
	_events.append([day, "%s was lost %s, with %d crew." % [ship.name, where, crew], crew])
	for commitment in commitments:
		if commitment.state == Kept.OPEN and commitment.ship == ship.id:
			_settle(sim, commitment, Kept.MISSED, day, "%s was lost" % ship.name)
	_ship_news(sim, ship, day, "was lost")


## A ship was damaged. With forced_home it has to come home for repairs.
func heard_of_damage(sim: Simulation, ship: Ship, day: float, hull_lost: float, cause: String,
		forced_home: bool) -> void:
	var killed := roundi(Economy.SHIP_TYPES[ship.role].crew * CASUALTY_SHARE * hull_lost / Ship.FULL_HULL)
	_causes[ship.id] = DAMAGED + cause + "."
	_events.append([day, "%s was damaged %s%s." % [ship.name, cause,
			", with %d crew killed" % killed if killed else ""], killed])
	if forced_home:
		_ship_news(sim, ship, day, "had to come home for repairs")


## Headquarters heard how a battle went for each of our ships.
func heard_of_battle(sim: Simulation, battle: Battle, day: float) -> void:
	var where := "in the battle at %s on Day %d" % [battle.star.full_name(), battle.day]
	for unit in battle.ours():
		var ship := sim.ships[unit.ship]
		if unit.destroyed:
			heard_of_loss(sim, ship, day, where)
		elif unit.hull < unit.before - 1e-6 or unit.salvos < unit.salvos_before:
			if unit.hull < unit.before - 1e-6:
				heard_of_damage(sim, ship, day, unit.before - unit.hull, where, unit.sent_home)
			else:
				_causes[ship.id] = "It fought %s." % where


## A repaired ship has nothing left to explain.
func repaired(ship: Ship) -> void:
	_causes.erase(ship.id)
