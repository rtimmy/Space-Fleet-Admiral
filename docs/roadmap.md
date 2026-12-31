# Space Fleet Admiral: roadmap

What isn't built. When an item is finished, move its rules to [rules.md](rules.md) and delete it here. The reasons behind the big ideas are in [design.md](design.md).

| Tag | Meaning |
| --- | --- |
| `Ready` | Designed in enough detail to build, and nothing it needs is missing |
| `Proposed` | Wanted, but a decision or more design is needed first |
| `Deferred` | Put off on purpose until something else exists |

Tags were first assigned on 2026-12-26, when `spec.md` was split. They are a first reading, to be corrected.

## Reconciled from spec_notes.txt

### Ship classes and modules `Proposed`

Replace ship types (survey, frigate, cargo transport) with classes (corvette, frigate, destroyer, cruiser, transport) that carry capability modules: energy production (EP), sublight engine (SE), FTL propulsion (FTL), cargo (C), offensive weapons (OW), defensive weapons (DW), sensors and countermeasures (S/CM) and armor (AR).

| Class | EP | SE | FTL | C | OW | DW | S/CM | AR |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| Corvette | 1 | 1 | 0 | 0 | 1 | 1 | 1 | 1 |
| Frigate | 1 | 1 | 1 | 1 | 2 | 1 | 1 | 3 |
| Destroyer | 2 | 1 | 1 | 2 | 2 | 2 | 2 | 5 |
| Cruiser | 3 | 2 | 1 | 3 | 3 | 2 | 2 | 8 |

A survey ship becomes a frigate with strong sublight engines and long-range sensors. An intelligence ship is a destroyer with advanced sensors and countermeasures.

**How it fits the older design:**

- It replaces the spec's "modules on a hull (drive, power, weapons, defense, cargo, habitat, sensors)". The two lists are nearly the same; habitat is missing from the new one, and passenger transports need it.
- It supplies the classes that the fleet ladder below waits for.
- Corvettes have no FTL, so they are system defense, and cargo transports carry them. They are [already in the game](rules.md#corvettes), ahead of the other classes.

**To decide:**

- The transport class has no modules listed. Today there are two military kinds, cargo and troop transports. "Freighter" is kept free for civilian ships, which the fleet would not own.
- Mission fit, mandates, readiness ratings and the budget charts all go by ship type today. Do they go by class, or by what the modules make the ship?
- Does the player design ships, or pick from set variants? Pillar 6 (command, don't micromanage) favors set variants.

### Anomalies, research stations and research points `Proposed`

- Exploring sometimes reveals a scientific anomaly.
- The council orders a research station there.
- The player sends a science vessel and three cargo transports of station supplies.
- The station yields research points.
- Rivals can capture or destroy it. Raiders ignore it, as it has no economic value to them.

**How it fits the older design:** the spec funds technology only through an R&D share of the budget. Use both: the R&D share sets how fast research goes, and points from stations open what can be researched.

**To decide:** what the points buy (this needs the tech tree); whether a station is a kind of outpost or something new; whether the science vessel is its own ship or a survey variant; which faction sponsors the mandate.

### Colony convoys instead of the colony ship `Proposed`

Replace the colony ship with several personnel transports and cargo transports. The player forms a convoy and sends it to the system. All its ships can be used again afterwards.

**How it fits the game today:** convoys exist, but only as a frigate escorting cargo transports along a supply route to a colony that exists. A colony ship costs 8 and is used up, which is the main price of expanding.

**To decide:** what replaces that price if every ship comes back; whether a convoy can lose some ships and still found a colony; how Living space deadlines allow for the return trip.

## Making the choice matter

The design's main question is whether how you do the job changes the job you're given. These items bear on it most.

- **An Admiral who just follows orders** `Proposed` — in a Republic the Doves ask for every lost colony to be won over, so a bot that just follows orders now drifts 17 points toward Diplomacy in 10 years, up from about 5. Decide whether that is the state's own pull or a thumb on the scale.
- **Secret treaties under a Hegemony** `Proposed` — the council turned down all 9 in 12 bot games. The envoy still moves the state, but the treaty is nearly out of reach. Either accept that or make the vote easier there.
- **Conquest comes too late in a ten-year game** `Proposed` — wars start in year 4 at the earliest and often after year 8, so the forceful bot takes a world in about one game in ten and seldom sees the peace. Over 20 years, now the default, about half its wars end. Decide whether the 10-year game needs wars to start sooner, or accept it.
- **How far a refusal moves the state** `Deferred` — 5 instead of 3 made refusals about 60% of all movement. Lost colonies and envoys closed the gap instead, so there is no need for it now.
- **Cost in the grade** `Proposed` — the spec wanted spending scored against what was achieved. The budget already punishes waste, so this may not be needed.
- **Inquiries and court-martial of the Admiral** `Proposed` — for repeated refusals without backing, a disaster or a scandal.
- **More that moves alignment** `Deferred` — martial law, shared worlds, trade pacts, refugees and aid. Each waits for the action itself.

## Campaign and endings

- **Playing it twice** `Ready` — one person plays twice, once with force and once with talks, and says how the two states differed and why. That was the point of the vertical slice, and bots can't do it.
- **Collapse** `Proposed` — a lasting Crisis at home ends the game. How long is lasting? Today a Crisis at the end of the term means leaving under a cloud.
- **Coup** `Deferred` — needs defiance and officers' loyalty to count in politics.
- **Founding Father** `Deferred` — needs alliances.
- **Setup options** `Proposed` — sector size, number and type of polities, and difficulty (how strictly the government grades and how quickly it removes an Admiral).
- **Holdings by era** `Proposed` — 2–3 colonies in a Middle start; 6–10 colonies and known neighbors in a Late one. Every era starts with the same five ships and no colonies today.
- **Fleet by regime** `Proposed` — more warships toward Force; more envoys, cargo transports and survey ships toward Diplomacy.
- **Mandates that scale with the era** `Proposed` — an outpost or first contact early; treaties, sector control or a dozen colonies late.

## Succession

- **Other ways an Admiral leaves** `Deferred` — each waits for its cause. Relationships carry over one band lower unless the table says otherwise.

| Departure | Successor | Starting Confidence | Also |
| --- | --- | --- | --- |
| Death from age or illness | Nominated | 55 | A memorial |
| Killed in action aboard the flagship | Nominated; a surviving flag captain is the natural choice | 50 | |
| Assassination | Appointed from a shortlist | 50 | An investigation weakens the faction blamed |
| Resigned in protest | Nominated, with council backing | 50 | Dove-leaning captains rise a band; drift toward Force slows |
| Court-martial | Appointed | 35 | Relationships reset; alignment shifts toward the faction that pushed for it |

- **The successor as a character** `Proposed` — keeps their own skills, traits and friendships. A government appointee leans toward the faction in power.
- **A new Admiral's first year** `Proposed` — relationships improve faster.

## Map, travel and technology

- **World view** `Proposed` — 6–20 surface regions, biomes, landing sites, region claims and terraforming.
- **Colony view** `Proposed` — districts, infrastructure, garrison and local policy.
- **Seamless zoom across all four levels** `Deferred` — needs those two views.
- **Auto-pause by kind of event** `Ready` — see [The Flag Desk](#the-flag-desk), step 1.
- **Pace of play** `Proposed` — the spec wanted a year to take 4 to 30 minutes by speed. The speeds in the game make it about 12 seconds to 6 minutes. Decide which is right.
- **Tech tree and R&D** `Proposed` — a budget share, a tree that changes with the regime, and something left to research in every era (terraforming, defenses, diplomatic tools, megastructures in a Late start).
- **Drives as research** `Deferred` — needs the tech tree. Older ships stay slow until refitted. Fusion and antimatter torches can be weapons, which regimes and treaties may restrict. The table below is from before [fuel](#fuel) made every era's drive a fusion one, from crude to advanced, with today's crossing times. It needs to be redone to match: the starting, chemical and nuclear drives go, or become drives for cargo transports that need no deuterium.

| Drive | Era | Time to cross (Sun-like star) | Strengths | Weaknesses |
| --- | --- | --- | --- | --- |
| Chemical rocket | Starting | 6–9 months | Cheap, reliable, high thrust for landing | Very slow; fuel-hungry |
| Solar sail | Early | Several months | No fuel; cheap bulk freight | Weak around dim red dwarfs; can't land |
| Nuclear thermal | Early | 2–4 months | About twice as efficient as chemical | Radiation; heavy shielding |
| Fission-electric (ion) | Mid | 1–3 months | Very efficient; ideal for cargo transports | Low thrust; needs a high-thrust lander |
| Fusion torch | Late | 1–4 weeks | Fast and efficient; capital-ship standard | Expensive; the exhaust is a weapon |
| Antimatter | Endgame | Days | Fastest; deep-strike capable | Fuel is rare and dangerous to store |

- **Star type and habitability** `Ready` — a system's best world is rolled against its star's odds. The game uses one set of odds for every star today: 55% none, 30% marginal, 15% good, and none in a system without planets.

| Star | No livable world | Marginal | Good |
| --- | --- | --- | --- |
| Red dwarf (M) | 55% | 38% | 7% |
| Orange dwarf (K) | 35% | 35% | 30% |
| Sun-like (G) | 30% | 30% | 40% |
| F | 45% | 35% | 20% |
| A | 80% | 20% | 0% |
| White dwarf (D) | 90% | 10% | 0% |

- **Flares at red dwarf colonies** `Ready` — now and then output and growth fall for a few months and the colony grows restless. The size and frequency still need numbers.
- **Survey prospects** `Ready` — the system panel says good, fair or poor by star type, and auto-explore favors Sun-like and orange stars when trips are about as long.
- **Why a world is marginal** `Ready` — survey reports say why, such as "tidally locked, livable only along the twilight band". Only "atmosphere thinned by flares" has an effect.

Left out on purpose: star age, and stellar winds as a separate rule.

## Fuel

From `reference/fuel.txt`. Ships burn two fuels, and each asks something different of the player.

| | Deuterium | Iridium |
| --- | --- | --- |
| Powers | Fusion engines, between orbit and the jump limit | Antimatter for the jump drive |
| Burned by | Each crossing, so **stops** cost it. A ship jumping on through a system doesn't cross it. | Each jump, so **distance** costs it |
| Held in | A tank on each ship, and stocks at bases | One stockpile for the fleet, at Sol |
| Comes from | Gas and ice giants | Asteroid belts rich in it |
| When it runs short | A ship must go back for more | Part of the fleet stays in port |

The numbers are first guesses, set against 24 balance games: see the balance log, 2026-12-28.

All five steps are built: the tank, the stocks, depots and tankers, raiders and rivals, and mandates, treaties and readiness. See [rules.md](rules.md#fuel). What is left is below.

With ship classes, a corvette would burn 0.5 of either fuel, a destroyer 2 and a cruiser 4.

### Put off `Deferred`

- Skimming fuel from a giant. Every refueling point is something the player holds, built or brought along.
- Rivals that burn and run out of fuel.
- Limits on antimatter as a weapon, which wait for drives as research.
- Extra fuel for battles.

**To decide:**

- Should depots be paid from MILCON once that exists? Now they come out of Procurement.
- Are tankers worth it in the Early era? Sol can spare only 15 crossings there, a third of a load.
- Is a 12-crossing tank too generous? Bots' ships stop for fuel a few times a game. The stocks matter more: a big fleet runs short of iridium from about year 14.
- Do Mars or other bodies at Sol ever raise its output, or does only the era?
- Does the "Fleet supply" idea below still add anything once ships carry fuel?

## Defending the colonies

From play on 2026-12-30: there were never enough frigates to cover the colonies and meet the mandates. All three steps are built: raiders [make demands](rules.md#demands) instead of just sitting at a colony, the council lends the Admiral [two old frigates](rules.md#the-reserve) in a crisis, and [corvettes](rules.md#corvettes) guard colonies so that frigates needn't.

**To decide, after some play:**

- Two corvettes meet the mandate to guard a colony. Does that make it too cheap?
- The fleet ladder below has corvettes in deltas of three or four, which never operate alone. For now they come in pairs, as many as a cargo transport carries, and a colony berths four.
- Should the corvettes at a colony that rises against Sol go over to it? For now they stay loyal and do nothing.
- Can the player keep a reserve frigate for good, at a price?
- Does paying raiders move the state, or only the Hawks? For now, only the Hawks.
- Paying raiders every time costs about as much as guarding. It was meant to cost more.

### Put off `Deferred`

- Colony militia: settlers who arm themselves as a colony grows, and may turn the guns on Sol if they are unhappy. Fits with garrisons, under [Colonies and the economy](#colonies-and-the-economy).
- Armed cargo transports: a cheap refit that lets one fight, weakly.

## Fleet and ships

- **Corvette deltas, destroyer and cruiser squadrons, combined groups** `Deferred` — need ship classes.

| Level | Made of | Name |
| --- | --- | --- |
| Delta | 3 or 4 corvettes, which never operate alone | — |
| Squadron | 3 to 6 ships of one class, or 3 or more deltas | DESRON, CRURON, CORRON, beside today's FRIRON |
| Group | 3 to 5 squadrons of one class | DESGRU, CRUGRU |
| Combined group | 3 to 5 squadrons of different classes; the backbone of the fleet | COMGRU |

- **Capital ships** `Deferred` — need ship classes. Using one moves the state toward Force.
- **Stations and starbases** `Deferred` — need MILCON. Fixed yard, defense or trade hub that anchors a system.
- **Fleet supply** `Proposed` — the farther a fleet operates from friendly colonies or cargo transport routes, the weaker it gets. [Fuel](#fuel) may cover this.
- **Joining whole squadrons and groups away from Sol** `Proposed` — only a single frigate can today.
- **Detailed maintenance** `Deferred` — then readiness reports say when one ship was stripped of parts to keep another running.

## Officers

- **Relationship at the extremes** `Proposed` — Devoted officers act in the player's spirit and speak up at reviews; Wary ones ask for a transfer; Hostile ones leak or testify.
- **Leaning** `Proposed` — an officer's own view on Force and Diplomacy, which colors how they take orders.
- **Captains who defy orders** `Proposed` — a Humanitarian refuses a bombardment, a Maverick attacks when told to hold. Built so far: firing on unidentified ships, coming home without leave and refusing to fire on a colony.
- **Court-martial of officers** `Proposed` — for disobedience, cowardice or atrocities. Force regimes expect harsh verdicts, Diplomacy regimes due process.
- **Career-broadening tours of 1–3 years** `Deferred` — a skill or a new trait, a friend in the capital or an embassy, and later a council seat.
- **Officers captured, rescued or traded back** `Proposed`
- **Fit from the ship as well as the officer** `Deferred` — needs ships that differ. Then half of the rating comes from each.
- **A Director of Fleet Intelligence appointed from the roster** `Deferred`
- **Officers with Diplomacy serving as envoys** `Deferred`
- **Captains who travel out to a forward shipyard** `Proposed` — they take command at once today.

## Decorations and streamers

From `reference/awards.txt`. Medals belong to officers and go with them. Streamers belong to ships and stay when the officer leaves. Neither makes anyone fight better: they change how officers feel, how they are regarded and what is remembered.

All four steps are built: service records, streamers, medals and their consequences. See [rules.md](rules.md#service-records). An award takes effect when the Admiral approves it, and a new Admiral keeps the medals on record, but only as much goodwill as with any change of Admiral.

### Put off `Deferred`

- Rivalries between named officers, and officers who turn down a mission over an old slight.
- A new ship that takes a lost one's name and honors, kept apart from what it earns itself.
- Museum ships and retired colors.
- Medals and streamers the player designs.
- Rescue streamers, which need lives saved to be counted.
- Effects on crew morale and crew experience, which the game doesn't have.

## Commanding in person `Proposed`

The Admiral boards a flagship and leaves with a fleet.

| | Headquarters | Aboard a flagship |
| --- | --- | --- |
| Orders to the fleet you're with | Courier delay | Immediate |
| Orders to every other fleet | Courier delay from Sol | Courier delay from the flagship, often longer |
| Operations in that system | No bonus | Bonus to combat, negotiation and ground operations |
| Politics | First to hear new mandates; can brief a councillor | News arrives late, and factions can move unseen |
| Personal risk | Assassination only | Death or capture in battle as well |

- **The flag captain** `Deferred` — runs the ship. A Devoted one risks it to get the Admiral out; a Hostile or Political one is the easiest route for an assassin.
- **Capture** `Deferred` — the senior captain acts as Admiral. If the Admiral isn't recovered within two years, succession follows.
- **The Admiral negotiating in person** `Deferred`

## Colonies and the economy

- **Development focus** `Proposed` — industry, research, civic or military.
- **Garrisons** `Proposed` — cost upkeep, add safety and lower unrest.
- **Local policy** `Proposed` — immigration, martial law, autonomy. Autonomy makes a distant colony cheaper to hold, but it sends less home.
- **Founding type** `Deferred` — conquered worlds have unrest and resistance; treaty worlds have mixed populations and trade. Needs conquest and shared worlds.
- **Shocks and reserves** `Proposed` — a failed harvest, an epidemic, a solar storm or a neighbor's collapse, every few years. Good years build reserves that absorb the blow. A second shock never arrives while the first is running, each step gives a warning, and the government always funds a minimum fleet.
- **Heavy extraction** `Proposed` — the government orders a colony stripped: more for a few years, then an exhausted resource and a bitter colony. The player can refuse.
- **The council calms down or looks for someone to blame with the home condition** `Proposed`
- **MILCON** `Proposed` — a budget share for orbital yards, resupply depots, colony defenses and starbases. Forward shipyards are built and paid from Procurement until then. A yard that is too far away would back a raise, and a cut would share the blame for ships lost on the way to one. With MILCON and R&D the factions want:

| Faction | O&M | Personnel | Procurement | MILCON | R&D |
| --- | --- | --- | --- | --- | --- |
| Hawks | 20% | 15% | 45% | 15% | 5% |
| Doves | 25% | 30% | 20% | 15% | 10% |
| Industrialists | 30% | 15% | 25% | 10% | 20% |

- **Crew morale** `Deferred` — something for the Personnel share to pay for.

## War and force

- **More on open war** `Deferred` — attacks on Sol, which need an ending of their own, and allies.
- **Danger on the way for transports** `Proposed` — in a war, a rival's warships in a system would find transports crossing it half the time. A lone one then gets away 35% of the time, and an escort fights first. The order form names systems where warships were last reported, and how old the report is. Build it only if convoys leave the player nothing to decide: the risk is a chore.
- **More on conquest** `Deferred` — a rival's home world, rivals landing on ours, troops against an uprising, sieges, and regiments with experience.
- **Orbital bombardment** `Deferred` — wins faster and moves the state sharply toward Force.
- **Doctrine** `Proposed` — standing orders such as "protect transports" or "no strikes on civilian targets". Only when to withdraw is built.
- **Terrain in battle** `Proposed` — bodies, stations and planetary defenses.
- **Plasma weapons and nuclear torpedoes** `Proposed` — nuclear ones would be a political choice that angers the Doves.
- **Blockades beyond ultimatums** `Deferred` — by opportunists, and governing settlers under a rival's rule.
- **More on retaking** `Deferred` — civilian losses, resistance inside an occupied colony, a peace treaty that returns a colony. Taking back worlds that left by choice is conquest.
- **More on rivals' offers of peace** `Deferred` — colonies a rival took given back in the peace, which needs rules of its own.
- **Rival ships that fire without orders** `Proposed` — the rival may disown it, and the council decides how to answer.

## Rivals and other peoples

- **A regime for each rival** `Proposed` — rivals have an intention and values, but no regime.
- **Opportunists that read real readiness** `Proposed` — they count unguarded colonies and laid-up frigates today, not the fleet's ratings.
- **Values that do more** `Proposed` — universalists act against raiders and object to settling inhabited worlds; an achieving rival arms faster when the Admiral's fleet grows; self-direction resents ultimatums.
- **Corvettes, destroyers and cruisers for rivals** `Deferred` — need ship classes.
- **Bandit communes** `Deferred` — amnesty, trade or autonomy, or suppression.
- **Zealot sects** `Deferred` — guarantee autonomy, or crush them and radicalize the rest.
- **Corporate holdouts** `Deferred` — buy out, contract or seize. Popular with Industrialists.
- **Refugee flotillas** `Deferred` — settle them, or turn them away.
- **Raiders who can be hired** `Deferred` — a clan paid to guard colonies against the others. Quick and cheap, but Doves and rivals object, and it may change sides when the money stops. Buying raiders off is part of [Defending the colonies](#defending-the-colonies).
- **Attitude and Leverage** `Proposed` — only Trust is built.
- **Aliens** `Deferred` — perhaps an expansion.

## Diplomacy

- **Trade pacts, research exchanges, defensive alliances and federation** `Deferred` — trade needs partners, exchanges need research.
- **Shared worlds** `Deferred` — need inhabited worlds.
- **Ultimatums from the Admiral's side** `Proposed` — often work, but shift the state toward Force.
- **Envoys to other peoples** `Deferred` — need those peoples.
- **More than one envoy at a time** `Proposed`
- **A mandate to keep a treaty for a year** `Ready`
- **A Vain envoy who asks for a Captain to lead the escort** `Ready` — today they only complain about a cargo transport.
- **Restoring a suspended treaty** `Proposed`

## Government and regimes

- **Assassination** `Deferred` — at the Force extreme, by a Hostile councillor. Needs other ways to leave office.
- **Troop production, alliance fleets and shared technology as perks** `Deferred` — need those systems. Repairs and colony revenue stand in for military discounts and trade income today.
- **Envoys from allied polities on the council** `Deferred` — at the Diplomacy extreme.
- **Regime cues still missing** `Proposed` — euphemisms in orders, music, typography and frames, ship names, colony views, map borders, the government liaison, and ships that keep the look of the regime that built them.

## The Flag Desk

From a review of the interface on 2026-12-31. Two bot games in the Middle era were played to year 20. From year 5 the clock stopped 24 to 53 times a year. In the first 12 years only about 13% of the stops needed a decision. Bots leave officers idle, so some of the rest is their doing. At 1440×900 the mandates panel covered about half of the map by year 16. The reasons for what follows are in [design.md](design.md#attention-is-a-resource).

Move each item's rules to [rules.md](rules.md) as it is finished. Sections 1, 3, 8 and 19 change the most.

### Step 1: clear the desk

- **What stops the clock** `Ready` — each kind of event is set to one of three levels: *stop*, *notify* (shown, but the clock runs on) or *log only*. This replaces the one Auto-pause switch. The defaults:

| Level | Events |
| --- | --- |
| Stop | Ultimatums, incidents, raiders' demands, petitions, uprisings, war votes and other decisions with a deadline; battles; a ship or colony lost; a captain asking to come home; the yearly review; readiness reports that need the Admiral |
| Notify | Raids and harassment, raiders or warships sighted, survey results, a ship built or arrived to wait for orders, a colony's new stage or low supplies, officers thinking of resigning, tours that are over, recommended decorations |
| Log only | Scouts and unidentified ships, ships on station, finished courses, tours that end soon, officers growing restless |

- **Readiness by exception** `Ready` — the report opens with a count, such as "13 ships C1, 1 needs you", and lists only the ships below C2, those the staff and the commanding officer rate differently, and problems. The full table is one click away. A quarterly report with nothing to list files itself as drafted, which is never misreporting, and is logged. A setting makes every report wait, for an Admiral who wants to change one. The annual report always waits, as it carries the budget request.
- **Right-click to order** `Ready` — right-clicking a star sends the selected ship there. If the order form would warn of anything, the form opens instead and nothing is sent. Shift-drag still pans; right-drag no longer does.
- **A title screen** `Ready` — new game (era, government, term, seed), load, settings and quit. These leave the header, with the typeface and sound. "Show true positions" moves behind a debug flag.
- **Text size and key remapping** `Ready` — text at 100%, 125% and 150%, and every key in the table can be changed.

**Done when** the same bot games average 12 stops a year or fewer outside of war, and one person has played a year without missing something that mattered.

### Step 2: the desk

- **One inbox** `Proposed` — replaces the "matters for your decision" bar and the decision cards in the mandates panel. Mandates become a thin strip that opens on demand, and never covers Sol.
- **One decision card** `Proposed` — the same layout for every decision: what happened, how old the news is, the choices, who approves or objects to each, and the deadline.
- **The Chief of Staff** `Proposed` — a portrait at the head of the inbox, always present. Sorts what comes in and recommends an answer, with a bias that follows the state's alignment. The raw report is one click away.
- **Standing orders** `Proposed` — set once for the fleet, such as changing commanding officers when tours end, or sending damaged ships home.
- **The order form beside the ship** `Proposed` — ship, destination, cost and Send in one place, with patrols planned and sent there too.

**To decide:**

- How strong is the bias, and does the player ever learn of it other than by noticing?
- Is the Chief of Staff an officer from the roster, or someone the council appoints?
- Which routine work may standing orders do without making the officers matter less (pillar 2)?

### Step 3: couriers on the map

- **Couriers you can see** `Proposed` — orders travel out along the lanes, and expected reports travel back. Selecting a ship shows when its order arrives and when an answer could return. Only what HQ could know is drawn: a report nobody expects appears when it arrives.

**To decide:** how to keep the lanes readable with 20 or more ships. Perhaps only the selected ship's couriers, and urgent ones, are drawn in full.

### Put off `Deferred`

- Replaying how the news of a crisis reached HQ, day by day.
- Map lenses for threat, supply, fuel and loyalty. "Show coverage" is the first of them.

## Interface

- **A tutorial in the first year** `Proposed` — the Chief of Staff walks a new Admiral through surveying, settling and supplying one colony. Needs [the desk](#step-2-the-desk).
- **A cone of where an old contact could be by now** `Proposed`
- **The bridge frame aboard a flagship** `Deferred` — needs commanding in person.
- **A Steam release** `Deferred`

## The first slice

The spec's vertical slice was meant to answer the design's main question. All of its parts are built. It also asked for about 20 systems and 3 regimes; the game has 60 to 180 systems and all 5.
