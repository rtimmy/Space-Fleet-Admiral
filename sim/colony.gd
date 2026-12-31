class_name Colony
extends RefCounted
## A settled world. It grows on its own; headquarters sees it as last reported.

enum Stage { OUTPOST, SETTLEMENT, COLONY, CORE_WORLD }

const STAGE_NAMES: Array[String] = ["Outpost", "Settlement", "Colony", "Core world"]
## Population needed for each stage.
const STAGE_POPULATION: Array[float] = [0.0, 2000.0, 100000.0, 1000000.0]
const STARTING_POPULATION := 500.0


## What the colony looked like on one day.
class Snapshot:
	var day: float
	var stage: Stage
	var population: float
	## Days of supplies left.
	var supplies: float
	## Materials waiting for a cargo transport.
	var stock: float
	## Materials produced per year.
	var output: float
	## Deuterium in store, and iridium waiting for a cargo transport: see Fuel.
	var fuel := 0.0
	var iridium := 0.0
	## 0 is calm, 100 is revolt.
	var unrest: float
	## What its people think of Sol, from 0 to 100, and what they complain of. See Separatism.
	var loyalty: float
	var complaints: Array[String] = []
	## It is working slowly.
	var slowdown: bool


var star: StarSystem
var body: SystemBody
var name: String
## The name its people have chosen, and when headquarters hears of it, or "".
var chosen_name := ""
var chosen_heard := 0.0
var founded_day: float
## Days for news to reach headquarters.
var news_delay: float

var stage := Stage.OUTPOST
var population := STARTING_POPULATION
var supplies := 0.0
var stock := 0.0
var output := 0.0
var fuel := 0.0
var iridium := 0.0
## Taken from a rival that had settled a planet here: its people mine the rich belt as well.
var digs_belt := false
var unrest := 0.0
var loyalty := Separatism.SETTLES
var complaints: Array[String] = []
var slowdown := false
## The share of what it makes that it sends home, and whether the council gave it a say.
var quota := 1.0
## The share of its revenue and materials that reaches Sol while a rival still fights for it.
var revenue_share := 1.0
var has_say := false
## The days it last petitioned, or had a petition settled, and was last attacked.
var petitioned := -INF
var attacked := -INF
## The day its slowdown began, the petitions turned down since it was last content, what the
## last of them asked for, and the day an uprising here was put down by force.
var slowed := -INF
var turned_down := 0
var last_demand := 0
var crushed := -INF
## When frigates took it from people who were living on their own.
var occupied := -INF
## Materials promised to raiders that it has yet to make.
var owes := 0.0
## Robbed by raiders, it makes less until this day.
var wrecked_until := -INF
## What it does when raiders make demands, what headquarters last told it, and from when that counts:
## see Demands.
var raid_orders := 0
var raid_orders_new := 0
var raid_orders_from := 0.0
## Days each officer has stood guard here.
var guards := {}
## Headquarters has been warned about supplies since the last delivery.
var supply_warning_sent := false
var unrest_warning_sent := false

var _history: Array[Snapshot] = []


func _init(p_star: StarSystem = null, p_body: SystemBody = null, day := 0.0, starting_supplies := 0.0, p_news_delay := 0.0) -> void:
	if p_star == null:
		return
	star = p_star
	body = p_body
	name = star.claim if star.claim else body.name
	founded_day = day
	news_delay = p_news_delay
	supplies = starting_supplies
	record(day)


## Headquarters hears what its people call it. The star goes by the same name from then on.
func hear_name(day: float) -> void:
	if chosen_name and day >= chosen_heard:
		name = chosen_name
		star.settled_name = chosen_name
		chosen_name = ""


## Colony stage or later: big enough to support its neighbors.
func is_hub() -> bool:
	return stage >= Stage.COLONY


func record(day: float) -> void:
	var entry := Snapshot.new()
	entry.day = day
	entry.stage = stage
	entry.population = population
	entry.supplies = supplies
	entry.stock = stock
	entry.output = output
	entry.fuel = fuel
	entry.iridium = iridium
	entry.unrest = unrest
	entry.loyalty = loyalty
	entry.complaints = complaints.duplicate()
	entry.slowdown = slowdown
	_history.append(entry)
	if _history.size() > 200:
		_history.pop_front()


## Has headquarters heard that it exists?
func is_known(now: float) -> bool:
	return founded_day + news_delay <= now


## The colony as headquarters last heard.
func last_known(now: float) -> Snapshot:
	return _as_of(now - news_delay)


func _as_of(day: float) -> Snapshot:
	for i in range(_history.size() - 1, 0, -1):
		if _history[i].day <= day:
			return _history[i]
	return _history[0]


## A head count in round numbers.
static func people_text(count: float) -> String:
	if count >= 1e6:
		return "%.1f million" % (count / 1e6)
	if count >= 10000.0:
		return "%d,000" % roundi(count / 1000.0)
	return str(roundi(count / 10.0) * 10)
