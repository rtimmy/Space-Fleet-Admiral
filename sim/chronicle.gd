class_name Chronicle
extends RefCounted
## What the epilogue is written from: the events of the term as headquarters heard of them, the
## Admirals who have left, and where the state stood after each review.

## The kinds of event, the ones a history would keep first.
enum Kind { REGIME, WAR, COLONY, LOST_COLONY, REVOLT, ADMIRAL, TREATY, SHIP, FOUNDED }
enum Left { REMOVED, RETIRED }

const FIRST_COLONY := "%s was founded, the fleet's first colony."
const MOST_EVENTS := 8
const MOST_A_YEAR := 2
## Otherwise a long war would crowd out everything else.
const MOST_OF_A_KIND := 3


class Event:
	var kind := Kind.REGIME
	var day := 0.0
	var text := ""
	## The colony it is about, or "".
	var place := ""
	## Where the first colony was founded, or -1: it may be given a name later.
	var star := -1


## An Admiral who has left office.
class Service:
	var name := ""
	var title := ""
	var since := 0.0
	var until := 0.0
	var left := Left.REMOVED


var events: Array[Event] = []
var admirals: Array[Service] = []
## [day, alignment] at the start and after each review.
var alignments: Array = []
## When the present Admiral took office.
var since := 0.0
## When this record starts: later than day 0 in a game saved before there was one.
var began := 0.0
## Written once, when the game ends, so that nothing done afterwards changes it.
var epilogue: Epilogue


func _init(sim: Simulation = null) -> void:
	if sim == null:
		return
	began = sim.now
	since = 0.0 if sim.now == 0.0 else (sim.government.admiral_since - 1.0) * Economy.YEAR
	alignments.append([sim.now, sim.government.alignment])


## Notes an event on the day headquarters hears of it.
static func note(sim: Simulation, kind: Kind, text: String, place := "") -> void:
	if sim.chronicle == null:
		return
	var event := Event.new()
	event.kind = kind
	event.day = roundf(sim.now)
	event.text = text.left(1).to_upper() + text.substr(1)
	event.place = place
	sim.chronicle.events.append(event)


## The Admiral leaves office, and another takes over the same day.
func leaves(sim: Simulation, how: Left) -> void:
	var service := Service.new()
	service.name = sim.government.admiral
	service.title = sim.government.title()
	service.since = since
	service.until = roundf(sim.now)
	service.left = how
	admirals.append(service)
	since = service.until


## The year a day is in. The day of a review belongs to the year reviewed.
static func year_of(day: float) -> int:
	return maxi(1, ceili(day / Economy.YEAR))


func has(kind: Kind) -> bool:
	return events.any(func(e: Event) -> bool: return e.kind == kind)


## The events worth a place in a short history, oldest first.
func chosen() -> Array[Event]:
	var ranked := events.duplicate()
	ranked.sort_custom(func(a: Event, b: Event) -> bool:
		if a.kind != b.kind:
			return a.kind < b.kind
		return a.day < b.day if a.day != b.day else events.find(a) < events.find(b))
	var result: Array[Event] = []
	var in_year := {}
	var of_kind := {}
	for event: Event in ranked:
		var year := year_of(event.day)
		if in_year.get(year, 0) >= MOST_A_YEAR or of_kind.get(event.kind, 0) >= MOST_OF_A_KIND:
			continue
		in_year[year] = in_year.get(year, 0) + 1
		of_kind[event.kind] = of_kind.get(event.kind, 0) + 1
		result.append(event)
		if result.size() == MOST_EVENTS:
			break
	result.sort_custom(func(a: Event, b: Event) -> bool:
		return a.day < b.day if a.day != b.day else events.find(a) < events.find(b))
	return result
