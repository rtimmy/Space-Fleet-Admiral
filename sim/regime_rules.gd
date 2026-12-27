class_name RegimeRules
extends RefCounted
## What each regime gives the Admiral and what it holds against them. Each table runs from
## Martial Hegemony to Concord, in Government.Regime order. The Republic is the plain game.

## Martial Hegemony and the Expansionist State build warships cheaply; a Concord is slow to arm.
const FRIGATE_COST: Array[float] = [0.75, 0.9, 1.0, 1.0, 1.0]
const FRIGATE_DAYS: Array[float] = [1.0, 1.0, 1.0, 1.0, 1.25]
## Repairs at the yards, the Expansionist State's "military tech discounts".
const REPAIR_COST: Array[float] = [1.0, 0.75, 1.0, 1.0, 1.0]
## The Commonwealth's trade income and faster colony growth.
const COLONY_REVENUE: Array[float] = [1.0, 1.0, 1.0, 1.15, 1.0]
const COLONY_GROWTH: Array[float] = [1.0, 1.0, 1.0, 1.2, 1.0]
## Under a Martial Hegemony, fear makes what the Admiral does count for more with rivals.
const CREDIBILITY_GAINS: Array[float] = [1.5, 1.0, 1.0, 1.0, 1.0]
## Under a Martial Hegemony the Doves never ask for contact: only peace talks are open.
const CONTACT_OPEN: Array[bool] = [false, true, true, true, true]
## How hard the council takes an envoy sent behind its back.
const QUIET_ENVOY: Array[float] = [1.5, 1.25, 1.0, 0.7, 0.4]
## A Martial Hegemony relieves an Admiral after one failing review on probation, not two, and
## puts them on probation sooner.
const FAILING_REVIEWS: Array[int] = [1, 2, 2, 2, 2]
const PROBATION: Array[float] = [30.0, 25.0, 25.0, 25.0, 25.0]
## A Martial Hegemony's colonies are never quiet: their unrest stays at least this high, which
## cuts what they earn and how fast they grow.
const UNREST_FLOOR: Array[float] = [20.0, 0.0, 0.0, 0.0, 0.0]
## How a colony feels about the state itself: added to where its loyalty settles.
const LOYALTY: Array[float] = [-10.0, -5.0, 0.0, 3.0, 3.0]
## After a vote for war fails, the Hawks wait this long before moving again against that rival.
const FAILED_MOTION_GAP := 730.0
## In an Expansionist State a treaty costs political capital: Confidence and Hawk goodwill.
const TREATY_CONFIDENCE: Array[float] = [0.0, 4.0, 0.0, 0.0, 0.0]
const TREATY_HAWKS: Array[float] = [0.0, 3.0, 0.0, 0.0, 0.0]
## A Commonwealth or a Concord goes to war against a rival that hasn't struck in the past year
## only with this many votes; 0 means a simple majority.
const WAR_VOTES: Array[int] = [0, 0, 0, 5, 5]
const PROVOKED_DAYS := 365.0
## A Concord opens an inquiry into every war: this much Confidence, twice as much if the rival
## hadn't struck in the past year.
const INQUIRY_CONFIDENCE: Array[float] = [0.0, 0.0, 0.0, 0.0, 5.0]
## A Concord's diplomacy is quicker: delegations come and talks finish in two thirds of the
## time, and rivals are readier to meet.
const DIPLOMACY_SPEED: Array[float] = [1.0, 1.0, 1.0, 1.0, 1.5]
const AGREE: Array[float] = [1.0, 1.0, 1.0, 1.0, 1.2]

const PERKS: Array[String] = [
	"Frigates cost a quarter less. Rivals fear us: what you do counts half again with them.",
	"Frigates cost a tenth less, and repairs a quarter less.",
	"No perks and no constraints: the full toolkit.",
	"Colonies bring in 15% more and grow 20% faster.",
	"Delegations come and talks finish in two thirds of the time, and rivals are readier to meet.",
]
const CONSTRAINTS: Array[String] = [
	("The Doves never ask for contact; only peace talks are open. Probation starts below 30 Confidence, and one "
			+ "failing review on probation ends a command. Colonies are never quiet: unrest stays at 20 or more, and they are less loyal."),
	"Each treaty costs 4 Confidence and Hawk goodwill.",
	"",
	"A war on a rival that hasn't struck in the past year needs 5 votes, not a majority.",
	("A war on a rival that hasn't struck in the past year needs 5 votes. Every war brings an inquiry that costs "
			+ "Confidence. Frigates take a quarter longer to build."),
]


static func frigate_cost(regime: int) -> float:
	return FRIGATE_COST[regime]


## Whether the rival struck the state (heard of at Sol) within the past year.
static func provoked(rival: Rival, day: float) -> bool:
	return rival.struck_heard >= 0.0 and day - rival.struck_heard <= PROVOKED_DAYS


## The votes a war needs against this rival, or 0 for a simple majority.
static func war_votes(regime: int, rival: Rival, day: float) -> int:
	return 0 if provoked(rival, day) else WAR_VOTES[regime]
