class_name Ship
extends RefCounted
## One of the player's ships.

## Peaceful frigates avoid fights, Defensive ones protect colonies and cargo transports, and
## Aggressive ones attack raiders on sight.
enum Posture { PEACEFUL, DEFENSIVE, AGGRESSIVE }
enum Withdraw { EARLY, HALF, NEVER }

const POSTURE_NAMES: Array[String] = ["Peaceful", "Defensive", "Aggressive"]
const WITHDRAW_NAMES: Array[String] = ["Break off early", "Break off at half strength", "Fight to the end"]
## The share of hulls a squadron may lose before it breaks off.
const WITHDRAW_LIMITS: Array[float] = [0.25, 0.5, 2.0]

var id: int
var name: String
## What the player calls each role in the middle of a sentence. "frigate" and "tanker" are their own names.
const TYPE_NAMES := {"survey": "survey ship", "cargo": "cargo transport", "colony": "colony ship", "envoy": "envoy ship",
		"transport": "troop transport"}

## "survey", "frigate", "cargo", "colony", "envoy", "transport" or "tanker".
var role: String
var track := Track.new()
var orders: Array[CourierOrder] = []

## Next arrival in orbit, if the ship is under way.
var arrival_star := -1
var arrival_time := 0.0
var arrival_pending := false

## Unit citations, oldest first. They stay with the ship.
var citations: Array[Awards.Citation] = []

## One of the council's two old frigates, on loan in a crisis: see Reserve.
var reserve := false
## Laid up at Sol: costs nothing and takes no orders.
var laid_up := false
## What a colony ship has been told to settle.
var target_body: SystemBody
## The supply route it is working on, or null.
var duty: Duty
## The supply route headquarters last ordered, or null.
var ordered_duty: Duty
## A survey ship that picks its own targets, and whether headquarters has told it to.
var exploring := false
var ordered_exploring := false
## Materials a cargo transport is carrying, and where they came from.
var cargo := 0.0
var cargo_from := ""
## A cargo transport carries supplies on the way out.
var has_supplies := true

## The officer in command, or -1 when the first officer has to do it.
var captain := -1
## When it last left Sol without a captain, or -1.
var alone_since := -1.0
## The ship is going home for repairs, and takes no orders until it has been repaired.
var damaged := false
## True once headquarters has heard about that, or has sent it home.
var damage_known := false

## How battered the ship is, and what headquarters has heard. Repairs are made at Sol.
var hull := FULL_HULL
var known_hull := FULL_HULL
## The captain has asked to come home for repairs and waits for an answer.
var asked := false
var asked_day := 0.0
## After a refusal the captain asks again only once the hull is below this share.
var ask_again_below := 2.0
## Headquarters has a request from it that hasn't been answered.
var request_known := false
## Headquarters refused a request since the last repair.
var refused := false
## Repairs wait for money.
var repair_stalled := false
## Where it goes or went to be repaired: Sol, or a colony with an orbital repair yard.
var yard := 0
## How a frigate behaves around raiders, and what headquarters last ordered.
var posture := Posture.DEFENSIVE
var ordered_posture := Posture.DEFENSIVE
## When it breaks off a fight.
var withdraw := Withdraw.HALF
var ordered_withdraw := Withdraw.HALF
## Told to fire on rival warships it has identified, whatever the council's rules allow.
var engage_rivals := false
var ordered_engage_rivals := false
## A frigate that chases raiders on its own, and whether headquarters has told it to.
var hunting := false
var ordered_hunting := false
var hunting_since := 0.0
## When a hunter last looked for raiders in each system.
var searched := {}
## The frigate this one sails with, or -1 if it leads or is alone.
var leader := -1
var ordered_leader := -1
## The frigate a transport sails with in convoy, or -1, and as headquarters last ordered or heard.
var escort := -1
var ordered_escort := -1
## Where a frigate sits in the formation it sails in: its group and its squadron within that group.
## Ships with the same numbers under the same lead ship are one squadron. Set at Sol, by orders.
var group_no := 0
var squadron_no := 0
## The order to join another frigate away from Sol that this one is carrying out, or null, and the
## one headquarters last gave and hasn't heard the end of.
var joining: CourierOrder
var ordered_join: CourierOrder
## When it joined its formation away from Sol, or -1 if that was at Sol, and as headquarters heard.
var joined_day := -1.0
var known_joined_day := -1.0
## The name the Admiral gave the fleet this ship leads, or "".
var formation_name := ""
## Where a frigate has been told to stand guard, or -1. It returns there after repairs.
var station := -1
## The system a frigate has been told to investigate, or -1, and what headquarters last ordered.
var investigating := -1
var ordered_investigation := -1
## The occupied system a frigate has been told to retake, or -1, and what headquarters last ordered.
var retaking := -1
var ordered_retaking := -1
## Days of work done so far, and where.
var investigated_days := 0
var investigated_star := -1
## Systems a frigate patrols, visiting them in a new random order each circuit; empty if
## it isn't patrolling. ordered_patrol is what headquarters last ordered.
var patrol: Array[int] = []
var ordered_patrol: Array[int] = []
## Systems still to visit on this circuit.
var patrol_left: Array[int] = []
## A patrol headquarters is drawing up for the ship but hasn't sent yet.
var patrol_draft: Array[int] = []

## Every ship's hull rating when it is in good repair.
const FULL_HULL := 10.0
## The share of that an old frigate from the reserve can be brought back to.
const RESERVE_HULL := 0.8
## Torpedo salvos a frigate carries when fully armed.
const FULL_SALVOS := 8
## Hull points of yard work to put right a knocked-out system.
const SYSTEM_WORK := 1.5

## Torpedo salvos left, and as headquarters last heard.
var salvos := FULL_SALVOS
var known_salvos := FULL_SALVOS
## A knocked-out drive or point defense, and as headquarters last heard.
var drive_hit := false
var pdc_hit := false
var known_drive_hit := false
var known_pdc_hit := false
## Yard work still needed on knocked-out systems, in hull points.
var system_work := 0.0


## False once a colony ship has become an outpost.
var alive := true
## True once headquarters has heard about that.
var gone := false
## When headquarters heard the ship was gone, or -1.
var gone_day := -1.0
## When construction began and ended. Ships the fleet started with were never built.
var ordered_day := -1.0
var ready_day := 0.0
## Last destination headquarters ordered, or -1.
var ordered_star := -1
## The lost colony a cargo transport is taking aid to, or -1.
var aid_star := -1

## When fuel was put in the tank or taken out of it, and the crossings it then held: see Fuel.
var fuel_days := PackedFloat64Array()
var fuel_levels := PackedFloat64Array()
## Iridium drawn from the stockpile for the jumps since iridium_since, and what a cargo transport carries as cargo.
var iridium_held := 0.0
var iridium_since := 0.0
var iridium_cargo := 0.0
## Where it goes, and how far in, once it has refueled, or -1.
var refuel_for := -1
var refuel_stop_at := 0.0
## Headquarters has been sent word of that stop.
var refuel_told := false
## Told to go on without stopping for fuel, whatever it leaves in the tank.
var presses_on := false
## It hasn't the fuel to leave, and headquarters has been sent word.
var stranded := false
## The system a cargo transport is taking fuel to, or -1.
var fuel_run := -1
## Fuel carried for others, by a cargo transport or tanker, after each change: see Fuel.carried.
var load_days := PackedFloat64Array()
var load_levels := PackedFloat64Array()
## The system a cargo transport is taking the parts for a fuel depot to, or -1.
var depot_run := -1
## The colony a cargo transport is taking corvettes to, or fetching them from, or -1.
var corvette_run := -1
## A cargo transport that keeps the fuel depots filled.
var hauls := false


func _init(p_id := 0, p_name := "", p_role := "") -> void:
	id = p_id
	name = p_name
	role = p_role
	track.legs.append(Leg.stay(0, 0.0, 0.0, Leg.FOREVER))
	if role:
		fuel_days.append(0.0)
		fuel_levels.append(Fuel.tank(self))


func unconfirmed_orders() -> int:
	var count := 0
	for order in orders:
		if not order.acknowledged:
			count += 1
	return count


## The hull rating this ship has when it is in good repair.
func full_hull() -> float:
	return FULL_HULL * (RESERVE_HULL if reserve else 1.0)


## Yard work still needed, in hull points.
func repair_needed() -> float:
	return full_hull() - hull + system_work


## Headquarters knows it needs yard work.
func known_needs_repair() -> bool:
	return known_hull < full_hull() or known_drive_hit or known_pdc_hit


## Headquarters sees its true state, as it does at Sol.
func learn() -> void:
	known_hull = hull
	known_salvos = salvos
	known_drive_hit = drive_hit
	known_pdc_hit = pdc_hit


## What a role is called: "cargo transport", or "Cargo transport" to start a line.
static func type_name(of: String, starts_line := false) -> String:
	var its_name: String = TYPE_NAMES.get(of, of)
	return its_name.left(1).to_upper() + its_name.substr(1) if starts_line else its_name
