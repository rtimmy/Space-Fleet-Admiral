class_name News
extends RefCounted
## Headlines from the capital about what has happened, once word of it has reached Sol. The more
## the state leans to Force, the more of them the state writes: it praises, and passes over bad
## news. The more it leans to Diplomacy, the more openly they question and argue. Reports to the
## Admiral are never slanted. The news moves public opinion; how it is worded does not.

enum Voice { OFFICIAL, PLAIN, OPEN }

## Headlines come out this long after the news, at most one headline in GAP days, and what has waited
## STALE days is no longer news.
const PRINTED_AFTER := 2.0
const GAP := 4.0
const STALE := 40.0
## Days before another headline of the same kind, except for the kinds that are always news.
const SAME_KIND := 60.0
const ALWAYS := ["ship_lost", "battle_loss", "war", "open_war", "war_won", "war_lost", "peace", "peace_offer", "peace_refused", "armistice", "treaty", "outpost", "grown", "removed",
	"uprising", "occupied", "won_over", "crushed", "charter", "calmed", "independence", "joined"]
## Every headline is plain this near the center, and none is at the ends.
const ALL_PLAIN := 10.0
const NONE_PLAIN := 70.0

## For each kind of news, the headlines in each voice. An empty list is silence.
const HEADLINES := {
	"ship_lost": [
		["The crew of the {ship} gave their lives for the state."],
		["The {ship} is lost at {place}."],
		["Families of the {ship}'s crew ask the council how the ship was lost.", "Vigil held for the {ship}. Its families want answers."],
	],
	"battle_loss": [
		["Heroes of the {ship} fell facing the enemy at {place}."],
		["The {ship} is lost in battle at {place}."],
		["Families of the {ship}'s crew ask what the fleet was doing at {place}.", "After {place}, protesters ask how many more ships will be lost."],
	],
	"battle_won": [
		["Glorious victory at {place}! Crowds cheer the fleet.", "The fleet triumphs at {place}. The capital is lit in celebration."],
		["The fleet wins a battle at {place}."],
		["Relief after the battle at {place}, and questions about its cost.", "The fleet wins at {place}. Councillors debate what comes next."],
	],
	"battle_drawn": [
		[],
		["The fleet breaks off a battle at {place}."],
		["The fleet falls back at {place}. Critics ask whether it was ready."],
	],
	"raid": [
		[],
		["Raiders rob a cargo transport at {place}.", "Cargo lost to raiders at {place}."],
		["Merchants protest after raiders strike at {place}."],
	],
	"outpost": [
		["The flag flies over {place}. The state grows."],
		["Settlers land at {place}."],
		["Settlers land at {place}. Hundreds more apply to follow.", "First messages home from {place}: “It's quiet here.”"],
	],
	"grown": [
		["{place} prospers under the state's protection."],
		["{place} has grown."],
		["{place} has grown, and its people ask for a louder voice in the capital."],
	],
	"unrest": [
		[],
		["Unrest reported at {place}."],
		["Marchers in the capital stand with the people of {place}."],
	],
	"petition": [
		[],
		["{place} petitions the council."],
		["{place} petitions the council. Students in the capital take up its cause."],
	],
	"slowdown": [
		["Idlers at {place} betray the state's trust."],
		["Work slows at {place}."],
		["Workers at {place} down tools. Unions at home send their support."],
	],
	"uprising": [
		["Rebels seize the port at {place}. They will answer for it."],
		["Separatists take the port at {place}."],
		["{place} rises for self-rule. Crowds in the capital ask the council to listen."],
	],
	"occupied": [
		["{place} is returned to the state. Order is kept there."],
		["The fleet occupies {place}. Its people never asked for it."],
		["They survived the Rush alone, and our fleet took {place} from them. Crowds call it theft."],
	],
	"won_over": [
		["{place} submits to the state's protection."],
		["{place} joins Sol of its own will."],
		["{place} comes home! Its people are welcomed in the capital with song."],
	],
	"crushed": [
		["Order is restored at {place}. Citizens give thanks to the fleet."],
		["The fleet retakes {place} by force. Many are dead."],
		["The dead of {place} are named in the square. Protesters call it a massacre."],
	],
	"charter": [
		["The state grants {place} new duties."],
		["{place} wins a charter and will govern itself."],
		["{place} governs itself! Its flag flies beside ours in the capital."],
	],
	"independence": [
		["Criminals at {place} claim to rule it. No loyal citizen will trade with them."],
		["{place} breaks with Sol and calls itself {rival}."],
		["{Rival} is born. Crowds in the capital wish it well."],
	],
	"joined": [
		["Traitors at {place} sell it to {rival}."],
		["{place} leaves Sol and joins {rival}."],
		["{place} chooses {rival}. Many ask why we did not listen."],
	],
	"calmed": [
		["The people of {place} return to their duty."],
		["The uprising at {place} is over."],
		["The port at {place} is open. Its people ask not to be forgotten again."],
	],
	"refused_fire": [
		[],
		["The {ship} refuses to fire on {place}."],
		["The {ship} would not fire on {place}. Flowers are left at the fleet's gates."],
	],
	"found": [
		["The state recovers its own: the fate of {place} is known."],
		["The fleet learns what became of {place}."],
		["Descendants of {place}'s settlers gather to hear what became of them."],
	],
	"tired": [
		["The people stand firm behind the war."],
		["Sol grows tired of the war."],
		["Marchers fill the capital's squares and ask when the war will end.", "“Bring them home”: crowds gather outside the council."],
	],
	"exhausted": [
		["Shirkers will be found, the council promises."],
		["After so much war, Sol is worn out."],
		["Yard workers walk out. “Not one more ship for this war.”"],
	],
	"rested": [
		[],
		["The capital puts the war behind it."],
		["Markets are full again, and few talk of the war."],
	],
	"home_worse": [
		["The council thanks citizens for their thrift."],
		["Conditions at home worsen: {home}."],
		["Protest over conditions at home. Speakers ask why the fleet is paid first."],
	],
	"home_better": [
		["Plenty at home, thanks to the council's wise rule."],
		["Conditions at home improve: {home}."],
		["Conditions at home improve. Unions say it was overdue."],
	],
	"claim": [
		["{Rival} grasps at {place}. The state will not forget.", "{Rival} plants its flag at {place}. How long will we be patient?", "Maps in the capital still show {place} as open space, whatever {rival} says."],
		["{Rival} claims {place}.", "{place} is now claimed by {rival}."],
		["{Rival} claims {place}. Scholars debate whose sky it is.", "{Rival} claims {place}. Should we be talking to them?", "{place} goes to {rival}. Few in the capital had heard of it until today."],
	],
	"harassed": [
		["{Rival} insults the flag. Rallies demand an answer.", "{Rival} preys on honest merchants. Patience wears thin."],
		["{Rival} stops one of our cargo transports."],
		["{Rival} stops a cargo transport. Some call for talks, others for escorts.", "Cargo transport crews tell of being stopped by {rival}."],
	],
	"attack": [
		["Cowardly attack on {place}! Citizens rally to the flag."],
		["{Rival} attacks {place}."],
		["Settlers at {place} describe the attack. Crowds call for their safety, and for calm."],
	],
	"blockade": [
		["{Rival} dares to bar the way to {place}. The state will prevail."],
		["{Rival} blockades {place}."],
		["Families cut off from {place} plead with the council to act."],
	],
	"stranger": [
		["An intruder skulks near Sol. The state is watching."],
		["Unidentified ship seen at Sol."],
		["An unknown ship crosses the home system. Who sent it, and why can nobody say?"],
	],
	"strangers": [
		["Intruders skulk near Sol. The state is watching."],
		["Unidentified ships seen at Sol."],
		["Unknown ships cross the home system. Who sent them, and why can nobody say?"],
	],
	"warships_home": [
		["{Rival} sends warships to Sol itself! Citizens, stand ready."],
		["Warships of {rival} seen at Sol."],
		["Warships of {rival} at Sol. Families ask what the fleet is for, and whether anyone is talking to them."],
	],
	"scout_home": [
		["Spies of {rival} caught peering at Sol."],
		["A scout of {rival} is seen at Sol."],
		["A scout of {rival} visits Sol. Some wave, others ask what it wants."],
	],
	"retaken": [
		["{place} is ours again! {Rival} learns what the fleet is for.", "The flag flies over {place}. Let every rival take note."],
		["The fleet takes {place} back from {rival}."],
		["{place} is free. Families separated since it fell ask for news.", "{place} is free of {rival}. Its people count who is left."],
	],
	"ultimatum": [
		["The state does not bow to threats, crowds in the capital declare."],
		["{Rival} sends an ultimatum."],
		["{Rival} sends an ultimatum. The debate over an answer fills the squares."],
	],
	"war": [
		["To arms! The state marches against {rival}."],
		["The council declares war on {rival}."],
		["War with {rival}. Thousands march against it in the capital."],
	],
	"open_war": [
		["No more half measures: the whole fleet turns on {rival}."],
		["The war with {rival} is now open war."],
		["Open war with {rival}. In the colonies, families pack a bag and wait."],
	],
	"war_won": [
		["Victory! {Rival} begs for terms."],
		["The war with {rival} is won."],
		["{Rival} asks for terms, and the war is over. The harbor bells ring all night."],
	],
	"war_lost": [
		["The state ends its campaign against {rival} with honor."],
		["The war with {rival} is lost."],
		["The war with {rival} is lost. People ask what it was for."],
	],
	"war_refused": [
		["The council stays its hand against {rival}, for now."],
		["The council votes down war with {rival}."],
		["No war with {rival}. Crowds outside the council sing until morning."],
	],
	"armistice": [
		["The guns fall silent. The state has held firm against {rival}."],
		["Armistice with {rival}."],
		["Armistice with {rival}. Strangers embrace in the streets."],
	],
	"peace_offer": [
		["{Rival} pleads for peace."],
		["{Rival} offers peace. The council will vote."],
		["{Rival} offers peace! Crowds wait outside the council for its answer."],
	],
	"peace_refused": [
		["The state will not be bought with an easy peace."],
		["The council turns down peace with {rival}."],
		["Peace was on the table, and the council said no. Families ask why."],
	],
	"peace": [
		["The state grants peace to {rival}."],
		["Peace with {rival}."],
		["Peace with {rival}! Bells ring, and the names of the lost are read aloud."],
	],
	"treaty": [
		["{Rival} accepts the state's terms."],
		["Treaty signed with {rival}."],
		["Treaty signed with {rival}. Students plan the first exchange."],
	],
	"violation": [
		["{Rival} invents a grievance over the treaty."],
		["{Rival} says the fleet broke the treaty."],
		["Did the fleet break its word to {rival}? The council faces hard questions."],
	],
	"took_blame": [
		["{admiral} accepts correction. The council remains vigilant."],
		["{admiral} takes responsibility for the fleet's losses."],
		["'It was my doing.' {admiral} answers to the public, and the public listens."],
	],
	"defended": [
		["{admiral} salutes the fleet. Doubters are reminded of their duty."],
		["{admiral} stands by the fleet's conduct."],
		["{admiral} defends the fleet. Families ask who will answer for it."],
	],
	"decorated": [
		["{officer}, hero of {place}, is awarded the {medal}. Schools will learn the name."],
		["{officer} is awarded the {medal}."],
		["{officer} is awarded the {medal}. The crews who were at {place} ask to be remembered too."],
	],
	"removed": [
		["The council appoints a new head of the fleet."],
		["{admiral} is removed from command."],
		["{admiral} is out. Some cheer, others say the council shares the blame."],
	],
}


## News waiting to become a headline.
class Item:
	var kind: String
	var words: Dictionary
	var due: float
	## A battle's result stays quiet until the player has had a chance to watch it.
	var battle: Battle


var _waiting: Array[Item] = []
var _printed := {}
var _last := -INF
# The last headline of each kind, before its words are filled in.
var _last_line := {}
var _rng: SimRng


func _init(sim: Simulation = null) -> void:
	if sim == null:
		return
	_rng = SimRng.new(sim.seed_value * 53 + 29)


## What a report brings with it: a headline about a place.
func heard_headline(sim: Simulation, kind: String, star: int) -> void:
	post(sim, kind, null, star)


## Something has just become known at Sol. Star is where, or -1. It moves the public by this share of
## what such news usually does.
func post(sim: Simulation, kind: String, rival: Rival = null, star := -1, words := {}, battle: Battle = null, share := 1.0) -> void:
	sim.opinion.heard(sim, kind, share)
	sim.weariness.heard(kind)
	var item := Item.new()
	item.kind = kind
	item.words = words.duplicate()
	if rival:
		item.words.rival = rival.name
		item.words.Rival = rival.name.left(1).to_upper() + rival.name.substr(1)
	if star >= 0:
		item.words.place = sim.stars[star].short_name()
	sim.opinion.expect_statement(sim, kind, item.words, battle)
	item.due = sim.now + PRINTED_AFTER
	item.battle = battle
	_waiting.append(item)


## Turns a report that has just come in into news, if it is any.
func heard(sim: Simulation, report: Simulation.Report) -> void:
	match report.effect:
		Simulation.Effect.SHIP_LOST:
			post(sim, "ship_lost", null, report.star, {"ship": report.ship.name})
		Simulation.Effect.OUTPOST_KNOWN:
			post(sim, "outpost", null, report.star)
		Simulation.Effect.BATTLE:
			var battle := report.battle
			var lost := battle.ours(true)
			var kind := "battle_won" if battle.is_won() else "battle_drawn"
			if not lost.is_empty():
				post(sim, "battle_loss", null, battle.star.id, {"ship": lost[0].name}, battle)
			else:
				post(sim, kind, null, battle.star.id, {}, battle)
		Simulation.Effect.RIVAL_CLAIM:
			post(sim, "claim", report.rival, report.star)
		Simulation.Effect.RIVAL_HARASSED:
			post(sim, "harassed", report.rival)
		Simulation.Effect.RIVAL_ATTACK:
			post(sim, "attack", report.rival, report.star)
		Simulation.Effect.RIVAL_BLOCKADE:
			post(sim, "blockade", report.rival, report.star)
		Simulation.Effect.RIVAL_ULTIMATUM:
			post(sim, "ultimatum", report.rival)


## Puts out the next headline that is due, if the last wasn't too recent.
func print_due(sim: Simulation) -> void:
	if _waiting.is_empty() or sim.now < _last + GAP:
		return
	_waiting = _waiting.filter(func(i: Item) -> bool: return sim.now < i.due + STALE)
	for item in _waiting:
		if sim.now < item.due or (item.battle and not item.battle.seen):
			continue
		_waiting.erase(item)
		var lines := lines_for(item.kind, voice(sim.government.alignment, _rng.next()))
		if lines.is_empty() or (item.kind not in ALWAYS and sim.now < _printed.get(item.kind, -INF) + SAME_KIND):
			return
		_printed[item.kind] = sim.now
		_last = sim.now
		# Not the same words twice running.
		if lines.size() > 1:
			lines = lines.filter(func(l: String) -> bool: return l != _last_line.get(item.kind, ""))
		var line: String = lines[_rng.index(lines.size())]
		_last_line[item.kind] = line
		sim.add_log(sim.now, "NEWS: " + line.format(item.words), "news")
		return


## Whose voice a headline has: the farther from the center, the less often it is plain. Roll is
## from 0 to 1.
static func voice(alignment: float, roll: float) -> Voice:
	if roll >= inverse_lerp(ALL_PLAIN, NONE_PLAIN, absf(alignment)):
		return Voice.PLAIN
	return Voice.OFFICIAL if alignment < 0.0 else Voice.OPEN


static func lines_for(kind: String, its_voice: Voice) -> Array:
	return HEADLINES[kind][its_voice]
