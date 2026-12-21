class_name SectorGenerator
extends RefCounted
## Builds a sector from a seed. The order of random draws matters: changing it
## changes every sector, so add new draws at the end.

## The original prototype's sector. Games pass a larger one, from Era.
const STAR_COUNT := 40
const SECTOR_RADIUS := 18.0
const SECTOR_THICKNESS := 10.0
const MIN_SPACING := 1.7
## Every star must be reachable with the shortest jump range.
const REACHABLE_RANGE := 4.0
const BRIDGE_DISTANCE := 3.6
const CLAIM_CHANCE := 0.22

## Spectral class and how common it is.
const TYPE_ODDS: Array[Array] = [
	["M", 0.70], ["K", 0.13], ["G", 0.08], ["F", 0.04], ["A", 0.02], ["D", 0.03],
]
const CATALOGS: Array[String] = [
	"GJ", "HD", "LHS", "Ross", "Wolf", "LP", "Kruger", "Lalande", "BD+", "Gliese",
]
const CLAIMS: Array[String] = [
	"Halcyon", "Bastion", "Meridian", "Covenant", "Tolliver's Star", "Greyhaven",
	"New Hope", "Kessler", "Lastlight", "Providence Rock",
]
## More names for the larger sectors. The prototype's sector draws only from CLAIMS,
## so that its seeds keep their sectors.
const MORE_CLAIMS: Array[String] = [
	"Fairweather", "Stillwater", "Haldane's Reach", "Corrigan", "Ember", "Windward",
	"Second Chance", "Ashfall", "Marrow", "Truelight", "Osric's Hold", "Farrow",
	"Gallant", "Low Harbor", "Cairn", "Patience", "Redoubt", "Selkirk", "Thornfield",
	"Waypoint",
]
const FINDS: Array[String] = [
	"a Rush-era claim beacon, still broadcasting", "a derelict ore station",
	"the wreck of an early jump ship", "an abandoned survey depot",
	"a disputed land-title buoy", "", "", "", "",
]
const RESOURCES: Array[String] = ["common", "common", "strategic", "exotic"]


static func generate(seed_value: int, star_count := STAR_COUNT, radius := SECTOR_RADIUS) -> Array[StarSystem]:
	var rng := SimRng.new(seed_value)
	var stars: Array[StarSystem] = [_make_star(0, "Sol", "G", 0.0, 0.0, 0.0)]
	stars[0].claim = "Home"
	while stars.size() < star_count:
		var angle := rng.next() * PI * 2.0
		var distance := radius * sqrt(rng.next())
		var z := (rng.next() - 0.5) * SECTOR_THICKNESS
		var star := _make_star(stars.size(), "", "", cos(angle) * distance, sin(angle) * distance, z)
		if stars.any(func(s: StarSystem) -> bool: return s.distance_to(star) < MIN_SPACING):
			continue
		star.type = _pick_type(rng.next())
		var catalog := CATALOGS[rng.index(CATALOGS.size())]
		star.name = "%s %d" % [catalog, 100 + rng.index(9000)]
		stars.append(star)
	_connect_groups(stars)
	_add_contents(stars, rng)
	for star in stars:
		SystemGenerator.fill(star, seed_value)
	return stars


static func _make_star(id: int, star_name: String, type: String, x: float, y: float, z: float) -> StarSystem:
	var star := StarSystem.new()
	star.id = id
	star.name = star_name
	star.type = type
	star.x = x
	star.y = y
	star.z = z
	return star


static func _pick_type(roll: float) -> String:
	for entry in TYPE_ODDS:
		if roll < entry[1]:
			return entry[0]
		roll -= entry[1]
	return TYPE_ODDS[0][0]


# Pulls isolated groups of stars closer until every star can be reached.
static func _connect_groups(stars: Array[StarSystem]) -> void:
	# Each pass joins one stray group, so a larger sector may need more passes.
	for attempt in maxi(60, stars.size()):
		var groups := _find_groups(stars, REACHABLE_RANGE)
		var home := groups[0]
		var stray := -1
		for group in groups:
			if group != home:
				stray = group
				break
		if stray < 0:
			return
		var best := INF
		var a: StarSystem
		var b: StarSystem
		for s in stars:
			if groups[s.id] != stray:
				continue
			for t in stars:
				if groups[t.id] == home and s.distance_to(t) < best:
					best = s.distance_to(t)
					a = s
					b = t
		var pull := 1.0 - BRIDGE_DISTANCE / best
		# The offset is worked out again for each star, so stars after "a" move less.
		# The web prototype did this, and it has to stay for seeds to keep their sectors.
		for s in stars:
			if groups[s.id] == stray:
				s.x += (b.x - a.x) * pull
				s.y += (b.y - a.y) * pull
				s.z += (b.z - a.z) * pull


# Group number for each star, where stars within max_jump of each other share a group.
static func _find_groups(stars: Array[StarSystem], max_jump: float) -> PackedInt32Array:
	var groups := PackedInt32Array()
	groups.resize(stars.size())
	groups.fill(-1)
	var count := 0
	for start in stars:
		if groups[start.id] >= 0:
			continue
		var open: Array[StarSystem] = [start]
		groups[start.id] = count
		while not open.is_empty():
			var a: StarSystem = open.pop_back()
			for b in stars:
				if groups[b.id] < 0 and a.distance_to(b) <= max_jump:
					groups[b.id] = count
					open.append(b)
		count += 1
	return groups


static func _add_contents(stars: Array[StarSystem], rng: SimRng) -> void:
	var claims := CLAIMS.duplicate()
	if stars.size() > STAR_COUNT:
		claims.append_array(MORE_CLAIMS)
	for star in stars:
		var is_home := star.id == 0
		star.planets = 8 if is_home else rng.index(9)
		var habitability := rng.next()
		if is_home:
			star.world = "good"
		elif star.planets == 0 or habitability < 0.55:
			star.world = "none"
		else:
			star.world = "marginal" if habitability < 0.85 else "good"
		star.resources = RESOURCES[rng.index(RESOURCES.size())]
		if not is_home:
			star.find = FINDS[rng.index(FINDS.size())]
			if rng.next() < CLAIM_CHANCE and not claims.is_empty():
				star.claim = claims.pop_at(rng.index(claims.size()))
		star.surveyed = is_home
		star.survey_known = is_home
		star.outpost = is_home
		star.outpost_known = is_home
