class_name FleetWatch
extends RefCounted
## What raiders and rival states know of where the Admiral's frigates keep watch. They
## don't see the fleet as it is today: they judge each system by how many frigates they
## have seen there, on average, over a window of days that ended a little while ago.
## A fixed post shows plainly; a patrol shows as a share of the time.

## Days the window covers, at least, and as many crossings as it covers in slower eras,
## where a patrol takes longer to go round.
const SHORTEST_WINDOW := 120
const WINDOW_CROSSINGS := 2.0

## Days the window covers.
var window: int
## Days before word of a frigate reaches them: as long as a courier takes in the era.
var lag: int

# Frigates in each system on each day, for the last WINDOW + LAG + 1 days, as a ring.
var _rows: Array[PackedInt32Array] = []
# Frigate-days in each system over the window.
var _sum: PackedInt32Array
var _last_day := -1
## Corvettes at each colony on an average day, as raiders know it.
var _corvettes := {}


func _init(star_count := 0, era: Era = null) -> void:
	if era == null:
		return
	window = maxi(SHORTEST_WINDOW, roundi(era.cross_days * WINDOW_CROSSINGS))
	lag = roundi(era.courier_days)
	_sum.resize(star_count)
	for i in window + lag + 1:
		var row := PackedInt32Array()
		row.resize(star_count)
		_rows.append(row)


## Day 0: they take the fleet's posture then to have held for the whole window.
func start(sim: Simulation) -> void:
	var counts := _count(sim, 0)
	for row in _rows:
		for star in counts.size():
			row[star] = counts[star]
	for star in counts.size():
		_sum[star] = counts[star] * window
	_last_day = 0


## Once a day: notes where the frigates are and moves the window on.
func record(sim: Simulation, day: int) -> void:
	if day <= _last_day:
		return
	_last_day = day
	_rows[day % _rows.size()] = _count(sim, day)
	var entering := _rows[posmod(day - lag, _rows.size())]
	var leaving := _rows[posmod(day - lag - window, _rows.size())]
	for star in _sum.size():
		_sum[star] += entering[star] - leaving[star]
	var posts := {}
	for corvette in sim.corvettes.list:
		if corvette.can_fight(day):
			posts[corvette.star] = posts.get(corvette.star, 0) + 1
	for star: int in _corvettes.merged(posts):
		_corvettes[star] = _corvettes.get(star, 0.0) + (posts.get(star, 0) - _corvettes.get(star, 0.0)) / window


## Frigates in the system on an average day of the window, as they know it.
func frigates(star: int) -> float:
	return _sum[star] / float(window)


## The system's watch: the share of the window a frigate was there, at most 1.
func level(star: int) -> float:
	return minf(1.0, frigates(star))


## How likely a band of a given size is to pass the system over: a band bigger than
## the frigates usually there is less put off. Two corvettes count as a frigate.
func deters(star: int, band: int) -> float:
	return minf(1.0, (frigates(star) + _corvettes.get(star, 0.0) * Corvettes.WORTH) / maxf(1.0, band))


func _count(sim: Simulation, day: int) -> PackedInt32Array:
	var counts := PackedInt32Array()
	counts.resize(_sum.size())
	for ship in sim.ships:
		if ship.role != "frigate" or not ship.alive or ship.laid_up or ship.gone:
			continue
		var star := sim.economy.system_of(ship, day)
		if star >= 0:
			counts[star] += 1
	return counts
