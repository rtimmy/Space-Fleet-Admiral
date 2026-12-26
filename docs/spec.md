# Stellar Fleet Admiral — Design Spec (Draft v0.1)

*A copy of the design spec as of December 26, 2026 (revision 881). The online document is the one that gets edited; this is a backup.*

## Overview

The player is a military commander, with the title of Admiral, serving a civilian government. Their job is to expand humanity into nearby star systems by building ships, settling worlds and dealing with whatever is already there. The home world is outgrowing its own system, and what the colonies send back keeps it running. The government sets objectives, grades the player's performance and can remove them. How the player gets results, by force or by negotiation, slowly reshapes the government and, over time, the whole civilization.

**Elevator pitch:** a 4X game where you are not the emperor. You are a single leader with great military authority, but you answer to someone, and the way you do the job decides what kind of state you end up serving, or if you are allowed to serve.

### Design pillars

1. **You are a military officer, not a god.** The player commands; the government decides. Tension comes from meeting someone else's goals with your own methods and limited resources.
2. **Captains matter as much as ships.** Ship commanders' skills, traits and loyalty weigh as heavily as hulls and weapons. Building a roster of trusted officers is the game's twist.
3. **Methods shape the state.** Every conquest or treaty moves the civilization along a Force/Diplomacy axis. The endgame civilization is a consequence, not a menu choice.
4. **War is Politics by Other Means.** Your ship commanders fight the adversary in space, while you fight the political battles with the council and the diplomats.
5. **Grounded scale.** Distances, travel times, logistics and colony growth feel physical and plausible. Ships take time to build and time to arrive. FTL has costs and constraints, particularly early on, and is more than just a magical plot device.
6. **Command, don't micromanage.** Combat and colony growth run themselves. The player makes strategic decisions: what to build, who commands it, where to send it, what posture to take, which deals to accept.
7. **Readable from sector to street.** Players can zoom from a sector of dozens of stars down to a single colony, and each level shows the decisions made at that level.

## Setting: after the Rush

The invention of the jump drive set off **the Rush**, a stellar gold rush. For decades, anyone with a ship and a reason went out to stake a claim: corporations, communes, religious sects, adventurers and opportunists. There was little coordination, little law and little thought given to supply lines.

The Rush explains everyone the player meets:

| What happened to the claim | What it became |
| --- | --- |
| Strong claims that organized and held together | Rival splinter states |
| Settlements cut off when funding or supply failed | Lost colonies |
| Company outposts left behind when their backers went bust | Corporate holdouts |
| Groups that left to escape any authority | Zealot sects and anarchist communes |
| Survivors of failed claims who turned to raiding | Raider clans and bandits |
| Claims collapsing somewhere else right now | Refugee flotillas |

**Now:** the governing council has finally built up enough raw materials and technology to run an orderly colonization program. The player's office exists for that program. Order needs protecting in a sector full of armed claimants, so the government gives the job to the military.

**The theme:** the Rush was expansion without rules. The program promises order. Whether that order means law or tyranny is what the player decides.

**Starting era and the Rush:** in an Early start the Rush is recent, the sector is lawless and few splinter groups have organized. In a Late start the Rush is a century gone, and its claims have grown into established states with their own histories.

**Leftovers from the Rush** give the sector texture and something to find: abandoned stations, derelict ships, wrecks of early jump drives, old claim beacons and disputed land titles.

## Core gameplay loop

Each review period (a "mandate cycle") repeats the same loop: receive objectives, plan, execute, then get graded.

1. **Receive the mandate.** The government issues objectives for the cycle, such as housing a population target, securing a resource or resolving a border dispute.
2. **Survey.** Scout ships explore nearby systems and reveal worlds, resources and inhabitants.
3. **Build.** Shipyards turn industry into colony ships, freighters, warships and diplomatic vessels.
4. **Dispatch.** Fleets get orders and a posture (peaceful, defensive, aggressive) and travel to their targets.
5. **Resolve.** Arrival triggers automated outcomes: colonies found, combat resolves, negotiations open.
6. **Grow.** Colonies grow on their own, add population and industry, and create new demands.
7. **Review.** At the end of the cycle the government scores the player, adjusts its regime alignment and issues the next mandate. Too many failing reviews and the player is relieved of command.

A cycle is about one year of game time and should take about 20 to 40 minutes of play. That's long enough for a fleet to go out and come back, and short enough that reviews come up often.

### Time and pacing

The game runs in real time with pause. The clock ticks in game days, and the player can give any order while paused.

| Speed | Real time per game day | About one cycle (one year) |
| --- | --- | --- |
| Paused | — | — |
| Normal | About 5 seconds | About 30 minutes |
| Fast | About 2.5 seconds | About 15 minutes |
| Fastest | About 0.6 seconds | About 4 minutes |

**Auto-pause events** (each can be turned on or off):

- A courier arrives with new orders or reports
- A jump arrival is detected in a system the player holds
- A battle report arrives
- A polity makes an offer or an ultimatum
- A colony reaches a new growth stage or unrest crosses a threshold
- The end-of-cycle review, and each quarterly readiness report

**Battles** take hours of game time, and headquarters hears of them afterwards. The replay stops the main clock and has its own speed control.

The day-based clock fits the travel model: a jump takes about 7 days, and an in-system crossing takes anywhere from a few days to most of a year depending on the drive.

## Map scales

The map has four zoom levels, and each one gets its own decisions. Zooming is seamless, so a player can follow one colony ship from the sector view down to its landing site.

| Level | What it shows | Player decisions | Typical size |
| --- | --- | --- | --- |
| Sector | Dozens of stars, travel lanes, borders, other polities, fleet tracks | Strategic targets, fleet routing, diplomatic stance per polity | 30–80 star systems |
| System | Star, planets, moons, belts, stations, orbital assets | Where to place shipyards, mining and defenses; which world to settle | 1 star, 3–12 bodies |
| World | Planetary surface regions, biomes, resources, lost-colony settlements | Landing sites, region claims, terraforming focus | 6–20 regions |
| Colony | Districts, infrastructure, population, morale, garrison | Development focus (industry, research, civic, military) and local policy | 1 settlement |

### Travel: jump drives and in-system drives

The game uses constrained FTL. The jump drive is the only exception to known physics; everything else follows real physics.

- **Jump:** about one week per jump, whatever the distance. Range is limited by drive tech (roughly 4–7 light-years; at realistic star densities, neighbors are about 3–4 light-years apart), so routes run through chokepoint systems.
- **Jump limit:** ships can't jump near a large mass. The limit is a sphere around the star, 2.5 AU out for a Sun-like star and about 0.3 AU for a red dwarf, and always at least 2.2 times as far out as the main world. Ships usually climb out of the plane of the planets to reach it, as that is the shortest way. A star nobody has surveyed shows the usual limit for its type.
- **Fuel:** jump drives burn fuel, refilled at stations or by skimming gas giants. Fuel range sets supply lines.
- **No communication faster than ships:** orders, reports and news travel by courier ship. The government grades the player on reports that are weeks old, and the player acts on orders that are just as old.

**In-system drives** are a separate research track. They set how long a ship takes to cross from the jump limit to a planet. Times below are approximate, for a Sun-like star; small stars are quicker to cross.

| Drive | Era | Time to cross (Sun-like star) | Strengths | Weaknesses |
| --- | --- | --- | --- | --- |
| Chemical rocket | Starting | 6–9 months | Cheap, reliable, high thrust for landing | Very slow; fuel-hungry |
| Solar sail | Early | Several months | No fuel; cheap bulk freight | Weak around dim red dwarfs; can't land |
| Nuclear thermal (fission) | Early | 2–4 months | About twice as efficient as chemical | Radiation; heavy shielding |
| Fission-electric (ion) | Mid | 1–3 months | Very efficient; ideal for freighters | Low thrust; needs a high-thrust lander |
| Fusion torch | Late | 1–4 weeks | Fast and efficient; capital-ship standard | Expensive; the exhaust is a weapon |
| Antimatter | Endgame | Days | Fastest; deep-strike capable | Fuel is rare and dangerous to store |

**Why drive speed matters:**

- **Warning time:** defenders detect a jump arrival and have until the attacker reaches orbit to respond. Faster drives shrink that window. Slow drives give diplomacy time to work.
- **Supply and growth:** faster freighters shorten supply runs, so new colonies grow faster.
- **Refits:** the drive is a ship module. Older ships stay slow until refitted, which forces a choice between upgrading the fleet and building new hulls.
- **Drives as weapons:** a fusion or antimatter torch can devastate a world if pointed the wrong way. Force-leaning regimes can weaponize them; Diplomacy-leaning regimes and treaties may restrict them. This ties propulsion research to regime drift.

## Fleet and starships

Ships and the officers who command them are the player's main tools. Everything the player does in the outside world happens by sending a ship, and its commander, somewhere.

| Role | Purpose | Notes |
| --- | --- | --- |
| Survey | Explore systems, reveal worlds and inhabitants | Cheap, fast, fragile |
| Colony ship | Carries settlers and a starter kit to found a colony | Expensive; capacity sets the colony's starting size |
| Freighter | Moves resources and supplies between colonies | Builds supply lines; needs escorts in contested space |
| Envoy | Carries a diplomatic mission | Opens negotiations; makes diplomacy show up on the map |
| Escort / frigate | Patrol, protect convoys, anti-piracy | Main peacekeeping hull |
| Capital ship | Fleet backbone and planetary assault | Strong deterrent; using one moves regime alignment toward Force |
| Troop transport | Lands ground forces to take or hold a world | Using one is an explicit act of conquest |
| Station / starbase | Fixed shipyard, defense or trade hub | Built on site; anchors a system |

**Ship design:** modules on a hull (drive, power, weapons, defense, cargo, habitat, sensors), drawn from a tech tree that changes with the regime's alignment. More on that under Regime drift.

**Fleets and posture:** ships sail alone or in formations (see Fleet organization). Each gets a destination and a posture:

- **Peaceful:** never fires first and withdraws under threat.
- **Defensive:** returns fire and protects its charges.
- **Aggressive:** engages any hostile target.

Posture affects combat results and how other polities read your intentions.

**Logistics:** fleets use supply. The farther they operate from friendly colonies or freighter routes, the weaker they get. This gives settling chokepoint systems a real purpose.

**Auto-explore:** the player can tell a survey ship to explore on its own. Its captain picks the next unsurveyed system on the spot, quickest to reach first and favoring those near home, and no two ships pick the same one. When trips are about as long, it favors Sun-like and orange stars. Each report says where the ship is heading next. The ship comes home when nothing is left to survey, and any direct order ends exploring. Its reports auto-pause the game only for a good world, exotic resources, a Rush-era find or the end of the job.

**Investigate:** a frigate can survey a system too, if it is sent to investigate and stays. A survey ship finishes on arrival; a frigate takes 90 days, less 10 for each point of its commanding officer’s Exploration. In a squadron the best explorer counts, and more ships don’t make it faster. It needs a commanding officer of any rank aboard. The frigate still defends the system while it works. Orders to go elsewhere end the work, but days already done count if it is the last system that ship worked on; a frigate that leaves for repairs takes the work up again when it returns. The result is a full survey, so it counts for both kinds of Exploration mandate, whose cards say what they take: a survey ship, or a frigate sent to investigate. These are starting numbers for playtesting.

**Commanding officer:** the officer in charge of a ship, whatever their rank. The game says “commanding officer”, or “CO” where space is tight, and keeps “Captain” and “Commander” for the ranks. Where this spec says a ship’s captain, it means its commanding officer.

### Patrols and what others see

Raiders and rivals don’t see the Admiral’s fleet as it is today, any more than headquarters sees theirs. They judge each system by how often they have seen frigates there lately. The fleet commits to a pattern; its enemies learn the pattern, not the schedule.

**Watch.** A system’s watch is the share of days in a 120-day window that a frigate was in the system, as raiders and rivals know it. The window ends 15 days ago, since word reaches them late too. A frigate on a fixed post gives its system a watch of 1; a system no frigate visits has 0.

**Who uses it.**

- **Raider clans** choose where to go by watch, not by what is there now. The chance a clan passes a system over is its watch, so a system with watch 0.5 is skipped half the time. What happens on arrival depends on what is actually there: a frigate that has just come in defends as now, and a clan that finds a gap raids it. Raiders can be caught by a patrol they didn’t expect, and can get lucky.
- **Opportunist rivals** count a colony as unguarded when its watch is below 0.25, rather than when no frigate is there at that moment. The same goes for the colonies they pick to shadow and raid.
- **Other rivals** count frigates near their border by average presence over the last quarter, as they already do for showing the flag.

**Patrol orders.** A frigate or formation can be ordered to patrol two to four systems. It visits them in a new random order each circuit and stays 20 to 40 days at each, so no two circuits are alike. Enemies can estimate how often it is at each system but not when. A patrol counts as guard duty for mission fit. Like other duties it reports only when something happens, and the map draws its systems as a loop.

| Posture | Watch | What raiders do |
| --- | --- | --- |
| A fixed post at one colony | 1 there, 0 elsewhere | Stay away from that colony and go for the others |
| A patrol of three systems | About 0.3 at each, less the time spent travelling | Come sometimes; often find nobody; now and then run into the frigate |
| No frigates | 0 | Come freely |

With fewer frigates than colonies, a fixed post fully protects one place and plainly leaves the rest bare. A patrol gives each place some protection and some risk, and it puts frigates in the path of raids, which gives hunters and battles a chance. The choice is the Admiral’s.

**What the Admiral sees.** A coverage overlay on the map shows each system’s watch as raiders and rivals would see it: a ring around the star that fills as watch rises. Headquarters works it out from its own reports, so it carries the same courier delay as everything else.

Starting numbers, to be settled by playtesting.

**Patrols, as built.**

- **The window follows the era.** A frigate crossing in or out of a system counts as being there, and crossings are slow in the early eras, so a patrol takes much longer to go round. The window is two crossings long, at least 120 days: 400 days in the Early era, 180 in the Middle and 120 in the Late. Word lags by a courier’s time: 80, 30 and 3 days.
- **Watch counts frigates.** It is the average number of frigates in the system, so two frigates on a post count twice. A raider clan is put off by the frigates usually there divided by its own ships, at most 1: a lone frigate always there keeps a lone raider away, but a band of two only half the time. Raiders pick among targets with weights of one minus that, so a fully watched system is never picked. A clan already in a system still sees what is really there.
- **Rivals.** An opportunist counts a colony as unguarded below a watch of 0.25. Every rival counts frigates near its border by their watch, summed over the systems in question.
- **Patrol orders.** Two to four systems. The first stop is the nearest; after that each stop is picked at random from those not yet visited on the circuit, never the one it just left, and it stays 20 to 40 days. Another order ends the patrol; repairs pause it, and the frigate resumes it afterwards. If the leader is lost, the next ship in the squadron takes the patrol over.
- **On screen.** On the order form for a frigate, “Add to a patrol” builds a plan of up to four systems; the ship’s card sends it, clears it, or stops a patrol under way. The map draws each patrol as a dotted loop, with the selected frigate’s plan in white. “Show coverage” in the header rings each system by its watch. It shows the record as raiders and rivals know it, which lags by a courier’s time.
- **Mission fit** is by ship type in this game, so a patrol uses the frigate’s fit; there is no separate guard duty.

### Fleet organization

Warships are organized on a fixed ladder: squadrons of one class, groups of squadrons and fleets of groups. Each level fights a little better than the same ships would apart, and each is a force element in the readiness reports.

| Level | Made of | Names | In battle | Led by |
| --- | --- | --- | --- | --- |
| Delta | 3 or 4 corvettes; corvettes never operate alone | — | No bonus | The senior corvette captain |
| Squadron | 3 to 6 ships of one class, or 3 or more corvette deltas | FRIRON (frigates), DESRON (destroyers), CRURON (cruisers), CORRON (corvettes) | A slight bonus | A Captain or above |
| Group | 3 to 5 squadrons of one class | FRIGRU, DESGRU, CRUGRU | A modest bonus | A Commodore |
| Combined group | 3 to 5 squadrons of different classes | COMGRU | A modest bonus | A Commodore |
| Fleet | 2 or more groups | Named by the player | Its groups’ bonuses | The Admiral in person, or a Commodore |

**The combined group is the backbone.** It mixes classes, so cruisers lead, destroyers strike at long range and frigates screen. Once those classes exist, it is the fleet’s basic fighting unit.

**Fewer than three.** One or two frigates sailing together are a section. They move and fight together and cover each other with their point defense, but get no bonus and are rated ship by ship.

**Leaders and rank.** The bonus needs a leader of the right rank, so promotions matter. A squadron led by a Commander still sails as one, without the bonus. The leading ship’s captain commands the formation.

**Readiness of a formation.** A squadron, group or fleet is a force element of its own, listed above its ships in the readiness report. In each area it gets the best rating that at least two-thirds of its members meet, but never more than one step better than its worst member. Without a leader of the right rank it is no better than C2 in personnel. Its commander rates it too, colored by their traits as captains are. Reporting a formation better than the staff rated it is misreporting, found out like a ship’s: if any of its ships is lost or has to come home within 90 days.

**Building formations.** At Sol, formations are put together at once. A frigate can join any squadron of a formation there, or start a new squadron in it. A squadron holds at most six ships, and a group at most five squadrons. A formation’s lead ship can bring the whole formation under another lead ship: a squadron comes in as a squadron, into the lead ship’s group while it has room, and a group comes in as a group, which makes a fleet. The ship leading a squadron or group within a formation can take it off on its own. Two squadrons sailing together, or a group with a squadron beside it, are not a formation of their own; each squadron still counts.

**Joining away from Sol.** A frigate on its own can be sent to join another anywhere. A courier carries the order, and the frigate sails to where the lead ship was last known to be, or was bound. If the lead ship has moved on, the frigate follows it and says so. If another ship has taken the lead, it joins that one. If the lead ship is lost, laid up or going for repairs with nobody to take over, the frigate holds where it is and reports. Any other order calls the joining off. A ship that joins away from Sol counts toward the drill bonus only after 30 days in the formation; ships that were already drilled together keep theirs. Whole squadrons and groups are still brought together only at Sol.

**The Groups tab, as built.** Every formation has a card, and “+ Create group” puts together two or more frigates that are at Sol with no orders on the way. The player can call any formation a group; the cards use the proper names, from section to fleet. From a card the player can also change the lead ship, at Sol with the whole formation there, or take a frigate out: at once at Sol, or elsewhere by a courier telling it to carry on alone.

**Who leads.** The formation’s lead ship leads every unit it is in. Any other squadron or group is led by its most senior captain: highest rank, then longest in command. The Admiral doesn’t sail, so a fleet is led by its lead ship’s captain, and a fleet without a Commodore in the lead is no better than C2 in personnel. The Admiral can name a fleet on its lead ship’s card; otherwise it takes the lead ship’s name.

**First version.** The game has only frigates, so it has sections, frigate squadrons, frigate groups and fleets of them. Deltas, destroyers, cruisers and combined groups come with those classes. A group needs nine frigates at Sol together, and Commodore posts open at one for every eight ships, so groups belong to the later game.

**Starting numbers.** A squadron’s ships hit 10% more often and their point defense stops 6% more torpedoes, the same as two more points of skill. A group doubles that, and a fleet adds nothing more. Playtesting will settle the numbers.

## Ship commanders

Commanders matter as much as ships. A good captain in an old frigate can beat a poor captain in a new one. After a few cycles, the player's most valuable asset is a roster of officers who trust them. The system stops at ship command: crews are only a number, used to count casualties, and nobody below the captain is named.

### What a commander has

| Attribute | What it is | Range or examples |
| --- | --- | --- |
| Skills | Tactics, Logistics, Diplomacy, Exploration, Leadership | 1–5 each |
| Traits | 1–3 personality traits; some stay hidden until revealed in service | Bold, Cautious, Humanitarian, Glory-seeker, By-the-book, Maverick, Ambitious, Political |
| Rank | Lieutenant Commander, Commander, Captain, Commodore | Captains lead squadrons, and Commodores lead groups |
| Experience | Missions and battles survived | Raises skills over time |
| Leaning | Personal view on Force versus Diplomacy | Hawk, moderate or Dove |
| Relationship | How the commander feels about the player | Five bands, below |
| Age and service | Years served and years to retirement | Ends careers naturally |

### Mission fit

Every mission has a profile. Survey needs Exploration and good sensors. Convoy escort needs Tactics and Logistics. An envoy mission needs Diplomacy and a ship that doesn't look threatening.

When the player assigns a mission, the game shows a fit rating (Poor, Fair, Good or Excellent). Half of it comes from the commander and half from the ship. Fit sets the odds of success and how the commander feels about the assignment.

**Starting numbers.** Until ships differ from one another, fit comes from the commander alone. Survey ships call for Exploration and then Leadership, frigates for Tactics and then Logistics, and colony ships for Leadership and then Logistics. Traits, rank and relationship shift the rating a little. Hidden traits count too, so the rating shown can be wrong until a commander has served a year.

### Relationship

| Band | Effect |
| --- | --- |
| Devoted | Large bonus to mission success; acts in the player's spirit when out of contact; speaks for the player at reviews |
| Loyal | Bonus to mission success; uses good judgment when out of contact |
| Professional | The starting point; does the job as ordered |
| Wary | Follows the letter of orders with little initiative; may ask for a transfer |
| Hostile | Performs poorly; may leak to government factions, testify against the player or ask for a transfer |

**Relationship improves with:** missions that fit the commander's skills, traits and ship; success with credit given; promotion; a ship they want; staying on a ship they're attached to.

**Relationship worsens with:** poor-fit missions; orders against their traits or leaning, such as ordering a Humanitarian to bombard a world; being passed over for promotion; blame for losses; frequent reassignment.

Relationship matters more here than in most games. With no communication faster than ships, a commander far from the capital is on their own for weeks, and their relationship and traits decide what they do with that freedom.

**Captains can defy the player too.** The same rules apply one level down. A Humanitarian may refuse a bombardment order, and a Maverick may attack when ordered to hold. The player judges them by the result and their relationship, just as the council judges the player.

### Personnel actions

| Action | What happens |
| --- | --- |
| Screen candidates | Each cycle the service offers 3–5 candidates. Skills are visible; some traits stay hidden until the commander serves. The player can recruit two a year. |
| Assign and reassign | Put a commander on a ship. Commanders bond with a ship over time, so moving them often costs relationship. |
| Promote | Slots per rank are limited by fleet size. Each step up takes two years in command and one course at the current rank. Promotion raises relationship; commanders passed over may resent it. |
| Relieve | Remove a commander from command while their ship is at Sol. After two years on the ship it is a normal end of tour, and nobody minds. Before that they resent it, and the rest of the roster notices. |
| Court-martial | For disobedience, cowardice or atrocities. The verdict isn't guaranteed. Force regimes expect harsh verdicts; Diplomacy regimes expect due process. |

### Education and broadening tours

The player decides when to send an idle commander at Sol to professional military education. A course takes six months, raises one skill by 1 and keeps the commander from growing restless. They can’t be called back early, and each commander can take two courses at each rank. Career-broadening tours of 1–3 years come later.

**Learning in command.** A captain picks up the main skill their ship calls for, then its second skill. Going from 1 to 2 takes one year in command, from 2 to 3 two years, and each point after that three. Moving to a ship that teaches a different skill starts the count again. Every third battle an officer comes through also adds a point of Tactics. The officer’s card and the personnel report show the days left to the next point. A course is always faster, but the officer has to be ashore.

### Personnel report

A button in the Officers list opens it. It has three tabs:

- **Officers:** each officer’s status, time in post, training rating, courses taken and what they still need for promotion.
- **Officer timeline:** one row per officer, from two years back to three years ahead. It shows their commands, waits and courses, with the day they return from a course.
- **Ship timeline:** one row per ship, showing who has commanded it and when.

A diamond marks the end of each three-year tour, and the table shows anyone past it in orange.

### Tours and promotion gates

- **Promotion:** each step up needs two years in command and one finished course, both at the current rank. The starting captain of the first frigate is already a Commander, so the first squadron leader isn’t too far off; larger starting fleets have one Commander for every six captains.
- **Passed over:** a promotion is resented only by officers of the same rank who also qualified and have served longer.
- **Tours:** six months before a three-year tour ends, the staff give notice. After three years the officer fears for their promotion, and their relationship with the player drops by 3 every 60 days until they rotate. Commodores are exempt, and nobody blames the player while their ship is on its way home.
- **On the ship’s card:** an outlined amber diamond and the days left once notice is given, then a solid one with “Tour over: change captain now” at Sol, or “at Sol” when the ship is away. It shows whether the card is open or closed.
- **Before sailing:** the order form warns when a ship at Sol would leave with a captain whose tour is over, or lead out others that would. It names whoever waiting at Sol fits best, and the button reads “Send with the same captain”. The explore, hunt and patrol buttons on the ship’s card turn red and say the same. The Admiral may still send it.
- **Tours that end on the way:** if a captain’s tour would end before the ship could be back at Sol, the order form says so in amber, with the days left and the earliest return. The button stays as it is. Colony ships are left out, since they are taken apart where they settle.
- **Ending a tour:** after two years on a ship, handing it over costs nothing.
- **Staggered starts:** the first captains took their ships 120 days apart, so their tours don’t all end together. Time before the game began doesn’t count toward promotion.
- **Room for rotation:** the fleet has room for one officer per ship plus a third as many again and one more, and never fewer than three spare.

Commanders come back better, with a skill increase or a new trait. Political and diplomatic postings pay off further: a Loyal commander posted to the capital or an embassy becomes a friend there. That gives a small Confidence bonus or early warning of mandate changes.

### The bench

The player can recruit more commanders than there are ships, so someone is ready when a new ship leaves the yard. The fleet has room for one commander per ship, plus a bench of a third as many and never fewer than two. Freighters have civilian crews and don’t count. There are no salaries to manage.

- **Waiting wears on them.** A commander waits patiently for about a year. Ambitious and Glory-seeking ones last about seven months, By-the-book ones eighteen, and anyone who has taken a course expects a ship sooner. After that their relationship drops every two months. The player gets a warning first, and a commander who turns Hostile resigns.
- **Captains change only at Sol.** A commander can join or leave a ship only while it is docked there.
- **Colony ships are used up.** The commander comes home with the courier that brings the news, and rejoins the bench.
- **Laying up a ship** puts its commander ashore, and they resent it.
- **Being passed over.** Commanders who have waited longer resent a newcomer getting the ship.

### Sailing without a captain

A ship can leave Sol without a captain. Its first officer commands, and no captain can join until it is back. This is meant to be a decision the player agonizes over: waiting can cost a mandate, and going can cost the ship.

| In command | Risk of a mishap | What a mishap does |
| --- | --- | --- |
| Captain, Excellent fit | 1% | The mission fails |
| Captain, Good fit | 3% | The mission fails |
| Captain, Fair fit | 8% | The mission fails |
| Captain, Poor fit | 20% | The mission fails |
| First officer | 35% | The mission fails, and two times in five the ship is lost with everyone aboard |

A failed survey sends the ship home for repairs. A hard landing costs a new colony half its settlers and supplies. These risks don’t apply to frigates, which are tested in battle: a first officer shoots worse, is unpredictable about when to withdraw, and is less likely to bring a crippled ship home.

- **The price:** a lost ship costs 10 Confidence at once and counts again at the review. Idle commanders who could have led the ship resent being left behind.
- **The temptation:** a first officer who manages alone for two years becomes the ship’s captain, with modest skills.
- **On screen:** before the player commits, the order form shows both risks, who is waiting at Sol, and when the next commander returns from a course.

### Permanent loss

Commanders can be killed in action, captured (rescued or traded back through diplomacy), retired at the end of service, or resign.

A captain always brings the ship home from a survey or a landing, but can die in battle. Good captains lose ships less often. When a frigate is destroyed, its captain may be rescued if the rest of the squadron holds the field; otherwise the captain is lost with the ship.

### Keeping it light

- A roster of roughly 8–30 commanders, covering ship and station command only
- One personnel summary per cycle, not a stream of events
- An Auto-assign button that suggests the best fit for each mission, which the player can accept or change

## Commanding in person

The Admiral is always somewhere physical. By default they work from headquarters in the home system. Boarding a flagship and leaving with a fleet is a deliberate choice for an operation worth the risk.

|  | Headquarters (default) | Aboard a flagship |
| --- | --- | --- |
| Orders to the fleet you're with | Weeks of courier delay | Immediate |
| Orders to every other fleet | Courier delay from the home system | Courier delay from wherever the flagship is, often longer |
| Operations in that system | No bonus | Bonus to combat, negotiation and ground operations |
| Government and politics | First to hear new mandates; can counter faction moves before reviews | Mandates and political news arrive late; factions can move against you unseen |
| Personal risk | Assassination only | Death or capture in battle, plus assassination |

**When to go:** a decisive battle, a first contact or treaty negotiation, a planetary invasion, or a frontier crisis where weeks of order delay would be fatal.

### The flag captain

While the Admiral is aboard, one ship commander serves as flag captain. They run the ship; the player runs the fleet. Their relationship with the player decides how safe the player is.

- **Survival:** if the flagship is losing, a Devoted flag captain risks the ship to get the Admiral out. A Wary one follows procedure, and escape is less likely.
- **Assassination:** under Force-leaning regimes, a Hostile or Political flag captain is the easiest route for an assassination attempt.
- **Succession:** the flag captain works closest to the player, so they're the natural candidate when the player nominates a successor.

### Capture

If the Admiral is captured, the senior captain present becomes acting Admiral and play continues through them. The player can try to recover the Admiral by rescue mission or diplomacy. If the Admiral isn't recovered within two cycles, succession takes place as if they had died.

## Colonization and colony growth

Colonies grow automatically. The player sets direction, not details. Every colony goes through the same stages, and how fast it moves depends on the world, the supplies it gets and how it was founded.

| Stage | Population | Character | Unlocks |
| --- | --- | --- | --- |
| Outpost | Hundreds | Dependent on supply ships | Local survey, basic extraction |
| Settlement | Thousands | Partly self-sufficient | Local industry, small garrison |
| Colony | Hundreds of thousands | Self-sufficient, exports surplus | Shipyard, research, political voice |
| Core world | Millions | Major economic and political center | Capital-class yards, seat in government |

**Colony names, as built.** An outpost goes by its catalog number, such as “BD+ 5372 b”. When it grows into a settlement (2,000 people), its settlers give it a name, such as Brightwater or Tamsin’s Landing. The Admiral hears by courier, and the old name is used until then. The star takes the name too, so the map, orders, mandates and reports all agree; the system panel and search still know the catalog number. No name is used twice. A world with a Rush-era claim name keeps it, even as an outpost. The player can’t rename colonies or ships.

**Barren worlds and mining outposts, as built.** About 60% of systems with planets have no livable world, and roughly half of those have strategic or exotic resources. They can’t become full colonies, but any planet or belt in them, gas giants included, can be settled for its materials.

- **What it yields:** strategic resources multiply a site’s output by 1.5 and exotic by 2.5. In a 15-year trial with steady supplies, a barren exotic site gave 7.5 materials a year within 5 years, as much as a good world with common resources gave as a core world after 15.
- **Limits:** people live in sealed habitats, with room for 5,000 to 50,000, and their numbers grow at half the rate of a good world. A site can become a settlement but never reaches the Colony stage (100,000 people), so it never gets a repair yard, never supports itself fully and always needs supply ships.
- **Choosing a site:** a colony ship lands by itself only on a livable world. At a surveyed barren system the order panel says so, names the site that would yield most and has a button to choose it; the player can pick any other in the system view. If the system hasn’t been surveyed, the panel warns that the ship will wait for orders if nothing there is livable.
- **Mandates:** a site with exotic resources meets the mandate to found a colony on them.
- **Wording:** reports and panels call the best world of such a system “barren”, not “none”, and the Surveyed list groups them as “Barren: mining only”, so that the player doesn’t write them off.

**Mars.** Mars was settled long before the game starts: 60,000 people in the Early era, 450,000 in the Middle and 1.6 million in the Late. It is governed from Earth as part of the home world, so it isn’t one of the fleet’s colonies and no colony ship can be sent there.

**Growth drivers:** habitability, resources, supply-line connection, safety (recent combat nearby), morale and the colony's founding type.

**Founding type matters.** A colony founded peacefully on an empty world, by treaty on a shared world, or by conquest of an inhabited world starts with different traits. Conquered worlds have unrest, a resistance and a garrison requirement. Treaty worlds have mixed populations, trade bonuses and a diplomatic tie to the original inhabitants.

**Player levers per colony:**

- Development focus: industry, research, civic or military
- Garrison level, which costs upkeep but adds safety and lowers unrest
- Local policy: open or restricted immigration, martial law, autonomy

**Population pressure:** the home population grows every cycle. If colonies don't add enough room, overcrowding hurts stability at home, and that shows up as a failed objective in government reviews.

## The economy: why the program exists

The home world needs more every cycle than its own system can supply, and the colonies make up the difference. That is why the player finds planets, settles them and protects them. The civilian government runs the economy. The player never sets a tax, a price or a trade route, but feels the result in the size of the fleet and the mood at home.

| Home needs | Met by | If it falls short |
| --- | --- | --- |
| Room for its people | Colonies that take settlers | Overcrowding |
| Food and materials | Freighters arriving from colonies and trade partners | Rationing; slower shipyards |
| Revenue | Colonies past the Settlement stage, and trade pacts | A smaller fleet budget |

**Only what arrives counts.** A mine behind a raider blockade sends home nothing, so protecting a lane matters as much as founding the colony at the end of it.

### Supply routes and convoys

The player gives each freighter a route once, and it runs back and forth until told otherwise. Supplies go out and materials come back. These are military supply runs; civilian trade stays with the government.

- **Where routes start:** the freighter’s current system by default. One end must be home or a world at the Colony stage, so grown colonies can supply smaller ones. Their materials then collect at that colony and need a freighter of their own to reach home.
- **Milk runs:** a lone freighter is enough while space is quiet. Raiders can rob it while it crosses a system or passes through one between jumps.
- **Convoys:** when a route turns dangerous, the player assigns a frigate to one or more freighters on it. They gather where the route starts, then travel together. Sending the frigate elsewhere breaks up the convoy, and the freighters go on alone.
- **Guard or escort:** a frigate on guard protects everything in one system. An escort protects only its convoy, but along the whole route.

**Danger follows wealth.** The richer the colonies, the more raider clans they draw, at most one new clan a year and up to a limit. The player hears when one arrives. Struggling colonies draw fewer, so a bad start doesn’t snowball. No new clan comes for a year after one has been destroyed. The game now starts with two clans and stops at six; playtesting will settle the numbers.

### Home condition

One word sums up how well those needs are met. The Command Briefing shows it with the main reason, such as "Strained: ore shipments from Kessler are two months late."

| Condition | At home | For the player |
| --- | --- | --- |
| Thriving | Growth, confidence, full reserves | A larger budget; the council tolerates risk |
| Stable | Needs are met | A normal budget |
| Strained | Prices rise; the news ticker turns anxious | A flat budget; Resources mandates become more common |
| Shortages | Rationing and protests | Budget cuts; councillors look for someone to blame |
| Crisis | Riots; the government may fall | Emergency mandates; a lasting Crisis leads to the Collapse ending |

### The fleet budget

Each cycle the government gives the fleet a budget drawn from home's surplus. The Admiral’s annual readiness request, as the council amends it, splits the budget among priorities such as operations and maintenance, personnel and new construction (see Annual readiness request). Upkeep for ships, stations and garrisons comes out of operations and maintenance first. The briefing puts it in one line: "Upkeep takes 70% of the O&M money."

A bigger fleet can protect more lanes but leaves less for colony ships, and a fleet that outgrows its colonies can't keep building. If upkeep exceeds the budget, the player chooses one: lay up ships, withdraw a garrison, or ask the council for emergency funds, which costs 5 Confidence.

The regime sets the fleet's share. A Force-leaning government gives the fleet more and lets home go short; a Diplomacy-leaning government gives it less and leans on trade. A threat supplement raises it when the year’s threat assessment calls for one (see Annual threat assessment).

### Overstretch

Expanding too fast is as dangerous as not expanding. Every holding costs something to run, and the cost rises with its courier distance from the nearest hub: home, a starbase or a world at the Colony stage. Past a certain distance a holding is out of reach. Its costs climb, unrest rises and local officials start deciding for themselves. The map shows reach as a soft boundary around each hub, and playtesting will set the distance.

The player extends reach with new hubs and faster drives. Granting a distant colony autonomy makes it cheaper to hold, but it sends less home.

How a world is gained decides when it pays:

| How it was gained | Cost | Return |
| --- | --- | --- |
| Settling an empty world | High until it reaches Settlement | Slow to start, then the full output |
| Treaty or shared world | Low; no garrison | A shared output, soon |
| Conquest | A garrison for years, more if the people resist | Immediate, but unrest can make it a net loss |
| Trade pact, no colony | An envoy | Modest; ends if Trust breaks |

### Shocks and reserves

Every few cycles something goes wrong that the player didn't cause: a failed harvest at home, an epidemic, a solar storm that shuts a shipyard, or a neighbor's collapse that ends a trade pact and sends refugees. Good years build government reserves, and reserves absorb the shock. A state that was already Strained has none to spend.

The real danger is one problem feeding the next. Raiders cut a lane, shortages follow, the budget shrinks, and fewer escorts are left to clear the lane. Three rules keep a spiral recoverable:

- Each step takes about a cycle and gives a warning first.
- A second shock never arrives while the first is still running.
- The government always funds a minimum fleet.

### When colonies push back

Unrest isn't limited to conquered worlds. A colony that keeps sending home more than it gets back grows resentful in stages: protests, then work slowdowns and smuggling, then a declaration of independence. An independent colony becomes a splinter state like the ones the Rush left behind. The Separatism section gives the stages in full.

A government facing shortages may order a colony stripped. Heavy extraction raises shipments for a few cycles, then leaves the resource exhausted and the colony bitter. The player can refuse that order like any other mandate.

## The Government

The Government is the player's employer and the game's scorekeeper. It is not a passive scoreboard. It has its own factions, moods and memory, and it reacts to what the player does.

### Mandates

Each cycle the government issues 2–4 objectives. They come from the civilization's current needs and its regime alignment.

| Objective type | Example | More common when |
| --- | --- | --- |
| Living space | House 2 million new citizens by cycle end | Always present |
| Resources | Secure a reliable source of exotic metals | Industry is short |
| Security | Remove the pirate presence in a border system | Threats are high |
| Expansion | Claim the Kessler system before a rival does | Leaning toward Force |
| Relations | Sign a non-aggression pact with a neighboring polity | Leaning toward Diplomacy |
| Prestige | Build a capital ship or a starbase | Leaning toward Force |
| Stability | Bring unrest on a conquered world below a threshold | After conquests |

Objectives can conflict. A Security mandate against a neighbor can clash with a Relations mandate toward that same neighbor. That conflict is on purpose: it is where the player's choices matter most.

**Starting numbers.** These are first values, to be tuned in playtesting. The council sets two mandates while there are no colonies, three with one to three colonies, and four after that. A mandate is judged at a yearly review, and only on news that has reached headquarters. Its deadline allows the estimated time plus 35%, or plus 10% on probation. The estimate includes the years of saving needed when the building funds don’t cover the new ship or shipyard on top of what other open mandates already call for. No mandate runs longer than four years, except founding a colony on a livable world.

| Mandate | Faction behind it | Weight in the review |
| --- | --- | --- |
| Living space: found a colony on a livable world, or help one grow | Doves | 2 |
| Stability: restore calm at a colony | Doves | 2 |
| Exploration: survey systems | Doves | 1 |
| Resources: found a colony with exotic resources | Industrialists | 2 |
| Resources: bring materials home | Industrialists | 1.5 |
| Security: keep shipments safe from raiders | Hawks | 1.5 |
| Security: put a frigate on guard | Hawks | 1 |
| Security: destroy a raider clan | Hawks | 2 |
| Prestige: add a frigate to the fleet | Hawks | 1 |
| Prestige: assemble frigates at Sol for a review of the fleet | Hawks | 1 |
| Readiness: every frigate rated C3 or better in two reports in a row | Hawks | 1.5 |
| Training: keep a squadron (or a group) together | Hawks | 1.5 |
| Deterrence: draw a red line around a colony and hold it | Hawks | 1.5 |
| Basing: build a forward shipyard at a colony (once MILCON exists) | Hawks | 2 |

**Four more Hawk mandates (planned).** The Hawks’ list was mostly coverage and ship counts, so a Hawk-heavy council ran out of new things to ask and repeated itself. These four test different things: concentration, readiness, discipline and resolve. Each uses a system the game already has.

- **Fleet review.** The council names a review day six to nine months out. It is met if, on that day, half the fleet’s frigates (at least two) are in orbit at Sol, whatever their state; no courier is needed, since Sol sees it. It is asked at most once every two years, and a Martial Hegemony asks twice as often. The cost is the frigates’ absence: their stations go uncovered on the way in, at the review and on the way back, and rivals that watch the fleet’s patrols see the gap.
- **Readiness standard.** By the deadline, two quarterly reports in a row must rate every frigate C3 or better. Ships laid up or in the yard (C5) don’t count: they are being fixed. It is judged on the reports as submitted, so shading the ratings can meet it, but misreporting found out during the year fails it on top of its usual cost. Asked only when a frigate outside the yard was rated C4 in the last report.
- **Squadron drill.** Keep the same three frigates formed as a squadron for 120 days by the deadline; once the fleet has nine frigates or more, a group (three squadrons) instead. Days count only while all of them are together as headquarters ordered them. The clock restarts if one leaves the formation; a ship lost in battle drops out, and if too few remain the clock waits.
- **Hold a red line.** The council names a colony within three jumps of a rival’s systems or claims. It is met if the Admiral draws a red line around it within 60 days of hearing the mandate and the line still stands at the review, with every crossing answered. It fails if the line is never drawn, is withdrawn, or a crossing goes unanswered. Never asked under a treaty with that rival. The Doves dislike the line as they already do, so meeting it costs something with them.

**As built.** All four are in the game. The council offers them at the review with the other mandates: a fleet review needs two frigates and is due 180 to 269 days out, or later if bringing the frigates nearest Sol home (the courier out and the trip back) would take longer, plus 30 days (its goal is half the frigates in service, at least two, counted by what is in orbit at Sol on the day); a drill needs three frigates, and its deadline allows for bringing them to Sol, where formations are put together, before the 120 days; a red line goes around the colony nearest a rival, within three jumps of its space, that has no line yet and whose rival has no treaty with us. Changes from the plan: the readiness standard was first C2 with ships in the yard counting against it, but in bot play it was met under 20% of the time, since C2 needs a captain with Tactics 3 on every frigate, which takes years of training; it is now C3 with the yard excluded. The bots that follow mandates bring lone frigates and whole formations (hunters included) home for a review, form a squadron at Sol for a drill when there is none, and draw the red line asked for and answer crossings by asking for war.

When the council has nothing new to ask, it still repeats a kind it just settled. With these four, a council of Hawks has eleven kinds to choose from instead of seven, twelve once forward shipyards exist.

### Grading

Each review scores the player on four parts:

- **Objectives met:** the main factor, weighted by difficulty
- **Losses:** ships, colonists and colonies lost
- **Cost:** resources spent compared with what was achieved
- **Conduct:** how well the player's methods match what the current government prefers

The result is a grade from A to F and a change in **Confidence**, a single meter from 0 to 100.

**How the score works.** Each councillor scores the year from 0 to 100, and the average sets the grade. The base is the share of mandate weight that was met. A failed mandate still earns up to 40% of its weight for progress. The fleet’s routine work always counts as a mandate of weight 1.5 that is 70% met, so one small failure can’t decide a year.

| Grade | Score | Change in Confidence |
| --- | --- | --- |
| A | 85 or more | +10 |
| B | 70 to 84 | +5 |
| C | 55 to 69 | 0 |
| D | 40 to 54 | −8 |
| F | Under 40 | −15 |

Other results then move the score:

| Result | Points |
| --- | --- |
| Shipments lost to raiders | Up to −15, by the share lost |
| The council had to cover the fleet’s upkeep | −6 |
| Home is in Crisis | −15 |
| Home has Shortages | −8 |
| Home is Strained | −4 |
| Home is Thriving | +5 |
| Ships lost without a captain aboard | −10 each, up to −20 |
| Other mishaps without a captain aboard | −5 each, up to −15 |

Conduct has no points until regimes are built.

### Quarterly readiness reports

Four times a year the Admiral approves a fleet readiness report and briefs it to the council. A report never moves Confidence by itself: what it shows, and what later proves true, goes into the annual review as points. The report states what headquarters knows, and the Admiral may misrepresent it.

**What it covers.** Headquarters staff draft each report from the latest news. It has seven parts:

| Part | What it says |
| --- | --- |
| Problems | Each problem affecting the fleet: a ship that needs repairs, a frigate short of torpedoes, a knocked-out drive or point defense, a ship without a captain, a captain with only 1 in their ship’s main skill (T4), repairs stopped for lack of money, a colony unguarded with raiders about, fewer frigates than a mandate asks for |
| Causes | What led to each problem: the battle, the empty budget, no officer free, the nearest yard too far away |
| Fixes | The Admiral’s short-term fix for each problem, with the time and cost the staff estimate and any request for council funds |
| Ratings | A readiness rating for each force element, with its personnel, supply, equipment and training ratings |
| Captains’ changes | Each captain who raised or lowered their own ship’s rating, with the reason in their words |
| Support | Yards and their speed, freighters on routes and idle, colony ships ready, convoys running |
| Losses and damage | Every ship destroyed or damaged in the quarter, and the crew killed |

**Readiness ratings.** Each ship gets a rating from C1 (fully ready) to C4 (not ready) in four areas. Its overall rating is its worst area, and a ship in a yard or laid up is C5. Supply counts only for frigates until other ships carry stores. Force elements are ships and the squadrons, groups and fleets they form (see Fleet organization).

| Area | C1 | C2 | C3 | C4 |
| --- | --- | --- | --- | --- |
| Personnel | Captain with a Good or Excellent fit | Captain with a Fair fit | Captain with a Poor fit | First officer in command |
| Supply | 6 to 8 torpedo salvos | 4 or 5 | 2 or 3 | 0 or 1 |
| Equipment | Hull at 90% or more, nothing knocked out | Hull at 70% or more | Hull at 50% or more, or a system knocked out | Hull under 50% |
| Training | Captain’s main skill for the ship at 4 or 5 | 3 | 2 | 1, or no captain |

A rating is as of the ship’s last report. The report marks it stale after 90 days and unknown after 180.

**Captains rate their own ships.** Every captain sends a rating of their own ship with their latest report each quarter. They see the ship as it really is, but their traits color what they send:

| Captain | Rates their ship |
| --- | --- |
| By-the-book | Exactly as it is |
| Cautious | One step worse in its weakest area |
| Bold or Glory-seeker | One step better in equipment and supply |
| Political | One step better overall while Confidence is under 50 |
| Anyone else, or a first officer | Within one step either way, at random |

The captain’s rating sits in the report beside headquarters’ own. Where the two differ, the player learns something about the captain, which helps bring hidden traits to light.

**Approving the report.** The clock pauses when a report is due. The Admiral deals only with what is new: problems, fixes, rating changes and requests for funds. The draft reports the worse of the staff’s and the captain’s ratings, so approving it as written is never misreporting. With nothing new, approving takes one click. Each fix the Admiral approves becomes a commitment with a due date. Like a mandate, it is judged only on news that has reached headquarters.

**Commitments.** Under each problem the staff propose a fix, with how many days until headquarters could hear it is done and what it costs: repair a ship at the nearest yard, restock its torpedoes, give it a captain, raise it above T4 in training, post a frigate on guard, or bring the fleet up to the frigates the council wants. The estimate counts travel as headquarters knows it, yard time, the courier home, and the wait for next year’s budget or recruits when there is no money or officer. The Admiral can commit to a fix by one of two report days: the first by which the staff expect it done, or the one after. Committing is optional, and a problem left out of the report can’t be committed to. The fix is met as soon as headquarters hears the problem is gone, and missed if the due date passes first or the ship is lost. A later report shows the commitment beside the problem instead of offering a new one, and lists every commitment still open or settled since the last report. Commitments only track what was promised: the Admiral still has to give the orders.

**Undertrained captains.** The staff name the best remedy they can see: a better officer waiting at Sol, then an exchange with another captain that leaves neither ship worse off, then a course or time in command, with the days each takes.

**Requests for funds.** The Admiral can ask the council for extra money to fix a listed problem. The council votes at the briefing, and a majority grants it. Hawks lean toward readiness requests, Industrialists against anything costly, and relationship moves every vote. Granted money comes out of next year’s budget, like emergency funds, but costs no Confidence. A refused request costs nothing.

**How the council votes on a request.** The request is for the cost of the staff’s fix, and a problem already paid for can’t be asked for again. Each councillor’s lean starts at +5, since a reported problem backs it, and moves by half of their relationship above or below neutral (three-quarters for a Corrupt councillor). Hawks add 15. Doves add 10 for a colony left unguarded or a ship without a captain. Industrialists take off 5, and 4 more for each point of cost. Hardliners take off 5. Every councillor takes off 10 for each misreport found out in the last year and 3 for each request already granted this year. A councillor with a lean above 0 votes for. Hovering the request shows how each seat would vote as things stand. These are starting numbers for playtesting.

**Misrepresenting readiness.** The Admiral can raise any rating, overrule a captain’s rating or leave a problem out. Nobody can tell at the briefing. The truth comes out when news reaches headquarters that contradicts the report:

- A ship reported C1 or C2 is lost, or has to come home, within 90 days of the report.
- A problem left out leads to a loss or a failed mandate.
- A captain whose honest rating was overruled tells the council. By-the-book captains always do; others do once their relationship with the Admiral is Wary or worse.

Each discovery costs relationship with every councillor, more with Hardliners, and counts at the annual review. Overruling a captain’s rating also costs relationship with that captain, who knows what they sent.

**At the annual review.** The year’s four reports add these results to the score:

| Result over the year | Points |
| --- | --- |
| Fixes delivered by their due date | +2 each, up to +8 |
| Fixes not delivered by their due date | −3 each, up to −12 |
| Misreported readiness found out | −5 each, up to −15 |

Each councillor weighs these by faction: Hawks count misreporting double, Industrialists count undelivered fixes double, and Doves count ships lost with their crews 1.5 times.

**Starting numbers.** Reports fall due on days 91, 182 and 273 of each year; the fourth goes in with the annual review. Crews: survey ship 12, frigate 40, freighter 8, colony ship 30, settlers not counted. A lost ship loses its whole crew, and damage kills a share of the crew half the share of hull lost. A discovered misreport costs 3 relationship with each councillor, or 6 with a Hardliner. Overruling a captain costs 5 with that captain. The Admiral can make one request for funds a quarter, up to a quarter of the year’s budget.

**Later.** Once maintenance is modeled in detail, reports will also say when one ship was stripped of parts to keep another running.

### Annual threat assessment

Once a year the Director of Fleet Intelligence assesses the sector’s rival states for the Admiral. The assessment opens the year’s cycle: it changes how big a budget the council gives the fleet, how the council wants it split, and which mandates it issues. The Admiral can shade it before the council sees it.

The year runs in this order:

1. In the fourth quarter the Director drafts the threat assessment, alongside the readiness report.
2. The Admiral approves it, shading a rival’s threat level if they choose, and sends it with the report and the FRDA.
3. At the annual review the council grades the year, sets next year’s budget with any threat supplement, answers the FRDA and issues mandates that answer the threats.
4. Through the year the rivals act, and quarterly readiness reports follow.

**Rival states.** Each sector has one to three rivals, chosen at random. They are splinter states from earlier waves of the Rush, human like everyone else. Each holds a home system and one or two colonies four to five jumps from Sol where the map allows, at least four jumps from any other rival’s home, and starts in the same era as the player. Homes are placed by distance from Sol rather than at the sector’s edge, so a large sector leaves room behind a rival to grow into rather than a gap between it and the Admiral. At least one rival is always strong enough to be dangerous. Each has its own regime, one intention and two cultural values. Its capabilities (fleet, ship types, build rate, drive speed, reach) can be partly seen. Its intention and values can only be inferred from what it does.

**Intentions.**

| Intention | Wants | Provoked by | Deterred by | Usually climbs to |
| --- | --- | --- | --- | --- |
| Expansionist | Empty systems, most of all near its border | The Admiral settling near its space | Claims that are defended, with frigates or garrisons in the system | Claims, shadowing, ultimatums over systems |
| Opportunist | Easy gains | Weakness it can see: low real readiness, unguarded colonies, laid-up ships | Visible strength within its reach | Harassment and raids on outposts |
| Defensive | Safety | Warships near its border | Distance, or a treaty | Arms fast; shadowing, with clashes only near its own border |
| Hostile | A system the Admiral holds | Anything: it wants that system | Strength alone | Every step, ending in ultimatums over that system |

An opportunist sees the fleet’s real readiness, not the readiness the Admiral reports, so misreporting doesn’t fool it.

**Cultural values.** Each rival holds two of the ten basic values in Shalom Schwartz’s theory, picked at random (summarized in Ramu Bishwakarma’s essay “The 10 Universal Values That Shape Every Culture”). The values shape how it pursues its intention. An expansionist culture that values tradition and hedonism claims ancestral systems but backs off once it takes losses. A defensive culture that values achievement and stimulation trains hard and probes often, though it wants only to be left alone.

Schwartz arranges the values in a circle: self-direction, stimulation, hedonism, achievement, power, security, conformity, tradition, benevolence, universalism. Neighbors agree and opposites pull apart. Two values within three steps of each other strengthen each other. Two that are four or five steps apart make a divided state: each year one of its values leads, so its behavior swings, and the Director’s confidence about it stays lower.

| Value | What it means for a rival | Effect in play |
| --- | --- | --- |
| Self-direction | Freedom to think and act for oneself | Its captains act on their own, so its ships operate alone and less predictably, and intelligence on it is less certain. It resents ultimatums. |
| Stimulation | Excitement and new experience | Takes risks: probes more often, climbs the ladder faster, and its intention changes more often. |
| Hedonism | Enjoyment and comfort | Spends less on warships, and steps back down after small losses. |
| Achievement | Success and competence | Better-trained crews, a point of skill above its era, and arms faster when the Admiral’s fleet grows. |
| Power | Status and control | A bigger fleet, and ultimatums sooner. It answers a show of strength by escalating if it thinks it is stronger, and by backing down if not. |
| Security | Safety and stability | Keeps most of its fleet at home. Easily deterred, but arms hard when threatened. |
| Conformity | Following the rules | Predictable and centralized: the Director’s confidence about it is higher, and it keeps the treaties it signs. Slow to change course. |
| Tradition | Custom and heritage | Wants named ancestral systems, taken from Rush-era claims. Remembers incidents longer, so its hostility fades slowly. |
| Benevolence | Care for its own | Guards its own colonies fiercely. Reluctant to strike first, but answers every loss. |
| Universalism | Care for all | The least aggressive. It may act against raider clans, and objects to the Admiral settling worlds where people already live. |

**What rivals do.** Each rival stands somewhere on an escalation ladder:

1. Probes: a scout passes through the Admiral’s systems.
2. Claims: it claims empty systems next to its space, including ones the Admiral wanted. Settlers won’t land in a claimed system.
3. Shadowing: its warships follow patrols or sit in the Admiral’s systems.
4. Harassment: its warships, far stronger than raiders, stop freighters and impound their cargo.
5. Border clashes: brief exchanges of fire with frigates near its border, and raids on outposts.
6. Ultimatum: it demands that the Admiral give up a system or pull ships back. Giving in costs the system and Confidence. Refusing brings harder clashes, and, once open war exists, makes it more likely to climb.
7. Open war: not in the first version.

Each quarter a rival may climb a step when its intention is provoked. It steps back down when deterred, or after more losses than it tolerates. Its warships fight through the same battle model as raiders, with their own crew skill.

**How the six steps play.** These are starting numbers for playtesting.

- **Probes:** a scout leaves home for Sol or one of the Admiral’s colonies within five jumps, looks around for 15 to 30 days and goes home. It never passes through Sol on the way somewhere else. Headquarters hears of it only when one of the Admiral’s ships or outposts is in the same system, once for each system on each trip.
- **Claims:** a rival claims one system a quarter at most, with a 35% chance if it is expansionist, 15% if defensive, 5% if opportunist and 3% if hostile, since a hostile state wants one of the Admiral’s systems rather than empty space. An expansionist holds up to five claims, the others three. It spreads one jump at a time: each claim is next to its space or to an earlier claim. The claim is broadcast, so headquarters hears of it by courier from the claimed system, and the map marks it with a dashed diamond in the rival’s color. A colony ship that arrives at a claimed system reports it and doesn’t land, and the council stops asking for claimed systems.
- **Shadowing:** two warships hold station for 60 to 120 days in the Admiral’s colony nearest the rival’s border, or in the colony a hostile rival wants. An expansionist patrols its whole frontier, picking any colony within three jumps each trip; an opportunist picks one with no frigate on guard. With no colony in reach, they sit where the Admiral’s frigates are near its border. The rival keeps at least half its warships at home, more if it values security. Shadowing needs something of the Admiral’s to shadow, so a rival with nothing in reach stops at claims.
- **Harassment:** two warships stay 60 to 120 days in a system on the Admiral’s shipping lanes within three jumps of the rival’s space, nearest it first. A hostile state stops freighters on a lane serving the colony it wants, as near that colony as it can; an expansionist, on a lane next to its claims. They stop each freighter passing through, at most once a month, and impound its cargo. Frigates on hand may face them down: the chance rises with how many frigates there are for each warship and falls with the rival’s nerve. If the rival won’t back off, frigates fight for the freighter only when the rules allow defending and there are at least as many frigates as warships; otherwise they stand aside. Harassment needs a shipping lane in reach.
- **Border clashes:** each quarter at this step there is a 40% chance the rival goes looking for a fight; otherwise it harasses. Up to three warships go to a system within two jumps of its border where the Admiral’s frigates are, or failing that to a colony there. A hostile state goes for the colony it wants, from up to three jumps away. An opportunist goes first for the nearest colony within three jumps that no frigate guards, and raids it. Once a trip they fire on the frigates they find, or raid the outpost if there are none, taking up to 2 materials and raising unrest by 15. Then they go home. A clash is a brief exchange of fire: three rounds at most, and the rival breaks off at half its usual nerve.
- **Warships in battle:** rival warships are frigates of their own make, with frigates’ hulls, weapons and torpedoes, and the rival’s own crew skill. A rival whose warships are all destroyed gets none back until it builds more. More losses in a year than it tolerates (two, times its loss tolerance) make it step back down the ladder.
- **Ultimatums:** a rival at the top step that has something to clash over issues an ultimatum at most once every two years. A hostile state demands the colony it wants, however big. Any other demands its nearest small colony within two jumps of its space (an outpost or settlement that isn’t a hub), or else that the Admiral dismantle a forward shipyard near its space (see Shipyard ultimatums, as built) or keep every frigate out of systems within two jumps of its space for a year. It reaches headquarters by courier, and the Admiral has 90 days to answer; silence counts as refusing.
  - **Giving in to a demand for a colony:** the colony becomes the rival’s at once, its supply routes end, and mandates about it lapse. It costs 8 Confidence and 10 points at the review; Hawks are furious and Doves relieved.
  - **Giving in to a demand to keep away:** frigates have 60 days to leave the zone, which shows on the map as a faint ring around each system. It costs 4 Confidence and 5 points at the review. A frigate found in the zone after that voids the deal, and the rival treats it as a refusal.
  - **After giving in,** the rival climbs no higher than claims for two years.
  - **Refusing** pleases the Hawks and displeases the Doves. For a year the rival goes looking for a fight every quarter, with one more warship than usual.

**What provokes and deters each intention.** Each quarter a rival compares what provokes it with what deters it. The chance it climbs a step is the difference times its aggression, at most 80%. When deterrence is greater, it may step down, more slowly if it holds grudges. With little to provoke it, it slowly calms down anyway.

- **Expansionist:** provoked by the Admiral’s colonies within two jumps of its space and by empty systems left to claim; deterred by frigates within two jumps, against its own warships.
- **Opportunist:** provoked by unguarded colonies within three jumps and by laid-up frigates; deterred by frigates within three jumps, against its own warships.
- **Defensive:** provoked by frigates within two jumps of its border; otherwise it settles down.
- **Hostile:** always somewhat provoked, more so with a colony to want; deterred by frigates near its border.

**Fleets.** A rival starts with two to four warships, and the strongest has at least four. Each year it builds 0.35 of a ship, times its arms trait, up to ten.

**Credibility.** Each rival holds a read of the Admiral’s resolve: when pushed, does the Admiral answer? It is separate from Trust, which is about keeping agreements. A rival can trust the Admiral to keep a treaty and still doubt the Admiral will fight. Deterrence needs both capability and credibility, and until now only capability counted. Credibility runs from 0 to 100 and starts at 50, 10 higher with a Hegemony and 10 lower with a Concord.

**What changes it.** An incident is answered if, within 90 days of headquarters hearing of it, frigates reach the system where it happened or show the flag in that rival’s claims.

| What happens | Credibility |
| --- | --- |
| Frigates face down or beat its harassers | +5 |
| Frigates fight its warships in a clash and win | +5; +2 if they lose |
| Refusing an ultimatum | +8 |
| Holding a red line | +10 |
| Showing the flag in its claims | +1 for every 30 frigate-days, at most +3 a quarter |
| A freighter it stopped goes unanswered | −3 each, at most −9 a quarter |
| A clash or raid goes unanswered | −5 |
| Giving in to an ultimatum | −15 |
| Asking it for an armistice while ahead | −5 |
| A red line crossed without an answer | −25 |

Each year credibility drifts 10% of the way back toward 50, as memories fade.

**Word travels.** Every other rival takes half of each change. Giving in to one rival makes the others bolder, and standing firm against one gives the others pause. This is the repeated game: a concession that buys a quiet year on one border can cost the Admiral on every other.

**What it does.** The chance a rival climbs a step is multiplied by 1.5 minus credibility/100: ×1.5 at 0, ×1 at 50 and ×0.5 at 100. Its chance of stepping back down is multiplied by 0.5 plus credibility/100. Credibility below 30 also makes a rival bolder in what it demands: it asks for a colony rather than for frigates to keep away.

**Red lines.** On the Council screen the Admiral can declare a red line: “An attack on this system will be answered.” It needs no vote, but it is broadcast, so rivals hear it by courier. The Admiral can hold at most two at once.

- **While it stands:** a rival tests the line in 10% of quarters if its credibility is 50 or more, and in 25% if it is lower. In any other quarter it won’t pick that system for a clash, a raid or an ultimatum.
- **When it is crossed:** a clash, a raid or a stopped freighter in that system, or an ultimatum demanding it, crosses the line. The Admiral has 90 days from hearing of it to answer, by fighting that rival’s warships or by asking the council for war.
- **Holding it:** +10 credibility with that rival, half that with the others, and the Hawks approve.
- **Failing it:** −25 with that rival and half that with the others; the Hawks lose 5 relationship and the Admiral 3 Confidence.
- **Withdrawing it** quietly costs 5 credibility with every rival.
- **The Doves** dislike brinkmanship: declaring a red line costs 2 with them.

**The council and the Director.** The Hawks count the year’s change in credibility at the annual review; the Doves don’t. The Director’s threat assessment reports each rival’s read of the Admiral’s resolve as an estimate with a confidence rating, like the rest of the report.

Starting numbers, to be settled by playtesting.

**Credibility, as built.**

- **Starting point.** The government picked at setup, next to the era, sets where every rival starts and drifts back to: 60 for a Martial Hegemony, 55 for an Expansionist State, 50 for a Republic, 45 for a Commonwealth and 40 for a Concord. A warlike state is believed to answer; a peaceable one is doubted. Only the starting alignment is built so far: it doesn’t drift during play yet, and the regimes’ other effects wait for regime drift.
- **Who sees what, when.** A rival sees what its own ships meet at once: harassers faced down or beaten (+5 for each freighter they let pass), and clashes. Unanswered incidents are counted from when headquarters hears of them. A frigate already in the system when word arrives counts as an answer.
- **Red lines** are drawn and withdrawn from the system panel of a colony, not the Council screen, and only around colonies. They also keep a rival’s harassers away, not only clashes, raids and ultimatums, so that a stopped freighter behind a line is a deliberate test. The map rings each red line.
- **Answering a crossing.** A crossing appears with the ultimatums and incidents. Fighting that rival’s warships anywhere, or the Admiral’s own request for war, answers it. The request is new: the staff draft the war estimate and the council votes as on a Hawk motion, without a dissent. Asking answers the line however the vote goes.
- **Bolder demands.** Below 30, a rival with no small colony near its border demands any colony but a hub within 3 jumps of its space.
- **The review.** The Hawks count 0.3 points for each point the rivals’ average read rose or fell over the year, at most 6 either way. Only the Hawks count it.
- **The Director** reports each rival’s read as “Our resolve”: doubts we will answer, unsure, expects an answer, or fears our answer. The more the fleet and that rival tested each other in the year, the surer the read: high confidence after 3 such events, moderate after 1.

**Intentions change.** Once a year each rival may change intention. A defensive state that comes to outgun the fleet may turn opportunist. An expansionist with no empty systems left turns hostile. An opportunist that meets strength everywhere turns defensive. Values make some changes likelier: power leans toward opportunism, security toward defense. A treaty that holds for two years can turn an opportunist defensive (see Envoys, talks and treaties).

**The Director of Fleet Intelligence.** A staff officer who commands no ship. The assessment is built only from what headquarters has heard: sightings by ships and outposts in or next to a rival’s space, reaching Sol as late as every other report. A rival nobody watches is mostly guesswork, so survey ships and frigate patrols near a border are intelligence work, and the report names the gaps.

Every estimate carries a confidence of low, moderate or high, from how many sightings back it and how recent they are. Estimates are sometimes wrong, more often at low confidence. The Director also has a slant: even-handed, alarmist (rates a threat a level high about a third of the time) or complacent (a level low). The slant is hidden at first, and the Admiral learns it by comparing reports with events.

**The report.** For each rival:

- its estimated fleet as a range, the trend and the confidence;
- its assessed intention, with confidence;
- the values inferred so far, and those only suspected;
- this year’s activity: steps climbed and incidents;
- its threat level: Low, Moderate, Substantial, Severe or Critical;
- the Director’s forecast of its most likely steps next year, and of whether it will keep any treaty in force;
- the gaps in what headquarters can see.

The report ends with the Director’s recommendation, such as “a squadron within two jumps of Halcyon.”

**Shading the assessment.** Before it goes to the council, the Admiral can move each rival’s threat level one step up or down. The Director’s original stays on record. Each level predicts the highest step a rival will reach in the year: Low, probes; Moderate, claims or shadowing; Substantial, harassment; Severe, border clashes; Critical, an ultimatum.

- A level raised is found out at the review half the time if the rival climbed no higher than the Director’s level predicted. Industrialists count it double.
- A level lowered is found out whenever the rival climbs past what the shaded level predicts. Hawks count it double, and losses to that rival get no allowance at the review.

Learning the Director’s slant pays off: correcting an alarmist’s rating down to the truth is never found out, because the rival doesn’t climb past the truth.

**How the Director reads the evidence.** These are starting numbers for playtesting.

- **What counts as evidence:** headquarters’ news of each rival, as it arrives by courier: scouts seen, claims, warships seen in the Admiral’s systems, freighters stopped, clashes and outpost raids, and ultimatums. Unidentified ships count for nothing until identified.
- **Counting its fleet:** every 10 days, if one of the Admiral’s ships or outposts is in or next to a rival’s space, there is a 50% chance, times how readable the rival is, of counting its warships, at most once a month. A count is a ship off 30% of the time, less for a readable rival. Two counts in the past year give high confidence, one moderate, none low; with no count at all, the Director guesses from the largest group of warships seen.
- **Intention:** the Director weighs what was seen in the last two years against what each intention would do. A rival seen above shadowing isn’t defensive, and one that issued an ultimatum isn’t an opportunist. One that only ever shadowed is probably defensive. Claims point to expansion, and away from hostility and opportunism. A rival that keeps coming back to one colony, and has gone beyond shadowing, is probably hostile; one whose warships roam from colony to colony, expansionist. One that raids unguarded outposts more than it fights frigates is probably an opportunist. With fewer than two telling events, its intention is unknown.
- **Values:** each year a value the rival holds may come to light a step further, from suspected to inferred: a 25% chance, more with more evidence and for a readable rival. Now and then a wrong value is suspected, and a wrong suspicion may be dropped the next year.
- **Threat level:** the highest step the rival was seen at in the last two years. A rival at the top swings between clashes and ultimatums from one year to the next, so one quiet year doesn’t lower it.
- **Errors and slant:** an estimate is a level off 35% of the time at low confidence, 15% at moderate and 5% at high. A slanted Director is also a level high (alarmist) or low (complacent) a third of the time. Each estimate shows last year’s rating beside what the rival actually did, so the Admiral can learn the slant.
- **Shading found out:** costs 6 points at the review, twice that for the faction that minds it.
- **The screen:** a Threats button beside Budget shows the latest assessment, and the fourth-quarter readiness report links to the draft. The draft has ▲ and ▼ beside each rival’s level; once sent it can’t be changed.

**Money for intelligence.** With the annual readiness request, the Admiral can pay for agents to learn about one rival in the coming year. The choice is the Admiral’s, not the council’s, and stands until changed. It costs 3% of the budget for a modest effort or 6% for a major one, out of the money to build with; if there isn’t enough left, the next effort down is bought instead. These are starting numbers for playtesting.

- **Values:** the rival’s values are 1.6 times as likely to come to light with a modest effort, 2.2 times with a major one, and wrong ones are suspected less often.
- **Intention:** one telling event is enough to judge by instead of two, and agents tip the Director’s reading toward the truth.
- **Fleet size:** a 30% or 60% chance each quarter of a count with no ship near. Agents are a ship off half the time, their count is worth half a sighting, and they never give high confidence alone. What a ship or outpost saw in the past year goes first.
- **Courting:** the chance each quarter of finding out that the rival courts a colony rises from 30% to 45% or 60%.
- **What it doesn’t change:** news still travels by courier, and the Director keeps their slant. Trust and resolve still show only in dealings with the rival.
- **The council:** Hawks approve and Industrialists would rather have ships, by 1 point for a modest effort and 2 for a major one. Doves approve by as much if the council has talks or a treaty with that rival.
- **In the balance run** (162 games of each), the Director read the rival’s intention correctly in 24% of estimates with no effort, 34% with a modest one and 46% with a major one. The fleet founded 11.0, 10.5 and 9.8 colonies. Confidence and grades changed little overall, but in the Late era a major effort cost about 7 Confidence.

**How the council responds.**

- **Budget size:** a threat supplement on top of what home’s surplus allows. For each rival it adds 0, 3, 6, 10 or 15% by the threat level sent, up to 30% in all. The council grants all of it at Confidence 40 or above, and half below. It comes when the council answers the FRDA, split the same way as the rest of the budget, and shows on the Budget screen as its own line. The draft request says how much the assessment as it stands would bring.
- **Split:** each level of the highest threat sent above Low moves the council’s preferred split 2 points from Personnel, half to O&M and half to Procurement. The assessment goes in just before the council answers the FRDA, so shading it moves the split too.
- **Mandates:** the Hawks answer the worst threat with one mandate for the year. At Substantial or above: keep a frigate at, or one jump from, the colony nearest that rival for 180 days (Deterrence). Otherwise, when the Director can’t count the rival’s fleet: keep a ship or outpost within one jump of its space for 60 days (Intelligence). Days count by what headquarters knows, and a frigate at Sol doesn’t count. A distant survey ship may take months to get the order and reach the border, so the watch is hard to keep without planning.
- **Annual review:** frigates lost in battle to a rival rated Severe or Critical in that year’s assessment count half, and the review says so. There is no allowance for a rival whose level the Admiral lowered and was found out.

**Starting numbers.** The supplement, the 2-point pull, the one-in-three slant, the even chance of discovery and the four-jump distance are starting numbers for playtesting. Each value raises or lowers one or two of a rival’s seven traits by about a quarter: aggression, nerve, loss tolerance, the share it spends on warships, crew skill, how readable it is, and how long it holds a grudge.

**First version.** Rivals with hidden intentions and values, fleets that grow and intentions that change; the ladder up to ultimatums; the Director’s report; shading; the council’s budget, split, mandates and review allowance (all built); the war vote and war estimate (see Rules of engagement and escalation); and envoys, talks and treaties (see Envoys, talks and treaties). Rival warships are frigates of their own make. Later: open war and attacks on colonies, once the first version works; corvettes, destroyers and cruisers on both sides; trade and alliances with rivals; and a Director the Admiral appoints from the roster.

### Rules of engagement and escalation

The council decides when the fleet may fight a rival, and the Admiral answers for every shot fired. The Admiral can break the rules, and captains sometimes break them on their own. Escalation comes from incidents as often as from decisions.

**Rules of engagement.** A standing council policy toward each rival, shown on the Council screen beside the rival’s name.

| Rules | What the fleet may do |
| --- | --- |
| Hold fire | Fire only when fired upon. The default toward a rival in talks or under a treaty. |
| Defend | Fire on rival warships that threaten the Admiral’s ships or colonies, or that won’t leave the Admiral’s systems when warned. The default otherwise. |
| Engage | Attack rival warships on sight, outside the rival’s own systems. |
| War | Anything, including the rival’s own systems. Only a declaration of war sets it. |

Hawks push the rules up and Doves push them down. The council votes on a change when an incident gives one side the argument: Hawks move for Engage after rival warships fire on the fleet, and Doves move for Hold fire when talks open. Votes follow the same weighing as a declaration of war, below.

**Breaking the rules.** Nothing stops the Admiral ordering an attack the rules don’t allow; the order form warns before it is sent. The council judges the breach by how it turned out:

| Outcome | Hawks | Doves | Industrialists | Everyone |
| --- | --- | --- | --- | --- |
| A clean win | Pleased | Very displeased | Uneasy | A small loss of Confidence for acting without authority |
| Ships lost | Displeased at a pointless loss | Very displeased | Displeased | A large loss of Confidence, counted twice at the review |
| The rival climbs a step | Mixed | Very displeased | Very displeased if shipping suffers | Blamed on the Admiral for the rest of the year |

The rival treats a breach as provocation, and one that values tradition or benevolence holds the grudge longer.

**Claimed and held systems.** The council doesn’t recognize a rival’s claim unless a treaty does, so sending ships into a claimed system breaks no rule. It shows the flag, and each intention reads it differently: an expansionist or defensive rival is provoked and more likely to climb or shadow; an opportunist is deterred and looks for easier targets; a hostile rival is provoked and may test the ships sent. Hawks like it, and may set a mandate to show the flag at a named system for 60 days. Doves object only while talks are under way or a treaty is in force, when it can count as a fleet violation. Entering a system the rival holds with warships breaks the rules under anything short of War, however peaceful the intent.

**Showing the flag, as built.** Each day a frigate spends in a system a rival claims, unless a treaty recognizes the claim, counts toward the flag shown. When the rival weighs its course each quarter, the average number of frigates there since its last weighing, up to two, adds 0.3 each to what provokes an expansionist, defensive or hostile rival, and 0.3 each to what deters an opportunist. Frigates seen in a claim within 30 days draw its warships there to shadow them (not an opportunist’s), and a hostile rival at border clashes tests them half the time. When headquarters hears of a new claim, the Hawks ask for the flag to be shown there with a 25% chance for each Hawk seat: “Show the flag at a system for 60 days”, counted while a frigate is known to be in orbit there, one such mandate at a time, never at war or under a treaty with that rival. The Doves object once a mission, and once a treaty, when the flag is shown while an envoy seeks talks with that rival or a treaty with it is in force: 3 relationship. A frigate entering a system the rival holds short of war is an incursion, counted once a visit: the rival protests, is stirred (0.3) and loses 10 Trust, and when the protest arrives the Doves lose 3 and Confidence 2; under a treaty it is a fleet violation instead. To keep this the Admiral’s choice, frigates route around a rival’s own systems short of war unless bound there or there is no other way, and hunting captains won’t chase raiders through one. The order form warns before an order crosses a rival’s space and when the Doves would object.

**The answer: harassment.** A rival other than an opportunist that has seen frigates in its claims within the last 91 days answers by harassing shipping, each time it weighs its course with a 70% chance, from the claims step on rather than waiting to climb to harassment. A defensive state answers this way too, though its ladder otherwise stops at shadowing: it defends what it claims. Answering, it looks for shipping one jump farther than its usual reach. It doesn’t answer at war, under a treaty, a ceasefire or an armistice, or while content after an ultimatum. The harassment report says its captain answers the frigates at the claim. An opportunist is still deterred.

**Unidentified contacts.** A ship that’s sighted is first reported as unidentified: it may be a raider or a rival. Each day in contact the captain may identify it, more likely with high Tactics, a frigate rather than an outpost, and a later era. Rival scouts are identified sooner than warships, which run dark.

**Ships at Sol, as built.** When foreign ships come to Sol, the council wants to know whose they are. It is alarmed if they turn out to be a rival’s warships or an unwatched scout, or if nobody can name them within 5 days. The public is uneasy too, and the news media report it.

| Seen at Sol | Hawks’ relationship |
| --- | --- |
| A rival’s scout, with no frigate on guard | −1 |
| One ship nobody can identify | −2 |
| Several ships nobody can identify | −3 |
| A rival’s warships | −4 |

A frigate on guard at Sol identifies ships sooner and halves the loss. A treaty with that rival, or its deep Trust, halves it too. Either is answer enough for a scout. Scouts and unidentified ships can alarm the council once in six months at most, whoever sent them, and so can each rival’s warships. To watch in play: in the Early era scouts visit Sol up to about five times a year, which may be too often.

**Incidents.** Orders to hunt or guard against raiders leave the captain to judge what a contact is. A By-the-book or Cautious captain holds fire until sure, and may let a raider get away. A Bold, Glory-seeker or Maverick captain with an Aggressive posture may fire on a contact not yet identified; the chance rises with each of those traits and with how unsure the contact is. If it was a rival ship, that is an incident. The Admiral hears by courier, weeks later, after the rival has already answered with a protest, a step up the ladder or a demand.

The Admiral then chooses:

| Choice | Hawks | Doves | The rival | Officers |
| --- | --- | --- | --- | --- |
| Stand by the captain | Approve | Disapprove | Holds a grudge | Morale rises |
| Discipline the captain (reprimand or relieve) | Disapprove | Approve | More likely to step back down | Bold and Glory-seeker officers may resign |
| Report it as a raider engagement | — | — | — | — |

Reporting it as a raider engagement follows the misreporting rules: it may be found out, and if it is, Doves count it twice and the rival publishes its own account.

Rival captains have incidents too. A rival ship may fire on the Admiral’s ships without orders, and the rival may disown it. The council then decides how to answer, and the Admiral can only advise.

**Declaring war.** The council votes on war when Hawks raise a motion, which they do only with a reason: an envoy killed, a colony attacked, frigates lost to a rival, or an ultimatum refused after border clashes. Each councillor weighs:

- their faction: Hawks lean yes and Doves no, while Industrialists weigh the cost to shipping and materials;
- their relationship with the Admiral, and Confidence, since a council that doubts the Admiral won’t trust them with a war;
- the threat assessment as delivered, so raising a rival’s threat level can help talk the council into war;
- the Admiral’s war estimate.

**The war estimate.** Before the vote the council asks the Admiral two questions: can the fleet win, and at what cost? The staff draft an answer from what headquarters knows of the rival’s fleet: the frigates in service against its warships, counting the high end of the range when the count is uncertain. The outlook is one of four: the fleet cannot win, doubtful, can win at a heavy cost, or can win. The estimate also gives the frigates the staff expect to lose. The Admiral has 30 days, and can send the outlook one step rosier or grimmer than the staff’s, enter a dissent, or send it to the vote at once. Silence sends it as it stands. The council can vote for war against the Admiral’s advice. The review then remembers who said what: a dissent on record halves the blame for a war that goes the way the Admiral warned.

**Judging a war.** At each review the council sums up every war that lasted into the year: frigates lost and the rival’s warships the fleet is known to have destroyed. A war went badly if the fleet lost at least two frigates and more than it destroyed, and well if it destroyed at least two warships and more than it lost. If it went badly over the Admiral’s dissent, frigates lost to that rival count half. A rosier estimate is found out half the time when the war goes badly, and Doves count it twice; a grimmer one, half the time when it goes well, and Hawks count it twice. A war ends only in peace or an armistice.

**Making peace.** The council sues for peace when war-weariness outweighs resolve. War-weariness grows with ships and crews lost (which Doves count 1.5 times), colonies lost or cut off, shipping lost (which Industrialists feel most), strain on the budget, and a worsening condition at home. Resolve comes from Hawks’ strength on the council, recent victories and how much the rival demands. Doves move first, and Industrialists join once the economy suffers.

**Peace, as built.** Each quarter, once a war is half a year old and at most once a year, the Doves move to sue for peace. Each councillor weighs war-weariness against resolve:

- **Leaning:** Doves lean toward peace and Hawks against it.
- **Weariness:** each frigate lost to the rival (1.5 times for Doves), shipping harassed in the past year (Industrialists only), a raid in the past year, half a year with no fighting, and each year of war.
- **Resolve:** each of the rival’s warships destroyed in the past year, and a hostile rival or one whose ultimatum was refused that year.

If the motion passes, the council sends an envoy to sue for peace, with a mandate like the one to open contact; the war goes on until a peace is ratified. A rival at war is readier to talk for each year of war, more so if it is losing, and seldom attacks a peace envoy. If it agrees, a ceasefire holds while the talks go on: it calls home warships sent to fight, though its scouts and shadows go on, and the fleet holds fire. Peace talks succeed more often than other talks, and more for each year of war up to three. Failed talks end the ceasefire.

The terms follow how the war went: the rival’s warships destroyed less the frigates lost to it, from −3 to 3, plus one for a hard bargainer and minus one for an idealist or timid envoy. Each point the fleet is ahead makes a frigate cap 10% less likely, a withdrawn claim and our recognized claims 10% more likely, and the rival’s recognized claims 10% less. At −2 or worse, the rival takes the colony it would have demanded in an ultimatum, and its settlers are taken home. Ratified, the peace ends the war, sets the rules to Hold fire and binds like any treaty. Doves are pleased and Hawks dismayed; a colony handed over costs 6 Confidence, another 6 with the Hawks, and 2, 4, 6 or 8 with the Industrialists, from an outpost to a core world.

Whether the rival will talk depends on its intention, its values and above all its losses. A stronger rival accepts only once its losses near what it tolerates. Hedonism and benevolence make it settle sooner; power and achievement make it want a visible win first. A hostile rival demands the colony it wanted. So against a stronger enemy the fleet’s job isn’t to win the war: it is to make the war cost the rival enough that the council can get terms it can live with.

The council and its envoy set the terms, not the Admiral. They may give up a system the fleet held at great cost, or accept a frigate cap. While talks go on, a ceasefire holds the fleet to Hold fire, and the rival may still be moving ships.

**Armistice.** An armistice is the military’s way out of a war: the two fleets stop trading blows, and nothing is settled. Peace belongs to the council and its envoy; an armistice is the Admiral’s to propose, though the council must approve it. Claims, colonies and trade stay as they are, so nothing is handed over and nothing is won back.

**Asking for one.** Once a war is half a year old, the Council screen offers “Request an armistice”. Like a war motion, the request carries a war estimate: the staff’s outlook, which the Admiral may shade rosier or grimmer before it goes in. The council votes 30 days later. Each faction weighs how the war is going, measured as for peace terms by the rival’s warships destroyed less the frigates lost to it:

|  | Fleet ahead | Even | Fleet behind |
| --- | --- | --- | --- |
| **Hawks** | Against, and angry: it throws away a victory. A large loss of relationship. | Mostly against, a small loss of relationship. | Some for, as a breather to rebuild the fleet. |
| **Doves** | For, though they would rather the council made peace while the fleet held the upper hand. | For, and pleased the Admiral stepped forward. | For. |
| **Industrialists** | For if the rival harassed shipping in the past year, which the armistice stops; otherwise they lean against. | As when ahead. | As when ahead. |

The Admiral’s record counts. If the Admiral dissented against the war, Hawks read the request as “I told you so” and lose more relationship; if the Admiral advised for the war, Doves notice the change of heart, though it costs less. Some Hawks vote for an armistice expecting to resume the war once the fleet is rebuilt: it ends the war without a treaty, so there is no treaty to break when they next move for war, after the usual gap.

**The rival’s answer.** The rival must accept too, but no envoy is needed: any frigate at the border passes the request under a flag of truce. A rival that is losing, or tired after a long war, accepts readily; a hostile rival with low Trust that is winning may refuse. A refusal changes nothing, but Hawks remember that the fleet asked.

**In force.** The war ends without a peace. The rules return to Defend, and the rival steps down to shadowing at most. An armistice is fragile: any clash in its first year ends it, and the war resumes without a vote. Each quiet year makes it sturdier, and the rival’s Trust creeps up slowly. It doesn’t meet the Doves’ diplomatic mandates: they welcome it, but a year or so later still ask for contact to make a real peace. A rival under an armistice that has held is readier to agree to peace talks.

**At the review.** The estimate is judged as for war. A grimmer estimate is found out half the time if the fleet was ahead when the armistice was signed, and Hawks count it twice. A rosier one is found out half the time if the war resumes and goes badly, and Doves count it twice.

**Who calls it.** Only the Admiral. The council never calls an armistice itself, so a war doesn’t end without someone deciding to end it. The bots need teaching: the cautious ones request an armistice when the fleet is behind, the hunter only when it is far behind.

**Starting numbers.** The vote 30 days after the request; a war half a year old before the Admiral may ask; a clash in the first year ends it; the shading checks as for war. The sizes of the relationship changes are still to be set.

**Armistice, as built.** The Admiral may ask once a war is half a year old, and again half a year after the last request. Each councillor’s lean starts from the table: Hawks −1.2 with the fleet ahead, −0.6 even and −0.2 behind; Doves +0.8; Industrialists −0.3, or +0.4 if the rival harassed shipping in the past year. Half the outlook’s war weight is taken off, so a grimmer outlook leans toward yes, and a councillor who backs the Admiral adds 0.3. Asking costs 6, 3 or 1 with the Hawks (ahead, even, behind), 3 more after a dissent against the war, and earns 1, 3 or 3 with the Doves, 2 less after a rosier war estimate. The war’s standing is the rival’s warships destroyed less frigates lost, as headquarters heard them: ahead at +1 or more, behind at −1 or less. Once approved, a frigate must reach a system next to the rival’s space within 180 days, stopping or passing through. The rival answers at once: a 40% chance, 15% more for each warship it has lost beyond the frigates it destroyed, 10% more for each year of war, times its Trust, times 0.6 if hostile, kept between 5% and 95%. It stops fighting as soon as it accepts; the war ends for the fleet, with the rules at Defend, when headquarters hears. A refusal costs 2 with the Hawks. A clash within a year of its acceptance breaks it, and the war resumes at Engage without a vote; after that, a clash leaves it standing. Each year it holds adds 4 to the rival’s Trust, scaled by its values. A treaty or peace takes its place, and a new vote for war ends it. A rival under an armistice that has held a year is 1.3 times as likely to agree to talks. The Council screen shows “Request an armistice” under the rules of engagement, an Armistice request card carries the estimate and shading, and a Flag of truce card shows the days left to reach the border.

**Starting numbers.** The defaults (Defend, or Hold fire during talks and treaties), the 60-day show of the flag and the halved blame for a dissent are starting numbers for playtesting. So are these:

- **Identifying a contact:** each day the fleet watches unidentified ships, it identifies them with a 12% chance in the Early era, 20% in the Middle and 30% in the Late. A frigate adds 5 points for each point of its best captain’s Tactics above 2. An outpost alone does half as well, and scouts are twice as easy. Ships that stop a freighter or open fire are identified at once.
- **Attacking:** frigates on the hunt or aggressive go after identified warships only at even odds or better, with a chance each day of 12% times 0.7 plus 0.15 for each point of the best captain’s Tactics.
- **Incidents:** the chance each day a captain fires on unidentified ships is 2% for each of Bold, Glory-seeker and Maverick, half again with an aggressive posture. A hot-headed captain doesn’t count raiders, so stands aside only at three to one.
- **Breaches:** a clean win costs 2 Confidence and 3 points at the review; ships lost cost 6 Confidence and 8 points; anything between costs 3 and 4.
- **Deciding an incident:** the Admiral has 60 days. A false report is found out half the time, 30 to 180 days later, costing 5 Confidence and 6 points at the review (12 for Doves).
- **Council motions:** a new motion waits at least 30 days after the last vote on the same rival. Industrialists vote to raise the rules if the rival’s warships stopped a freighter in the past year, and to lower them if none did in the past half year.
- **Relaxing the rules:** with the rules at Engage and no war, Doves move to bring back Defend after half a year without the rival firing on the fleet. With the rules at Hold fire, Hawks move to lift them after a year without trouble.
- **War votes:** the Hawks look for a reason each quarter, at most one motion a year against each rival, with a reason from the past year (envoys aren’t built yet). Each councillor leans: Hawks +0.8, Doves −0.8, Industrialists −0.3, or +0.3 if the rival stopped a freighter in the past year; ±0.25 for each threat level sent above or below Moderate; −0.8, −0.4, +0.2 or +0.6 by outlook; ±0.3 for Confidence 50 points above or below 50; and, with a dissent, −0.8 for a councillor at Loyal or better and −0.3 for the rest. Above zero votes for war. A dissent costs 6 with the Hawks when the vote is held; a vote for war pleases Hawks (+4) and dismays Doves (−3). The staff call it a win at two frigates for each warship, at a heavy cost at 1.25, doubtful at 0.75, and expect to lose 0.7 frigates for each warship at even odds.

**First version.** Built so far: the rules of engagement and council motions on them, unidentified contacts, incidents with the Admiral’s four choices, the order to fire on rival warships, harassment, border clashes, ultimatums, the war vote with the war estimate and dissent, and peace (see Peace, as built). Until open war exists, a vote for war sets the rules to Engage and stirs the rival up; the Council screen shows the war, and any ceasefire. Rules change for every ship as soon as the council votes, without waiting for couriers. Harassment impounds cargo rather than turning freighters back. A councillor’s relationship with the Admiral counts in a war vote only through a dissent. Peace as built leaves out colonies cut off, strain on the budget and the condition at home from war-weariness, and the Admiral has no say in the terms. The armistice is built (see Armistice, as built). Showing the flag and incursions into a rival’s space are built (see Showing the flag, as built).

### Blockade and seizure

**Built.** A rival whose demand for a colony is refused may blockade that colony, and takes it if the fleet doesn’t break the blockade in time. This gives an ultimatum a real threat behind it. The numbers are the ones in the game.

**When it happens.** Only a hostile or expansionist rival does this, and only over a colony it demanded and was refused; silence counts as refusing. Each time it weighs its course in the year after the refusal, while it is at border clashes or above, it sails if all of these hold:

- It can send at least two warships and still keep 30% of its fleet at home. It sends three at most.
- It has not seen as many frigates at the colony as the warships it would send. Frigates posted there during the 90 days to answer can stop a blockade before it starts.
- It isn’t deterred by a red line around the colony.
- It means what it said. This is rolled once, at the refusal: 75% for a hostile state and 50% for an expansionist, each 25 points lower if the Admiral’s credibility with it is 50 or more. Otherwise it was bluffing, and only the usual harder clashes follow.

A rival blockades one colony at a time. It never blockades a core world. Refusing to dismantle a shipyard or to keep the fleet away doesn’t lead to a blockade in the first version.

**The blockade.** The warships hold station at the colony until it falls or they are driven off.

- **Supply:** no freighter gets in or out, so nothing the colony produces reaches home. Its population stops growing, its unrest rises by 5 a month, and work in its shipyard stops.
- **News:** couriers still get through. The first report names the warships seen and the day the staff expect the colony to fall, and the map marks the colony with that date.
- **The council:** a blockade counts as an attack on a colony, so the Hawks may move for war. Under Hold fire, they also move to restore Defend.

**How long it holds.** The time depends on the colony’s size, plus twice the courier time between Sol and the colony. That covers the news reaching the Admiral and an order going back, so the days in the table are what the frigates have to get there.

| Colony | Days to relieve it |
| --- | --- |
| Outpost | 90 |
| Settlement | 120 |
| Colony | 180 |

**Breaking it.** The blockading warships fire on any frigates that arrive, so relief means a battle even under Hold fire. They fight harder than in a border clash: there is no three-round limit, and they break off only at their usual nerve. If they are destroyed or driven off, the blockade ends and the rival steps down to claims. If the frigates lose or withdraw, the days keep running, and more frigates can try again. The rival sends no reinforcements. A ceasefire, an armistice or a treaty also ends the blockade; a declaration of war doesn’t.

**The seizure.** If any blockading warship is still there on the last day, the rival takes the colony. The system becomes the rival’s, its settlers live on under occupation, and any shipyard is lost with the ships being built in it, as when a colony is handed over. Taking it doesn’t make the rival content, as giving in does: it stays on its step and may go on clashing, though its next ultimatum still waits the usual two years.

**What it costs.** The council judges whether the Admiral fought for the colony:

| Outcome | Confidence | Review points | Hawks | Doves | Industrialists |
| --- | --- | --- | --- | --- | --- |
| Blockade broken | +4 | +6 | +5 | 0 | +4 |
| Colony taken after frigates fought for it | −4 | −5 | −2 | −2 | −2 to −6, by size |
| Colony taken and no frigate fought | −10 | −12 | −10 | −2 | −2 to −6, by size |
| Handed over, the fleet can’t win (as built) | −4 | −5 | −8 | +3 | −2 to −8, by size |
| Handed over otherwise (as built) | −8 | −10 | −8 | +3 | −2 to −8, by size |

The Industrialists feel a blockade most, because it stops trade while it lasts. They lose 2 when the news arrives and 1 more for each month it holds, up to 4 more. If the colony is taken they lose a further 2 for an outpost, 4 for a settlement or 6 for a colony, whether or not the fleet fought: they care about the trade, not the effort. For a year after the news they also lean toward war with that rival, as they do when it harasses shipping. Frigates lost in the attempt count as they do in any battle. Breaking a blockade raises credibility with that rival as winning a clash does; losing a colony undefended lowers it as giving in does.

**The choice it should create.** Handing the colony over is cheap when the fleet can’t win, and buys two quiet years. Refusing keeps the colony if the rival is bluffing or the frigates arrive in strength. Refusing and doing nothing is the worst outcome.

**As measured.** The bots that follow mandates send as many frigates as there are warships, in one formation, when they have them. In the balance and starting-regime runs there were 43 blockades in 26 of 432 games: 38 took the colony, 14 of them after a fight, and 5 were broken. Average Confidence and removals hardly changed. In the 110 games where a bot handed a colony over, refusing instead ended with 40 Confidence against 35, a gap of 5 where it had been 17. In those games the fleet broke 16 of the 65 blockades it fought, against 8 of 61 when a rival could send four warships. Where refusing led to a blockade, the two came out level; where it didn’t, refusing was 16 better. Refusing also brought more than twice the wars and frigates lost.

**Left for later.** Blockades in an open war without an ultimatum first, blockades by opportunists, and governing settlers under a rival’s rule.

**Decided.** A seized colony can be won back (see below). The Admiral isn’t told how likely a bluff is, and can’t hand the colony over once the blockade has begun. The colony changes hands when the news of its fall reaches Sol.

### Retaking a seized colony

**Built.** The Admiral can win back a colony that a rival took by blockade: send frigates, beat the warships that guard it, and hold the system until its people are safe under Sol again. In saved games from before these rules, colonies already seized stay lost.

**Which colonies.** Only one taken by force. A colony handed over in an ultimatum or a peace treaty was given up by agreement, and one that joined a rival chose to leave, so neither can be retaken under these rules.

**The settlers stay.** A colony taken by force keeps its people, who live under occupation; one handed over still sends them home. The occupied colony earns the rival nothing in the first version, and headquarters hears nothing from it.

**The garrison.** The rival leaves warships in orbit, taken from its own fleet: one at an outpost or a settlement, two at a colony. Its other warships go home. Holding what it took leaves it weaker elsewhere, and its later raids and blockades have fewer ships to draw on.

A garrison left alone for 90 days after a fight has mended its ships.

**Leave to attack.** Frigates may not enter a rival’s space short of war, so the council should agree first. There are three ways:

- **War:** if the state is at war with that rival, no further vote is needed.
- **A mandate:** in the two years after a seizure, the Hawks may ask for the colony back (“Retake Haldane’s Reach”, weight 2). The mandate carries the permission with it. At each review the chance is 100% under a Martial Hegemony, 75% in an Expansionist State, 50% in a Republic, 30% in a Commonwealth and 15% in a Concord.
- **The Admiral’s request:** made from the Council screen, with the staff’s outlook (our frigates against the garrison, or against three warships if the garrison is smaller), and voted on 30 days later. It can be made once a year. Hawks lean for it, Doves against, and Industrialists for it more strongly the larger the colony.

Permission lasts a year and covers that one system. It isn’t a declaration of war. A treaty, a ceasefire or an armistice cancels it, calls off any attack, and rules out another while it holds.

**Without leave.** The Admiral can give the order anyway, from a red button that says so. The council finds out when the news of the attack arrives. It costs 8 Confidence and 8 review points, multiplied by 0.4 under a Martial Hegemony, 0.7 in an Expansionist State, 1 in a Republic, 1.25 in a Commonwealth and 1.5 in a Concord. The Doves lose 8, the Industrialists 2, and the Hawks gain 2. The state moves 8 toward Force rather than 4. A colony won back this way still earns everything below.

**The attack.** “Retake” is an order for frigates on the system panel, given to a lone ship or to a formation. It shows the warships last seen there, how old that news is, and the odds against one, two and three warships. The garrison fires on arrival, and frigates that stay fight it again every 10 days. As when a blockade is broken, there is no three-round limit, and both sides break off only at their usual nerve.

**Holding the system.** Winning the battle isn’t enough. At least one frigate must stay in orbit while the rival’s hold on the ground is broken, for at least:

| Colony | Garrison | Days to hold |
| --- | --- | --- |
| Outpost | 1 warship | 30 |
| Settlement | 1 warship | 60 |
| Colony | 2 warships | 90 |

It is never safe before the rival has had time to answer: if the news takes longer to reach the rival and its warships to arrive, the hold lasts that long and 10 days more. With the fixed days alone, no Early-era counterattack could have arrived in time. If the frigates leave or are driven off, the count starts again.

**The counterattack.** The rival tries once to take the system back. When news of the battle reaches it, it sends up to three warships if it can still keep 30% of its fleet at home, and they fight whoever is holding. If they win, they stay as the new garrison. So the question after winning is whether to stay with damaged ships or wait to be reinforced.

**What comes back.** The colony returns to Sol when the news reaches headquarters.

- **People:** 80% of those it had, less 10 points for each year under occupation, but never under 40%. Its stage follows from the number left, so a settlement may come back as an outpost.
- **Loyalty:** 60 if it is freed within a year, and 10 less for each further year, down to 30. A colony that waited three years for the fleet remembers it.
- **Supplies:** 60 days’ worth, so a freighter must follow soon.
- **Shipyard:** lost for good.

**What it earns and costs.**

| Outcome | Confidence | Review points | Hawks | Doves | Industrialists |
| --- | --- | --- | --- | --- | --- |
| Colony retaken | +6 | +10 | +6 | 0 | +2, +4 or +6, by size |
| Attack beaten off | −3 | −4 | −2 | −3 | 0 |
| Permission given, no attack within the year | −3 | −4 | −5 | +1 | −1 |

Frigates lost count as they do in any battle. The Doves lose 3 when the council grants permission, and are glad only that the settlers are free. Each battle over the colony moves credibility with that rival as a clash does. An attack made short of war moves the state 4 toward Force, a little less than firing first, because the colony was Sol’s.

**What the rival does next.** It steps down to claims if it lost, and can’t demand the same colony again for two years. It loses Trust as when it is fired on. A hostile rival may answer elsewhere.

**The choice it should create.** Going at once finds the garrison alone and the people still loyal, but perhaps with too few frigates. Waiting builds a stronger force while the colony shrinks and grows bitter. Letting it go costs nothing more, unless the Hawks have asked for it back.

**Left for later.** Troops and civilian losses, sieges of a rival’s own worlds, resistance inside an occupied colony, a peace treaty that returns a colony, and taking back worlds that left by choice. That last one is conquest, and belongs with open war and the price of taking the Force path.

**Decided.** The settlers stay under occupation. The Admiral may attack without leave and answer for it afterward. The rival counterattacks once.

**As measured.** Seizures are rare: in 48 bot games of 20 years, 2 of 4 blockades took the colony. The bots won both back, one after 872 days on a Hawk mandate and one after 113 days in a war. The games without a seizure came out as they did before these rules.

### Annual readiness request

Once a year the Admiral petitions the council on how the fleet’s budget is split, in the Fleet Readiness Deficiency Assessment (FRDA). The council still sets how big the budget is, including any threat supplement (see Annual threat assessment); the petition asks only how it is spent, and the council decides the final split. Mandates run from the council to the fleet. The FRDA runs the other way, and the council answers for what it chooses.

*Image: Mock-up of the FRDA screen: a dial with up and down arrows for each of O&M, Personnel, Procurement, R&D and MILCON*

**The priorities.**

| Priority | What it pays for | In the game from |
| --- | --- | --- |
| O&M (operations and maintenance) | Upkeep, repairs and torpedo restocks | The first version |
| Personnel | Recruits and their quality, officers’ courses and patience ashore; crew morale later | The first version |
| Procurement | New ships | The first version |
| MILCON (military construction) | Orbital repair yards, resupply depots, colony defenses and starbases | When yards are built rather than appearing on their own |
| R&D (research and development) | Technology | The tech tree |

Until MILCON and R&D arrive, the request splits the budget among the first three.

**Forward shipyards (planned, the first MILCON project).** Today a colony that reaches the Colony stage gets an orbital repair yard on its own, and only Sol builds ships. Sol builds any number at once, limited only by money, so a forward shipyard adds reach, not capacity.

- **Where and what it costs.** At a Colony-stage or Core world colony, one per colony. It costs 12 from the MILCON share (two frigates’ worth), takes a year to build, and has an upkeep of 1 a year.
- **What it does.** It builds frigates, freighters and envoy ships at 75% of Sol’s speed and the same cost; colony ships and survey ships are still built only at Sol. New ships enter service there, on the frontier. It repairs at Sol’s full speed instead of the forward 60%, and it doesn’t slow when home struggles. A new ship there still needs a captain sent from Sol.
- **What it risks.** It is a target. A hostile rival at border clashes or above, or an opportunist that sees no frigate keeping watch, may raid it, which stops work for 90 days and damages any ship in the yard. An ultimatum may demand it be dismantled. A colony that falls or is ceded takes the shipyard with it.
- **Politics.** The Hawks may ask for one at a named colony (Basing, weight 2). The Industrialists like it at a colony with exotic resources (+3 with them when it opens). The Doves see it as provocation within three jumps of a rival’s claims (−2 with them when it opens there), and a rival that hears of it is stirred as by an incursion.
- **Evidence.** A readiness problem of “the nearest yard too far away” backs a MILCON raise at the annual request, as planned above.

**Forward shipyards, as built (first version).** Begun from the system panel of a Colony-stage world (“Build a forward shipyard here”), one per colony. Until MILCON exists, the 12 comes out of the year’s building funds, the same pot as new ships, and the budget screen lists it under Procurement. It takes 365 days from the order; headquarters hears it is open by courier, and only then can ships be ordered there, from buttons on the same panel. Frigates, freighters and envoy ships take a third longer than at Sol (75% speed) and cost the same; each is launched at the shipyard, and the news of it comes by courier. Its upkeep of 1 is added to the colony’s holding upkeep. Repairs there run at Sol’s full speed whatever home’s condition. A ship docked there without orders can take a captain, as at Sol; for now the captain takes command at once rather than travelling out. When it opens, the Industrialists gain 3 if the world has exotic resources, and if it is within 3 jumps of a rival’s space the Doves lose 2 and each such rival is stirred as by an incursion (0.3). A shipyard is lost, with any ship being built there, when its colony is ceded. The Hawks’ Basing mandate (weight 2) names the Colony-stage world nearest a rival that has none, while there are fewer than two shipyards; it is met when headquarters hears the shipyard is open. The bots that follow mandates save up for the one asked for; the hunting and patrolling bots also build one near a rival once they have five colonies, and build their frigates there. In the balance run, Basing was met 62 times and failed 33, mostly by bots that ignore mandates, and games with a shipyard did no worse than those without. Not built yet: captains travelling out, and MILCON itself.

**Shipyard raids, as built.** When a hostile or opportunist rival at border clashes or above sends warships to fight, half the time they go for the nearest working shipyard within 4 jumps of its space, one farther than they reach for colonies. A hostile rival goes for any shipyard. An opportunist goes only for one it counts as unguarded, where it has seen a frigate less than a quarter of the time lately. Expansionist and defensive rivals leave shipyards alone, even when they attack the colony. A frigate on guard is fought instead and the shipyard is untouched. With none, the raid stops all building and full-speed repair there for 90 days (the colony’s own repair yard still works, at its slower rate) and takes 30% off the hull of every ship docked there, never destroying one. Ships being built, or a half-built shipyard at a colony that is attacked, are finished later by the days lost. A shipyard already shut is not a target. It counts as an attack on the colony in every other way: materials taken, unrest, a red line crossed, the Hawks’ motion to engage. Red lines and treaties hold raids back as they do other attacks. Headquarters hears by courier: only then do the build dates slip and the panel show the shipyard shut, and a ship ordered in the meantime waits. In the balance and starting-regime runs raids were rare, 20 across 9 of 432 games, because few shipyards stand near a hostile or opportunist rival that has climbed to clashes.

**Shipyard ultimatums, as built.** A rival issuing an ultimatum may demand that a finished forward shipyard within 3 jumps of its space be dismantled. If it also wants a colony, it picks the shipyard half the time; if it doesn’t, it demands the shipyard rather than that the fleet keep away. The Admiral has the usual 90 days. Giving in takes the shipyard down at once, with any ship being built there and nothing refunded; the colony stays. It costs 6 Confidence and 7 points at the review; the Hawks lose 6, the Industrialists lose 2 and the Doves gain 3. The rival is content for two years, and no shipyard may be built at that world while it is, unless war comes first. The council withdraws a Basing mandate for that world and won’t ask for one there in that time. Refusing works as for any ultimatum. Demanding a shipyard behind a red line crosses the line, and a line the rival believes in keeps it from asking. If the shipyard is gone before the Admiral answers, the demand becomes one to keep the fleet away. In the balance and starting-regime runs there were 13 such demands across 7 of 432 games, when no bot answered ultimatums.

**Giving in, as measured.** The bots that follow mandates now give in when the rival is thought to have more warships than the fleet has frigates, which was so for about nine ultimatums in ten. Against the same games with every ultimatum refused, the 138 games where a bot gave in had a third as many wars (129 to 42) and half the frigates lost, but average Confidence fell from 52 to 37 and removals rose from 127 to 182. Handing over a colony did the harm: Confidence fell by 19 where that was the first demand met. Where it was a promise to keep away, Confidence rose by 4, within the noise. Demands to dismantle a shipyard were too few to judge.

**When the fleet can’t win.** Handing over a colony costs 8 Confidence and 10 points at the review, or half of both when the staff’s estimate, before any shading, says the fleet cannot win (fewer than three frigates for every four warships). The factions react the same either way: the Hawks lose 8, the Doves gain 3, and the Industrialists lose 2 for an outpost, 4 for a settlement, 6 for a colony or 8 for a core world, for the lost trade. The ultimatum card shows the staff’s view and the price that applies. This changed little in the balance run: where a colony was the first demand met, Confidence fell by 17 instead of 19. Most of the harm comes later, from the lost colony: in those games the fleet ended with 4.4 colonies instead of 6.0 and a yearly budget of 29 instead of 37, and home was worse off. At the time refusing never cost the colony, because rivals couldn’t take one by force; now they can (see Blockade and seizure).

**What a share buys.** O&M and Procurement are pots of money for the year. Upkeep comes out of O&M first, then out of the savings and the Procurement money; what is still unpaid is a shortfall as before. What is left of O&M pays for repairs, torpedo restocks and bringing laid-up ships back; when it runs out, those stop until the next year, even if there is money to build with. Procurement and the savings pay for new ships. Personnel works by share rather than by spending: a bigger share brings more recruits, better ones and more course places. The budget includes the fleet’s pay, so at a Personnel share of 20% the rest equals what the fleet had to spend before the split existed. Unspent money from any pot goes into the fleet’s savings at the end of the year.

**Making the request.** It goes in with the fourth-quarter readiness report, which shows a dial for each share in steps of 5%, starting from this year’s split. A raise in one share comes out of Procurement first, then Personnel, then O&M. O&M can’t go below the share that covers the year’s upkeep, plus one step for repairs and torpedoes. Beside the dials the report shows what each share would buy, the council’s own split, what the council would enact if briefed now, the problems in the year’s reports that back each priority, and each seat’s wishes.

**The council’s answer.** It comes when the Admiral briefs the fourth-quarter report, on the day of the annual review and right after it. The new year opens on last year’s split, and the pots are split again when the council answers; the clock is stopped in between, so nothing is spent on the old split. Each faction wants its own split. The council’s preference is the average across all seven seats, but Loyal and Devoted councillors back the Admiral’s request instead. The enacted split moves the request toward the council’s preference: all the way at Confidence 0, halfway at 50 and not at all at 100, and never below the O&M floor. The report lists which way each seat leaned.

| Faction | O&M | Personnel | Procurement | MILCON | R&D |
| --- | --- | --- | --- | --- | --- |
| Hawks | 20% | 15% | 45% | 15% | 5% |
| Doves | 25% | 30% | 20% | 15% | 10% |
| Industrialists | 30% | 15% | 25% | 10% | 20% |

While a priority isn’t in the game yet, each faction’s other shares are scaled up to make 100%.

**Evidence from the quarterly reports.** A raise backed by problems in the year’s readiness reports is pulled back only half as far, and keeps that share; the other shares make up the rest of the 100. Each problem backs the priority that fixes it: damage, low torpedoes and stalled repairs back O\&M; ships without captains back Personnel; too few frigates back Procurement; a yard too far away will back MILCON. Problems left out of a report don’t count. If misreporting was found out during the year, the council ignores the reports as evidence. So inflating readiness helps each quarter and hurts at budget time: a fleet reported ready all year has no case for more.

**When the council cuts.** If the council sets a priority’s share 10 points or more below the request, it shares the blame for failures that the cut explains. Their penalty at the next review is halved, with a note such as “The council cut O&M”.

| Priority cut | Failures it explains |
| --- | --- |
| O&M | Frigates lost in battle |
| Personnel | Ships lost, and mishaps, without a captain aboard |
| Procurement | Frigate and settlement mandates failed for want of a ship |
| MILCON | Ships lost on the way to a distant yard |

**Starting numbers.** The budget is 1.25 times what it was before the split, to pay for Personnel. At a 20% Personnel share the fleet takes 2 recruits a year; every 10 points more adds 1, and under 10% it takes 1. At 30% or more, recruits start with 1 more point in their specialty, and officers ashore wait a quarter longer before growing restless. One officer can be on a course for every 10 points of Personnel share. A change to Personnel when the council answers changes that year’s recruits too. Funds granted on a quarterly request go to O&M, or to Procurement for frigates. In the first year the council sets the split to its own preference, raised to the O&M floor.

**Size of the budget.** Before the fleet’s pay is added, home gives 20 a year in the Early era, 22 in the Middle and 23 in the Late (it was 14, 15 and 18). The aim is two or three new ships a year while the fleet is small, and fewer as its upkeep grows. In Middle-era bot games the fleet now builds 1.5 ships a year in Years 1–6, up from 0.9, and the average grade rose from 1.98 to 2.29. If money still feels tight in play, frigate upkeep is the next number to lower.

### Removal

- Confidence under 25 puts the player on probation, with a warning and tighter objectives.
- Confidence at 0, or two failed reviews in a row while on probation, means the current Admiral is relieved. Play continues as a successor (see Succession).
- Event-driven removal: a disastrous loss or a scandal, such as an atrocity under martial law, can trigger an immediate inquiry or court-martial.

**Starting numbers.** Confidence starts at 50. A failed review is a D or an F. A new Admiral’s first review is never graded below C. After a removal the successor starts at 40, councillors’ opinions return to Professional, and unfinished mandates get one more year. The third removal in a row ends the game.

### Factions

### The governing council

The government is a council of 5–7 named members. Each belongs to a faction (Hawks, Doves or Industrialists), has one or two traits and has a relationship with the player. The relationship uses the same five bands as ship commanders, from Hostile to Devoted, so the player learns one system and uses it twice.

| Councillor attribute | What it is | Examples |
| --- | --- | --- |
| Faction | Which bloc they vote with | Hawk, Dove, Industrialist |
| Traits | How they behave | Idealist, Pragmatist, Hardliner, Corrupt, Ambitious |
| Relationship | How they feel about the player | Hostile to Devoted |
| Pet project | Something they want done | Claim a specific system, sign a specific treaty, build a starbase |

**Faction strength is seats.** The number of seats each faction holds sets the mandates. Seats change at elections and when the regime changes. As the state moves toward Martial Hegemony, seats are abolished until one remains, which matches the council chamber visual cue.

**Reviews are votes.** Each councillor votes on the player's grade. Confidence moves with the weighted result, so a Hostile Hardliner and a Devoted Pragmatist can see the same report very differently.

**Relationship improves with:** results that serve the councillor's faction, completing their pet project, defying orders in the direction they favor, and in-person briefings. The player can brief one councillor per cycle, but only while at headquarters, which adds a political cost to going out on a flagship.

**Relationship worsens with:** results that hurt their faction, ignoring their pet project, and defiance they oppose.

**Effects:** Loyal and Devoted councillors back the player when they defy orders and soften bad reviews. Hostile councillors push for inquiries. At the Force extreme, a Hostile councillor may sponsor an assassination attempt.

**Starting numbers.** The council has seven members: two from each faction, plus one more from whichever leads. Each has one trait. Relationship runs from 0 to 100 and starts at 50, and each of the five bands covers 20 points. It moves a councillor’s score by up to 15 points either way. Mandates from a councillor’s own faction count 1.5 times as much in their score.

| What happens | Change in relationship |
| --- | --- |
| A mandate from their faction is met | +5 |
| A mandate from their faction fails | −5 |
| Their pet project is done | +15, or +25 if Corrupt |
| Their pet project is ignored for more than three years | −3 a year |
| The player briefs them | +8 |

| Trait | Effect on their score |
| --- | --- |
| Pragmatist | Relationship counts 30% as much |
| Hardliner | −8 for each failed mandate |
| Idealist | Their own faction’s mandates count 3 times as much, not 1.5 |
| Corrupt | Relationship counts 1.5 times as much |
| Ambitious | +6 when Confidence is 60 or more, −6 when it is under 40 |

**Old friends:** a Loyal ship commander sent on a political career-broadening tour can later take a council seat.

### Disobeying orders

The player can defy a mandate in either direction:

- **Principled defiance:** refuse an order the player finds too oppressive, such as bombarding a world or crushing a protest.
- **Expedient defiance:** use force when ordered to negotiate, betting that the result and the Hawks on the council will justify it.

The government judges defiance on three things:

1. **The result.** Success forgives a lot. A quick, clean win or a crisis averted can turn defiance into a commendation.
2. **Council backing.** Councillors whose faction favors what the player did vote in the player's defense. Their relationship with the player improves; councillors on the other side turn against the player.
3. **The regime.** A Hegemony punishes any refusal of force harshly. A Concord punishes unsanctioned force harshly but tolerates principled refusal.

Alignment shifts according to what the player actually did, not what they were ordered to do. Repeated defiance without backing leads to an inquiry or a court-martial.

**Where defiance leads:** sustained expedient defiance with Hawk backing and a loyal roster opens the coup ending. Sustained principled defiance can end in resigning in protest (see Succession), which slows the state's drift toward Force.

## Succession

The campaign outlasts any single Admiral. Jumps take weeks and review periods last a year, so a campaign spans decades and the player expects to play several Admirals in turn. When the current Admiral leaves, play continues as their successor.

### How an Admiral leaves

| Departure | Who picks the successor | Starting Confidence | Relationships with ship commanders |
| --- | --- | --- | --- |
| Honorable retirement | The player nominates; the government usually agrees | 60 | Carry over, one band lower |
| Death from age or illness | The player nominates | 55 | Carry over, one band lower; memorial event |
| Killed in action aboard the flagship | The player nominates; a surviving flag captain is the natural choice | 50 | Carry over, one band lower |
| Assassination | The government appoints from a shortlist | 50 | Carry over, one band lower; an investigation weakens the faction blamed |
| Resigned in protest | The player nominates; approval depends on council backing | 50 | Carry over, one band lower; Dove-leaning captains rise one band; alignment drift toward Force slows |
| Removed by the government | The government appoints, often from the faction in power | 40 | All reset to Professional |
| Court-martial | The government appoints | 35 | All reset to Professional; alignment shifts toward the faction that pushed for it |

**Starting numbers.** An Admiral can retire after five years in office if Confidence is 50 or more. The successor must be at Sol and hold the rank of Commander or above. An honorable retirement ends a run of removals.

A clean exit is rewarded. A removal costs the player their personal bonds but nothing else.

### The successor

The successor is a character with their own skills and traits. When the player nominates, they choose from their own senior commanders. Promoting a trusted Captain into the Admiral’s chair is the main long-term reward for building a strong roster, and that successor keeps the relationships they already had with fellow officers.

A government appointee is an outsider whose traits lean toward the faction in power.

### Keeping the restart surmountable

- Ship commanders keep their skills, experience and traits. Only personal bonds reset, so the fleet's know-how survives.
- Professional is a working baseline, not a penalty.
- New-Admiral grace period: the first review after a succession is graded leniently, and relationships improve faster during the first year.
- Mandates in progress are reissued to the successor rather than counted as failed.

## Regime drift: the Force/Diplomacy axis

The civilization has a hidden-but-hinted **Alignment** value from −100 (Force) to +100 (Diplomacy). It starts at 0, a moderate republic. Each of the player's actions moves it, and the change feeds back into the mandates the player receives. That loop is the core of the game.

*Diagram: Your methods reshape the state that grades you (regime feedback loop · 4 stages)*

Player actions · conquer, negotiate, posture\
Faction strength · Hawks, Doves, Industrialists\
Alignment and regime · Force -100 to Diplomacy +100\
Mandates and grading · objectives, Confidence, perks\
strengthen or weaken\
move\
set\
steer

The loop builds on itself: aggressive play strengthens the Hawks, the Hawks push for more conquest, and the next mandates reward even more aggression.

### What moves alignment

| Action | Shift | Notes |
| --- | --- | --- |
| Conquer an inhabited world | Large toward Force | Bigger if the population resists |
| First strike on a neutral polity | Large toward Force | Even if it wins |
| Martial law on a colony | Small toward Force, each cycle | Ongoing while active |
| Aggressive posture in neutral space | Small toward Force | Read as saber-rattling |
| Defend against an attack | Neutral | Legitimate defense isn't penalized |
| Sign a treaty or trade pact | Moderate toward Diplomacy |  |
| Found a shared or treaty colony | Moderate toward Diplomacy |  |
| Accept refugees or offer aid | Small toward Diplomacy | Costs resources |
| Break a treaty | Very large toward Force | Also damages trust with every polity |

### The five regimes

| Alignment | Regime | Government behavior | Player perks | Player constraints |
| --- | --- | --- | --- | --- |
| −100 to −60 | Martial Hegemony | Demands conquest, punishes restraint, purges failures quickly | Cheap warships, fast troop production, fear makes rivals give in | Diplomacy mostly closed; constant unrest; harsh removal thresholds |
| −59 to −20 | Expansionist State | Rewards territory and prestige | Military tech discounts | Treaties cost more political capital |
| −19 to +19 | Republic | Balanced, pragmatic mandates | Full toolkit | None in particular |
| +20 to +59 | Commonwealth | Rewards trade, alliances and growth | Trade income, faster colony growth | Offensive war needs extra justification |
| +60 to +100 | Concord | Exploration and cooperation; resists force | Alliance fleets, shared tech, fast diplomacy | Starting a war triggers an inquiry; slow to arm in a crisis |

The extremes map onto the pitch: Martial Hegemony plays like a warrior empire, and Concord plays like an idealistic federation. Neither is a "win" state. Each comes with its own pressures and its own ways to lose.

### Momentum and pushback

- Alignment has inertia. The farther it moves from the center, the harder it is to pull back, and that models institutions hardening.
- Moving toward an extreme gives warning signs through news headlines, faction speeches, protests or rallies, so the player can see the drift happening.
- A player who disagrees with where the state is going can resist, for example by refusing a Force mandate. That costs Confidence, but if Confidence holds, it can slow the drift. Principled defiance is a real choice with a real cost.

### Visibility

The player never sees an alignment number. They see the state changing around them through cues that start subtle and become impossible to miss. Two kinds of change work together:

- **Continuous cues** shift a little with every change in alignment, such as colors, wording and music.
- **Threshold cues** change only when the state crosses into a new regime, such as the government's name, its emblem and the player's title. Each crossing gets a short announcement event, like a ceremony, a new charter or emergency powers being declared.

| Cue | Toward Diplomacy (Concord) | Toward Force (Hegemony) | Kind |
| --- | --- | --- | --- |
| Briefing banners | Pale blue and white, light gold trim | Deep crimson and black, heavy gold | Continuous |
| Objective wording | "We ask that you explore…" | "You will secure…", "Failure will not be tolerated" | Continuous |
| Euphemisms in orders | "Settle", "assist", "welcome" | "Pacify", "liberate", "relocate" | Continuous |
| Government emblem | Open hands holding an olive branch | Sword over a spiked star | Threshold |
| Government name | Terran Commonwealth, Terran Concord | Terran Directorate, Terran Hegemony | Threshold |
| Player's title | Commissioner, Fleet Coordinator | Marshal, Lord Admiral | Threshold |
| Government liaison | Civilian clothes, office with a garden view | Uniform with medals, a war room | Continuous |
| Typography and UI chrome | Rounded type, soft panels | Condensed block capitals, hard angular frames | Continuous |
| Main theme music | Strings and woodwinds | Brass, snare and percussion; same melody | Continuous |
| News ticker | Debate, protests and dissent reported openly | Rallies, victories and official announcements only | Continuous |
| Automatic ship names | Explorers and scientists | Battles and weapons | Continuous |
| Colony views | Parks, plazas, markets | Barracks, statues, propaganda posters | Continuous |
| Map borders | Soft glowing edges | Thick hard lines | Continuous |

**Fleets as history:** a ship keeps the look of the regime that built it. A late-game fleet of pale explorers mixed with dark warships tells the player's history at a glance.

**Regime drift, as built (first version).**

- **Starting point.** Setup picks the starting regime. Each one starts at the middle of its band: −80, −40, 0, +40 or +80. A state that starts away from the center has its council tilted to match, with one seat moving toward the Hawks or the Doves for each step from the Republic.
- **What moves it now.** Only actions the game already has. Toward Force: a treaty the rival renounces because the fleet kept breaking it (−10), the council declares war (−8), the fleet fires first on a rival’s warships (−6), each treaty violation by the fleet found out (−3), frigates entering a rival’s space (−2), and showing the flag in a rival’s claims (−1, once a year for each rival). Toward Diplomacy: a treaty (+6), a peace (+6), an armistice (+3), talks held with a rival’s delegation (+2), each year a treaty holds without a violation (+2), a treaty that recognizes a rival’s claims (+2 more), and a war motion the council votes down (+2, once a year at most). After a vote for war fails, the Hawks wait two years before moving again against that rival. Shifts collect over the year, and the review applies them, at most 25 either way.
- **Inertia.** A shift back toward the center counts for 1 − |alignment|/150 of itself, never less than 0.3. At −75, only half of it takes effect.
- **Pushback.** While Confidence is 50 or more after the review, each failed Hawk mandate counts as principled refusal and moves the state 2 toward Diplomacy. Each failed Dove mandate moves it 2 toward Force.
- **Crossing into a new regime.** An announcement goes out: emergency powers or a new charter. The government is renamed (the Terran Hegemony, Directorate, Republic, Commonwealth or Concord), and the head of the fleet is retitled (Lord Admiral, Marshal, Admiral, Fleet Coordinator or Commissioner). One council seat goes to the faction the state moved toward, taken from the Doves or the Hawks, or from the Industrialists if that faction is down to one seat. A crossing never takes a faction’s last seat; only abolition does (below). Rivals’ credibility then drifts toward the new regime’s starting point.
- **Warnings.** When the year’s drift leaves the state within 10 of the next regime, a headline warns of it: rallies for a firmer hand, or marches for peace.
- **Seats abolished.** The council keeps all seven seats down to −40, the Expansionist State’s center. Past that, one seat is abolished for each 10 points toward Force: 5 seats at −60, 3 at −80 (where a Martial Hegemony starts) and 1 at −100. The Doves’ seats go first, then whichever of the Hawks and Industrialists holds more (the Industrialists on a tie), and the last seat is a Hawk’s. Each abolished seat is reported; once a faction has no seats, its open mandates are withdrawn and the council stops asking for its kind. Seats come back the same way as the state moves away from Force, each to the faction with the fewest (the Doves first). The Council screen lists only the councillors who remain, and votes and the council’s budget preference count only the seats that remain.
- **Perks and constraints, as built.** Each one maps onto a system the game already has. The Council screen lists the current regime’s terms, and a crossing logs the new ones.

  | Regime | Perks | Constraints |
  | --- | --- | --- |
  | Martial Hegemony | Frigates cost 25% less. Rivals fear the state: credibility gains count ×1.5. | The Doves never ask for contact; only peace talks are open. Probation starts below 30 Confidence instead of 25, and one failing review on probation ends a command, not two. Colonies are never quiet: unrest stays at 20 or more, which cuts their revenue and growth. |
  | Expansionist State | Frigates cost 10% less; repairs cost 25% less (standing in for military tech discounts). | Each treaty costs 4 Confidence and 3 more with the Hawks. |
  | Republic | The full toolkit. | None. |
  | Commonwealth | Colony revenue +15% (standing in for trade income); colonies grow 20% faster. | War on a rival that hasn’t struck in the past year needs 5 of the council’s votes, not a majority. |
  | Concord | Delegations come and talks finish in two thirds of the time; rivals are 20% readier to agree to meet. | The same 5-vote rule. Every war opens an inquiry: −5 Confidence, or −10 if the rival hadn’t struck in the past year. Frigates take 25% longer to build. |

  “Struck” means the council heard of the rival stopping a freighter, firing on the fleet, raiding a colony or making demands.

  **Not yet built.** Troop production, alliance fleets and shared tech need systems the game doesn’t have yet. The other continuous cues (such as euphemisms and music) wait for later.

**The council chamber:** the Council screen is set in a painting of the council’s room, one for each regime. Each councillor has a row with their portrait, their faction in its color and, after a review, the grade they voted. It's the most direct readout of where the state stands. At the Force extreme the list shrinks until one councillor remains. At the Diplomacy extreme, envoys from allied polities start taking seats too.

The readiness report and the threat assessment are set in the same room, since both are briefed to the council.

**The wording shift, as built.** The council’s tone runs from commands to requests as the state moves from Force to Diplomacy. What it wants, how much and by when never change.

| Alignment | A mandate | Under the mandates | After a failing review |
| --- | --- | --- | --- |
| Below −50 | You will survey 3 more systems | Failure will not be tolerated. | Your failures weaken the state. |
| −50 to −10 | You are to survey 3 more systems | The council expects results. | These results are unacceptable. |
| −10 to +10 | Survey 3 more systems | Nothing | Nothing |
| +10 to +50 | Please survey 3 more systems | The council is counting on you. | The council is disappointed. |
| Above +50 | We ask that you survey 3 more systems | Thank you for all that you do. | We had hoped for better, and we are sorry to say so. |

- **Where it applies:** open mandates, new mandates announced in the log during the year, the first briefing, and the council’s remark after a review. Good and passing grades have remarks of their own.
- **Ahead of the regime:** the tones change inside the regimes, not at their edges, so a Republic drifting toward Force starts giving orders before it falls.
- **What stays plain:** the list of things that need the player, councillors’ own wishes, settled or withdrawn mandates, and notices of probation or removal.
- **No softened terms:** a request never says “if possible”, because failing a mandate costs the same under every regime.

**News headlines, as built.** Headlines from the capital follow real events once word of them reaches Sol. The farther the state leans, the more of them are slanted: within 10 of the center all are plain, and past 70 none are.

| Event | Leaning to Force | Plain | Leaning to Diplomacy |
| --- | --- | --- | --- |
| A ship is lost | The crew of the Wren gave their lives for the state. | The Wren is lost at Meridian. | Vigil held for the Wren. Its families want answers. |
| Conditions at home worsen | The council thanks citizens for their thrift. | Conditions at home worsen: strained. | Protest over conditions at home. Speakers ask why the fleet is paid first. |
| Raiders rob a freighter | Nothing is reported | Raiders rob a freighter at Meridian. | Merchants protest after raiders strike at Meridian. |

- They appear in the log under their own News filter, two days after the news or later, and at most one every four days.
- A battle stays out of the news until the player has watched it.
- Headlines change nothing in the game, and reports to the Admiral are never slanted.

**Accessibility:** color is never the only cue. Every color shift is paired with a change in shape, wording or emblem, so colorblind players can follow the drift.

### Public opinion

**Built.** The public is a third voice beside the council’s Confidence and the state’s alignment, and it can disagree with both. Sol and the colonies hold separate opinions, because they want different things and hear the news at different times.

|  | Sol | Each colony |
| --- | --- | --- |
| What is tracked | Support for the fleet, and appetite for a fight | Loyalty to Sol, from 0 to 100 |
| What raises it | Victories, new colonies and good times at home raise support. Attacks by a rival raise the appetite for a fight. | Supplies that arrive, a frigate on guard, a raid or blockade answered, a say in the council |
| What lowers it | Lost crews, raids and shortages lower support. Casualties and long wars lower the appetite. | Supplies that don’t arrive, distance from a hub, sending home more than it gets back, attacks nobody answered, force used on any colony |
| When it hears | At once | By courier, so a colony may be angry about something Sol settled weeks ago |

- **Loyalty is not unrest.** Unrest is how restless a colony is today, and supplies calm it within months. Loyalty is whether its people blame Sol, and it changes over years.
- **Elections:** every four years in a Republic, Commonwealth or Concord, one council seat moves toward the faction the public favors. Worlds at the Colony stage vote too. An Expansionist State and a Martial Hegemony hold none.
- **Votes on war and peace:** Sol’s appetite for a fight nudges each councillor, most of all under a Concord.
- **Polls:** the Council screen shows Sol’s opinion. Under a Hegemony the published figure is flattering, and is labeled as the state’s own.
- **Statements:** after a major event the Admiral may take responsibility, defend the fleet or say nothing. Taking responsibility wins support and costs some Confidence.
- **No spirals:** opinion drifts back toward the middle, an election moves one seat at most, and opinion never changes a review’s grade directly.

Sol’s opinion as built:

- **Scale:** support and appetite each run from 0 to 100 and start at 50. They drift back by 10 points a year, and the farther they are from 50, the less more of the same news moves them.
- **News:** each kind of headline has a fixed effect. A frigate lost costs 4 support, for example, and an attack by a rival adds 6 appetite. The same kind of news within 60 days counts for about a third. Toward the Force end the state hushes up bad news, and under the harshest Hegemony it does half the harm to support.
- **Where they settle:** support settles lower while home is badly off and higher while it thrives. Appetite settles 10 points lower for each year of a war, up to 25.
- **Votes:** at its strongest, appetite moves a councillor’s vote on war, armistice or peace by 0.1 under a Hegemony, 0.35 under a Republic and 0.75 under a Concord. A Hawk leans 0.8 toward war to begin with.
- **Elections:** appetite favors the Hawks, a wish for peace and restless Colony-stage worlds the Doves, and hard times and loyal worlds the Industrialists. Each seat above two costs a faction 3 points, so voters tire of whoever is in charge. With no lean of 8 points or more, the council stays as it is. A new councillor starts warmer or cooler toward the Admiral depending on support.
- **Campaigns:** 90 days before an election, a report says how the voters lean on the latest poll and what moved them, such as attacks by a rival or the Admiral’s own statements. The Council screen shows the same, and the result gives the reasons again. Defending the fleet in a statement adds 3 appetite, and taking responsibility takes 3 away.
- **Where the player sees it:** the Council screen counts down to the next election under the councillors, with the voters’ lean in the last year before it. During the campaign a card over the map shows the days left and the lean. The review of an election year gives the result and marks the councillor who is newly elected.
- **Polls:** quarterly, and off by up to 3 points. A Hegemony’s own figure for support is never below 80%, and it publishes nothing about appetite.
- **Shown as bars:** support fills from the left. Appetite for a fight fills from the middle, toward peace in the Doves’ color or toward a fight in the Hawks’. A white mark on each shows the poll before. The wait for an election is a bar of four years with the campaign outlined at its end, and the campaign card has a bar of its 90 days.
- **Statements:** journalists ask for one after a ship is lost, raiders strike, the fleet fires on a colony or a colony leaves. They ask at most once every 90 days, and about raids once a year. The Admiral has 30 days to answer, and silence costs nothing. Taking responsibility wins 5 support, pleases the Doves and costs Confidence: 6 under a Hegemony, 4 under a Republic, 2 under a Concord. It never ends a command by itself. Defending the fleet pleases the Hawks and annoys the Doves; it adds 2 support if support is 50 or more, and otherwise costs 2. After a battle, journalists wait until the player has seen the result.
- **Budget:** in a Republic, Commonwealth or Concord, the latest poll moves what Sol pays the fleet each year. The change grows evenly from nothing at 50 support to 6% more at 80 or 6% less at 20, and stops there. Colony revenue isn’t affected. The Council screen shows the change the current poll would bring, the yearly report says what it was worth, and the budget forecast counts it for the coming year only.

### Separatism

**Built, through independence.** A colony with low loyalty and high unrest moves toward independence one stage at a time. News of each stage travels by courier, so the Admiral always acts on an old picture.

| Stage | What happens | What headquarters hears |
| --- | --- | --- |
| Petition | The colony asks for one thing: supplies, a frigate on guard, lower quotas or a say in the council | The request, with a date to answer by |
| Slowdown | Output halves and some cargo is smuggled away | Short shipments, before anyone says why |
| Uprising | Local leaders take the port. No cargo leaves, and the shipyard stops. | Their demands, and what they will do if refused |
| Independence | The colony leaves. It becomes a neutral state, a hostile one, or part of a rival that has courted it. | A declaration broadcast to every state |

**Loyalty, petitions and slowdowns, as built.** Loyalty starts at 60 and moves 10 points a year toward a level set by how the colony is treated.

| What bears on it | Moves that level by |
| --- | --- |
| A frigate on guard | +20 |
| A say in the council | +15 |
| A lowered quota | +10 |
| A self-supporting world with neither a say nor a lowered quota | −10 |
| Out of reach of a hub | −25 |
| Cut off by a blockade | −25 |
| No supplies | −35, less at a settlement, which partly feeds itself |

- **At once:** an attack answered in time adds 5 and one left unanswered takes 8. A blockade the fleet breaks adds 10.
- **Petitions:** a settlement or larger below 40 loyalty with unrest of 25 or more asks for what it lacks most, at most once every two years. The Admiral has 90 days to answer. Supplies or a guard are promises: supplies must arrive, or a frigate stand guard for 60 days, within a year of the answer reaching the colony.
- **What an answer does:** a request granted or a promise kept adds 15 loyalty. A refusal takes 10, silence 15 and a broken promise 20. A lowered quota means the colony sends home 30% less for good, and costs 3 goodwill with the Industrialists; a say in the council costs 3 with the Hawks.
- **Slowdowns:** a colony turned down while below 45 loyalty, or any settlement below 25, ships half of what it should until it is back at 45. Headquarters first hears only that less is coming, and learns why 60 days later.
- **What is shown:** the system panel gives loyalty in words (Devoted from 70, Loyal from 45, Wavering from 25, Disloyal below) with the colony’s complaints, as last reported.
- **In play:** a supplied colony beyond reach petitions in about its third year. One within reach that is kept supplied never does unless it is attacked or cut off.

**What the council orders.** The same uprising brings a different mandate from each regime.

| Regime | Mandate |
| --- | --- |
| Martial Hegemony | You will pacify Meridian. |
| Expansionist State | You are to restore order at Meridian and reopen the port. |
| Republic | End the uprising at Meridian. The council leaves the means to the Admiral. |
| Commonwealth | Please settle the dispute at Meridian. |
| Concord | We ask that you carry an envoy to Meridian and hear its people. |

**What the Admiral can do.** Nothing forces the Admiral to use the means the council has in mind.

| Response | Works best when | Price |
| --- | --- | --- |
| Meet the demand | The grievance is supplies or protection | Ships and materials taken from elsewhere; other colonies learn that asking works |
| Send an envoy to offer a charter | Loyalty isn’t yet broken | The colony governs itself and sends home less for good. Hawks object. |
| Show force: frigates in orbit, port closed | Loyalty is middling | A loyal colony gives in. A disloyal one hardens, and time favors it. |
| Use force | Speed matters more than anything after | Calm at once. Loyalty collapses there, and falls at every other colony as the news arrives. The state moves toward Force and Doves turn cold. |
| Refuse the order | Confidence can bear it | The mandate fails. It counts as principled defiance and slows the drift toward Force. |
| Let it go | It is too far away to hold | The colony is lost, but recognized early it is a neutral neighbor that may trade or sign a treaty |

- **The Hegemony’s trap:** unrest there never falls below 20 and there are no elections to let off pressure, so a Hegemony faces the most uprisings. Each one it crushes makes the next more likely.
- **Captains have a say.** A captain may refuse to fire on a colony, and the Admiral hears of it weeks later. A cautious captain, or one who guarded that colony, is likelier to refuse.
- **What the council is told.** The Admiral can report an uprising as smaller than it is, to buy time for talks. It is a misreport like any other if it comes out.
- **The news** calls the same people rebels, separatists or a movement for self-rule, depending on where the state leans.
- **Rivals:** an expansionist or opportunist rival may court a disloyal colony near its space. Intelligence can catch it doing so.
- **Limits:** only colonies at the Settlement stage or beyond can rise, at most one at a time, and never without a petition first. A well-supplied colony within reach of a hub should never leave.

**Uprisings, as built.** A colony rises when it has turned to a slowdown for at least 180 days, has had a petition turned down, and is below 30 loyalty with unrest of 25 or more. In practice that is a second refusal, or one broken promise. Under a Martial Hegemony one refusal can be enough. Only one colony is in revolt at a time. Supplies may go in, but nothing comes out and its shipyard stops. While it lasts, its loyalty falls 10 points a year.

| Choice | How it is carried out | Result |
| --- | --- | --- |
| Promise it | Offered only if it asked for supplies or a guard. Supplies must arrive, or a frigate stand guard for 60 days. | Ends it and adds 15 loyalty. Every other colony with a grievance may petition again at once. |
| Offer a charter | An envoy ship or a frigate carries the offer from Sol, and talks take 30 days. The chance is 30%, plus 2% for each point of loyalty and 15% for an envoy ship. | Adds 25 loyalty and a say in the council; it sends home half of what it makes for good. Hawks lose 4 goodwill, Doves gain 4, and the state moves 3 toward Diplomacy. If turned down, it can be offered again. |
| Close the port | Frigates in orbit for 60 days. The chance rises with loyalty and by 10% for each frigate after the first. | It gives in, but its grievance remains and it loses 5 loyalty. If it holds out, it loses 10 and the 60 days start again. |
| Use force | The first frigate there whose captain will fire. | Ends it at once and kills 15% of its people. Its loyalty drops to 5, and every other colony loses 12 as the news arrives. Doves lose 8 goodwill, Hawks gain 3, and the state moves 8 toward Force. For five years a frigate on guard there does nothing for its loyalty. |

- **Orders travel by courier,** and the Admiral may change them while the uprising lasts.
- **Captains who refuse:** the chance is 10%, higher for a Humanitarian (+45%), a Cautious captain (+25%) and one who has guarded the colony for 180 days (+25%), and a little lower for a Bold, By-the-book or Glory-seeker one. A ship under its first officer refuses 20% of the time. Nobody is asked twice.
- **The mandate:** the Hawks sponsor it where the council gives orders, and the Doves elsewhere. It keeps the wording it was given in, and is met however the uprising ends, as long as the colony is still ours. Only an order can be refused: the mandate then fails at once and the Hawks lose 5 goodwill.
- **Loyalty by regime:** colonies settle 10 lower under a Martial Hegemony, 5 lower under an Expansionist State, and 3 higher under a Commonwealth or a Concord. A distant colony under a Hegemony rises about two years sooner.
- **Playing it down:** the council and the news media hear of an uprising 10 days after the Admiral. Until then the Admiral can call it a small dispute, so there is no mandate and no headline. After that, people may talk each month, with a chance from 6% under a Hegemony to 21% under a Concord, and half as much again once a frigate is sent there. The first time brings only rumors; the second time the council learns the truth. The card shows the chance. Until then the Admiral can tell the council, which costs 2 Confidence but isn’t a misreport. It always comes out if the fleet uses force, a captain refuses to fire, or the colony leaves. It then counts as a misreport and costs 5 support, and if the uprising is still going on, the council gives its mandate.

**Independence, as built.** A colony in revolt warns Sol once its loyalty falls below 20. It leaves when a year has passed since the warning and its loyalty is below 10, which for a colony left alone is in the second or third year of the revolt. A fit frigate in orbit, or talks on a charter, holds it back for as long as they last. It leaves the map when its declaration reaches Sol, and orders that arrive after it has declared change nothing.

- **What it costs:** 8 Confidence, 10 points at the review, the Industrialists’ goodwill by the size of the colony, and 6 credibility with the state that gains (half that with the others). The mandate to end the uprising fails. Every colony below 45 loyalty loses 5 as the news arrives.
- **Let it go:** a sixth choice during an uprising. The colony leaves as soon as word reaches it and is recognized at once, for half the Confidence and review points and no loss of credibility.
- **The new state** has one system, one warship and a defensive intention, always values self-direction, and builds warships at half the usual pace. It is a rival state in every other way: it can claim systems, change its intention, sign a treaty or go to war. Breakaway states share one emblem. Frigates have 150 days to leave its space before that counts as an incursion.
- **Recognition:** the Admiral has 90 days to answer, and silence is a refusal.

| Answer | The new state | The council |
| --- | --- | --- |
| Recognize it | Trust +20 | Doves gain 4 goodwill, Hawks lose 5, and the state moves 3 toward Diplomacy |
| Refuse | Trust −20. It turns hostile if the fleet ever closed its port or took it by force. | Hawks gain 3 goodwill, Doves lose 4, and the state moves 2 toward Force |

- **Rivals that court a colony:** each quarter, an expansionist or opportunist rival within 3 jumps of a settlement below 25 loyalty has a 25% chance to start, unless a treaty is in force. Courting lowers where the colony’s loyalty settles by 10. Intelligence has a 30% chance each quarter to find out, or 45% or 60% with a modest or major effort against that rival (see Money for intelligence). A frigate on guard drives the agents out. A colony being courted when it leaves joins that rival instead, and there is nothing to recognize.

**Build order.** First, loyalty for each colony, petitions and slowdowns. Second, uprisings with the council’s mandates and every response, using frigates and envoys only, because ground troops don’t exist yet. Third, independence and the states it creates. Sol’s opinion and elections can be built before or after these.

## Diplomacy and contact

Diplomacy has to be as interesting as war. If it isn't, players will pick Force because it's more fun, and the core choice falls apart. Diplomacy works through ships and time just like war does: envoys travel, talks take cycles, and deals can fail.

### Who's out there

Every other polity in the sector is human: splinter groups left behind by earlier waves of colonization. Aliens are left out for now and could come later as an expansion.

| Group | Who they are | Force option | Diplomacy option |
| --- | --- | --- | --- |
| Lost colonies | Settlements from an earlier wave that lost spaceflight and much of their technology | Occupy and annex | Protect, trade, uplift; shared-world colonies |
| Rival splinter states | Organized governments with their own fleets and regimes | War and annexation | Treaties, trade, federation |
| Raider clans | Organized, vicious predators on shipping and outposts | Hunt them down | Rarely possible; buy them off or hire them as privateers |
| Anarchist bandit communes | Loose, stateless groups in belts and stations who raid when desperate | Suppress | Amnesty, trade or autonomy; some become colonists |
| Zealot sects | Closed religious communities that left to live by their own rules; some peaceful, some militant | Crush them, which radicalizes the rest | Guarantee autonomy and negotiate boundaries |
| Corporate holdouts | Remnants of the companies that funded early colonization, guarding stations and patents | Seize their assets | Buy out, contract or partner; popular with Industrialists |
| Refugee flotillas | Ships fleeing collapse elsewhere | Turn them away or press them into service | Accept and settle them; moves alignment toward Diplomacy |

Some of these groups mirror what the player's own state could become. Raider clans are force with no order behind it. A rival splinter state may already be a small Hegemony or Concord.

Each polity has **Attitude** (how it feels about you), **Trust** (whether it believes you) and **Leverage** (how much it needs you). Attitude changes fast. Trust builds slowly and collapses when betrayed.

### Diplomatic actions

- Open contact, which requires an envoy ship on site
- Trade pact, research exchange, non-aggression pact, defensive alliance
- Shared-world agreement: colonize part of an inhabited world with consent
- Ultimatum: demand a concession under threat. This is the bridge between the two paths; it often works, but it shifts toward Force.
- Aid and refugee acceptance

### Negotiation

Negotiations are short card-style or offer/counter-offer exchanges, resolved over a cycle or two. The player's regime, fleet presence and history with the polity all change the odds. A big fleet in orbit makes deals more likely, but it also lowers Trust.

### Envoys, talks and treaties

The council conducts diplomacy and the fleet carries it. Doves issue diplomatic mandates, the council appoints the envoy, and the envoy negotiates. The Admiral gets the envoy there and back alive, under rules the envoy sets, and then keeps whatever the envoy signed. The point is for the player to feel what the military often feels when drawn into diplomacy: responsibility without control.

**Diplomatic mandates.** Doves issue them for rival states (see Annual threat assessment), more often when a rival’s threat level is Substantial or above, or after an incident.

| Mandate | Met when |
| --- | --- |
| Open contact with a rival | The envoy reaches the named border system and the rival answers |
| Hold talks with a rival | A rival delegation meets the envoy |
| Conclude a treaty with a rival | The envoy signs one and the council ratifies it |
| Keep the treaty | A year passes with no violation by the fleet found out |

**The envoy.** A civilian the council appoints, with a Diplomacy skill from 1 to 5 and one trait. The Admiral can’t choose or replace them.

| Trait | At the table | About the escort |
| --- | --- | --- |
| Professional | Takes what is on offer and no more | Accepts the escort the Admiral sends |
| Idealist | Trusts readily and gives away more | Wants the smallest escort, or none |
| Hard bargainer | Concedes little, and walks out more often | Wants a show of strength, up to a point |
| Vain | Wants ceremony | Asks for a Captain in command of the escort |
| Timid | Settles fast to get home | Leaves at the first sign of danger, talks or no talks |

**Getting there.** The envoy waits at Sol until the Admiral sends them, on one of three kinds of ship:

- an envoy ship: unarmed, built from the fleet budget, and the best chance of a meeting;
- a freighter: no ship to build, but the envoy hates it, and it takes a freighter off its route;
- a frigate: the safest, but the rival reads it as a threat, and the chance of a meeting drops.

**The envoy ship.** A small unarmed hull built to carry envoys, ordered from the build menu like any other ship (Concord, Amity, Parley, Accord, Covenant).

|  | Envoy ship | Freighter | Frigate |
| --- | --- | --- | --- |
| **Cost** | 3 to build, 1 a year, 60 days in the yard | None, but it leaves its supply route | None, but it leaves its post |
| **Chance the rival agrees to meet** | ×1.3 | Normal | ×0.7 |
| **If attacked** | Gets away 60% of the time | Gets away 35% of the time | Fights |
| **Vain envoy** | Content | Complains | Content |
| **Captain** | None needed | None needed | Needed |

Ordering one moves the factions a little: Hawks −2, who see upkeep doing nothing between missions, and Doves +2. The escort rules are unchanged: frigates at the border beside it count against the envoy’s limit, so sending it alone gives the best chance of a meeting but leaves it defenseless, while an escort makes a defensive rival likelier to refuse. When a contact or peace mission carried by a frigate comes to nothing, the Doves ask half the time for an envoy ship (“Have an envoy ship in service”, a Diplomacy mandate counting 1), unless the fleet has one in service or building. The budget charts give its upkeep its own color, violet, placed last so it never sits beside a color it could be mistaken for.

The envoy sets the rules of engagement: a cap on the escort’s size, often two frigates, and a posture that never fires first. The Admiral can send more ships or a harder posture anyway. The envoy then complains to the council, which costs relationship with the Doves, and the rival is likelier to stall or refuse.

**Contact.** At the border system the envoy broadcasts and waits. Every ten days the rival may answer:

- agree to meet: a delegation arrives within 20 to 60 days;
- refuse: the envoy goes home, and can try again next year;
- stall: no answer. The envoy waits as long as their patience lasts, usually longer than the Admiral would like, and the escort waits with them;
- attack: warships jump in and go for the envoy’s ship.

The answer depends on the rival’s intention, values, step on the ladder and Attitude, and on what it sees. A hostile or opportunist rival facing a weak escort is likeliest to attack. A defensive one facing a strong escort is likeliest to refuse. The window between too weak and too threatening is narrow, and the Admiral learns which side they missed only when the report comes back.

**Talks.** Once the delegation arrives, talks run 30 to 90 days in rounds of offers and counter-offers. The envoy plays them, not the player. The Admiral reads each round when its report reaches Sol. The envoy may promise things on the fleet’s behalf without asking, such as pulling frigates out of a system. Talks end in a treaty, no deal or a walkout. Every day of talks is a day the escort isn’t guarding, hunting or watching.

**Treaties.** The council ratifies a treaty as soon as it hears of it; the Admiral isn’t asked. A treaty combines terms like these:

| Term | What it binds |
| --- | --- |
| Non-aggression pact | The rival climbs no higher than claims on the escalation ladder, and the fleet starts no fights with it |
| Demilitarized systems | No warships of either side in the named border systems, which may include one of the Admiral’s outposts |
| Frigate cap | No more than a set number of frigates within two jumps of the border |
| Recognized claims | Each side recognizes the other’s claim to named systems, which may include one the Admiral wanted |
| Withdrawal | The rival pulls back from a system it holds or claims |

The map shades the systems a treaty covers. The order form warns when an order would break a term, but doesn’t stop it.

**Violations.** Either side may break a treaty.

- **The rival** breaks one when it thinks it can get away with it. Opportunists cheat when the fleet looks weak, rivals that value power or stimulation cheat more, and those that value conformity or tradition hardly ever. Its violations are often deniable: unmarked ships harassing freighters, or a buildup just outside the line. Seeing them takes eyes in or next to the zone, which is exactly where the treaty keeps warships out.
- **The fleet** breaks one with any order that crosses a term. The rival notices if it has eyes there, and complains to the council.
- **Reporting.** The Admiral can report a rival’s violation in the next quarterly report, with the sightings behind it. The council decides what to do: protest, suspend the treaty or ignore it. Doves defend a treaty they sponsored, and a sighting rated low confidence is easy to dismiss. Until the council acts, the treaty binds the fleet.
- Every violation costs Trust. Trust collapses when the fleet is the side caught.

**Credit and blame.** A treaty is the envoy’s success and the Doves’. An envoy lost is the Admiral’s failure, even with the escort the envoy chose. The one defense is the record: before the envoy sails, the Admiral can enter a dissent, advice against the mission or its rules. It costs relationship with the Doves at once, but if the mission goes wrong as warned, the review counts the failure half.

**At the annual review.**

- Envoy killed: −15, and Doves count it double.
- Envoy attacked but escaped: −5.
- A violation by the fleet found out: −8, and Doves count it double. Alignment moves toward Force, as for breaking a treaty (see Regime drift).
- A treaty that held all year: +4.
- An incident the council agreed was the rival’s violation: no blame for the Admiral.

**How the rival cheats, as built.** Each month a rival bound by a treaty may start a breach lasting 30 to 90 days, in one of four ways:

- **Warships in the zone:** a patrol in a demilitarized system.
- **A buildup:** warships massing in its own system next to the zone. It adds a warship to its fleet.
- **Unmarked ships:** warships flying no colors stop loaded freighters in or next to the zone and impound their cargo. The crew can only guess whose they were, so these sightings are always low confidence.
- **Claiming ours:** it claims an empty system it recognized as ours. The claim is broadcast, so headquarters hears it for certain, as a high-confidence sighting, and settlers won’t land there. Protested, the rival withdraws the claim; ignored, the claim stands.

**What the fleet sees.** Any ship in the system of a breach, or next to it, may sight it. Survey ships and frigates in the system see clearly (high confidence); freighters there, or survey ships next door, see less (moderate); anything else next door, low. Because the treaty keeps frigates out of the zone, survey ships are the best watchers. Ships near the zone also now and then take raiders or merchants for the rival’s warships: these false sightings are always low confidence. Each sighting reaches headquarters by courier and appears on a Treaty watch card.

**Reporting and the council’s decision.** The Admiral can report the sightings or set them aside. Reported sightings go to the council with the next quarterly report, which lists them. Each councillor leans by faction (Hawks toward acting, Doves against, Industrialists slightly against), by the weight of the evidence (a high-confidence sighting counts 1, moderate half, low a fifth, up to 2.5) and by their relationship with the Admiral; below 40 Confidence everyone leans less toward acting. The council then lets it go, protests, or suspends the treaty.

- **Let go:** the treaty still binds the fleet. If the breach was real, the rival cheats twice as often for a year.
- **Protest:** a real breach stops, and the rival cheats a third as often for a year. A protest over a false sighting angers the rival.
- **Suspend:** the treaty ends. Hawks approve and Doves don’t. Suspending over a false sighting angers the rival more.
- **A wrong report:** if the council acted on sightings that were false, it comes out half the time, two to five months later, and costs 4 relationship with the Doves and 3 Confidence (5 after a suspension).

**Trust.** Each rival has a hidden Trust from 0 to 100: how far it believes the fleet and the council will act in good faith. It follows the risk-based view of trust (Das & Teng, 2004): trust and perceived risk are mirror images, so the game keeps only one of them for each side of a relationship.

- **The rival’s view of us:** Trust, the one new stat. Its perceived risk from us is simply low Trust, so it gets no stat of its own.
- **Our view of the rival:** the Director’s threat assessment already is the council’s perceived risk. It needs no Trust of its own.
- **The council’s view of the Admiral:** relationship and Confidence already work as trust. A misreport found out costs relationship, and the council weighs the Admiral’s reports by it.

**Relational risk, not capability.** Trust covers only whether a rival expects good faith. Whether it can hurt us whatever its intentions (performance risk) stays with the fleet estimate. The threat level goes on combining the two.

**How Trust moves.** It builds slowly and collapses fast. Gains are capped at 15 a year; losses are not.

- **Builds:** talks that end in a treaty (+10); a year the treaty holds (+8); the fleet complying after a protest, with no second violation within 90 days (+3).
- **Falls:** a fleet violation found out (−15); a fleet ship firing first, whether ordered or in an incident (−20); a protest over sightings that were false (−10); the council suspending a treaty (−15, or −30 over false sightings).

**What Trust does: behavioral trust as risk-taking.** A rival acts on its Trust rather than announcing it.

- **Talks:** the chance it agrees to meet and the chance talks end in a treaty are each multiplied by 0.5 plus Trust/100. At 60 or more, a treaty gains one more term.
- **Treaties:** its chance of a breach is multiplied by 1.5 minus Trust/100.
- **Hedging:** below 30, most of its breaches are buildups outside the zone. A buildup can be fear as much as bad faith, and the fleet can’t tell which.
- **The ladder:** below 30 it climbs faster, and above 70 more slowly.

**Propensity.** How readily a rival trusts is part of its character. Its values set where Trust starts, from 25 to 60 around a base of 40, and how fast it builds: values that trust readily (see the values table) raise both, and power lowers both. On the council, faction plays the same part: Doves trust readily and Hawks don’t, as in the vote on a violation report.

**What the Admiral sees.** Never the number. The Director’s assessment reads each rival’s Trust as one of four words (trusting, open, wary or suspicious), with a confidence rating like the rest of the report, and the read can be wrong. The Admiral learns the rest from how the rival behaves.

**Starting numbers.** The ten-day contact check, the delegation’s 20 to 60 days, talks of 30 to 90 days and the review points are starting numbers for playtesting. So are these: at each check a rival agrees to meet one time in ten (hostile) up to one in three (defensive), and attacks the envoy at most one time in sixteen (hostile); a defensive rival never attacks. An unescorted freighter gets away a third of the time. After the council hears of a treaty, the fleet has as long as an order takes to reach the farthest system it covers and a frigate there to leave, plus 30 days; the report gives the date. A frigate that was already there doesn’t count as a violation while it is on its way out or its order to leave is on its way to it. After a protest reaches Sol, the rival waits as long again before it protests frigates in the zone a second time, and it renounces the treaty after the second violation. Firing first or entering the rival’s own space counts at once. An envoy’s complaint costs 4 relationship with the Doves, a dissent 6, and a violation 4 and 3 Confidence. Trust’s starting range, its gains and losses, the yearly cap on gains, its multipliers and its thresholds of 30, 60 and 70 are starting numbers too.

**First version.** Envoys to rival states only, one at a time. Built so far: the envoy, with a name, Diplomacy skill and one of five traits; the Doves’ mandate to open contact, then one to conclude a treaty; carrying the envoy on a frigate or freighter (“Carry the envoy” on the ship card), with the envoy’s escort rules and complaints; the rival’s answers (agree, refuse, attack, or silence until the envoy gives up); the delegation and talks in rounds; treaties with four terms (demilitarized systems, a frigate cap near the border, the withdrawal of a claim, and recognized claims); peace envoys and peace terms (see Peace, as built, under Rules of engagement and escalation); the rival protesting the fleet’s violations and renouncing the treaty after two; the rival’s own breaches, the fleet’s sightings of them, the Admiral’s report and the council’s decision; Trust, with the Director’s read of it (“Trust in us” on the Threats screen); warnings on the order form; the dissent; and the review points. A treaty holds the rival at claims and sets the rules to Hold fire, and a vote for war ends it. Changes from the design: deadlines for diplomatic mandates allow for the trip there and back, since a border system can be four months away by courier; talks that fail through no fault of the fleet are withdrawn rather than failed, and only taking the envoy away from the border during talks counts against the fleet. A suspended treaty ends for good; the council can’t yet restore it. Trust as built: firing first costs it at once, with or without a treaty, and the protest that follows costs nothing more; the extra term a trusting rival gives is the withdrawal of a claim, or else a cap of two frigates; the Director reads Trust with high confidence under a treaty or after talks in the past year, moderate after any other answer to an envoy, and low otherwise. The order form warns, in red, and its button reads “Send anyway”, when a frigate would enter or pass through a demilitarized system or a recognized claim, would put more frigates near a rival than a treaty’s cap allows, or would break a promise to keep frigates away after an ultimatum; and when the envoy’s ship would leave the border before the mission is over. It counts the frigates near a rival by where headquarters last ordered or saw them. The freighter carrying the envoy takes an ordinary move order rather than a supply route. Recognized claims as built: each of the rival’s claims is recognized with a 40% chance (65% with an idealist or timid envoy, 20% with a hard bargainer), except the border system, and leaves the demilitarized zone, so its warships may stay there and the fleet’s frigates may not; the map rings it solid in the rival’s color. In return the rival recognizes up to two empty, surveyed systems next to its border as ours, each with a 40% chance (70% with a hard bargainer, 20% with a timid envoy), and won’t claim them while the treaty holds; the map rings them in our color. Since nothing in the game contests a claim yet, our claims are sites the council could settle, not systems the fleet holds. The envoy ship is built (see The envoy ship); the bots that follow mandates build one when the Doves ask, and the dutiful bot also once the Doves hold two seats. A border system the rival claims and then withdraws stays demilitarized. Later: trade pacts, research exchanges, alliances and shared worlds; envoys to lost colonies and the other groups; officers with Diplomacy serving as envoys; and the Admiral negotiating in person.

## Automated combat

The player decides whether to fight, where, with what and in which posture. The simulation decides how the fight goes. Combat should be readable and quick, and the player's real decisions happen before it starts.

**Inputs:** fleet composition, ship designs, posture, supply state, commander traits, terrain (system bodies, stations, planetary defenses) and doctrine.

**Doctrine** is a standing order set per fleet, such as "protect transports", "focus capitals", "withdraw at 50% losses" or "no strikes on civilian targets". Doctrine is where the player's ethics shape fights. Allowing orbital bombardment wins faster but moves alignment sharply toward Force.

**Resolution:** a round-based simulation (range bands, targeting priorities, damage, morale) settles each battle. At headquarters the player hears of it only when the report arrives, so every decision is made beforehand. A replay comes with the report (see Weapons and ranges and Replay, below).

**Ground invasion:** taking a world needs orbital control and then troop landings. The result decides whether the world is occupied, how much unrest there is and how many civilians are lost. Civilian losses matter for both grading and alignment.

**After-action report:** a summary of losses, what decided the battle and how the government and other polities reacted. That reaction is the link back into the core loop.

### First version: frigates against raiders

The first combat in the game is between frigates and raider clans. Playtesting will settle the numbers.

- **Clans:** a clan starts with one to three ships. Contact reports say how many were seen, and one count in four is off by one.
- **Clans grow and join:** every four robberies buy a clan another ship, up to four. At the new year, a clan of four that robbed fewer than three times loses its worst ship, and a smaller clan that robbed someone and was not beaten may take on one, up to three. Now and then a clan sets out to join a bigger one within two jumps, which waits for it; together they make one band of up to five ships. Lookouts in the system report the joining, and headquarters stops looking for the smaller clan. Big bands last only while shipping goes unguarded, and they need a squadron to stop them.
- **Outnumbered frigates stand aside:** frigates won’t fight more than three raider ships each. They let the freighter go and report why.
- **Squadrons:** frigates can be put under one leading frigate, at once at Sol and by courier elsewhere. They move and fight together, and orders go to the leader. Three or more make a squadron, with a small bonus; one or two are a section (see Fleet organization). If the leader is lost or has to go home, another frigate takes over. A frigate given orders of its own leaves the squadron.
- **When to withdraw:** the player picks one of three standing orders: break off early, break off at half strength, or fight to the end. Bold captains and glory-seekers stay too long, cautious ones leave early, and a first officer is unpredictable.
- **Hunting:** a standing order, like auto-explore. The squadron goes to the latest sighting, tries to follow the trail, and attacks whatever its posture. After six months without news it waits at Sol and sets out again at the next sighting.
- **Odds:** before the player commits, the order form shows the chance of winning and of losing a ship against one, two and three raiders, and against bigger bands once one is known to be about.
- **Raiders choose too:** they avoid systems with at least as many frigates as they have ships, and they may attack a weaker guard.
- **Repairs:** see Ship damage and repairs, below. A repaired frigate returns to what it was doing. Damaged hunters who have to withdraw go home as well.
- **Replay:** the log doesn’t give away the result of a new report until the player has watched the battle or chosen to read the result. If the clock doesn’t stop for the report, the log tells the result at once. The last 20 battles can be watched again.
- **Clans can be wiped out:** a destroyed clan is gone for good, and no new one arrives for a year. Rich colonies then draw others, so hunting buys quiet years, not lasting peace.

| What happens | Confidence at once | At the review |
| --- | --- | --- |
| A raider clan is destroyed | +4, and Hawks are pleased | +6 each, up to +12 |
| A frigate with a captain is lost | −5 | −4 each, up to −12 |
| A frigate without a captain is lost | −10 | −10 each, up to −20 |

### Weapons and ranges

Three weapons are used at three ranges. Most fights are settled at long range, and close quarters is rare. Playtesting will settle the numbers.

| Range | Weapon | How it works |
| --- | --- | --- |
| Long, beyond 1,000 km | Torpedoes | Guided and too fast to dodge. Only the target’s point defense stops them. |
| Medium, under 1,000 km | Railguns | Unguided slugs. At the far end of the range the target sees them coming and dodges; close in, they almost always hit. |
| Close, 1 to 5 km | Point-defense cannons | Rapid fire. Built to stop torpedoes, but at close range they tear through hulls. |

- **Torpedoes are stopped, not missed:** whether a torpedo hits depends on the target’s point defense and the size of the salvo, not on the shooter’s aim. Ships in a squadron cover each other with their point defense. A bigger salvo overwhelms defenses, and a ship whose point defense is knocked out becomes an easy target.
- **Railguns are all or nothing:** a hit either passes through critical systems, costing a lot of hull and damaging a system, or passes clean through and leaves two small holes.
- **Point defense at close range finds vital systems:** close-range hits are likely to damage a system as well as the hull.
- **Damaged systems:** some hits knock out a ship’s drive, which makes it worse at chasing and escaping, or its point defense, which lets more torpedoes through. Reports name the damage, for example “Resolute lost a point-defense mount”.
- **Frigates and raiders fight differently:** raiders carry few torpedoes and try to close to railgun range. Frigates try to keep their distance and use torpedoes. Posture decides how that plays out: Aggressive closes in to finish faster at more risk, and Defensive keeps its distance.
- **Torpedoes run out:** a frigate carries a few salvos. Once they are spent it can only fight at railgun range or closer. It rearms automatically whenever it is at a yard, paid from the fleet budget.

Starting numbers:

- **Torpedoes:** a frigate carries eight salvos of two torpedoes and fires one salvo a round at long range. A raider carries a single torpedo. A frigate’s torpedo does 1.5 damage and a raider’s 2. Restocking costs 0.05 a salvo from the fleet budget.
- **Point defense:** each ship’s point defense stops a torpedo 60% of the time and can engage two torpedoes a round. Ships on the same side cover each other, so a lone ship stops about 60% of a salvo and two ships about 85%.
- **Railguns:** 32% to hit at medium range and 75% close in. A hit wrecks critical systems 35% of the time, for 4 damage (3.5 for raiders); otherwise it passes clean through for 1.
- **Point-defense fire at close range:** 60% to hit, for 1.5 damage from a frigate and 1 from a raider.
- **Damaged systems:** a close-range hit knocks out a system 35% of the time, a critical railgun hit 50%, a torpedo 15%. A knocked-out drive cuts a side’s chance of getting away by 30 points. Each knocked-out system adds 1.5 hull points of yard work.
- **Getting away:** a side breaking off gets away 35% of the time a round at close range and 60% at medium or long range.
- **Asking for a yard:** besides hull damage, a captain asks to come home when a system is knocked out or the torpedoes are gone, unless headquarters has already refused once since the last repair.

**How the range changes, as built.** Every battle opens at long range, and if any ship has torpedoes the first exchange is fought there. Each round after that, the side that wins the maneuver moves the fight one step toward the range it wants. The range can open again only once in a battle, and only when our frigates win the maneuver with torpedoes still to use. The report says who changed the range, when and why. In 3,000 test fights for each case, win rates hardly moved overall, but an aggressive posture is now a bigger gamble: an aggressive frigate alone against one raider wins 85% of the time (it was 80%), and against two raiders 14% (it was 20%).

Against one raider, a defensive frigate wins about 94% of fights and destroys the clan about 27% of the time. An aggressive one wins about 81% and destroys the clan about 46% of the time, but is lost in about 6% of fights rather than under 1%.

Left for later: plasma and nuclear warheads. Nuclear torpedoes would be a political choice, and using them would anger the Doves.

### Replay

The replay is a tactical plot seen from above, and it should give a sense of the vast distances involved. Ships are markers trailing drive plumes. Their paths curve, and they flip and burn to brake. Range rings mark the three ranges, and the clock and the distance between the sides show on screen.

- **Zooming in as the range closes:** the replay starts at thousands of kilometers, with torpedo trails and point-defense tracers rising to meet them. It zooms in to railgun range, and further still if the fight comes to point-defense range.
- **Pacing:** the replay moves quickly through the long approach and slows for each exchange. The default speed is slow enough to feel the distances; the player can speed it up.
- **Visible damage:** hits show as venting air and a flickering drive plume, and a destroyed ship breaks up.
- **Drive eras:** chemical-rocket ships maneuver slowly, and later drives make fights faster and longer-ranged.

### Ship damage and repairs

Damage stays with a ship until it is repaired. Captains decide when to ask to come home, and the player decides whether to let them. Playtesting will settle the numbers.

- **Tracking:** every ship has a hull rating. Headquarters sees the figure from the last report, so it can be out of date.
- **Damage costs firepower:** a damaged ship hits less often. At half its hull it fires about 15% less, so carrying on with a battered frigate is a real gamble.
- **Damaged systems:** a knocked-out drive or point-defense mount stays out of action until the ship is repaired, and adds to the repair time (see Weapons and ranges).
- **Asking to come home:** a damaged captain keeps operating until the hull falls to a point set by their traits, then sends a request by courier.
- **Answering:** the player can approve the request or keep giving operational orders. Each refusal costs relationship, and By-the-book captains mind it most.
- **No answer:** a captain whose request goes unanswered for a while may come home anyway, Mavericks most of all (see Disobeying orders).
- **Beyond asking:** below a quarter of its hull, every ship comes home whatever its orders.
- **Losing a ship after a refusal:** if a ship is lost after its captain asked to come home, the loss costs twice the usual Confidence, and every serving officer thinks less of the Admiral.
- **Repairs take yard time and money:** repairs at Sol use the yard alongside new construction and are paid from the fleet budget, in proportion to the damage. A full repair of a frigate takes about six weeks. Repairs are slower when home is Strained and slower still in Shortages, so a struggling economy keeps ships out of service longer.
- **Field repairs:** a colony that reaches the Colony stage gets an orbital repair yard. A damaged ship goes to the yard fewest jumps away, Sol or a forward colony. A ship without a captain always goes to Sol, where one can be put aboard. Forward yards work at 60% of Sol’s usual speed, cost the same and don’t slow down when home struggles. Frigates guarding a colony with a yard are patched up there between fights. News of repairs at a colony comes by courier. In playtests the first yard appears around year 10 to 12.
- **Wounded clans:** raider ships carry their damage too and heal slowly. Battle reports and sightings say whether a clan looked damaged, which gives hunters a short window to finish it off.

| In command | Asks to come home at about |
| --- | --- |
| By-the-book captain | 75% of the hull |
| Most captains | 50% |
| Bold captain or glory-seeker | 35% |
| First officer | Unpredictable, between 25% and 75% |

Starting numbers: a refusal costs 5 relationship, or 10 with a By-the-book captain. A captain asks again only once the hull has fallen another tenth. A captain who has had no answer 45 days after the courier could have come back has a 3% chance a day of coming home anyway, or 10% for a Maverick. A full repair costs 30% of the ship’s price and takes a third as long as building it. The yard works at 75% speed when home is Strained, 55% in Shortages and 40% in Crisis. When the fleet budget runs out, repairs stop until the next year’s budget.

## Procedural generation

Every campaign generates a new sector, but it should follow believable astrophysics so it feels grounded rather than random.

- **Stars:** distribution weighted toward realistic stellar populations, with mostly red dwarfs and few bright stars. Star type affects habitable zones and planet types, and sets the odds of a livable world (see Star type and habitability, below).
- **Planets:** generated from star mass and orbital distance. Rocky worlds sit inside, gas giants beyond the frost line, plus moons and belts. Habitability comes from temperature, atmosphere, gravity and water.
- **Resources:** common, strategic and exotic tiers, spread unevenly so that some systems are worth fighting over.
- **Inhabitants:** splinter groups and lost colonies are placed with their own histories, attitudes and needs. Each campaign should create a few natural flashpoints.
- **Lanes:** a travel network, either FTL lanes or reachable-distance links, that creates chokepoints and frontiers.
- **Seeds:** every sector can be reproduced from a seed so it can be shared and tested.

**Seeds and luck, as built.** The seed decides where a game starts, not how it goes.

- **Set by the seed:** the stars and worlds, the rivals and their intentions, the starting officers and the council. The same seed gives the same start in the same era and under the same government.
- **New in every game:** accidents, battles, raiders’ routes, what rivals do and every other roll. The same seed and the same orders can turn out quite differently, so an opening can’t be learned by heart.
- **Random by default:** the game opens on a random seed from 1 to 99,999, and New sector picks another. The Seed box always shows the one in play.
- **Playing a sector again:** the player enters its seed and presses New sector. The number is used once. Changing the era or government starts a new game with the seed in the box.

Tests and balance games leave the luck fixed, so the same seed and orders always give the same result there. The player can’t replay a game exactly from its seed, but a saved game keeps its luck: loading it and giving the same orders gives the same result.

### Star type and habitability

The star decides most of a system’s chances. Sun-like stars give the most stable conditions, orange dwarfs are a solid second, and red dwarfs have many planets in the right zone, but their flares strip atmospheres. A star’s type is visible on the map before any survey, so choosing what to survey first is a real decision.

**Odds by star type.** A system’s best world is rolled against its star’s odds:

| Star | Share of stars | No livable world | Marginal | Good |
| --- | --- | --- | --- | --- |
| Red dwarf (M) | 70% | 55% | 38% | 7% |
| Orange dwarf (K) | 13% | 35% | 35% | 30% |
| Sun-like (G) | 8% | 30% | 30% | 40% |
| F | 4% | 45% | 35% | 20% |
| A | 2% | 80% | 20% | 0% |
| White dwarf (D) | 3% | 90% | 10% | 0% |

Across a sector that comes to about 52% with no livable world, 36% marginal and 13% good. Over half the good worlds orbit Sun-like and orange stars. Star positions and types stay the same for a given seed; only which worlds are livable changes.

**Flares at red dwarf colonies.** Red dwarf worlds can be settled but are risky. Now and then a flare hits a colony there. The news arrives by courier, the colony’s output and growth fall for a few months, and it grows restless. There is nothing to manage: the player feels it, and the choice that matters is where to settle.

**Survey prospects.** Before a survey, the system panel says “Survey prospects: good”, “fair” or “poor”, based on the star’s type. Auto-explore favors Sun-like and orange stars when the trips are about as long.

**Why a world is marginal.** Survey reports say why, for example “tidally locked, livable only along the twilight band”, “atmosphere thinned by flares” or “cold, at the outer edge of the habitable zone”. These are descriptions only, except that a world thinned by flares is one where flares strike.

Left out on purpose: star age and how stars change over billions of years, since a campaign lasts about 20 years; and stellar winds as a separate rule, which the flares already cover.

Starting numbers, to be settled by playtesting.

## Campaign setup

At the start of a campaign the player chooses a starting era. The era sets starting technology, how much of a civilization already exists and how fast the early game moves. The rules are the same in every era; only the starting point changes.

| Era | In-system drives | Jump range | Starting holdings | Feel |
| --- | --- | --- | --- | --- |
| Early | Chemical, solar sail | About 4 light-years | Home system, perhaps one outpost | Slow and scrappy; every colony ship is a big bet; first contact still ahead |
| Middle | Nuclear thermal, ion | 5–6 light-years | Home system plus 2–3 colonies | The balanced default; growth and the first rivals |
| Late | Fusion, antimatter | 7–8 light-years | An established interstellar state with 6–10 colonies and known neighbors | Fast fleets, short warning windows, politics from the first cycle |

**Sector size by era.** The sector grows with the jump range, with the same number of stars to a cubic light-year, so it is roughly as many jumps across in every era. A Late sector is not smaller in jumps, only richer in lanes, so faster drives open more routes rather than shrinking the map. A longer route costs little time: each jump takes about a week, and the crossings in and out of the systems at either end take far longer.

| Era | Stars | Radius from Sol | Jumps from Sol to the edge | Lanes per star |
| --- | --- | --- | --- | --- |
| Early | 60 | 22 light-years | 9–14 | about 2 |
| Middle | 115 | 31 light-years | 11–14 | about 3.5 |
| Late | 180 | 39 light-years | 8–12 | about 6.5 |

The larger sectors draw on a longer list of Rush-era claim names. Every star can be reached with the shortest jump range.

Starting numbers, to be settled by playtesting.

**Starting alignment slider:** the player sets where the government starts on the Force/Diplomacy axis, in any era. The slider runs from Martial Hegemony to Concord and defaults to the center (Republic). It is labeled with regime names, not numbers, which keeps alignment hidden-but-hinted during play.

The starting alignment sets:

- **Faction balance:** which faction holds power at the start (Hawks, Doves or Industrialists)
- **Starting fleet mix:** more warships and troop transports toward Force; more envoys, freighters and survey ships toward Diplomacy
- **Neighbor attitudes:** polities begin wary of a Hegemony and friendlier toward a Concord
- **First mandates:** drawn from the starting regime's preferences

Alignment inertia still applies. Starting near an extreme and pulling the state back toward the center is a deliberate challenge, for example inheriting a warrior empire and trying to reform it.

**Other setup options:** sector size, number and type of polities, and difficulty (how strictly the government grades and how quickly it removes an Admiral).

**Design notes:**

- **Something left to research in every era.** In a Late start the drive track is mostly finished, so research shifts to terraforming, defenses, diplomatic tools and large projects such as starbases and megastructures.
- **Rivals start in the same era.** In a Late campaign the neighbors have fast drives too, so short warning windows cut both ways.
- **Mandates scale with the era.** Early mandates ask for an outpost or a first contact; Late mandates ask for treaties, sector control or managing a dozen colonies.

## Endings, failure states, UI and MVP scope

### Endings

A campaign runs for a length chosen at setup, such as 50 or 100 years, across several Admirals. It can also end early in one of the outcomes below. The epilogue describes the civilization the player leaves behind: its regime, territory, population, allies and enemies, the line of Admirals who served, and a short history built from key events.

| Outcome | Trigger |
| --- | --- |
| Honorable conclusion | Campaign length reached with the state stable |
| Office abolished | Three Admirals in a row removed or court-martialed; the government hands the fleet to someone else |
| Coup (Force extreme) | Very high Hawk power with strong roster loyalty; the player can seize power, which is a dark ending |
| Founding Father (Diplomacy extreme) | Concord reached with a lasting alliance network |
| Collapse | Home stability fails from overcrowding, shortages or losses |

### UI essentials

- One seamless zoomable map across the four scales
- A Command Briefing screen at the start of each cycle: mandates, faction mood, alignment headline
- A Review screen at the end of each cycle: grade, Confidence change, faction reactions
- A Readiness Report screen each quarter: the staff’s draft with what is new marked, a rating for each ship beside its captain’s own, a fix for each problem, and approve and brief
- A Budget screen: this year’s money as one bar (upkeep by ship type and colonies held, ships ordered, repairs and torpedoes, what is left to build with, and any upkeep still unpaid in red), the figures for what came in and went out, and budget against upkeep for three years back and three projected, with upkeep over the budget shaded red. The projection counts ships being built as in service and assumes home keeps heading where it is heading. A compact copy of the bar replaces the sidebar’s budget bar and opens the screen. A second tab shows money spent on new ships each year and ships in service by type, with the council’s frigate goal marked with how many frigates are in service and how many short. A third tab is the build plan: one row per ship, grouped by type, with construction, time in service, planned builds and commitments falling due. A planned build is ordered on its day, or as soon after as there is money, and the Admiral is told once if it has to wait. Plans can be dragged to another day or removed. They count in the forecast (cost the year they are ordered, upkeep once they are ready), and the staff mark in red any plan they expect the money not to reach.
- A Threat Assessment screen, opened with the fourth-quarter readiness report: the Director’s report on each rival (estimated fleet, intention, values, activity, threat level, forecast, gaps), a menu beside each threat level to shade it one step, and what the levels as sent would add to the budget.
- An annual readiness request section in the fourth-quarter report: a dial for each priority in 5% steps, what each share buys, the problems from the year’s reports that back each one, the council’s forecast answer and each seat’s wishes; once briefed, the council’s answer
- A news ticker that shows regime drift as headlines
- Fleet orders panel: destination, posture, doctrine
- Construction cards at the end of the fleet list, one for each ship being built, soonest first: name, type, progress bar and days left. Each says which commander will be free to take the ship when it’s ready, or warns that none will be. The forecast counts each commander once, gives ships already waiting at Sol first claim, and reserves nobody.
- A line under the build button with the number of ships being built and the next one due, which opens the fleet list at those cards

**Finding what matters, as built.** Everything here goes by what couriers have reported, so no list, count or search gives away a ship’s true position or a colony headquarters hasn’t heard of.

- **Matters for your decision:** a bar over the bottom of the map, such as “6 matters for your decision · 3 urgent”, in large type and the color of the most pressing thing on it. It pulses briefly when something red or amber is new, and is gone when nothing needs doing. Clicking it opens a list above it, with the most pressing first and the days left. Red: decisions with a deadline, blockades, ships asking for repairs, unpaid upkeep. Amber: colonies in trouble, mandates due within 180 days, commitments due within 90, restless officers, captains past the end of their tours (until their ship is called home), treaty breaches seen, a readiness report to approve, an envoy or armistice request waiting for a ship. White: ships waiting for orders or without a captain. A colony ship counts as waiting only when a free, livable world is known that no other colony ship is bound for; barren systems don’t count, because mining one is optional. Clicking a line goes to what it is about; a line about several ships goes to each in turn.
- **After a look:** once the player has opened the list, the bar turns small and gray and says “6 matters pending”, so that it reminds without demanding attention. It returns to full size when something new joins the list. While anything urgent is on the list it stays large and red, because those deadlines are costly to forget.
- **Grouping and sorting:** the player can group and sort each list, and the choices are kept between sessions. Ships group by status, location, class or formation; colonies by condition or stage; surveyed worlds by habitability or reach; officers by status, location or rank. Group headings show a count and fold.
- **Compact cards:** a ship, colony or officer takes two or three lines, with anything wrong in red. Clicking a card opens its full controls. Supply runs sit on the Colonies tab.
- **Double-click to find:** double-clicking a ship, colony, officer or surveyed system in a list zooms the sector map to it, and a ring closes in on it three times. An officer is found aboard the ship they command, or at Sol without one. If the ship is in the system now open, the ring shows it there. The second click always counts for the card that was clicked first, because opening a card can move the list.
- **Ships on the sector map:** up to 16 ships at one star have places of their own, with the selected ship on top. Ship names are placed before star names, so a name always stays close to its ship.
- **Zooming in on a star:** the star grows and the ships around it spread out, up to three times as far apart, and up close every ship is named, freighters too. The wheel opens the system view only when the star is nearly alone on screen, so that the change feels like arriving. Double-clicking a star opens it from any distance. Zooming out of a system goes on from close to its star; the back button and Esc return to the view the system was opened from.
- **Log:** buttons show only battles, rivals, council, colonies or fleet news, and the All button counts the news a filter hides. Clicking an entry goes to its system, replay or screen, and star and ship names are links. The log keeps 1,000 entries and shows the newest 300 that match.
- **Search:** F or the Find button finds a ship, officer, colony or star by any part of its name.
- **Mandates panel:** folds to its top row, and opens by itself when a new decision arrives.
- **Mandate icons:** each mandate has an icon to its left, on the map and on the council screen, so that the player can tell them apart at a glance. Exploration is a compass, Living space a ringed planet, Stability a pair of scales, Resources a cogwheel, Expansion four arrows pointing outward, Security a shield, Prestige a star, Deterrence a flag, Intelligence an eye, Diplomacy two speech bubbles, Readiness a check mark, Training a target and Basing an anchor. Icons have the console’s color, so they shift with the regime. A settled mandate’s icon is green if it was met and red if it failed.
- **Decision icons:** a decision about a rival shows the rival’s emblem. The others have an icon: a flame for an uprising, a sealed document for a petition, a microphone for a statement to the public and a ballot box for an election campaign.
- **Drawn in code:** both sets are line drawings made by the game, like the map, not painted images, so they stay sharp at a small size.
- **Skill bars:** a skill of 1 is red and a 5 is green; those between stay plain.
- **System map:** shows every foreign ship headquarters has had reported there, rivals’ as well as raiders’, with the number seen at the time. Labels scroll off the edge with whatever they name.

| Key | What it does |
| --- | --- |
| Space | Pauses, or carries on at the last speed |
| 1, 2, 3 | 1, 7 or 30 days a second |
| Tab, Shift+Tab | Next or previous ship waiting for orders |
| F | Search by name |
| M | Folds or opens the mandates panel |
| F5 | Quick save |
| F9 | Goes back to the quick save, asking first if the game has moved on |
| Esc | Closes a screen or leaves the system view |

The keys wait while a screen is open or the player is typing.

**Later idea: the Chief of Staff.** A portrait of the Admiral’s Chief of Staff could come up at rare, serious moments, such as an ultimatum, a blockade, an uprising or probation. The Chief would have a name, a view on what to do first and a manner of speaking that changes with the regime. It should stay rare, a few times a year, so that players don’t learn to dismiss it unread. Playing with the “matters for your decision” bar first will show which moments are still missed.

**Saving and loading, as built.** Save and Load buttons in the header open a list of saved games, each with its date, era, government and seed. The player names a save, and is asked before one is overwritten or deleted. The game also saves itself at the start of each year and keeps the last three, shared between all games. Loading brings back everything, luck included. New sector, and choosing another era or government, ask before dropping a game that has gone on since it was last saved, unless that game is over.

### MVP scope (vertical slice)

- 1 sector of about 20 systems, a lost colony, one to three rival splinter states (see Annual threat assessment) and raider clans
- 5 ship roles: survey, colony, freighter, frigate, troop transport
- 8–12 ship commanders with skills, traits and relationship; assign, promote and relieve; mission fit ratings
- 3 regimes instead of 5: Hegemony, Republic, Concord
- Mandates, grading, Confidence, removal and one succession fully working
- Home condition and the fleet budget, with upkeep and overstretch; supply routes, convoys and raiders that multiply as colonies get richer; shocks and colony independence come later
- Basic auto-combat with posture, a standing order for when to withdraw, and replays; no other doctrine yet
- 10-cycle campaign with epilogue text

The slice should answer one question: **does how you do the job visibly change the job you're given?**

## Art direction: the tactical console

The player sees the sector the way a commander would, through a tactical console. Maps, ships and charts are drawn in luminous vector lines on a dark field. It reads cleanly at every zoom level, it's generated in code, and it fits the fiction. People, emblems and council rooms are painted images, tinted to match the console.

### Look

- **Field:** near-black navy background with a faint grid
- **Lines:** thin, glowing strokes; fills only at low opacity; a soft bloom on selected and active elements
- **Type:** monospace for data and readouts; a condensed sans for headers and labels
- **Depth:** objects sit above or below a tilted reference plane. The star map has no lines down to the plane, which only cluttered it. Turning the map shows the depth. Orbits are dashed ellipses, and range rings show sensor and weapon reach.

**Typefaces, as built.** A menu in the header changes the typeface of the whole console, and the choice is kept between sessions. “Readouts” are the clock, map labels, number tables and the age of reports.

| Choice | Text | Readouts |
| --- | --- | --- |
| Electrolize + VT323 | Electrolize | VT323 |
| Electrolize | Electrolize | IBM Plex Mono |
| VT323 | VT323 | VT323 |
| IBM Plex | IBM Plex Sans | IBM Plex Mono |

Readouts always use a fixed-width font so that figures line up, which Electrolize’s don’t. VT323 is drawn a quarter larger than its normal size, and its map labels about 30% larger again, because its blocky letters are hard to read when small. All of these fonts may be shipped with the game, and their licenses are kept with them.

Three more choices use Workbench, whose letters are cut by fine scanlines: **Workbench + VT323** (Workbench text, VT323 readouts and map), **Electrolize + Workbench** (Electrolize text, Workbench readouts and map), and **Workbench titles** (the default: Electrolize + VT323, with screen titles, the date and the review grade in larger Workbench). Workbench titles also shows names in VT323: ships, systems, worlds, colonies, officers, councillors and rivals, and the categories of mandates. Names inside a sentence stay in the sentence’s font.

**Figures as graphics, as built.** Where a figure can be read at a glance, it is drawn, with the word or number beside it so that nothing depends on color alone. The log, the reasons behind the voters’ lean and the choices on decision cards stay in words.

- **Colonies:** bars for supplies, mood and loyalty, with the limits that matter marked. A filled dot means a freighter or frigate is there. A ring means it isn’t: red for a freighter the colony needs, amber for a guard.
- **Upkeep:** a bar for this year and one for next, against a line at all of the O&M money.
- **Mandates:** a bar on those done bit by bit.
- **Threat assessment:** the rival’s warships as squares, filled up to the low estimate and outlined up to the high one, above our own frigates at the same scale. Steps show the threat level, trust and our resolve, and dots show the staff’s confidence.
- **Readiness:** a colored square with the rating for each area.
- **Officers:** a short bar for each skill, and five squares for each on the selected card.
- **Uprisings kept quiet:** bars for the monthly odds and for the days until people may next talk.
- **Councillors:** five steps for the relationship, and the vote as a colored badge.

### Contact symbols

Units use military-style symbology, so allegiance is shown by shape as well as color, in line with the accessibility rule.

| Allegiance | Color | Frame shape |
| --- | --- | --- |
| Friendly | Cyan | Circle |
| Neutral | Green | Square |
| Unknown | Amber | Quatrefoil |
| Hostile | Red | Diamond |

**Regime colors never touch these.** The regime's pale-blue-to-crimson drift tints the console's chrome (frames, banners, headers and briefing screens), not the contacts. A Hegemony console still shows friendly ships in cyan.

**The color shift, as built.** Frames, headings, buttons, the top banner and the council’s room take their color from the state’s exact alignment, so the console warms or cools within a regime as well as between them. The yearly review applies the drift, so the color moves once a year.

| Alignment | Look |
| --- | --- |
| −100 (Force) | Crimson frames on near-black, rose-gold headings, a room lit dim red |
| −40 | Muted plum |
| 0 | The plain blue console |
| +100 (Diplomacy) | Paler, softer blue with near-white headings |

Maps, charts, contacts, warnings and the Confidence bar keep their colors. Portraits shift with the state, as the council rooms do. Headings under a Hegemony are rose-gold rather than red so that they don’t look like warnings, and text stays readable at every step.

### Information age

Because news only travels by ship, every contact shows how old its information is ("Last report: 23 days"). Old contacts fade to a ghosted outline, with a dashed cone of where they could be by now. This makes the courier delay visible on the map.

### By view

| View | Treatment |
| --- | --- |
| Sector | Stars as glowing points sized by type; jump lanes as thin lines with jump times; territory as hatched outlines |
| System | Tilted orbital plane, dashed orbits, planets as outlined circles with a terminator line, jump-limit ring |
| World | Topographic contour lines, region outlines, landing-site markers |
| Colony | District outlines on a grid, infrastructure icons, readouts for population, morale and unrest |
| Battle | Ships as wireframe silhouettes, tracers as streaks, missiles as dotted tracks, hits as expanding rings and debris particles |
| Ships up close | Line-art hull silhouettes with flat panels at low opacity; drive and weapon modules marked |

**People:** commanders and councillors appear as dossier cards with stylized duotone portraits behind a scanline filter, alongside traits, skills and relationship.

**Painted art, as built.** Four kinds of image are made with Leonardo.Ai in black and white, and the game tints them.

| Art | Where it appears | Look |
| --- | --- | --- |
| 36 portraits | Officers, recruitment candidates and councillors | Dark oil painting, tinted navy to pale blue behind scanlines, and shifting to deep red as the state moves toward Force. A face suits the person’s first name and roughly their age, and stays with them all game. |
| 8 rival emblems | The threat assessment and every card about a rival | A flat shape in the rival’s map color |
| 5 government emblems | Beside the title of the Council screen, one for each regime | A flat shape in the console’s pale white, so it can’t be mistaken for a rival’s |
| 5 council rooms | Behind the Council screen, one for each regime | Dim painting that fills the screen, tinted red to pale blue with the state’s alignment |

The rooms are a vast hall lined with colossal armored statues (Martial Hegemony), a hall overlooking a shipyard (Expansionist State), a columned senate with tall windows (Republic), sweeping lit balconies (Commonwealth) and a garden under glass (Concord). The room changes when the state crosses into a new regime.

The government emblems are a sword over a spiked star (Martial Hegemony), a rocket rising through a ring of stars (Expansionist State), a column under seven stars, one for each council seat (Republic), interlocking bands around a small sun (Commonwealth) and open hands holding an olive branch (Concord). The emblem changes with the room, and the government’s name is written beside it.

**The sky behind the maps** holds dark nebulae and faint stars under fine scanlines. The nebulae are clouds, torn threads and hollow shells of many sizes, in dim blue, teal, slate and moss green, chosen to stay clear of the colors that mark rivals. Each sector’s seed turns the sky a different way, so every sector has its own. It lies behind both the sector map and the system view. It turns with the camera but doesn’t pan or zoom, because it is so far away. The scanlines cover only the sky, so ships, stars and labels stay sharp.

**Sound** is that of a quiet command center: a low synth pad that drifts slowly between four chords throughout, and a soft click for each button. Two falling bells mean a courier’s report has arrived. Three low rising notes mean something new and pressing needs the Admiral’s decision. A low metallic swell is kept for battles and ultimatums. When several come at once, only the most important is heard, and the report chime sounds at most once every four seconds. The player sets the pad and the other sounds separately, or mutes everything, and the choice is kept between sessions.

Rules for new art:

- A rival’s emblem goes with its name only. It never hints at the rival’s hidden intention or values.
- A backdrop keeps its interest at the top and sides, because the panel covers the middle.
- Shapes are crisp with strong contrast. Fine texture, such as loose leaves, turns to blobs once tinted.
- Images carry no text, signatures or real-world symbols.

**Location changes the frame:** at headquarters the console has a command-center frame. Aboard a flagship it changes to a bridge frame, which reminds the player where they are and what they're risking.

## Technical approach

The game uses the Godot 4.8 engine and ships as a Windows desktop app. It is single-player and PC only. Claude writes and tests the code, and Tim directs and playtests.

| Layer | Choice | Why |
| --- | --- | --- |
| Language | GDScript, with type annotations | One language for simulation, UI and rendering; built into Godot, so nothing else to install |
| Simulation core | Plain GDScript classes with no rendering, seeded random numbers and unit tests | Holds the game's rules; deterministic, testable and independent of the interface |
| Map and battle rendering | Godot's 2D renderer, drawn in 2.5D | Fast sprites, particles and layered parallax without a full 3D engine |
| Interface | Godot's interface nodes, with a theme built in code | Strong built-in tables, panels and themes; the theme can shift with the regime |
| Desktop packaging | Godot's Windows export | Ships as a normal Windows app, with a path to Steam later |
| Saves | The whole simulation state, luck included, as a compressed file of plain values | New rules are saved without extra code, and a file from somebody else can’t run anything |

**How the 2.5D look works:**

- **Sector view:** stars placed on a tilted plane with depth, parallax and soft glow; jump lanes as lines across it
- **System view:** a tilted orbital plane; planets drawn as lit, shaded spheres; ships as sprites drawn from several angles
- **Battles:** a tilted top-down view with ship sprites, weapon tracers and particle effects
- **Zoom between levels:** camera moves and crossfades between the sector, system, world and colony views

**Architecture rule:** the simulation runs on its own in fixed time steps, and the interface only reads snapshots of its state and sends orders. Rendering never contains game rules.

**Suggested build order:**

1. Simulation skeleton: game clock, sector generation, jump travel and courier delay. Prototyped as the [Sector command prototype](https://claude.ai/artifact/NbPByimxXgp26vjjLo4zAN); playtest verdict: the delays feel tense but not slow, even in an Early start. Since ported to Godot.
2. 2.5D sector and system map
3. Colonies and growth, home condition, the fleet budget, supply routes and convoys
4. Mandates, reviews, Confidence and the council
5. Ship commanders and mission fit
6. Automated combat
7. Regime drift and its visual cues

## Open design questions

Settled: single-player only, PC only, Godot engine with 2.5D rendering, tactical-console art direction.

No open questions remain. New ones will be added as the prototype raises them.
