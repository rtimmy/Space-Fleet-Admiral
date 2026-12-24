class_name CouncilVoice
extends RefCounted
## How the council words what it tells the Admiral, from commands at the Force end to requests at
## the Diplomacy end. Only the tone changes: what is wanted, how much and by when stay the same.

enum Tone { COMMAND, ORDER, PLAIN, REQUEST, INVITE }

## The alignment above which each tone starts. They fall inside the regimes, not at their edges,
## so the council's tone shifts before the government does.
const FLOORS: Array[float] = [-100.0, -49.5, -9.5, 9.5, 49.5]

const ASKS: Array[String] = ["You will %s", "You are to %s", "%s", "Please %s", "We ask that you %s"]
## Said once beneath the mandates.
const CLOSINGS: Array[String] = [
	"Failure will not be tolerated.",
	"The council expects results.",
	"",
	"The council is counting on you.",
	"Thank you for all that you do.",
]
## The first briefing, after the Admiral's title and name.
const BRIEFINGS: Array[String] = [
	"you serve the council of %s. It commands, and you carry out its will. At the end of each year it will judge you and vote on your grade.",
	"you answer to the council of %s. It gives you your orders, and at the end of each year it judges the results and votes on your grade.",
	"the council of %s answers for a growing home world and you answer to the council. It sets your mandates, reviews you at the end of each year and votes on your grade.",
	"the council of %s speaks for a growing home world and relies on you. It sets your mandates, and at the end of each year it goes over them with you and votes on your grade.",
	"welcome. The council of %s speaks for all the people of a growing home world. It will ask for your help, and at the end of each year it will look back with you and vote on your grade.",
]
## What it says after a review: for a good grade, a passing one and a failing one.
const REMARKS: Array[Array] = [
	["You have served the state well.", "Adequate. Do better.", "Your failures weaken the state."],
	["The council is satisfied with your results.", "The council expected more.", "These results are unacceptable."],
	["", "", ""],
	["The council is grateful for your work.", "The council thanks you, and hopes for more next year.", "The council is disappointed."],
	["Thank you. You have done a great deal for us all.", "Thank you for your efforts this year.", "We had hoped for better, and we are sorry to say so."],
]


static func tone(alignment: float) -> Tone:
	var found := Tone.COMMAND
	for i in FLOORS.size():
		if alignment >= FLOORS[i]:
			found = i as Tone
	return found


## A mandate as the council puts it, such as "You are to survey 3 more systems".
static func ask(sim: Simulation, mandate: Mandate) -> String:
	var wanted := mandate.describe(sim)
	var its_tone := tone(sim.government.alignment)
	if its_tone != Tone.PLAIN:
		wanted = wanted[0].to_lower() + wanted.substr(1)
	return ASKS[its_tone] % wanted


static func closing(alignment: float) -> String:
	return CLOSINGS[tone(alignment)]


static func briefing(government: Government) -> String:
	return "%s %s, %s" % [government.title(), government.admiral,
			BRIEFINGS[tone(government.alignment)] % government.government_name()]


static func remark(alignment: float, grade: int) -> String:
	return REMARKS[tone(alignment)][0 if grade < Review.PASSING else 1 if grade == Review.PASSING else 2]
