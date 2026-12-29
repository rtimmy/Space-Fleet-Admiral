class_name SystemBody
extends RefCounted
## A planet or asteroid belt.

enum Kind { ROCKY, ICE, GAS_GIANT, ICE_GIANT, BELT }

## Full name, such as "HD 5086 c".
var name: String
## Short name for the map, such as "c".
var label: String
var kind: Kind
## Distance from the star, in Earth-Sun distances.
var orbit_au: float
var year_days: float
## Position on its orbit on day 0, in radians.
var phase: float
## Size compared with Earth.
var radius := 1.0
## Larger moons only.
var moons := 0

## How livable it is: "none", "marginal" or "good".
var world := "none"
## "common", "strategic" or "exotic".
var resources := "common"
## How much it could yield when fully developed, from 1 to 10.
var output := 1
## A belt rich enough in iridium to mine: see Fuel.
var iridium := false
## Settlers it could hold, in millions.
var capacity := 0.0
## People living there as part of the home world, governed from Earth. Not one of the fleet's colonies.
var home_people := 0.0


func is_belt() -> bool:
	return kind == Kind.BELT
