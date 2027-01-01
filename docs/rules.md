# Space Fleet Admiral: rules

How the game works today. This file must match `sim/*.gd`, `ui/*.gd` and `tests/run_tests.gd`. When they disagree, the code is right and this file needs fixing. A change to a rule changes this file in the same commit.

- [design.md](design.md) says why the game is this way.
- [roadmap.md](roadmap.md) lists everything that isn't in the game.
- [balance_log.md](balance_log.md) keeps test results and old numbers.

**Words:** the *commanding officer* (CO) is the officer in charge of a ship, whatever their rank. *Captain* and *Commander* are ranks. *Relationship* is how an officer or councillor feels about the Admiral. *HQ* is headquarters, at Sol.

**Contents**

1. [Time, news and travel](#1-time-news-and-travel)
2. [Starting a game](#2-starting-a-game)
3. [Ships and orders](#3-ships-and-orders)
4. [Officers](#4-officers)
5. [Colonies](#5-colonies)
6. [Home and the budget](#6-home-and-the-budget)
7. [The council](#7-the-council)
8. [Readiness reports](#8-readiness-reports)
9. [Regimes and drift](#9-regimes-and-drift)
10. [Public opinion and the news](#10-public-opinion-and-the-news)
11. [Loyalty, uprisings and independence](#11-loyalty-uprisings-and-independence)
12. [Raiders and combat](#12-raiders-and-combat)
13. [Rival states](#13-rival-states)
14. [The threat assessment](#14-the-threat-assessment)
15. [Rules of engagement](#15-rules-of-engagement)
16. [Ultimatums, blockades and retaking](#16-ultimatums-blockades-and-retaking)
17. [War, peace and armistice](#17-war-peace-and-armistice)
18. [Envoys and treaties](#18-envoys-and-treaties)
19. [The interface](#19-the-interface)
20. [How it is built](#20-how-it-is-built)
21. [Lost colonies](#21-lost-colonies)
22. [The term and the epilogue](#22-the-term-and-the-epilogue)
23. [Troops and conquest](#23-troops-and-conquest)

## 1. Time, news and travel

*Code: `simulation.gd`, `alerts.gd`, `era.gd`, `leg.gd`, `courier_order.gd`*

- The game runs in real time and can be paused. Speeds are 1, 7 and 30 days a second. Any order can be given while paused.
- A year is 365 days. The council reviews the Admiral at the end of each.
- **What stops the clock.** Important news comes in 13 kinds, and each is set to *stop*, *notify* (shown over the map while the clock runs on) or *log only*, under Alerts in the header. The choices are kept between sessions, not in saved games. A readiness report that waits for the Admiral stops the clock whatever is chosen. News that nobody has sorted counts as serious, and stops it.

| At first | Kinds |
| --- | --- |
| Stop | Decisions and serious news (demands, ultimatums, petitions, votes, reviews, uprisings, losses); battles |
| Notify | Raids and harassment; raiders and warships sighted; survey results; ships ready for orders; colonies; officers; decorations; politics |
| Log only | Other ships sighted; ships on station; officers' training and plans |

- **News travels only by courier.** What is true and what HQ knows differ. Orders take as long to arrive as reports take to come back.
- **Couriers on the map** *(`couriers.gd`, `ui/star_map.gd`)*: a solid dart carries orders to a ship, and a hollow one brings back its answer, or word that it has arrived. The selected ship's are larger, with their lanes and the day they are due, and its card says the same.
  - They follow HQ's timetable, not the truth. A courier heads for where HQ last knew the ship to be, and so does the delivery date in the log. An answer takes as long as the order should, and arrival goes by the plan made when the order was sent.
  - A ship that was lost still seems to answer until the day it is due. After two days the card says how late it is, which may be the first sign of trouble.
  - If the ship was on the move when the order was sent, the courier may find it weeks sooner or later than that. The card says so.
  - News that nobody expects, such as a raid, isn't drawn before it arrives. Nor are orders to colonies.
- **Jumps** take 7 days whatever the distance. The era sets how far a ship can jump.
- **The jump limit** is a sphere around each star that ships can't jump inside. It is always at least 2.2 times as far out as the main world. Ships cross between it and orbit at a speed set by the era's drive. Small stars are quicker to cross.
- A frigate goes around a rival's own systems short of war, unless it starts or ends there or there is no other way.

| Era | Jump range | Crossing, Sun-like star | Courier's crossing | Drive | Stars | Radius from Sol |
| --- | --- | --- | --- | --- | --- | --- |
| Early | 4 light-years | 200 days | 80 days | Early fusion | 60 | 22 light-years |
| Middle | 5.5 | 90 | 30 | Improved fusion | 115 | 31 |
| Late | 7 | 10 | 3 | Advanced fusion | 180 | 39 |

## 2. Starting a game

*Code: `sector_generator.gd`, `system_generator.gd`, `simulation.gd`*

**The player chooses** an era, a government (one of the five regimes), a term (20 years unless they pick 10 or no end) and, if they like, a seed.

They choose on the title screen, in the council chamber of the state they pick. The console takes that state's colors, its perks and constraints are spelled out, and the sector the seed gives turns beside them. It shows only where the stars are.

**Every era starts the same:** survey ships Kestrel and Wren, frigate Resolute, colony ship Providence, cargo transport Juno, no colonies, two raider clans and one to three rival states.

**Seed and luck.** The seed sets the stars and worlds, the rivals and their intentions, the starting officers and the council. Accidents, battles, raiders' routes and what rivals do are different in every game. A new game suggests a random seed from 1 to 99,999, and the player can type one or ask for another.

**Stars.** Every star can be reached with the shortest jump range.

| Type | Share |
| --- | --- |
| Red dwarf (M) | 70% |
| Orange dwarf (K) | 13% |
| Sun-like (G) | 8% |
| F | 4% |
| White dwarf (D) | 3% |
| A | 2% |

**Systems.** A star has 0 to 8 planets. Those with planets have a good world 15% of the time, a marginal one 30% and none 55%, whatever the star's type. Rocky worlds lie inside the frost line; gas giants, ice giants and icy worlds beyond it. A system may have a belt, and one without planets always does. Every system has common, strategic or exotic resources; common is twice as likely as either of the others. Some have a name left by Rush-era claimants, and a survey may turn up something they left behind.

**Mars** was settled long ago: 60,000 people in the Early era, 450,000 in the Middle and 1.6 million in the Late. It is governed from Earth, isn't one of the fleet's colonies and can't be settled.

## 3. Ships and orders

*Code: `ship.gd`, `economy.gd`, `freight.gd`, `simulation.gd`, `fleet_watch.gd`, `combat.gd`*

| Ship | Cost | Upkeep a year | Days to build | Crew | Job |
| --- | --- | --- | --- | --- | --- |
| Survey ship | 3 | 1 | 60 | 12 | Surveys a system on arrival |
| Cargo transport | 4 | 1 | 90 | 8 | Carries supplies out and materials home |
| Frigate | 6 | 2 | 120 | 40 | Guards, escorts, patrols, hunts and fights |
| Colony ship | 8 | 1 | 150 | 30 | Founds a colony, and is used up |
| Envoy ship | 3 | 1 | 60 | 10 | Carries an envoy; unarmed |
| Troop transport | 6 | 2 | 120 | 620 | Lands its regiment (section 23); unarmed |
| Tanker | 5 | 1 | 90 | 12 | Refuels the ships it sails with; unarmed |

Sol builds any number at once, limited only by money. Ordering an envoy ship moves the Hawks −2 and the Doves +2, and ordering a troop transport does the reverse. A ship at Sol can be laid up to save its upkeep; bringing it back costs 1.

**Right-clicking a star** on the sector map sends the selected ship there at once. If the order form would warn of anything, nothing is sent and the form opens there instead. The same goes for an order that ends other work, such as a patrol, an investigation or a place in a squadron; for raiders last seen there who would probably win; and for a system where the ship could attack or land troops. Colony ships and cargo transports always go through the form, as they need a world or a route. While a patrol is being planned for the ship, a right-click adds the star to it instead.

**Return to Sol**, below the button that sends a ship out, orders it home whichever system is picked. Cargo transports have **End route, return to Sol** on their card instead.

### Fuel

*Code: `fuel.gd`, `depots.gd`, `convoys.gd`*

Ships burn two fuels: deuterium to cross a system, and iridium to jump. Amounts are counted in what a frigate burns.

**Deuterium.** Ships burn it to cross between orbit and the jump limit. A ship jumping on through a system doesn't cross it, so stops cost fuel and distance doesn't: any trip is one crossing out and one in. Waiting and fighting burn nothing.

| Ship | Tank, in crossings | Deuterium a crossing (frigate = 1) | Iridium a jump (frigate = 1) |
| --- | --- | --- | --- |
| Survey ship | 24 | 0.5 | 0.7 |
| Envoy ship | 16 | 0.5 | 0.7 |
| Frigate | 12 | 1 | 1 |
| Cargo transport, tanker | 12 | 1.5 | 1 |
| Troop transport, colony ship | 8 | 2 | 1.4 |

- **Where:** ships fill up at Sol, at any colony in a system with a gas or ice giant, and at fuel depots, whenever they are in orbit there. A treaty can open a rival's port to them too (section 18). A blockade stops it, and an uprising stops the colony. The map marks these systems with a drop.
- **Stocks:** Sol refines 15 frigate crossings a year in the Early era, 60 in the Middle and 300 in the Late. A colony refines 5% of that as an outpost, 15% as a settlement, 35% as a colony and 50% as a core world, and a quarter more with an ice giant. Unrest and a lack of supplies cut it. Each place stores up to two years' worth, and Sol starts full.
- **Reserve:** a commanding officer keeps two crossings in orbit, enough to reach fuel from anywhere. If a trip would leave less, the ship refuels first, wherever makes the trip shortest, and then carries on with what it was doing. HQ gets a report. A trip that ends at fuel needs no reserve.
- **Together:** ships that sail together refuel together, when the one with least needs it. One that can't make the trip at all is left behind.
- **Officers go by known news,** so a colony may have been cut off or run dry by the time they get there. They only count on a colony or depot that had enough in store for all of them when HQ last heard. At Sol they wait for more.
- **Pressing on:** the order form shows the stop, the days it adds and the fuel left on arrival. The player can order the ship to go straight there instead. That lasts until its next order.
- **Damaged ships** heading for repairs don't stop for fuel. They go to Sol rather than to a yard without fuel if they have less than four crossings.
- **Stranded:** a ship in orbit with less than two crossings, and no fuel there, can't leave. HQ is told. It can still fight.
- **Help:** our other ships in orbit there share what they have beyond their own reserve, by themselves. Otherwise a cargo transport at Sol without a route can be sent with up to 36 frigate crossings, three full tanks, out of Sol's stock. It always gets at least 6. It gives them to whoever has least first, and brings the rest home. A tanker in the same orbit gives a stranded ship enough to leave.

**Depots.** A depot is a store of deuterium in a system where nobody refines any.

- **Building one:** it costs 6 from the building funds and 0.5 a year once open. It can stand in any surveyed system that no rival holds, or claims unless we are at war with it, unless a colony there already refuels ships. A cargo transport at Sol without a route takes the parts, and the depot opens 180 days after they arrive. If a rival has got there first, the parts come home and the money is paid back.
- **What it holds:** 48 frigate crossings, four full tanks. It opens empty.
- **Filling it:** a cargo transport at Sol can be told to keep the depots filled. It takes 12 to 36 crossings at a time to the depot that has least, whenever one has room, and waits at Sol in between. It needs no orders for each trip.
- **What Sol can spare:** loads for depots and tankers come only from what is above half a full store, so ships at Sol don't go short.
- **News** of what a depot holds comes by courier. The attention panel says when one is nearly empty and no cargo transport fills it.
- **Raiders** help themselves at a depot with fuel in it and no frigate on guard: up to 24 crossings at a time, and the same clan not again for 60 days.
- **Rivals** don't claim a system with a depot, but may raid one (section 13). If one takes the system some other way, the depot is lost.

**Tankers.** A tanker sails with frigates as a troop transport does (section 23): it joins a formation from its card, each frigate covers two troop transports or tankers, and orders go to the lead ship.

- **Its load** is 48 frigate crossings besides its own tank. It is built empty, and loads at Sol or at a colony that refines fuel, from what that place can spare. It doesn't load at depots.
- **Sharing:** in orbit anywhere but Sol it tops up the ships it sails with, and itself. If there isn't enough, everyone first gets what it takes to leave again.
- **Planning:** officers count its load when they decide whether to stop for fuel, so a formation with one goes on for longer.
- **Danger:** it is lost like a troop transport: to warships that find it in orbit with no frigate, or when every frigate it sails with is destroyed.

**Iridium.** It makes the antimatter for the jump drive, and comes from one stockpile at Sol. The Fleet tab shows what is left of both fuels.

- **Drawing it:** a ship leaving Sol draws enough for the trip there and back, or one way for a colony ship. If there isn't enough it waits in orbit and leaves when there is. The attention panel says who waits.
- **Ships already away** can always jump. Once back at Sol, what they didn't use is returned and anything beyond it is charged. A colony they call at sends word of a debt, so the stockpile can go below zero.
- **Sol** makes 18 frigate jumps a year in the Early era, 45 in the Middle and 170 in the Late, and starts with two years' worth. There is no limit to what it can store.
- **Rich belts:** a quarter of belts are rich in iridium. At least one lies within 3 jumps of Sol and two within 5. A survey finds them, and the map marks them with a hexagon.
- **Mines:** a colony founded on a rich belt itself mines it, 40% of what Sol makes as an outpost and 70% as a settlement. Unrest and a lack of supplies cut it. Cargo transports bring the iridium to Sol with the materials, and raiders can take it.
- **Who goes first:** the player puts cargo transports, warships with troop transports and tankers, settlers with envoys, and survey ships in order, for both fuels. Each place further down leaves another tenth of a full store (two years' worth) for those ahead. Cargo transports with an escort go as cargo transports, and one taking fuel to a stranded ship always goes first.
- **Warnings:** the staff warn when either will run out within a year at the rate of the last one.

### Surveying

- **Auto-explore:** a survey ship picks the unsurveyed system that is quickest to reach, favoring those near home. No two ships pick the same one. It comes home when nothing is left. Its reports stop the clock only for a good world, exotic resources, a Rush-era find or the end of the job.
- **Investigate:** a frigate can survey a system too. It takes 90 days, less 10 for each point of the best Exploration among the commanding officers there. It needs a commanding officer and still defends the system. Days already done count if it comes back without working on another system.

### Supply routes and convoys

- The player gives a cargo transport a route once, and it runs back and forth until told otherwise. Supplies go out and materials come back. One end must be Sol or a world at the Colony stage.
- A frigate can escort one or more cargo transports. They gather where the route starts and travel together. Sending the frigate elsewhere breaks up the convoy.
- A frigate on guard protects everything in one system. An escort protects only its convoy, but along the whole route.
- Raiders can rob a lone cargo transport while it crosses a system.

### Patrols and watch

- **Watch** is the average number of frigates in a system over a window of days, as raiders and rivals know it. Word reaches them a courier's crossing late.

| Era | Window | Lag |
| --- | --- | --- |
| Early | 400 days | 80 days |
| Middle | 180 days | 30 days |
| Late | 120 days | 3 days |

- **A patrol** covers two to four systems. The first stop is the nearest. After that the order is random on each circuit, with a stay of 20 to 40 days at each.
- It is planned on the order form: pick a star and add it, or right-click more stars, then send it from there. The form warns of treaties it would break. Any other order ends the patrol. Repairs pause it. If the lead ship is lost, the next takes the patrol over.
- A patrol reports only when something happens.
- "Show coverage" rings each system on the map by its watch.

### Formations

| Formation | Made of | Led by | In battle |
| --- | --- | --- | --- |
| Section | 2 frigates, or a lone one | Anyone | Nothing |
| Squadron | 3 to 6 frigates | A Captain or above | As good as 2 more points of skill |
| Group | 3 to 5 squadrons | A Commodore | As good as 4 more points |
| Fleet | 2 or more groups | A Commodore | Its groups' bonus |

- Without a leader of the right rank a formation still sails and fights as one, but gets no bonus. The bonus also needs at least three of the squadron in the fight.
- Orders go to the lead ship. It leads every unit it is in; any other unit is led by its most senior officer.
- **At Sol**, formations are put together, split and merged at once. The Groups tab has a card for each, and "+ Create group" makes a new one.
- **Elsewhere**, a frigate on its own can be sent to join another. It follows if the lead ship has moved on, and holds and reports if that ship is lost or going for repairs. It counts toward the bonus after 30 days.
- A fleet can be given a name.

### Posture

| Posture | What the frigate does |
| --- | --- |
| Peaceful | Doesn't fight for others or count as a guard |
| Defensive | Protects what is in its system; fights at long range |
| Aggressive | Also goes after raiders it shares a system with; closes in |

Another order says when to break off a battle: early (25% of the hulls lost), at half strength, or never.

**Hunting:** the frigate goes to the latest sighting of raiders, follows the trail and attacks whatever its posture. After 180 days without news it waits at Sol. Hunters don't chase raiders through a rival's own space.

### Standing orders

*Code: `standing_orders.gd`, `ui/standing_menu.gd`*

Routine the staff see to without asking, set under **Standing orders** at the top of the screen. At first they ask about everything. The choices belong to the game, are saved with it, and stay when the Admiral changes.

| When | Choices |
| --- | --- |
| A captain asks to come home for repairs | Ask me, or grant it |
| An officer's tour is over | Ask me, change officers on ships free at Sol, or call ships home for it too |

- **Who takes over:** whoever has waited ashore longest and has at least a Fair fit for the ship. Nobody is passed over that way, but the Admiral may know of someone better.
- **Called home:** frigates and survey ships on station, on patrol or exploring. They go back to it once the officers have changed, unless that would now break a treaty. Each needs someone ashore who suits it. Any other order ends the errand.
- **A frigate that is the only one** at its post, or at any stop of its patrol, is left to the player, unless the player allows it. Two corvettes count as a guard.
- **Always left to the player:** ships on escort or sent to take a system. For a change of officers, also ships in a squadron, hunting, investigating or facing a blockade.
- **Nothing happens unseen:** the log tells of each step, and a change of officers counts as news of officers. When the staff leave a ship to the player, the inbox says why.
- **What they never do:** give a new ship its first officer, promote, train, decorate or relieve anyone before the tour is over.

## 4. Officers

*Code: `officer.gd`, `roster.gd`*

Survey ships, frigates and colony ships need a commanding officer. Cargo transports, envoy ships, troop transports and tankers don't. Every officer has:

- **Skills** from 1 to 5: Tactics, Logistics, Diplomacy, Exploration and Leadership.
- **One to three traits:** Bold, Cautious, Humanitarian, Glory-seeker, By-the-book, Maverick, Ambitious or Political. Some stay hidden until they have served a year in command.
- **A rank:** Lieutenant Commander, Commander, Captain or Commodore.
- **A relationship** with the Admiral from 0 to 100, in five bands of 20: Hostile, Wary, Professional, Loyal and Devoted.
- **An age.** They retire at 60.

### Fit

| Ship | Main skill | Second skill |
| --- | --- | --- |
| Survey ship | Exploration | Leadership |
| Frigate | Tactics | Logistics |
| Colony ship | Leadership | Logistics |

Fit is 16 points for each point of skill (the main skill counts 70% and the second 30%), plus 3 for each rank, a little for relationship and up to 10 either way for each trait. It is Fair from 35, Good from 50 and Excellent from 65. The rating shown counts only the traits the player knows.

### Mishaps

Surveys and landings can go wrong. Frigates are tested in battle instead.

| In command | Risk |
| --- | --- |
| Excellent fit | 1% |
| Good fit | 3% |
| Fair fit | 8% |
| Poor fit | 20% |
| First officer | 35%, and two times in five the ship is lost |

- A failed survey sends the ship home for repairs. A hard landing costs a new colony half its settlers and supplies.
- **Without a commanding officer** a ship can still leave Sol under its first officer. Nobody can join it until it is back. If it is lost, that costs 10 Confidence at once, and officers left waiting resent it.
- A first officer who manages alone for two years takes command, with modest skills.

### The roster

- **Room:** one officer for each ship that needs one, plus a third as many again and one more, and never fewer than three spare.
- **Recruits:** three to five candidates a year. The fleet takes 2 at a Personnel share of 20%, one more for every 10 points above that, and 1 below 10%. At 30% or more, recruits have a point more in their specialty and officers wait 91 days longer before growing restless.
- **Changing command:** only while the ship is at Sol, or docked without orders at a forward shipyard.
- **Auto-assign** suggests who fits best.
- **Waiting:** an officer ashore is patient for a year. Ambitious and Glory-seeking ones wait 0.6 as long, By-the-book ones 1.5 times, and anyone who has taken a course 0.6. After that relationship falls 10 every 60 days. A Hostile officer resigns, after a warning.
- **Courses** at Sol take 182 days and raise one skill by 1. Each officer can take two at each rank. There is one place for every 10 points of Personnel share. There is no course in Diplomacy yet.
- **Leaving a course early:** the officer learns nothing. The course still counts as one of their two at that rank, but not toward promotion. Until it starts, the day after they are sent, dropping it costs nothing.
- **Learning in command:** the main skill the ship calls for, then the second. It takes 182 days to go from 1 to 2, a year from 2 to 3 and a year and a half (548 days) for each point after. Changing to a ship that teaches a different skill starts the count again. Every third battle adds a point of Tactics.
- **Promotion** needs two years in command and one course, both at the present rank, and a free post.

| Rank | Posts, by ships that need an officer |
| --- | --- |
| Commander | One for every two, rounded up |
| Captain | One for every four, rounded up |
| Commodore | One for every eight, rounded down |

- **Tours** last three years, with notice 182 days before the end. After that, relationship falls 3 every 60 days until the officer rotates or the ship is called home. Commodores are exempt. After two years on a ship, handing it over costs nothing.

| What changes a relationship | By |
| --- | --- |
| Promotion | +15 |
| Battle won / lost | +4 / −2 |
| A course | +3 |
| A mission done / a mishap | +2 / −5 |
| Relieved before two years | −12, and −2 with everyone else |
| Replaced before two years | −8 |
| Moved before two years | −4 |
| Passed over for a ship by someone who waited 90 days less | −5 |
| Ship laid up | −5 |
| Ship sent out without a commanding officer while they waited | −8 |
| A medal | +3 to +12: see [Medals](#medals) |

### Service records

*Code: `service_records.gd`, `ui/record_screen.gd`*

Every ship and officer has a service record, opened from their card. Names in one record open another.

- **On record:** battles, surveys, troop landings, convoys, envoy missions, and how the ship was lost or where it settled. An officer has what their ships did while they were in command. A ship also lists its commanding officers, and an officer their commands and courses.
- **When:** from the day HQ hears of it. A battle doesn't show until the player has seen the result.
- **A survey** by several frigates goes to the lead ship.
- **A convoy** counts when a frigate and its cargo transports reach the colony at the far end of a supply route, unless a blockade turns them back. The trip home doesn't count, nor do troop transports sailing with frigates.
- **A landing** counts for each transport whose troops attack a rival's colony, help take a lost one or help win one of ours back.
- **An envoy mission** counts for the ship that carried the envoy, and is a success only if it brings a treaty or peace.
- **Lost ships** keep their records. A game saved before there were any starts them on the day it is loaded, and the screen says so.

### Streamers

*Code: `streamers.gd`, `ui/ribbon.gd`*

A ship earns streamers for its flag by itself, once HQ has heard of what it did. They stay with the ship when its officer leaves, are never lost, and change nothing about how it sails or fights. The log tells of each one.

**Campaign streamers**, one for each war or operation a ship took part in, won or lost:

| Campaign | Who earns it |
| --- | --- |
| A war with a rival; a second war with the same one is another campaign | Ships that fought its warships, landed troops on its worlds, carried an envoy to it, or brought in a convoy within 3 jumps of its space while the war was on |
| The capture of a rival's colony, the liberation of one of ours, the occupation of a lost colony, the pacification of a colony in revolt | Every ship in the system when it happened |
| The siege of a rival's home | Frigates that fought there |

A war that goes on after a broken armistice is the same campaign.

**Achievement streamers** rise from bronze to silver to gold:

| Streamer | Counts | Bronze | Silver | Gold |
| --- | --- | --- | --- | --- |
| Combat | Battles won | 3 | 6 | 10 |
| Colony Defense | Battles won at our colonies | 2 | 3 | 5 |
| Exploration | Systems surveyed | 10 | 25 | 50 |
| Convoy | Convoys brought in, for the frigate and each cargo transport | 10 | 25 | 50 |
| Landing | Landings that held | 1 | 2 | 3 |
| Diplomatic Service | Treaties and peaces brought back | 1 | 2 | 3 |

- **The flag** is on the ship's service record, with the government's present emblem. Clicking a streamer tells when each grade was earned and who was in command. Below it is what the ship is working toward.
- **The fleet memorial**, opened from the end of the Fleet tab once a ship has been lost, lists every lost ship with its dates, its last commanding officer and its streamers. Colony ships that landed aren't in it.

### Medals

*Code: `awards.gd`, `ui/awards_screen.gd`, `ui/medal_bar.gd`*

The staff recommend officers for medals, with a citation. The Admiral approves, gives a greater or lesser one, or declines. A medal takes effect at once and never makes an officer better at the job.

| Medal | Recommended for | Relationship | Reputation |
| --- | --- | --- | --- |
| Commendation | Founding an outpost without a mishap; every 10th convoy; a part in winning at a colony or against a force as strong | +3 | 1 |
| Reconnaissance Medal | Every 10th system surveyed | +6 | 3 |
| Fleet Combat Medal | Leading a win against a force as strong or stronger; every 3rd win | +6 | 3 |
| Guardian's Cross | Leading a win at one of our colonies | +8 | 4 |
| Distinguished Command Medal | Leading 3 or more ships to a win against at least 70% of their strength | +10 | 5 |
| Medal of Valor | Winning with 30% of their ship's hull left or less, or losing the ship in a win | +12 | 8 |

- **Strength** is the hulls on each side as the battle began.
- **When:** at the end of each year, the best thing each officer did. The Medal of Valor is recommended at once and pauses the clock. The staff go by what HQ has heard, and wait until the player has seen how a battle ended.
- **Undecided** recommendations lapse after a year, which counts as turning them down.
- **Passed over:** an officer who was turned down resents it if, within a year, someone else is decorated for something the staff rated no higher. It costs half of what the medal would have been worth to them, traits included. Turning everyone down offends nobody, nor does giving a lesser medal. The screen warns of it either way. A new Admiral starts with a clean slate.
- **The dead** can be decorated. It goes on their record.
- **Inflation:** each medal of the same kind given in the past three years takes 15% off what the next is worth, down to a quarter.
- **Reputation** is the sum of an officer's medals: Noted, Respected from 5, Decorated from 12 and Celebrated from 25. When a better regarded officer is promoted first, those who have served longer don't mind.
- **A new Admiral** finds the medals on record. Relationships change as with any new Admiral: back to 50 after a removal, or down 20 after a retirement.

| Trait | How they take it |
| --- | --- |
| Ambitious | Half as much again. After a medal (not a commendation) they expect a promotion within two years. If they qualify, a post is free and they don't get it, relationship falls 5. |
| Glory-seeker | Twice as much. From a reputation of 3 they accept 5 points more losses before breaking off a battle. |
| Humanitarian | Half as much |
| By-the-book | Loses 3 whenever another officer gets a greater medal than the staff recommended |

**The council and the public**

- **An officer who fired first** on a rival: a medal within a year of the incident, for anything, counts as standing by them. It decides an incident still open, and undoes a reprimand or relief in the council's eyes: Hawks +3, Doves −5, and the act counts at the review. Nothing more comes of it if the Admiral stood by them already, or if a cover-up still holds.
- **Headlines:** a Distinguished Command Medal or Medal of Valor makes the news and adds 1 to public support.

### Unit citations

*Code: `awards.gd`*

A rare award to a ship, which keeps it whoever commands. At the end of a year the staff recommend a ship that in that year won 3 battles, beat a force at least a quarter stronger, or surveyed 7 systems. The Admiral approves or declines, and declining offends nobody. A lost ship can be cited.

- **The officer in command** at the time gains 3. A Humanitarian gains 6, for the crew's sake. An Ambitious officer or a Glory-seeker gains nothing.
- **A ship's reputation** adds 3 for each citation, 1 for each campaign streamer, and 1, 2 or 3 for each bronze, silver or gold one: Known from 1, Respected from 4, Renowned from 8 and Legendary from 14. Each citation given in the past three years takes 15% off what the next adds, down to a quarter.
- **Proud to serve:** an officer given such a ship for the first time gains 1, 2, 4 or 6. It never makes the ship fight better.

## 5. Colonies

*Code: `colony.gd`, `economy.gd`*

A colony ship lands by itself only on a livable world. The player can pick any other planet or belt in a surveyed system. Settlers won't land in a system a rival holds, or claims unless we are at war with it.

| Stage | People | Output | Feeds itself | Revenue | Notes |
| --- | --- | --- | --- | --- | --- |
| Outpost | From 500 | ×0.25 | No | 0 | Needs supplies |
| Settlement | From 2,000 | ×0.6 | 40% | 1.5 | Gets a name |
| Colony | From 100,000 | ×1 | Yes | 4 | Repair yard; a hub; can supply others |
| Core world | From 1 million | ×1.5 | Yes | 9 | A hub |

- **Growth** is fastest on a good world, 0.65 as fast on a marginal one and half as fast on a barren one. It halves out of reach. An outpost without supplies shrinks by half a year.
- **Resources:** strategic ones multiply output by 1.5 and exotic ones by 2.5.
- **Barren sites** can be mined from sealed habitats. They have room for at most 50,000 people, so they never reach the Colony stage and always need supplies.
- **Supplies:** one cargo transport load lasts an outpost 1,100 days in the Early era, 600 in the Middle and 200 in the Late.
- **Reach:** a colony more than 3 jumps from a hub (Sol or a world at the Colony stage) is out of reach. It grows restless and costs much more to hold.
- **Unrest** runs from 0 to 100. It moves toward a level set by reach and supplies, 30 points a year at most, and cuts output and revenue.
- **Names:** an outpost goes by its catalog number, or its Rush-era name. When it becomes a settlement its people name it, and the star takes the name too. No name is used twice.

### Forward shipyards

- One at each world of the Colony stage or above. It costs 12 from the money to build with, takes 365 days and adds 1 to the colony's upkeep.
- It builds frigates, cargo transports and envoy ships at 75% of Sol's speed for the same cost. Repairs there run at Sol's full speed whatever the condition at home.
- HQ can order ships there once word arrives that it is open.
- When it opens, the Industrialists gain 3 if the world has exotic resources. Within 3 jumps of a rival's space the Doves lose 2 and the rival is stirred.
- It is lost, with the ships being built there, if the colony is handed over or taken.

## 6. Home and the budget

*Code: `economy.gd`, `government.gd`*

### Condition

Home needs materials and room for its people, and both needs grow every year. The one that is worst met sets the condition, which moves one level a year.

| Condition | Needs met | Budget | Speed of Sol's yard | Points at the review |
| --- | --- | --- | --- | --- |
| Thriving | 115% or more | ×1.2 | 100% | +5 |
| Stable | 95% | ×1 | 100% | 0 |
| Strained | 80% | ×1 | 75% | −4 |
| Shortages | 60% | ×0.8 | 55% | −8 |
| Crisis | Less | ×0.65 | 40% | −15 |

- **Materials** are what arrives at Sol, averaged over two years. Home makes 23 itself and needs 20, growing 3% a year in the Early era, 5% in the Middle and 7% in the Late.
- **Room** comes from colonies: a tenth of a settlement's capacity, half of a colony's and all of a core world's. It starts to matter after 2.5 years.

### The year's money

- **Income:** home gives 20 a year in the Early era, 22 in the Middle and 23 in the Late, times 1.25 for the fleet's pay, times the condition. The colonies' revenue, the threat supplement and public support are added, and money already owed comes off. It is never less than 6. Unspent money is carried over, up to one year's budget.
- **The split:** the budget is divided among O&M, Personnel and Procurement.
  - *O&M* pays upkeep first, then repairs, torpedoes and bringing ships back. When it runs out, those stop until next year.
  - *Procurement* and savings pay for ships and shipyards.
  - *Personnel* works by its share: recruits, their quality and course places.
- **Holding a colony** costs 0.5 a year if it is a hub. Otherwise it is 0.5, plus 0.25 for each jump from the nearest hub and 0.75 more for each jump past the third.
- **A shortfall:** if upkeep can't be paid, the player lays up ships or asks the council to cover it. That costs 5 Confidence and 6 points at the review, and the money comes out of next year's budget.

### The annual readiness request

- With the fourth-quarter report the Admiral asks for a split in steps of 5%. O&M can't go below the year's upkeep and one step more.
- **What the council wants** is the average of its seats. Loyal and Devoted councillors back the Admiral's request instead.

| Faction | O&M | Personnel | Procurement |
| --- | --- | --- | --- |
| Hawks | 25% | 19% | 56% |
| Doves | 33% | 40% | 27% |
| Industrialists | 43% | 21% | 36% |

- **The answer** pulls the request toward what the council wants: all the way at Confidence 0, halfway at 50 and not at all at 100.
- **Evidence:** a raise backed by problems in the year's reports is pulled back only half as far. Damage, low torpedoes and stalled repairs back O&M; missing commanding officers back Personnel; too few frigates back Procurement. Reports count for nothing in a year when misreporting was found out.
- **When the council cuts** a share 10 points or more below the request, the failures it explains cost half at the next review: frigates lost in battle (O&M), losses and mishaps without a commanding officer (Personnel), and failed frigate and settlement mandates (Procurement).

## 7. The council

*Code: `government.gd`, `councillor.gd`, `mandate.gd`, `review.gd`*

Seven councillors: two Hawks, two Doves, two Industrialists and one more from whichever leads. Each has one trait, a relationship with the Admiral that starts at 50, and sometimes a pet project. The Admiral can brief one councillor a year, for +8.

| Trait | Effect on their score |
| --- | --- |
| Pragmatist | Relationship counts 30% as much |
| Hardliner | −8 for each failed mandate |
| Idealist | Their own faction's mandates count 3 times as much, not 1.5 |
| Corrupt | Relationship counts 1.5 times as much |
| Ambitious | +6 when Confidence is 60 or more, −6 when it is under 40 |

A mandate from their faction moves relationship +5 when met and −5 when failed. A finished pet project gives +15, or +25 with a Corrupt councillor. One ignored for more than three years costs 3 a year.

### Mandates

The council keeps two open while there are no colonies, three with one to three, and four after that. One is about living space whenever that is possible. A mandate is judged only on news that has reached HQ.

**Deadlines** fall at a yearly review and allow the estimated time plus 35%, or plus 10% on probation. The estimate includes years of saving for a ship or shipyard. None runs longer than four years, except founding a colony on a livable world.

| Mandate | Sponsor | Weight |
| --- | --- | --- |
| Exploration: survey systems, or a named one | Doves | 1 |
| Living space: found a colony on a livable world, or help one grow | Doves | 2 |
| Stability: restore calm at a colony | Doves | 2 |
| Stability: end an uprising | Hawks where the council gives orders, otherwise Doves | 2 |
| Diplomacy: get the envoy to a rival | Doves | 1.5 |
| Diplomacy: conclude a treaty or peace | Doves | 2 |
| Diplomacy: have an envoy ship | Doves | 1 |
| Resources: found a colony with exotic resources | Industrialists | 2 |
| Resources: bring materials home | Industrialists | 1.5 |
| Expansion: settle a named system | Industrialists | 2 |
| Security: put a frigate on guard | Hawks | 1 |
| Security: keep shipments safe from raiders | Hawks | 1.5 |
| Security: destroy a raider clan | Hawks | 2 |
| Security: retake a colony | Hawks | 2 |
| Conquest: take a rival's colony, in a war | Hawks | 2 |
| Prestige: have more frigates | Hawks | 1 |
| Prestige: assemble the fleet at Sol for a review | Hawks | 1 |
| Deterrence: keep a frigate near a threatened colony for 180 days | Hawks | 1 |
| Deterrence: show the flag in a claimed system for 60 days | Hawks | 1 |
| Deterrence: draw a red line and hold it | Hawks | 1.5 |
| Intelligence: watch a rival's space for 60 days | Hawks | 1 |
| Readiness: every frigate rated C3 or better in two reports in a row | Hawks | 1.5 |
| Training: keep a squadron together for 120 days | Hawks | 1.5 |
| Basing: build a forward shipyard | Hawks | 2 |
| Fuel: open a mine on a rich belt | Industrialists | 2 |
| Fuel: build a depot at or next to a named system | Hawks within 3 jumps of a rival's space, otherwise Industrialists | 1.5 |
| Fuel: hold a year's iridium in reserve | Industrialists | 1 |
| Lost colonies: take one, or win its people over | Hawks where the council gives orders, otherwise Doves | 2 |

- **Fleet review:** half the frigates, and at least two, must be in orbit at Sol on a day at least 180 days off. It is asked at most every second year, or every year under a Martial Hegemony.
- **Readiness:** asked only when a frigate was rated C4. Ships in a yard or laid up don't count. Misreporting found out fails it.
- **Training:** asks for a group of three squadrons once there are nine frigates.
- **Red line:** the line must be drawn within 60 days, around the colony nearest a rival and within 3 jumps of its space.
- **Basing:** asked while there are fewer than two shipyards.
- **A mine:** asked while there are fewer than three, once a survey has found a rich belt in reach. The colony must be on the belt itself. The council wants it most when iridium is short.
- **A depot:** asked while there are fewer than three, for the colony furthest from fuel, if that is two jumps or more. It must be open by the review, but needn't hold any fuel. If no place is left to build one, the mandate is withdrawn.
- **A reserve:** the goal is the iridium used in the past year, or what Sol makes in one if that is more. It is asked only when the stock is lower, and judged only at the review.
- **Taking a rival's colony:** the Hawks go up to two jumps further for a world whose system has a rich belt.
- A mandate is withdrawn, and doesn't count, when a rival claims the system or the colony is gone.

### Refusing a mandate

*Code: `refusals.gd`*

**Which orders.** Retake a colony, take a rival's colony, show the flag, guard a frontier, draw a red line, build a forward shipyard, open contact or sue for peace, end an uprising, and deal with a lost colony. An order to conclude a treaty comes only once talks have begun, so it can't be refused.

**When.** Within 60 days of the order, one a year, and before it is begun: no line drawn, no shipyard started, no ships sent to take or retake the colony, no envoy sailed, and at a lost colony no occupation ordered (Hawks) or no aid or offer sent (Doves).

**Who stands behind the Admiral.** The vote is certain, and shown on the button before it is pressed. A councillor backs the refusal if these add up to more than 0:

| What moves the vote | By |
| --- | --- |
| Their own faction gave the order | −0.8 |
| Hawk or Dove, and the other of the two gave it | +0.8 |
| Industrialist | −0.3 |
| Relationship Loyal or better / Wary or worse | +0.3 / −0.3 |
| Confidence at 100 / at 0 | +0.3 / −0.3 |
| Each refusal by this Admiral in the past three years | −0.3 |
| Refusing to make peace in a free state tired of war (section 10) | −0.3 |

| | Backed by a majority | Not backed |
| --- | --- | --- |
| The mandate | Withdrawn; it doesn't count | Fails at once, with no credit for progress |
| Confidence | — | −4, or −8 for refusing peace in an exhausted free state |
| The faction that gave the order | −4 | −8, instead of the −5 for a failure |
| The other of Hawks and Doves | +2 | +4 |
| The state | 3 away from the order | 3 away from the order |

"Away from the order" is toward Diplomacy for a Hawk order and toward Force for a Dove one. The council doesn't give the same kind of order again for two years. After a refused envoy that includes suing for peace.

### The yearly review

Each councillor scores the year from 0 to 100, and the average sets the grade.

- **The base** is the share of mandate weight that was met. A councillor counts their own faction's mandates 1.5 times. A failed mandate earns up to 40% of its weight for progress. Routine work counts as a mandate of weight 1.5 that is 70% met.
- **Relationship** adds up to 15 points either way.

| Grade | Score | Confidence |
| --- | --- | --- |
| A | 85 or more | +10 |
| B | 70 to 84 | +5 |
| C | 55 to 69 | 0 |
| D | 40 to 54 | −8 |
| F | Under 40 | −15 |

| Also counted | Points |
| --- | --- |
| The condition at home | See section 6 |
| Shipments lost to raiders | Up to −15, by the share lost |
| The council covered the fleet's upkeep | −6 |
| Raider clans destroyed | +6 each, up to +12 |
| Frigates lost in battle | −4 each, up to −12 |
| Ships lost without a commanding officer | −10 each, up to −20 |
| Other mishaps without one | −5 each, up to −15 |
| Readiness fixes delivered / not delivered | +2 each, up to +8 / −3 each, up to −12 |
| Misreported readiness found out | −5 each, up to −15 |

Hawks count misreporting double, Industrialists undelivered fixes double, and Doves lost ships 1.5 times. Dealings with rivals add their own points, given in the sections below.

### Conduct

*Code: `conduct.gd`*

The review also judges how the Admiral did the job. Each of the Admiral's own acts counts, with its weight in section 9, once the council has heard of it.

- **Force:** crushing an uprising, attacking to retake a colony, asking for a war the council approves, firing first, entering a rival's space, refusing to recognize a state, showing the flag, occupying a lost colony, taking a rival's colony. An officer who fired first counts only if the Admiral stands by them.
- **Diplomacy:** a treaty or peace, an armistice, a charter, recognizing a state, talks held, recognizing claims, and aid to a lost colony, a pact with one or its joining, and giving a world back.
- **Hawks** gain 1.5 points for each point of force and lose 1.5 for each point of diplomacy. **Doves** do the opposite. **Industrialists** don't count it. At most 15 points either way for each councillor.
- **Force that fails**, a battle lost or a colony not retaken, earns nothing from the Hawks.
- **Defying the council counts double:** force against a rival while a mandate for contact or a treaty with it is open, force against a colony the Doves want settled or a lost colony they want won over, or a charter where the Hawks want the port retaken.
- **What doesn't count:** wars the council started, votes, a year a treaty held, and treaty violations, which have points of their own.
- A new Admiral doesn't answer for the last one's conduct.

### Confidence and removal

- Confidence runs from 0 to 100 and starts at 50.
- **Probation** starts below 25.
- **Removal** follows at Confidence 0, or after two failing reviews (D or F) in a row on probation.
- After a removal the successor starts at 40, officers and councillors return to 50, and open mandates get another year.
- **Three removals in a row end the game:** the office is abolished, and the [epilogue](#22-the-term-and-the-epilogue) follows.
- **Retirement:** after five years in office, with Confidence at 50 or more, the Admiral can name a successor of Commander's rank or above who is at Sol. The new Admiral starts at 60, and officers think 20 points less of them than of the last. It ends a run of removals.
- A new Admiral's first review is never graded below C.

## 8. Readiness reports

*Code: `readiness.gd`*

The staff draft a report on days 91, 182 and 273, and with the annual review. If it waits for the Admiral, the clock stops until it is approved. A report never moves Confidence itself; what comes out later counts at the review.

| Area | C1 | C2 | C3 | C4 |
| --- | --- | --- | --- | --- |
| Personnel | Good or Excellent fit | Fair fit | Poor fit | First officer in command |
| Supply: torpedoes (frigates) | 6 to 8 salvos | 4 or 5 | 2 or 3 | 0 or 1 |
| Supply: fuel | Tank half full or more | A third | 2 crossings | Less |
| Equipment | Hull 90% or more | 70% or more | 50% or more, or a system out | Under 50% |
| Training | Main skill 4 or 5 | 3 | 2 | 1, or a first officer |

- Supply is the worse of torpedoes and fuel.
- A ship's rating is its worst area. In a yard or laid up it is C5. A rating is stale after 90 days and unknown after 180.
- **Formations** get the best rating that two-thirds of their ships meet, but at most one step better than the worst. Without a leader of the right rank they are no better than C2 in personnel.
- **Commanding officers rate their own ships**, colored by their traits. By-the-book ones are exact, Cautious ones a step worse in the weakest area, Bold ones and Glory-seekers a step better in equipment and supply, Political ones a step better while Confidence is under 50, and the rest within a step at random.
- **When an officer's own rating changes,** they say why. If the ship really changed, they give the cause, such as the battle or mishap that damaged it. If only their opinion did, they say that nothing has happened.
- **The draft** gives the worse of the two ratings, so approving it as written is never misreporting.
- **By exception.** The report opens with a count of the fleet and of what is new. It lists the ships below C2 or not heard from, those the staff and the commanding officer rate differently, and all problems. Every ship is one click away. Ships in a yard are only counted.
- **The staff file a quarterly report themselves** if nothing in it is new: no ship or formation has fallen below C2 since the last report, and every problem was on that one too. Each problem is so put to the Admiral once. It goes in as drafted, and is logged. The annual report always waits, as does one with a rival's treaty violations to report. "Every readiness report waits for me", under Alerts, turns this off.

**Problems and fixes.** The report lists ships that need repairs or torpedoes, stalled repairs, missing or undertrained commanding officers, colonies unguarded with raiders about, too few frigates, and trouble with fuel (below). The staff propose a fix for each, with its days and cost. The Admiral can commit to it by one of two later reports. The fix is judged on news that has reached HQ.

**Fuel problems:**

| Problem | The staff's fix | Backs |
| --- | --- | --- |
| A ship has too little fuel to leave | A cargo transport brings some | O&M |
| Frigates on guard three jumps or more from fuel; only the furthest post is listed | A depot there | Procurement |
| Sol's deuterium won't last a year | Settle a system with a giant, or send fewer ships out | O&M |
| Sol's iridium won't last a year | A mine at the nearest rich belt, or a survey for one | Procurement |

**Asking for funds.** One request a quarter, up to a quarter of the year's budget. It comes out of next year's budget and costs no Confidence. Each councillor votes for it if their lean is above 0:

| What moves the lean | By |
| --- | --- |
| Every request | +5 |
| Relationship | Half of the points above or below 50; three-quarters if Corrupt |
| Hawk | +15 |
| Dove, for an unguarded colony or a missing commanding officer | +10 |
| Industrialist | −5, and −4 for each point of cost |
| Hardliner | −5 |
| Each misreport found out in the past year | −10 |
| Each request granted this year | −3 |

**Misreporting.** The Admiral can raise a rating, overrule a commanding officer or leave a problem out. It is found out within 90 days if a ship reported C1 or C2 is lost or has to come home, if a problem left out leads to a loss or a failed mandate, or if an overruled officer tells the council. By-the-book officers always tell; others do once they are Wary or worse. Each discovery costs 3 relationship with every councillor, or 6 with a Hardliner. Overruling an officer costs 5 with them.

## 9. Regimes and drift

*Code: `regime_drift.gd`, `regime_rules.gd`, `council_voice.gd`*

The state has a hidden alignment from −100 (Force) to +100 (Diplomacy).

| Regime | Alignment | Starts at | Name | The Admiral's title |
| --- | --- | --- | --- | --- |
| Martial Hegemony | −100 to −60 | −80 | Terran Hegemony | Lord Admiral |
| Expansionist State | −59 to −20 | −40 | Terran Directorate | Marshal |
| Republic | −19 to +19 | 0 | Terran Republic | Admiral |
| Commonwealth | +20 to +59 | +40 | Terran Commonwealth | Fleet Coordinator |
| Concord | +60 to +100 | +80 | Terran Concord | Commissioner |

| Regime | Perks | Constraints |
| --- | --- | --- |
| Martial Hegemony | Frigates cost 25% less. Gains in credibility count 1.5 times. | The Doves never ask for contact. Probation starts below 30, and one failing review on it ends a command. Unrest never falls below 20. |
| Expansionist State | Frigates cost 10% less, repairs 25% less | Each treaty costs 4 Confidence and 3 more with the Hawks |
| Republic | None | None |
| Commonwealth | Colony revenue +15%, growth +20% | War on a rival that hasn't struck in the past year needs 5 votes |
| Concord | Delegations and talks take two-thirds as long; rivals are 20% readier to meet | The same 5 votes. Every war costs 5 Confidence, or 10 if the rival hadn't struck. Frigates take 25% longer to build. |

| Toward Force | By | Toward Diplomacy | By |
| --- | --- | --- | --- |
| Breaking a treaty | 10 | A treaty, or a peace | 6 |
| Taking a rival's colony | 10 | Giving it back in the peace | 5 |
| Occupying a lost colony | 8 | A lost colony joins | 6 |
| The council declares war | 8 | An armistice | 3 |
| Crushing an uprising | 8 | A charter for a colony | 3 |
| Attacking to retake a colony, without leave / with leave short of war | 8 / 4 | Recognizing a new state | 3 |
| Firing first on a rival | 6 | Talks held | 2 |
| Open war by our vote | 6 | | |
| Attacking a rival's home, once a war / a colony signed over by a beaten rival | 4 / 4 | | |
| A treaty violation | 3 | A year a treaty holds | 2 |
| Entering a rival's space | 2 | Recognizing a rival's claims | 2 |
| Refusing to recognize a new state | 2 | A war motion voted down, once a year | 2 |
| Showing the flag, once a year for each rival | 1 | A pact with a lost colony | 3 |
| | | The first aid to a lost colony | 2 |

- **Once a year** the review applies the year's drift, at most 25 either way.
- **Inertia:** a shift back toward the center counts for 1 − |alignment|/150 of itself, and never less than 0.3.
- **Refusing an order** moves it 3 away from that order (section 7). Failing a mandate moves nothing.
- **Crossing into a new regime** changes the government's name, the title, the emblem and the council's room, and moves one seat toward the Hawks or the Doves.
- **Warning:** a headline comes when the state is within 10 of the next regime.
- **Seats abolished:** past −40, one for each 10 points, down to one Hawk at −100. The Doves' go first. A faction without seats has no mandates. Seats come back as the state moves away.
- A state that starts away from the center has its council tilted to match.

**The council's voice** changes with the alignment. What it wants, how much and by when never change.

| Alignment | A mandate | Under the mandates |
| --- | --- | --- |
| Below −50 | You will survey 3 more systems | Failure will not be tolerated. |
| −50 to −10 | You are to survey 3 more systems | The council expects results. |
| −10 to +10 | Survey 3 more systems | Nothing |
| +10 to +50 | Please survey 3 more systems | The council is counting on you. |
| Above +50 | We ask that you survey 3 more systems | Thank you for all that you do. |

## 10. Public opinion and the news

*Code: `opinion.gd`, `weariness.gd`, `news.gd`*

Sol has two opinions, each from 0 to 100 and starting at 50: **support** for the fleet and **appetite** for a fight. They drift back 10 points a year.

- **What moves them:** each kind of headline has a fixed effect. A lost ship costs 4 support; an attack by a rival adds 6 appetite; peace takes 5 off it. The same news within 60 days counts about a third. A cover-up that comes out costs 5 support.
- **Where they settle:** support settles lower in hard times and higher when home thrives. War-weariness lowers both (below).
- **Votes:** appetite moves each councillor's vote on war, armistice and peace, by 0.1 at most under a Hegemony, 0.35 under a Republic and 0.75 under a Concord.
- **Budget:** in a Republic, Commonwealth or Concord, support moves the budget by up to 6% either way, reached at 80 and 20.
- **Polls** come every quarter and are off by up to 3 points. A Hegemony's own figure for support is never below 80, and it publishes none for appetite.

**Elections** come every four years in a Republic, Commonwealth or Concord. One seat at most moves to the faction the voters favor, if it leads by 8 points or more. Appetite favors the Hawks, a wish for peace and restless colonies the Doves, and hard times and loyal worlds the Industrialists. Each seat above two costs a faction 3 points. A report comes 90 days before.

**Statements:** journalists ask for one after a ship is lost, a raid, force used on a colony or a colony that leaves, at most every 90 days, and about raids once a year. The Admiral has 30 days, and silence costs nothing.

| Answer | Effect |
| --- | --- |
| Take responsibility | +5 support, −3 appetite, Doves +2, and −2 to −6 Confidence, most under a Hegemony |
| Defend the fleet | +2 support if it is 50 or more, otherwise −2; +3 appetite; Hawks +3, Doves −3 |

**Headlines** follow real events once word reaches Sol, two days later or more and at most one every four days. Within 10 of the center all are plain; past 70 all are slanted. Reports to the Admiral never are. A battle stays out of the news until the player has watched it.

### War-weariness

How tired Sol is of war, from 0 to 100, over all its wars together. It goes by what Sol has heard.

| A year | By |
| --- | --- |
| A limited war / open war, by the worst one | +6 / +12 |
| Each further war at the same time | Half as much again |
| Each colony cut off by a blockade | +10 |
| Home Strained / in Shortages / in Crisis, during a war | +2 / +5 / +8 |
| Upkeep above 75% of the budget, during a war | +4 |
| Peace with everyone | −15 |

| Once | By |
| --- | --- |
| A frigate lost to a rival at war | +2 |
| A colony lost to a blockade | +8 |
| A world taken from a rival, or its home beaten, once a war | −5 |
| A peace or a won war / an armistice or a lost war | −15 / −8 |

If the rival struck in the year before the war, or opened it up itself, the war's own rate is halved for a year from then.

**Everywhere,** appetite settles 0.3 lower for each point and support 0.2 lower. The rest depends on the regime, and starts at 40 and 70. Each stage ends 5 points lower than it starts.

| | Tired, from 40 | Exhausted, from 70 |
| --- | --- | --- |
| Republic, Commonwealth, Concord | Councillors lean 0.3 further against backing a refusal to make peace | Also: ships begun at Sol take 25% longer, and refusing to make peace without backing costs 8 Confidence, not 4 |
| Martial Hegemony, Expansionist State | Every colony's loyalty settles 5 lower | 10 lower instead. Half as many recruits a year, and at least 1. Frigates begun anywhere take 25% longer |

The Council screen shows it with the two strongest causes. A Hegemony publishes no figure, but the staff say when people are tired. Reports and headlines come with each stage, the forms for asking for war warn of it, and the epilogue mentions an exhausted Sol. It never forces a peace.

## 11. Loyalty, uprisings and independence

*Code: `separatism.gd`, `uprisings.gd`, `independence.gd`*

### Loyalty

Each colony has a loyalty to Sol from 0 to 100, separate from unrest. It moves 10 points a year toward 60, changed by:

| Cause | By |
| --- | --- |
| A frigate on guard, or troops at a world taken by force | +20 |
| Troops at any other colony | −10 |
| A say in the council | +15 |
| A lowered quota | +10 |
| A self-supporting world with neither | −10 |
| Out of reach, or cut off by a blockade | −25 each |
| Courted by a rival | −10 |
| No supplies | −35, or −21 at a settlement |
| Taken by force from people of the Rush, for ten years | −25 |
| Sol tired / exhausted by war, in a Hegemony or an Expansionist State | −5 / −10 |
| The regime | Hegemony −10, Expansionist −5, Commonwealth and Concord +3 |

An attack answered in time adds 5, one left unanswered takes 8, and a blockade broken adds 10. The panel shows it in words: Devoted from 70, Loyal from 45, Wavering from 25, and Disloyal below.

### Petitions and slowdowns

- **A petition** comes from a settlement or larger with loyalty under 40 and unrest of 25 or more, at most every two years. It asks for supplies, a guard, a lower quota or a say in the council.
- The Admiral has 90 days to answer. Supplies, or a guard for 60 days, must be delivered within a year of the answer arriving.
- **Loyalty:** granted or kept +15, refused −10, ignored −15, a broken promise −20.
- A lower quota means the colony sends home 30% less for good and costs 3 with the Industrialists. A say costs 3 with the Hawks.
- **A slowdown** halves what a colony ships. It starts when a colony below 45 loyalty is turned down, or below 25 without a petition waiting, and ends at 45. HQ learns why 60 days after it hears that less is coming.

### Uprisings

A colony rises after a slowdown of 180 days and a petition turned down, below 30 loyalty with unrest of 25 or more. Only one can be in revolt at a time. Supplies may go in, but nothing comes out, and its shipyard stops. The council gives a mandate worded to suit the state. It is met however the uprising ends, as long as the colony is still ours.

| Choice | How | Result |
| --- | --- | --- |
| Promise what it asked | Supplies, or a guard for 60 days | Ends it, +15 loyalty; other colonies with a grievance may petition at once |
| Offer a charter | An envoy ship or frigate from Sol, then 30 days of talks. Chance 30%, +2% for each point of loyalty, +15% for an envoy ship. | +25 loyalty and a say; it keeps half of what it makes for good. Hawks −4, Doves +4. |
| Close the port | Frigates in orbit for 60 days. The chance rises with loyalty, and 10% for each frigate after the first. | Gives in, −5 loyalty. Otherwise −10 and the days start again. |
| Use force | The first frigate there whose officer will fire | Ends it. 15% of its people die, loyalty falls to 5, and every other colony loses 12. Doves −8, Hawks +3. A guard there does nothing for loyalty for five years. |
| Let it go | Word by courier | The colony leaves and is recognized |

- **Refusing the mandate** works as for other orders (section 7).
- **Officers who won't fire:** 10%; Humanitarian +45%, Cautious +25%, guarded that colony for 180 days +25%, By-the-book or Bold −5%, Glory-seeker −10%. A first officer refuses 20% of the time. Nobody is asked twice.
- **Playing it down:** the council hears 10 days after the Admiral, who can first call it a small dispute. Then there is no mandate or headline, but each month people may talk: 6% under a Hegemony to 21% under a Concord, and half as much again once a frigate is sent. The first time brings rumors and the second the truth. It also comes out if the fleet uses force, an officer refuses or the colony leaves. It counts as a misreport. Telling the council first costs 2 Confidence.

### Independence

- A colony in revolt warns Sol below 20 loyalty. It leaves a year later if it is below 10. A fit frigate in orbit, or talks on a charter, holds it back.
- **Cost:** 8 Confidence, 10 points at the review, the Industrialists' goodwill by size, and 6 credibility. Colonies below 45 loyalty lose 5. Letting it go costs half the Confidence and points, and no credibility.
- **The new state** has one system, one warship and a defensive intention, and builds at half the usual pace. Frigates have 150 days to leave its space.
- **Recognition** is due in 90 days. Recognizing it gives Trust +20, Doves +4, Hawks −5. Refusing gives Trust −20, Hawks +3, Doves −4, and turns it hostile if the fleet ever used force there or closed its port. Silence is a refusal.
- **Courting:** an expansionist or opportunist rival within 3 jumps of a settlement below 25 loyalty starts with a 25% chance each quarter, unless a treaty is in force. A frigate on guard drives its agents out. A colony being courted when it leaves joins that rival.

## 12. Raiders and combat

*Code: `raider.gd`, `combat.gd`, `battle.gd`, `economy.gd`*

### Clans

- A clan has one to three ships at first. Every fourth robbery buys it another, up to four. Clans can join into a band of up to five. A big clan that robs too little loses its worst ship at the new year.
- **Danger follows wealth:** colonies draw one more clan for every 12 materials they make, up to six clans, at most one a year, and none for a year after a clan is destroyed.
- **Where they go:** a clan is put off by a system's watch divided by its own ships, at most 1. It picks among the rest, favoring the least watched, and sees what is really there when it arrives.
- **Fuel draws them:** depots with fuel in them, the way there of cargo transports carrying it, and iridium mines are twice as likely to be picked. Raiders take fuel and iridium like any cargo, and rob tankers too. Robbing fuel counts double toward the three robberies a year that hold a big clan together.
- **Facing frigates:** raiders leave where there are as many frigates as they have ships, and may attack a weaker guard. Frigates stand aside when there are more than three raider ships for each of them.
- Reports count the ships seen, and one count in four is off by one.
- Destroying a clan gives +4 Confidence and +5 with the Hawks.

### Demands

*Code: `demands.gd`*

A clan at a colony with too weak a guard makes a demand, leaves, and says when it will be back.

- **What they want:** iridium if the colony has any waiting, otherwise supplies from an outpost or settlement, or materials. It is a tenth of a full load of supplies, or of a year's output, and as much again for each of their ships.
- **When:** the Admiral has 60 days to answer once the news reaches Sol. They come back when an answer sent on the last day would arrive. In between, that clan robs nobody there.
- **How often:** a clan makes at most one demand a year, and a colony gets no new one for a year after the last was settled.

| Answer | What happens |
| --- | --- |
| Pay | They take it, and that clan leaves the system alone for a year. Hawks −3. Each payment in the last two years adds half as much again to the next demand anywhere, up to three times the usual. |
| Refuse | They take half of what the colony has, and it makes half as much for 90 days. Then they leave. |
| Bluff | They believe it 20% of the time, and up to 80% where they have seen as many frigates as they have ships. Each bluff called in the last two years takes off 20 points. Believed, they stay away for 180 days. If not, they take three quarters. |
| No answer | As a refusal, and then they make camp. |

- **A guard:** with as many frigates there as they have ships, they leave with nothing, whatever the answer was. A weaker guard may face them down or fight.
- **A camp** stops supplies and shipments, as a blockade does, and raises unrest. Every 90 days they take half of what the colony has. They leave after a year, when paid, or when enough frigates come, and then the colony gets back half of what they took.
- **Standing orders:** on a colony's card the player can tell it to ask, pay or refuse. The order goes by courier. A colony told to pay does so on the spot. One told to refuse still has the time before they return.
- **Small clans at first:** while there are fewer than three colonies and none is past an outpost, no clan grows beyond two ships.

### The reserve

*Code: `reserve.gd`*

Two old frigates, Veteran and Stalwart, lie in storage at Sol. In a crisis the council lends them to the Admiral.

- **A crisis,** as far as HQ knows: raiders that outnumber the guard have made a demand of a colony, are camped there or were seen there in the last 60 days, or a rival blockades one. The offer is a card among the mandates, and costs nothing to leave.
- **The price:** 5 Confidence now, or 4 out of next year's budget. Hawks +3. Doves −3, unless a colony is already blockaded or has a camp.
- **What comes:** both frigates, ready at Sol after 30 days, with 80% of a new one's hull. No yard can do better. The council pays their upkeep, but not repairs or torpedoes. They need commanding officers like any other.
- **Room to breathe:** open mandates that have nothing to do with the crisis get another year. Those about the colony in trouble don't, nor do those about raiders when raiders are the trouble.
- **Going back:** they are due after a year, with a reminder 90 days before. From then on the council orders them home, with any ships that sail under them, and they go into storage once they are free at Sol.
- **Again:** three years after the last call. One that is lost isn't replaced.
- They don't count toward a mandate for more frigates, and can't be laid up.

### Corvettes

*Code: `corvettes.gd`*

Small warships without a jump drive, which guard one colony.

- **Ordering:** two at a time, at a colony. Each costs 2 from the building funds and 0.5 a year once built. A colony berths four. None can be ordered for one that is blockaded.
- **Building:** 60 days, at the colony's own forward shipyard if it has one, or else at Sol.
- **Delivery from Sol:** by a cargo transport that supplies the colony from Sol, in place of its supplies, or by one at Sol without a route. They are lost if the cargo transport is. A blockade stops delivery.
- **Bringing them home:** a cargo transport without a route fetches up to two at a time. They wait at Sol, still costing upkeep, and go out again free as part of the next order.
- **Guarding:** raiders count each as half a frigate, both on the spot and in what they learn over months. Two that are fit to fight meet a mandate to guard the colony, and answer its petition for protection. Rivals take no notice of them.
- **In battle:** a hull of 5 and 2 salvos, with a raider's weapons and a skill of 2. They fight beside any frigates there. Alone, they fight defensively and withdraw at half hull. One below half hull keeps out of the fight. They don't fight rival warships.
- **Repairs:** at the colony, 180 days from a wreck to a full hull, and a salvo every 30 days. At Sol the hull takes 45 days. Upkeep pays for it. Nothing is repaired at a colony while it is blockaded or raiders are camped there.
- **Losses:** they are lost with their colony. Losing one costs no Confidence.
- They have no commanding officers, and don't count as frigates.

### Battles

A battle runs in rounds, at most 16. The player decides everything before it starts and can watch a replay when the report arrives.

- **Range:** a battle opens at long range. Each round the side that wins the maneuver moves it one step toward the range it wants. Raiders want medium range; frigates want long range, or close if aggressive. It can open again only once, by frigates with torpedoes left.

| Range | Weapon | To hit | Damage from a frigate | From a raider | Knocks out a system |
| --- | --- | --- | --- | --- | --- |
| Long | Torpedoes | Unless stopped by point defense | 1.5 | 2 | 15% |
| Medium | Railguns | 32% | 4 if critical (35%), otherwise 1 | 3.5 or 1 | 50% of critical hits |
| Close | Railguns | 75% | The same | The same | 50% of critical hits |
| Close | Point defense | 60% | 1.5 | 1 | 35% |

- **Ships:** a frigate has a hull of 10 and 8 salvos of 2 torpedoes. A raider has a hull of 6 and one torpedo.
- **Point defense** stops a torpedo 60% of the time, for two torpedoes a round. Ships cover each other.
- **Skill:** each point of Tactics above 2 adds 5% to hit with guns and 3% to stop torpedoes. A formation's bonus counts as skill.
- **Damage** costs firepower: 15% at half the hull. A drive knocked out makes escape 30 points harder.
- **Breaking off** works 35% of the time each round at close range and 60% farther out. Bold officers and Glory-seekers stay longer, Cautious ones leave earlier, and Mavericks and first officers are unpredictable.
- **Officers:** when a frigate is destroyed and the others win, its officer is rescued 60% of the time.
- **Before sending:** the order form shows the odds of winning and of losing a ship.

A lost frigate costs 5 Confidence with a commanding officer aboard and 10 without, and twice that after a refused request to come home.

### Repairs

- **Cost:** a full repair takes 30% of the ship's price and a third of its building time. Each system out adds work. A torpedo salvo costs 0.05.
- **Where:** the nearest yard, at Sol or a world at the Colony stage. Colony yards work at 60% speed. A ship without a commanding officer goes to Sol.
- **Asking to come home:** By-the-book officers ask at 75% of the hull, most at 50%, Bold ones and Glory-seekers at 35%, and first officers at random from 25% to 75%. They also ask when a system is out or the torpedoes are gone.
- **Refusing** costs 5 relationship, or 10 if By-the-book. After 45 days without an answer, beyond the courier's time, a ship may come home anyway: 3% a day, or 10% for a Maverick.
- Below 25% of its hull every ship comes home.
- Raiders heal slowly, and reports say when a clan looks damaged.

## 13. Rival states

*Code: `rival.gd`, `rivals.gd`, `credibility.gd`*

One to three rivals live four or five jumps from Sol where the map allows, four jumps apart, each with a home and one or two colonies. They start with two to four warships, and the strongest has at least four. They build about one every three years, up to ten.

### Intentions

| Intention | Provoked by | Deterred by | Climbs to |
| --- | --- | --- | --- |
| Expansionist | Our colonies within 2 jumps; empty systems to claim | Frigates within 2 jumps | Ultimatum |
| Opportunist | Unguarded colonies within 3 jumps; laid-up frigates | Frigates within 3 jumps | Border clashes |
| Defensive | Frigates within 2 jumps | Being left alone | Shadowing |
| Hostile | Always, and more with a colony to want | Frigates within 2 jumps | Ultimatum |

Rivals count frigates by watch. A colony with a watch below 0.25 is unguarded. Being fired on, refused or intruded on stirs any of them. Once a year a rival may change its intention.

### Values

Each rival holds two of Schwartz's ten values. Two that are four or five steps apart on his circle make a divided state, led by one of them at a time.

| Value | Effect, by about a quarter |
| --- | --- |
| Self-direction | Harder to read; changes course more often |
| Stimulation | More aggressive, steadier nerve; changes course more often |
| Hedonism | Fewer warships; tolerates fewer losses |
| Achievement | More warships |
| Power | More aggressive; more warships |
| Security | Less aggressive; keeps more at home |
| Conformity | Easier to read; changes course less often |
| Tradition | Longer grudges; changes course less often; claims systems with Rush-era names first |
| Benevolence | Less aggressive; tolerates fewer losses; longer grudges |
| Universalism | Less aggressive; fewer warships |

### The ladder

Each quarter a rival weighs what provokes it against what deters it, and may climb a step or step back.

1. **Probes:** a scout visits Sol or a colony within 5 jumps for 15 to 30 days.
2. **Claims:** it claims empty systems next to its space, at most one a quarter and three in all, or five for an expansionist. The chance is 35% for an expansionist, 15% defensive, 5% opportunist and 3% hostile.
3. **Shadowing:** two warships sit 60 to 120 days in one of our systems.
4. **Harassment:** two warships stop cargo transports on a lane within 3 jumps and impound their cargo. Frigates may face them down, or fight if the rules allow and they are not outnumbered.
5. **Border clashes:** 40% of the time it sends up to three warships after our frigates or an outpost near its border. A clash lasts three rounds at most. A raid takes up to 2 materials and adds 15 unrest.
6. **Ultimatum:** see section 16.

Losing two warships in a year, more or less by its values, makes it step back.

### Raids on shipyards

A hostile or opportunist rival at border clashes goes for a forward shipyard within 4 jumps half the time; an opportunist only for an unguarded one. A frigate on guard is fought instead. Otherwise work stops for 90 days and ships docked there lose 30% of their hull.

### Range and fuel

- **Range:** a rival's warships operate within 4 jumps of its own worlds, or 6 for a hostile rival at war. Nobody counts their fuel. Taking one of its worlds shortens its reach. The system panel says whose warships can reach a colony or depot.
- **What they go for:** among the places they could strike, a colony that refines deuterium or mines iridium counts as one jump nearer. That goes for clashes, blockades, war campaigns, and the colony a hostile rival wants.
- **Cargo transports filling depots** are stopped like any others, and tankers too.
- **Raids on depots:** a rival at border clashes goes for a depot with fuel in it half the time; an opportunist only for an unguarded one. A frigate on guard is fought instead. Otherwise the fuel burns, and nobody can refuel there for 90 days.
- **Rich belts:** of the systems it could claim, a rival takes those with a belt rich in iridium first. It doesn't favor those within 3 jumps of Sol.
- **In a war** the enemy's claims keep nobody out: settlers may land and depots may be built there, and the claim is gone. Under an armistice it holds again.
- **A world taken from a rival** also mines the rich belt in its system, if there is one.

### Credibility

Each rival has a read, from 0 to 100, of whether the Admiral will answer when pushed. It drifts 10% a year toward a level set by the regime: 60 for a Hegemony, 55, 50, 45, and 40 for a Concord. Every other rival takes half of each change.

| What happens | Change |
| --- | --- |
| Harassers faced down or beaten | +5 |
| A clash won / lost | +5 / +2 |
| Refusing an ultimatum | +8 |
| Holding a red line | +10 |
| Showing the flag | +1 for every 30 frigate-days, up to +3 a quarter |
| A stopped cargo transport unanswered | −3, up to −9 a quarter |
| A clash or raid unanswered | −5 |
| Asking for an armistice while ahead | −5 |
| Giving in to an ultimatum | −15 |
| Failing a red line | −25 |

- **An answer** means frigates in that system, or showing the flag in the rival's claims, within 90 days of HQ hearing.
- **Effect:** the chance of climbing is multiplied by 1.5 at 0 and 0.5 at 100; the chance of stepping back runs the other way. Below 30, a rival demands bigger or farther colonies.
- **Review:** only the Hawks count the year's change, up to 6 points.

**Red lines:** the Admiral can draw two at once, around colonies. A rival tests one in 10% of quarters if its credibility is 50 or more, otherwise in 25%. A crossing must be answered within 90 days, by fighting that rival or asking for war. Holding it gives +3 with the Hawks; failing costs them 5 and the Admiral 3 Confidence. Drawing one costs 2 with the Doves. Withdrawing one costs 5 credibility with every rival.

## 14. The threat assessment

*Code: `intel.gd`*

The Director of Fleet Intelligence drafts it in the fourth quarter, from what HQ has heard. For each rival it gives the fleet as a range, the intention, values, the year's activity, Trust, our resolve, a threat level and the gaps in what is known. Each estimate has a low, moderate or high confidence, and is wrong 35%, 15% or 5% of the time.

| Level | The rival will at most | Budget supplement |
| --- | --- | --- |
| Low | Probe | 0 |
| Moderate | Claim or shadow | 3% |
| Substantial | Harass shipping | 6% |
| Severe | Clash at the border | 10% |
| Critical | Issue an ultimatum | 15% |

- **Counting a fleet** takes a ship or outpost in or next to the rival's space.
- **The Director's slant** is hidden: even-handed, alarmist or complacent. A slanted one is a level off a third of the time.
- **Shading:** the Admiral can move each level one step before sending. Raising is found out half the time if the rival climbed no higher than the Director's level. Lowering is found out whenever it climbs past the level sent. It costs 6 points, twice that for Industrialists (raised) or Hawks (lowered).
- **The council's answer:** the supplements add up to 30% at most, and half below 40 Confidence. Each level above Low moves the council's split 2 points from Personnel to O&M and Procurement. The Hawks set a mandate to guard the frontier at Substantial or above, or to watch a rival whose fleet can't be counted.
- **Review:** frigates lost to a rival rated Severe or Critical count half.

**Money for intelligence:** each year the Admiral can pay for agents against one rival.

| Effort | Cost | Values come to light | Fleet counted each quarter | Courting found out each quarter | Bluff found out |
| --- | --- | --- | --- | --- | --- |
| None | 0 | ×1 | — | 30% | — |
| Modest | 1.5% of the budget | ×1.6 | 30% | 45% | 50% |
| Major | 3% | ×2.2 | 60% | 60% | 90% |

Agents also tip the Director toward the rival's true intention. When that rival demands a colony, they may find out whether it means it or is bluffing; what they say then is always right, and the ultimatum's card shows it. Hawks gain and Industrialists lose 1 point for a modest effort and 2 for a major one. Doves gain as much if there are talks or a treaty with that rival.

## 15. Rules of engagement

*Code: `rivals.gd`*

The council sets a policy toward each rival. It applies to every ship as soon as the council votes.

| Rules | What the fleet may do |
| --- | --- |
| Hold fire | Fire only when fired upon. Set during talks and under a treaty. |
| Defend | Fire on warships that threaten our ships or colonies. The usual rule. |
| Engage | Attack warships on sight, outside the rival's own systems. Set by a vote for war. |
| War | The same, and attack its home when ordered to. Set by open war (section 24). |

- **Motions:** the Hawks move for Engage after a clash or raid, and for Defend after a cargo transport is stopped under Hold fire. The Doves move for Hold fire after a breach that lost ships, and for Defend after half a year without fighting.
- **Unidentified ships:** foreign ships are first seen as unknown. Each day the fleet identifies them with a 12%, 20% or 30% chance by era, better with Tactics and half as well from an outpost alone. Scouts are easier.
- **Attacking:** frigates on the hunt or aggressive go after identified warships only at even odds or better.

**Breaking the rules.** A button on a frigate's card lets it fire on rival warships anyway.

| Outcome | Hawks | Doves | Industrialists | Confidence | Review |
| --- | --- | --- | --- | --- | --- |
| A clean win | +4 | −8 | −2 | −2 | −3 |
| In between | −2 | −8 | −2 | −3 | −4 |
| Ships lost | −4 | −8 | −4 | −6 | −8 |

**Incidents.** A Bold, Glory-seeking or Maverick officer on the hunt or aggressive may fire on unidentified ships that turn out to be a rival's: 2% a day for each of those traits, half again if aggressive. The Admiral has 60 days to choose.

| Choice | Hawks | Doves | Also |
| --- | --- | --- | --- |
| Stand by the officer | +3 | −5 | The rival is stirred; the officer +5 |
| Reprimand | −2 | +3 | The rival may step back (30%); the officer −8 |
| Relieve of command | −4 | +5 | The rival may step back (50%); the officer −12 |
| Report it as a raider fight | — | — | Found out half the time: 5 Confidence and 6 points at the review, twice for Doves |

A Bold officer or a Glory-seeker who is punished resigns 30% of the time.

**Showing the flag.** Frigates in a system a rival claims break no rule. Each one, up to two, provokes an expansionist, defensive or hostile rival and deters an opportunist. All but an opportunist may answer by harassing shipping, 70% of the time. The Doves lose 3 if there are talks or a treaty with that rival.

**Incursions.** A frigate in a system a rival holds, short of war, costs 10 Trust, 3 with the Doves and 2 Confidence, and stirs the rival. Under a treaty it is a violation.

**Foreign ships at Sol** alarm the Hawks: −1 for a rival's scout, −2 for a ship nobody names within 5 days, −3 for several and −4 for a rival's warships. A frigate on guard, a treaty or good Trust halves it, and is answer enough for a scout. Unknown ships and scouts alarm at most every 182 days.

## 16. Ultimatums, blockades and retaking

*Code: `rivals.gd`, `blockades.gd`, `retaking.gd`*

### Ultimatums

A rival at the top of its ladder issues one at most every two years. A hostile one demands the colony it wants. An expansionist demands a small colony within 2 jumps, or 3 if it mines iridium, that a forward shipyard within 3 jumps be dismantled, or that frigates keep out of systems within 2 jumps for a year. The Admiral has 90 days, and silence is a refusal.

| Answer | Confidence | Review | Hawks | Doves | Industrialists |
| --- | --- | --- | --- | --- | --- |
| Hand over the colony | −8 | −10 | −8 | +3 | −2 to −8, by size |
| The same, when the staff say the fleet can't win | — | — | −8 | +3 | −2 to −8, by size |
| Dismantle the shipyard | −6 | −7 | −6 | +3 | −2 |
| Keep away | −4 | −5 | −5 | +3 | — |
| Refuse | — | — | +4 | −4 | — |

- **After giving in** the rival climbs no higher than claims for four years. Frigates have 60 days to leave the zone, and one found there later voids the deal. No shipyard may be built at a dismantled site for four years.
- **After a refusal** it looks for a fight every quarter for two years, with one more warship.

### Blockades

In the two years after a colony is refused, a hostile or expansionist rival at border clashes may blockade it. All of these must hold:

- It meant it: 95% for a hostile rival and 80% for an expansionist, 25 points less if credibility is 50 or more. It decides this when it issues the ultimatum.
- It can send two or three warships and keep 30% at home.
- It hasn't seen as many frigates there as it would send.
- No red line holds it back, and the colony isn't a core world.

**While it lasts** nothing gets in or out, the colony stops growing and unrest rises 5 a month. Couriers still get through.

**Time to relieve it:** 90 days for an outpost, 120 for a settlement and 180 for a colony, plus twice the courier's time. The warships fire on frigates that arrive, with no limit of rounds. Driving them off ends the blockade, and the rival steps down to claims. A treaty, ceasefire or armistice also ends it.

**If time runs out** the rival takes the colony, and its people live under occupation.

| Outcome | Confidence | Review | Hawks | Doves | Industrialists |
| --- | --- | --- | --- | --- | --- |
| Broken | +4 | +6 | +5 | 0 | +4 |
| Taken after a fight | −4 | −5 | −2 | −2 | −2 to −6, by size |
| Taken without one | −10 | −12 | −10 | −2 | −2 to −6, by size |

The Industrialists also lose 2 at the news and 1 for each month, up to 4.

### Retaking a colony

Only a colony taken by force can be won back.

- **Leave to attack** comes with a war, with a Hawk mandate in the two years after the loss, or from a vote the Admiral asks for, held 30 days later and at most once a year. It lasts a year. A treaty, ceasefire or armistice cancels it.
- **The garrison** is one warship, or two at a colony. "Retake" shows the odds. Frigates that stay fight again every 10 days.
- **Holding:** at least one frigate must stay 30, 60 or 90 days by the colony's size, and at least 10 days longer than the rival needs to answer. With troops there, each day counts double, but the wait for the rival's answer stays.
- **The counterattack:** the rival tries once, with up to three warships. If it beats the frigates, troops hold the colony alone for 90 days, once.
- **What comes back:** 80% of its people, less 10 points a year and at least 40%; loyalty 60, less 10 a year after the first and at least 30; 60 days of supplies; no shipyard. The rival can't demand it for two years.

| Outcome | Confidence | Review | Hawks | Doves | Industrialists |
| --- | --- | --- | --- | --- | --- |
| Retaken | +6 | +10 | +6 | 0 | +2, +4 or +6, by size |
| Beaten off | −3 | −4 | −2 | −3 | 0 |
| Leave not used within the year | −3 | −4 | −5 | +1 | −1 |
| Leave granted | — | — | — | −3 | — |
| Attacked without leave | −8 | −8 | +2 | −8 | −2 |

Attacking without leave costs 0.4 as much Confidence and points under a Hegemony, 0.7 under an Expansionist State, 1.25 times under a Commonwealth and 1.5 times under a Concord.

## 17. War, peace and armistice

*Code: `war.gd`, `diplomacy.gd`*

### The vote for war

Each quarter the Hawks may move for war if they have a reason from the past year: an envoy killed, frigates lost, a blockade, a raid, or a refused ultimatum followed by a clash. They wait a year between motions against a rival, and two after one fails. The Admiral can also ask for war.

- **The estimate:** the staff compare our frigates with the rival's warships. Two to one can win, 1.25 can win at a heavy cost, 0.75 is doubtful, and less cannot win. The Admiral has 30 days to shade it a step, enter a dissent or send it.
- **Each councillor leans:**

| | By |
| --- | --- |
| Hawk / Dove / Industrialist | +0.8 / −0.8 / −0.3 (+0.3 if the rival harassed or blockaded shipping in the past year) |
| Hawks, while Sol's iridium won't last a year and the rival holds a rich belt we know of | +0.3 |
| Each threat level sent above or below Moderate | ±0.25 |
| The outlook, from cannot win to can win | −0.8, −0.4, +0.2, +0.6 |
| Confidence at 100 or 0 | ±0.3 |
| The Admiral's dissent | −0.8 if Loyal or better, otherwise −0.3 |
| The public's appetite | See section 10 |

- **If it passes** the rules become Engage and any treaty ends. Hawks +4, Doves −3. A dissent costs 6 with the Hawks.
- **At each review** a war went badly if at least two frigates were lost and more than the warships sunk. After a dissent, frigates lost in a war that went badly count half. An estimate that proves wrong is found out half the time, for 6 points, twice that for Doves (rosier) or Hawks (grimmer).

After half a year, a second vote can turn it into open war: see section 24.

### Peace

Once a war is half a year old, and at most once a year, the Doves move to sue for peace. Losses, harassed shipping, raids, a quiet half-year and each year of war lean the council toward it. Holding a world taken from the rival leans it further toward peace, and lets the council ask at once. Victories, a hostile rival and a refused ultimatum lean it away. While Sol's iridium won't last a year, Hawks lean 0.6 toward peace if we hold a world taken from the rival that mines it. If the vote passes, the council sends an envoy, and a ceasefire holds during the talks.

**The terms** follow how the war went: the rival's warships sunk less the frigates lost, plus 2 for each world taken from it, from −3 to 3. At −2 or worse the rival takes a colony, which costs 6 Confidence, 10 points at the review and 6 with the Hawks. The council sets the terms, not the Admiral. Section 23 covers worlds taken in the war.

### A rival offers peace

*Code: `overtures.gd`*

A rival tires of its war with us. What it has lost of its resolve runs from 0 to 100, and goes by what really happened, except that our frigates count once Sol hears.

| | By |
| --- | --- |
| Each year of a limited war / open war | +8 / +12 |
| Each warship sunk | +6 |
| Each world we hold of its own; taken off again if it gets one back | +15 |
| Each month a fleet keeps its yards closed | +5 |
| Each colony it takes from us / frigate of ours it destroys | −8 / −2 |
| The end of a war, then each year without one | Half of it, then −15 |

- **From 40, tiring:** it starts no blockade in a limited war, and builds a quarter fewer warships.
- **At its breaking point,** it offers peace: 50 for a defensive or opportunist rival, 60 for an expansionist, 70 for a hostile one. One that turned hostile over a world it lost goes by what it was before.
- **Never** in a war's first year, when it is two or more frigates ahead (a world counts as two), while a fleet holds the orbit of its home, or while talks or an armistice are under way.

**The offer:** each side keeps what it holds. If we are two or more ahead, it adds payments of 4 a year for three years. The shooting stops at once. The council votes 30 days after the news arrives. The Admiral advises on the Council screen, for one vote, or two from 60 Confidence. This is no mandate, so it can't be refused, and the council can accept against that advice.

Each councillor leans as in a vote to sue for peace, 0.3 further toward yes, and 0.3 more if payments come with it. Worlds we took are kept or given back as the council votes (section 23), and colonies the rival took stay with it.

| | Accepted | Turned down |
| --- | --- | --- |
| The state | 6 toward Diplomacy | 3 toward Force, if the Admiral advised it |
| Hawks / Doves | −2 / +4 | +2 / −5 |
| Sol's weariness | −15 | +5 |
| The rival | Climbs no higher than claims for two years | Wins back 20 of its resolve, and doesn't ask again for a year |

Advice the council follows counts in Conduct.

The Council screen gives the staff's word for each rival at war: holding firm, tiring from 40, or close to asking from 50. They go by what Sol has heard, and don't count closed yards. With agents there, they know how it really is, and "close" is within 10 of its breaking point. The epilogue names a rival that was that close when the term ended.

### Armistice

The Admiral can ask for one once a war is half a year old, and again every 180 days. The council votes 30 days later.

| The fleet is | Hawks | Doves |
| --- | --- | --- |
| Ahead | −6 | +1 |
| Even | −3 | +3 |
| Behind | −1 | +3 |

Hawks lose 3 more after a dissent against the war. Doves give 2 less after a rosier estimate for it.

- **Carrying it:** a frigate must reach a system next to the rival's space within 180 days.
- **The answer** comes at once: 40%, plus 15% for each warship sunk beyond frigates lost and 10% for each year of war, times Trust, and times 0.6 if hostile.
- **In force:** the war ends, the rules return to Defend and the rival climbs no higher than shadowing. A clash in the first year ends it, and the war resumes. Each year it holds adds 4 Trust.

## 18. Envoys and treaties

*Code: `diplomacy.gd`*

### The mission

After the threat assessment the Doves may ask to open contact with the worst rival. The Admiral can also propose an envoy (below). The council appoints an envoy with a Diplomacy skill from 1 to 5 and one trait. One goes at a time. The Admiral gets them to the border system and back.

| Trait | At the table | Escort they accept, besides their own ship |
| --- | --- | --- |
| Professional | Takes what is on offer | 2 frigates |
| Idealist | Gives away more | None |
| Hard bargainer | Concedes little; walks out more often | 3 |
| Vain | Complains if sent on a cargo transport | 2 |
| Timid | Settles fast; leaves at the first sign of the rival's warships | 2 |

| Carried by | Chance the rival meets | If attacked |
| --- | --- | --- |
| Envoy ship | ×1.3 | Escapes 60% of the time |
| Cargo transport | ×1 | Escapes 35% |
| Frigate | ×0.7 | Fights |

- Too many escorts, or one set to fight, makes the envoy complain: 4 with the Doves, and worse odds of a meeting and a treaty.
- **At the border** the rival may answer every 10 days. The envoy waits a few months, or 40 days if Timid.

| Rival | Meets | Refuses | Attacks | Then signs a treaty |
| --- | --- | --- | --- | --- |
| Expansionist | 25% | 20% | 2% | 40% |
| Opportunist | 20% | 15% | 5% | 35% |
| Defensive | 35% | 20% | Never | 60% |
| Hostile | 10% | 20% | 6% | 20% |

Skill, Trust, values, the step on the ladder and the escort change these. A weak escort invites attack; a strong one makes a defensive rival refuse.

- **Talks:** a delegation comes in 20 to 60 days and talks last 30 to 90. The envoy's ship must stay, or the mission fails through the fleet's fault. Talks that fail for other reasons don't count against the Admiral.
- **A dissent** before the envoy sails costs 6 with the Doves and halves the blame if the mission goes wrong. It is only for missions the council asked for.

### An envoy the Admiral proposes

The Admiral can send an envoy to a rival with no treaty and no war, if no other envoy is out and none has been appointed for that rival in the past year. The council's vote is certain and shown on the button. A councillor agrees if these add up to more than 0:

| What moves the vote | By |
| --- | --- |
| Dove / Hawk / Industrialist | +0.8 / −0.8 / +0.2 |
| Relationship Loyal or better / Wary or worse | +0.3 / −0.3 |
| Confidence at 100 / at 0 | +0.3 / −0.3 |
| The rival clashed with us, raided or blockaded a colony or killed an envoy in the past year | −0.4 |

- **If a majority agrees,** the mission runs as any other, but it isn't a mandate. If it comes to nothing, or hasn't sailed in 180 days, it costs 3 points at the review.
- **If not, it goes in secret.** A Martial Hegemony never agrees. The council learns of it when it hears that talks have begun, or that the envoy was killed. That costs Hawks −6 and Doves +2, and Confidence: 4 in a Republic, 6 under a Hegemony, 5 under an Expansionist State, 2.8 under a Commonwealth and 1.6 under a Concord.
- **A secret treaty needs a vote,** by the same leans and +0.4. If it fails the treaty is void, a claim given up under it returns, and the rival loses 10 Trust.

### Treaties

The council ratifies whatever is signed, except by an envoy sent in secret. A treaty gives +3 Confidence, Doves +6 and Hawks −2. It holds the rival at claims and sets the rules to Hold fire. Its terms may be:

- **Demilitarized systems:** no warships in the border system or the rival's claims.
- **A frigate cap:** one or two within 2 jumps of the rival's space.
- **Withdrawal** from a claim.
- **Recognized claims:** ours for the rival, and up to two empty systems the rival leaves to us.
- **Iridium trade:** a side with a rich belt sells to one without. Each year a fifth of what Sol makes changes hands for 5% of the materials home needs, a quarter at a time. If the rival has none and we have a mine, we are the ones who sell. If Sol can't send its share, neither side sends anything that quarter.
- **Refueling rights:** our ships may fill up at the rival's nearest system, frigates too: it breaks no rule, and one there doesn't count toward a frigate cap. In return its merchants take a tenth of the deuterium Sol refines.

Trade comes up in half of all treaties where one side has iridium to sell, and refueling rights in 40%. Both are 20 points likelier with an Idealist envoy or Trust of 60 or more, and less likely after a war that went badly. When the council ratifies them, Doves gain 1 for each and Industrialists 3 for the trade.

**The fleet's side.** Frigates have as long as an order takes to arrive and a ship to leave, plus 30 days. A violation costs 3 Confidence, 4 with the Doves and 15 Trust. The second one ends the treaty. The order form warns before an order that would break a term.

**The rival's side.** Each month it may start a breach that lasts 30 to 90 days: warships in the zone, a buildup next to it, unmarked ships stopping cargo transports, a claim on a system it left to us, or a stop to the iridium trade and refueling rights. Everyone hears of that last one, and a protest ends it. Ships in or next to the place may see it, and some sightings are false. Reported sightings go to the council with the next quarterly report:

| Decision | Effect |
| --- | --- |
| Take no action | A real cheat breaks it twice as often for a year |
| Protest | A real breach stops, and it cheats a third as often for a year |
| Suspend | The treaty ends for good. Hawks +3, Doves −3. |

If the council acted on false sightings, half the time it comes out: 4 with the Doves and 3 Confidence, or 5 after a suspension.

| At the review | Points |
| --- | --- |
| Envoy killed | −15, twice for Doves |
| Envoy attacked but escaped | −5 |
| A violation by the fleet | −8, twice for Doves |
| A treaty that held all year | +4 |

### Trust

Each rival has a hidden Trust from 0 to 100: how far it believes we act in good faith. It starts between 25 and 60 by its values. Gains are capped at 15 a year.

| What happens | Change |
| --- | --- |
| A treaty signed | +10 |
| A year it holds | +8 |
| Complying after a protest | +3 |
| A protest over false sightings | −10 |
| An incursion | −10 |
| A violation | −15 |
| Suspending a treaty, or over false sightings | −15 / −30 |
| Firing first | −20 |

The chance of a meeting and of a treaty is multiplied by 0.5 plus Trust/100, and the chance of cheating by 1.5 minus Trust/100. At 60 or more a treaty gains a term. Below 30 the rival climbs its ladder faster, and above 70 more slowly.

## 19. The interface

*Code: `ui/`*

- **The title screen** opens the game: Continue (the newest save), New game, Load, Settings and Quit. During a game, Menu or Esc on the sector map opens it again with the clock stopped, and it can also save or go back to the game. Starting another game, loading and quitting ask first if this one isn't saved. Behind it the sector turns, with couriers leaving Sol for the stars, over a dim painting of an admiral before the high command. There are two paintings, and they take turns. Every few seconds an orange reticle closes on a star, as if it were raided, and when the raid is over an orange courier takes the news to Sol. This is only for show, and stops while a new game is being set up.
- **Maps:** a sector map and a system view. Zooming in on a star, or double-clicking it, opens its system. Contacts show how old the news of them is.
- **Side panel tabs:** Fleet, Colonies, Surveys, Officers and Groups. Fleet, Colonies, Surveys and Officers can be grouped and sorted, and the choices are kept. Double-clicking a card finds it on the map.
- **News over the map:** up to four lines at the top left, each for 7 seconds. What stopped the clock is outlined and stays until it runs again, unless it opened a screen of its own. Clicking a line goes to what it is about.
- **The mandates strip**, at the top right of the map, shows Confidence and the way to the council, battles, readiness, budget and threats. It opens to show the mandates, which are closed at first.
- **The inbox** hangs below it and lists everything that needs the player, most pressing first. Red is urgent, amber can wait, and white is idle ships and offers. What only needs patience, such as an envoy's mission or an election campaign, comes last under "Under way" and isn't counted. A decision opens in place, with its choices. A new one opens the inbox by itself, which folds again once it is made. Every decision has the same card: the deadline and what silence means, how old the news is, what happened, and the choices. Under each choice are the factions that approve (▲) or object (▼), with two arrows for 5 points or more, and what it costs. Only factions with a seat are named. A deadline within 30 days turns amber. The bar turns small and gray once the player has looked, unless something is urgent. Only one of the inbox and the mandates is open at a time.
- **The Chief of Staff** heads the open inbox, with a portrait. They recommend an answer to the open decision and give their main reason, and that answer's button is outlined. "The other side" shows what speaks for every other answer. If no decision is open they say how much is urgent.
  - *Code: `sim/chief_of_staff.gd`, `ui/chief_strip.gd`.* The staff weigh arguments, each with a weight and a slant from hard (−1) to gentle (+1). What an argument counts for is its weight × (1 + 0.8 × slant × alignment ÷ 100), so in a Republic each counts in full, and under a strong Hegemony or Concord the ones that don't suit the state count for about a third. The answer with the highest total is recommended.
  - Every argument is true as far as headquarters knows, and uses nothing headquarters doesn't know. Past 35 toward either end the tone changes too. Nothing in the game says that the advice leans.
  - They have no advice on envoys, flags of truce, elections, or on what to tell the council about an uprising.
  - They are appointed for the whole game, aren't an officer from the roster, and stay when the Admiral changes.
- **The first steps** *(`ui/first_steps.gd`, `ui/tour_card.gd`)*: in a new game the Chief of Staff can show the player how to survey, settle and supply a first colony. It is a box on the new game page, ticked until the player has been through it all or ended it once. They also explain six things once each, the first time they come up *(`ui/first_times.gd`)*: mandates, while the first survey ship is away; commanding officers, when a ship at Sol has none; recruits, from Day 30, when nobody is waiting for a ship; the yearly review, 60 days before the first; tours, when the first one ends, unless standing orders see to them; and careers, when someone could be promoted or take a course. “Understood” puts one away, and “I know the way” ends the steps and the explanations. In the first year most of them wait until the steps leave the player nothing to do. They never stop the clock. They speak at the lower left of the map, where the hint about the mouse and keys otherwise is, and step aside while the inbox is open, or the mandates if there isn't room for both.
  - "Show me" selects the ship and the star and points out the order form, but the player gives the order.
  - Each lesson follows from what HQ knows. So it skips what is already done, gives the real dates, and goes back if a ship is lost. If a ship is missing, it says to build one. It only suggests worlds where settlers would land: not one where people of the Rush live, a rival's, or one a treaty rules out. The inbox counts worlds the same way, except for treaties.
  - It ends once a cargo transport has orders to supply a colony, or with "I know the way". A saved game keeps it.
- **Screens:** the council and its reviews, the epilogue, readiness report, budget (this year, ships by year, and a build plan), threat assessment, personnel and battle replays. The last 20 battles can be watched again.
- **Personnel**, opened from the Officers tab, grows with the window past 1080p. It has a board above a table of officers and timelines of officers and ships. Officers are dragged between three columns: ashore (those waiting at Sol, and this year's recruits), the ships that need an officer, and The Academy with a box for each skill. Dropping a recruit on a ship or course recruits them too. While one is dragged, places that can take them light up, with their fit for each ship and what each course would teach. The game asks first when someone will resent the move or a course is lost. Officers can't be moved while their ship is away or has orders.
- **The order form** stays at the foot of the right-hand panel, whatever the facts about the system take up. It names the ship, its commanding officer and the destination, and has every button that sends the ship somewhere. It shows when the ship arrives, when HQ hears of it, the fuel, and the odds or the risk; the legs of the trip unfold. It warns of missing commanding officers, tours that are over or soon will be, broken treaties and long odds. The Admiral may send the ship anyway.
- **Log:** filters for battles, rivals, council, colonies, fleet and news. It keeps 1,000 entries and shows the newest 300 that match. A battle's result stays hidden until the player has seen it.
- **The console** takes its color from the state's exact alignment, as do portraits and council rooms. Maps, contacts and warnings keep theirs. The room and the government's emblem change with the regime.
- **Text size:** 100%, 125% or 150%, in the settings. The whole interface grows with it, but never beyond what the window has room for. Screens that fill the window, such as the council, stop growing sooner.
- **Typefaces:** seven choices in the settings. Workbench titles is the default.
- **Sound:** a pad, a click, a chime for reports, an alert for new decisions and a grave tone for battles and ultimatums. The pad and the rest have separate volumes in the settings, and everything can be muted.

Every key below can be changed in the settings. Two actions trade keys if one takes the other's. Esc always goes back, even if another key does too.

| Key at first | What it does |
| --- | --- |
| Space | Pauses, or carries on at the last speed |
| 1, 2, 3 | 1, 7 or 30 days a second |
| Tab, Shift+Tab | Next or previous ship waiting for orders |
| F | Search by name |
| M | Opens or folds the mandates |
| I | Opens or folds the inbox |
| F5 / F9 | Quick save / back to the quick save |
| Esc | Closes a screen, leaves the system view, or opens the menu |

| Mouse, on the maps | What it does |
| --- | --- |
| Drag | Turns the map |
| Shift and drag | Moves it |
| Wheel | Zooms |
| Click | Selects a star or a planet |
| Double-click a star | Opens its system |
| Right-click a star | Sends the selected ship there |

The keys wait while a screen is open or the player is typing.

**Saving:** games are saved by name. The game also saves itself at the start of each year and keeps the last three. Loading brings back everything, luck included. The game asks before dropping one that isn't saved.

## 20. How it is built

| Part | Choice |
| --- | --- |
| Engine | Godot 4.8, as a Windows desktop app; single-player |
| Language | GDScript with type annotations |
| Rules | `sim/`: plain classes with no screen code and seeded random numbers |
| Screens | `ui/`: 2D drawing and a theme built in code |
| Saves | The whole simulation state as a compressed file of plain values, so a file from somebody else can't run anything |
| Tests | `tests/run_tests.gd` |
| Balance games | `tools/balance.gd` |

**Architecture rule:** the simulation runs on its own in fixed steps of a sixteenth of a day. The interface only reads its state and sends orders. Drawing code never contains game rules.

In tests and balance games luck is fixed, so the same seed and orders always give the same result.

## 21. Lost colonies

*Code: `lost_colonies.gd`*

People of the Rush, cut off when their funding failed. They have no jump ships, no warships and no way to call for help. A sector has 2 in the Early era, 3 in the Middle and 4 in the Late, each on a livable world with a Rush-era name.

- **Finding one:** a survey, a frigate that investigates, or a colony ship that meets them. The nearest is 2 or 3 jumps from Sol where the map allows. If it is within reach, one of the council's first orders to explore is about it.
- **Until it is ours** no settlers land there and no rival claims it.
- **Size:** 2,000 to 20,000 people in the Early era, up to 100,000 in the Middle and 300,000 in the Late. From 100,000 it is a colony, below that a settlement.
- **Goodwill** toward Sol runs from 0 to 100. HQ knows it as last heard.

| Their story | Goodwill at first |
| --- | --- |
| Abandoned | 15 to 30 |
| Self-made | 30 to 45 |
| Forgotten | 45 to 60 |

**The mandate** comes 10 days after the news and is due at the third review after that year's. Where the council gives orders (alignment below −9.5) the Hawks want the world under Sol's rule. Elsewhere the Doves want its people won over. It is met once the world is ours by any means, and the Doves' also by a pact.

### Occupying one

The Admiral orders it, with no vote, and sends the frigates. A settlement takes 2 frigates in orbit for 30 days, a colony 3 for 60. Each commanding officer is asked once and may refuse, as at an uprising (section 11); that ship doesn't count.

With troops it takes one frigate and 10 days: 1 regiment for a settlement, 2 for a colony.

- 5% of its people die, or 15% if goodwill was under 30. With troops it is 2% or 6%.
- It becomes a colony at 15 loyalty (20 with troops) and 60 unrest, and its stores bring in 5 from a settlement or 10 from a colony, once.
- Hawks +5, Industrialists +3, Doves −8. The state moves 8 toward Force.
- Other lost colonies lose 15 goodwill, our other colonies 5 loyalty, and every rival 5 Trust.
- Under a pact it counts double as conduct and costs 6 credibility with every rival.

### Winning one over

| Step | What it takes | What it brings |
| --- | --- | --- |
| Aid | A load from a cargo transport at Sol, which goes and comes back by itself | +10 goodwill, for two loads a year. The first moves the state 2 toward Diplomacy. |
| Protection | A frigate on guard for 60 days, once a year | +5 goodwill |
| A pact | 50 goodwill, an envoy ship or frigate from Sol with the offer, 30 days of talks | Half the revenue of a colony that size, no upkeep. The state moves 3. Doves +4, Industrialists +2. |
| Joining | 75 goodwill and a year of the pact, then an offer carried the same way | A colony at 75 loyalty with a say, which keeps half of what it makes. The state moves 6. Doves +6, Industrialists +2, Hawks +1. |

Each year of a pact adds 10 goodwill if a load came that year. If none did it takes 15, and the pact ends below 40.

### If nobody acts

Each quarter there is a 5% chance that the nearest expansionist, opportunist or hostile rival within 4 jumps, without a treaty, makes ready to take it. HQ is warned, and it happens 91 days later. A frigate on guard or a pact stops it. Losing one costs 3 Confidence.

## 22. The term and the epilogue

*Code: `chronicle.gd`, `epilogue.gd`, `simulation.gd`, `government.gd`, `epilogue_screen.gd`, `regime_line.gd`*

### The term

- **Length:** 20 years unless the player picks 10 or no end. Games saved before there was a term have no end.
- **It belongs to the office.** Removals and retirements don't stop it.
- **The end** is the review of the last year. That review and the year's drift run as usual. Then time stands still.
- **Warnings:** the council screen always says when the term ends, and the review a year before says that one year is left.
- **Mandates:** the yearly mandates of the last year can all fall due within it. Any others still open at the end are listed as left to whoever comes next, not failed.
- **Play on:** the game continues with no end, and the council gives its mandates for the new year. A second epilogue comes only if the office is abolished.

### How it ended

The first heading that fits is used. Each has a different opening for each regime. There is no score.

| Heading | When |
| --- | --- |
| The office is abolished | Three removals in a row |
| Leaves under a cloud | Confidence under 25, home in Crisis, or the Admiral removed at the last review |
| Leaves with honor | Confidence 60 or more |
| Hands over the fleet | Anything else |

### What the epilogue says

It is written once, when the game ends. Nothing done afterwards changes it.

| Part | What it says |
| --- | --- |
| The state | What it was and what it became, with the years. If it never changed, which way it leans, once that is 5 points or more. A line shows its alignment after each review across the five regimes. |
| What made it so | The two causes that moved it most in the direction it went, and the largest that pulled the other way |
| The worlds | Colonies and people as HQ knows them, colonies lost, and what became of each lost colony HQ heard of |
| The neighbors | Who is at war, under an armistice or a treaty, and how the rest really feel about Sol |
| The Admirals | Years served, average grade and how each left |
| The years | The events that matter most |
| What you never knew | Up to four things: rivals whose intention the staff had wrong (at most two), something misreported that nobody found out, a lost colony never heard of, and bad news still on its way |
| After | The next twenty years |

**The years** takes at most eight events, two from one year and three of one kind, in this order: a change of regime, wars and their ends, colonies lost or won back, lost colonies, uprisings crushed or given a charter, Admirals who left, treaties, ships lost, and the first colony. Events count from the day HQ heard of them.

**After** has one sentence for the regime, one more if the office was abolished, and the first two of these that fit:

1. A colony is below 25 loyalty: it leaves.
2. Another colony was occupied: its children are taught what the fleet did.
3. A lost colony joined or has a pact: others come forward.
4. A war is going on: it outlives those who began it.
5. A treaty has held for three years: it is renewed.
6. The state has been moving toward another regime and is within 10 of it: it crosses.
7. Home is in Shortages or Crisis: ships are laid up.

A game saved before there was a record says "some" instead of how often, and that earlier Admirals aren't on record.

## 23. Troops and conquest

*Code: `landings.gd`, `convoys.gd`, `retaking.gd`, `lost_colonies.gd`*

A transport carries one regiment. The ship waits in orbit while the troops are ashore, and ordering it away takes them off again. Troops help at a lost colony (section 21) and at one of ours that a rival took (section 16). They are the only way to take a rival's colony.

**Danger:** a transport that stops in a system with an enemy's warships and no fit frigate of ours is lost with all aboard, unless its troops hold the world. On its way through a system it is safe. Each one lost costs 8 points at the review, as two frigates do.

### Transport convoys

- **Forming one:** pick a lead frigate on the transport's card. At Sol it joins at once; elsewhere it sails to the frigate. Each frigate in the formation covers two transports or tankers.
- **Orders** go to the lead ship and move everything. A convoy can't patrol, hunt or run a supply route. Transports aren't part of the squadron and don't count toward its bonus.
- **One order to land:** "Attack and land" has the frigates fight the guard while the transports stand off. The troops land together after the 10 days in orbit. The order form shows the odds of the fight and of the landing.
- **Beaten frigates:** any still fit stay, and the transports with them. When the last one has to go for repairs, the transports go with it and come back with it. Troops on the ground at a world of ours stay.
- **If every frigate is destroyed** by warships, each transport gets away 35% of the time and goes to Sol. Raiders let them all go.
- **Leaving:** an order of its own takes a transport out of the convoy. The form warns about that, and before an order takes troops off a world taken in the last two years.
- A transport can still be sent alone.

### Taking a rival's colony

Only in a war the council voted for, and never its home world. Each colony has a population from the same range as the era's lost colonies.

1. **Attack.** While a war is on, one of the rival's warships guards each of its colonies, as far as it has them. Frigates ordered to attack fight it.
2. **Orbit.** With the guard gone, a frigate must stay 10 days.
3. **Land.** The troops go in once every transport ordered there has arrived. The order form shows the odds.

| Regiments | Chance |
| --- | --- |
| 1 | 20% |
| 2 | 50% |
| 3 | 80% |
| 4 or more | 95% |

**If it fails,** half the transports are lost, rounded up, and the rest can try again after 60 days.

**If it succeeds,** 10% of its people die and it is ours at 10 loyalty and 70 unrest, with half the usual revenue until the peace. The rival turns hostile and comes for it once, with up to three warships. Troops alone hold out for 90 days, once.

| When headquarters hears | By |
| --- | --- |
| The state | 10 toward Force |
| Hawks / Industrialists / Doves | +6 / +3 / −10 |
| Every other rival | Trust −10, and it thinks us 8 points more credible |
| Lost colonies / our other colonies | Goodwill −15 / loyalty −5 |
| If it is lost again | Confidence −3, review −4, Hawks −3, Doves −2 |

**The mandate:** at the start of a year in a war, where the council gives orders (alignment below −9.5), the Hawks ask for a named colony, once a war. It lapses when the war ends.

### Keep it or give it back

The council decides, by faction: Hawks keep, Doves give back, and Industrialists keep a world of 100,000 people or more. The Admiral's advice, given on the Council screen, counts as one vote, or two from 60 Confidence. A tie goes the way the Admiral advised. The envoy's instructions are fixed when they sail.

- **The rival is readier to talk** by half while we hold one of its worlds. It bargains as it did before it turned hostile over it, and if it already was hostile, as an expansionist would.

| | Kept | Given back |
| --- | --- | --- |
| At the talks | The rival signs only at terms of 2 or better | Half as likely again to sign, at any terms |
| An armistice | No change | Half as likely again |
| Afterward | Ours, at full revenue. The rival stays hostile. Doves −4. | The state moves 5 toward Diplomacy. Trust +15, and the rival goes back to how it was. Hawks −6, Doves +4. Our ships have 180 days to leave. |

An armistice settles nothing: we hold the world, still at half revenue.

## 24. Open war

*Code: `open_war.gd`, `war.gd`, `blockades.gd`*

A vote for war starts a **limited war**: colonies are at stake, homes are safe. **Open war** is a second step that either side can take. Sol is never attacked.

### How it starts

- **The Hawks move for it**, or the Admiral asks, once a war is half a year old, and at most once a year. The Hawks need a reason from the past year: a colony taken or blockaded, an envoy killed, or two frigates sunk. The Admiral needs none.
- **The vote** works like the vote for war. Everyone leans 0.4 further against, and Industrialists a further 0.3 if we have five or more colonies.
- **The rival can start it.** Each quarter of a limited war, a hostile rival with at least as many warships as we have frigates does so 10% of the time, and an expansionist one 5%. Our rules change to War when the news arrives.

| When headquarters hears | By |
| --- | --- |
| Open war by our vote | The state moves 6 toward Force. Hawks +3, Doves −5 |
| Open war by the rival | Doves −1 |
| The first attack on its home | The state moves 4 toward Force, once a war. Every other rival: Trust −5 |
| Each year of open war | Industrialists −2. The public tires of the war twice as fast. |

Asking for open war and attacking a home count in Conduct.

### The rival's campaign

- **It blockades our colonies** with two or three warships and no ultimatum first. Each quarter it looks for the colony within its range (section 13) that is easiest to reach and least guarded. One at a time, with half a year between them.
- **Bigger worlds** (the Colony stage) are picked only when nothing smaller is in reach, and core worlds never. As many frigates on guard as it can send keep a colony safe. Red lines hold nobody back.
- **At home** it keeps 30% of its warships, or 50% for a year after its home was attacked.
- **It builds** half as many warships again each year.

Relief, news and costs are those of any blockade (section 16).

### Its home

1. **Attack.** Frigates ordered there fight up to four of its warships at once, and yard defenses that count as one more. The order form shows the odds for the fleet the staff think it has. A fleet that wins knocks out the yard defenses for as long as it stays.
2. **Hold orbit.** The yards build nothing while a frigate is there. Beaten warships come out again every 30 days.
3. **After 120 days in a row**, or as soon as it has no warships left, the rival asks for terms and stops fighting.

Troops can't land there.

### Victory

The council chooses one term 30 days later. Hawks want the colony, Industrialists the payments and Doves the limit. The Admiral's advice, given on the Council screen, counts as one vote, or two from 60 Confidence.

| Term | What it does |
| --- | --- |
| A colony | The nearest it has becomes ours, resentful but at full revenue. The state moves 4 toward Force. |
| Payments | 4 a year for five years, unless we are at war with it again |
| A limit | No more than three warships for ten years |

Confidence +6, review +10, Hawks +4, Industrialists +3, Doves +2. Worlds already taken are kept or given back as the council votes (section 23), and the rival can't object.

### Defeat

If the rival takes two colonies in an open war, or our frigates fall below half its warships, the Doves move to end it on its terms. Every councillor leans 0.6 further toward peace than usual. If the motion fails, they try again after half a year.

If it passes, the rival's answer comes by courier. It keeps the colonies it took, and gets back any we took from it. If there are neither, it takes one of ours. Confidence −8, review −10, Hawks −6, Doves +2.

After either ending the rival climbs no higher than claims for five years, and the state moves 6 toward Diplomacy, as with any peace. A treaty or an armistice also ends an open war.
