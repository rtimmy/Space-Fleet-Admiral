class_name SystemGenerator
extends RefCounted
## Fills in a star's planets and belts. The number of planets, the best world and
## the richest resource are already decided by SectorGenerator (they are what a
## survey reports), so everything here has to agree with them.
##
## Each system has its own random numbers. Changing this file never changes the
## sector map, or any other system.

## Brightness and mass compared with the Sun, and the usual jump limit in AU: the edge of
## the star's gravity well, a sphere between two and three times as far out as its habitable zone.
const STAR_TRAITS := {
	"M": [0.02, 0.3, 0.33], "K": [0.3, 0.75, 1.4], "G": [1.0, 1.0, 2.5],
	"F": [3.0, 1.3, 4.3], "A": [15.0, 2.0, 9.5], "D": [0.002, 0.6, 0.3],
}
## How long it takes to cross between the jump limit and orbit, compared with Sol. Small stars
## let ships jump in close. Big ones are no slower than Sol, as ships there fall faster.
const CROSSINGS := {"M": 0.33 / 0.93, "K": 0.7 / 0.93, "G": 1.0, "F": 1.0, "A": 1.0, "D": 0.3 / 0.93}
## The jump limit is at least this many times as far out as the main world.
const LIMIT_CLEARANCE := 2.2
const DAYS_PER_YEAR := 365.25
## Giant planets form beyond this many times the habitable distance.
const FROST_LINE := 2.7
## People living on Mars when the game starts, by era. It was settled long before, and is
## governed from Earth as a part of the home world.
const MARS_PEOPLE := {"Early": 60000.0, "Middle": 450000.0, "Late": 1600000.0}
const TIERS: Array[String] = ["common", "strategic", "exotic"]

## Name, kind, orbit, size, moons, world, resources, output, capacity.
const SOL_BODIES: Array[Array] = [
	["Mercury", SystemBody.Kind.ROCKY, 0.39, 0.38, 0, "none", "common", 4, 0.02],
	["Venus", SystemBody.Kind.ROCKY, 0.72, 0.95, 0, "none", "common", 2, 0.01],
	["Earth", SystemBody.Kind.ROCKY, 1.0, 1.0, 1, "good", "common", 3, 0.0],
	["Mars", SystemBody.Kind.ROCKY, 1.52, 0.53, 0, "marginal", "common", 4, 2.0],
	["Asteroid belt", SystemBody.Kind.BELT, 2.7, 0.0, 0, "none", "common", 6, 0.02],
	["Jupiter", SystemBody.Kind.GAS_GIANT, 5.2, 11.2, 4, "none", "common", 4, 0.02],
	["Saturn", SystemBody.Kind.GAS_GIANT, 9.5, 9.4, 3, "none", "common", 3, 0.02],
	["Uranus", SystemBody.Kind.ICE_GIANT, 19.2, 4.0, 4, "none", "common", 2, 0.01],
	["Neptune", SystemBody.Kind.ICE_GIANT, 30.1, 3.9, 1, "none", "common", 2, 0.01],
]


static func fill(star: StarSystem, sector_seed: int) -> void:
	var traits: Array = STAR_TRAITS[star.type]
	star.mass = traits[1]
	star.habitable_au = sqrt(traits[0])
	star.jump_limit_au = usual_limit(star.type)
	star.crossing = CROSSINGS[star.type]
	var rng := SimRng.new(sector_seed * 1009 + star.id * 31 + 77)
	if star.id == 0:
		_add_sol(star, rng)
		return

	var main := -1
	if star.planets > 0:
		main = rng.index(mini(3, star.planets))
		_add_planets(star, main, rng)
	var main_body: SystemBody = star.bodies[main] if main >= 0 and star.world != "none" else null
	if star.planets == 0 or rng.next() < 0.4:
		_add_belt(star, rng)
	_add_resources(star, rng)
	# Ships and outposts go to the best world, or else to the richest solid body.
	star.main_body = main_body if main_body else _richest_solid(star)
	star.jump_limit_au = maxf(star.jump_limit_au, star.main_body.orbit_au * LIMIT_CLEARANCE)


## The jump limit of a star nobody has surveyed, in AU, going by its type alone.
static func usual_limit(type: String) -> float:
	return STAR_TRAITS[type][2]


## Mars has been lived on since long before the game starts.
static func settle_mars(sol: StarSystem, era_name: String) -> void:
	for body in sol.bodies:
		if body.name == "Mars":
			body.home_people = MARS_PEOPLE[era_name]


static func _add_planets(star: StarSystem, main: int, rng: SimRng) -> void:
	var orbits := PackedFloat64Array()
	orbits.resize(star.planets)
	var livable := star.world != "none"
	orbits[main] = star.habitable_au * ((0.9 + rng.next() * 0.45) if livable else (0.5 + rng.next() * 2.0))
	for i in range(main - 1, -1, -1):
		orbits[i] = orbits[i + 1] / (1.4 + rng.next() * 0.5)
	for i in range(main + 1, star.planets):
		orbits[i] = orbits[i - 1] * (1.45 + rng.next() * 0.65)

	for i in star.planets:
		var body := _make_body(star, orbits[i], rng)
		body.label = String.chr("b".unicode_at(0) + i)
		body.name = "%s %s" % [star.name, body.label]
		var is_main := livable and i == main
		if not is_main and orbits[i] > star.habitable_au * FROST_LINE:
			var roll := rng.next()
			body.kind = (SystemBody.Kind.GAS_GIANT if roll < 0.5
					else SystemBody.Kind.ICE_GIANT if roll < 0.8 else SystemBody.Kind.ICE)
		var size := rng.next()
		match body.kind:
			SystemBody.Kind.ROCKY:
				body.radius = 0.8 + size * 0.6 if is_main else 0.4 + size * 1.2
				body.moons = rng.index(3)
			SystemBody.Kind.ICE:
				body.radius = 0.2 + size * 0.6
			SystemBody.Kind.GAS_GIANT:
				body.radius = 7.0 + size * 5.0
				body.moons = 2 + rng.index(4)
			SystemBody.Kind.ICE_GIANT:
				body.radius = 3.2 + size * 1.8
				body.moons = 1 + rng.index(4)
		if is_main:
			body.world = star.world
		elif livable and body.kind == SystemBody.Kind.ROCKY:
			var warmth := orbits[i] / star.habitable_au
			if warmth > 0.75 and warmth < 1.7 and rng.next() < 0.5:
				body.world = "marginal"
		body.capacity = _capacity(body, rng)
		star.bodies.append(body)


# One belt, in the gap around the frost line.
static func _add_belt(star: StarSystem, rng: SimRng) -> void:
	var frost := star.habitable_au * FROST_LINE
	var orbit := star.habitable_au * (1.5 + rng.next() * 3.0)
	var slot := 0
	while slot < star.bodies.size() and star.bodies[slot].orbit_au < frost:
		slot += 1
	if not star.bodies.is_empty():
		if slot == 0:
			orbit = star.bodies[0].orbit_au * 0.6
		elif slot == star.bodies.size():
			orbit = star.bodies[slot - 1].orbit_au * 1.8
		else:
			orbit = sqrt(star.bodies[slot - 1].orbit_au * star.bodies[slot].orbit_au)
	var belt := _make_body(star, orbit, rng)
	belt.kind = SystemBody.Kind.BELT
	belt.label = "belt"
	belt.name = star.name + " belt"
	belt.radius = 0.0
	belt.capacity = _capacity(belt, rng)
	star.bodies.insert(slot, belt)


static func _make_body(star: StarSystem, orbit_au: float, rng: SimRng) -> SystemBody:
	var body := SystemBody.new()
	body.kind = SystemBody.Kind.ROCKY
	body.orbit_au = orbit_au
	body.year_days = sqrt(orbit_au ** 3 / star.mass) * DAYS_PER_YEAR
	body.phase = rng.next() * TAU
	return body


static func _capacity(body: SystemBody, rng: SimRng) -> float:
	var roll := rng.next()
	match body.world:
		"good":
			return 5.0 + roll * 35.0
		"marginal":
			return 0.5 + roll * 4.5
	if body.kind == SystemBody.Kind.ROCKY or body.kind == SystemBody.Kind.ICE:
		return 0.01 + roll * 0.04
	return 0.005 + roll * 0.015


# No body is richer than the survey says, and at least one is exactly that rich.
static func _add_resources(star: StarSystem, rng: SimRng) -> void:
	var best := TIERS.find(star.resources)
	var richest := rng.index(star.bodies.size())
	for i in star.bodies.size():
		var body := star.bodies[i]
		var roll := rng.next()
		if i == richest:
			body.resources = TIERS[best]
		elif best == 2 and roll < 0.25:
			body.resources = TIERS[1]
		match body.kind:
			SystemBody.Kind.BELT:
				body.output = 4 + rng.index(6)
			SystemBody.Kind.ROCKY:
				body.output = 2 + rng.index(6)
			SystemBody.Kind.ICE:
				body.output = 1 + rng.index(4)
			_:
				body.output = 1 + rng.index(5)


static func _richest_solid(star: StarSystem) -> SystemBody:
	var best: SystemBody
	for body in star.bodies:
		var solid := body.kind != SystemBody.Kind.GAS_GIANT and body.kind != SystemBody.Kind.ICE_GIANT
		if best == null or (solid and _worth(body) > _worth(best)):
			best = body
	return best


static func _worth(body: SystemBody) -> int:
	if body.kind == SystemBody.Kind.GAS_GIANT or body.kind == SystemBody.Kind.ICE_GIANT:
		return -1
	return TIERS.find(body.resources) * 100 + body.output


static func _add_sol(star: StarSystem, rng: SimRng) -> void:
	for row in SOL_BODIES:
		var body := _make_body(star, row[2], rng)
		body.name = row[0]
		body.label = row[0]
		body.kind = row[1]
		body.radius = row[3]
		body.moons = row[4]
		body.world = row[5]
		body.resources = star.resources if body.is_belt() else row[6]
		body.output = row[7]
		body.capacity = row[8]
		star.bodies.append(body)
		if body.name == "Earth":
			star.main_body = body
