# Space Fleet Admiral: design

What the game is and why. This file rarely changes.

- [rules.md](rules.md) says how the game works today.
- [roadmap.md](roadmap.md) lists what isn't built yet. Some of what this file describes is there.
- [balance_log.md](balance_log.md) keeps test results and tuning notes.

## Overview

The player is a military commander, with the title of Admiral, serving a civilian government. Their job is to expand humanity into nearby star systems by building ships, settling worlds and dealing with whatever is already there. The home world is outgrowing its own system, and what the colonies send back keeps it running. The government sets objectives, grades the player's performance and can remove them. How the player gets results, by force or by negotiation, slowly reshapes the government and, over time, the whole civilization.

**Elevator pitch:** a 4X game where you are not the emperor. You are a single leader with great military authority, but you answer to someone, and the way you do the job decides what kind of state you end up serving, or if you are allowed to serve.

**The question the game must answer:** does how you do the job visibly change the job you're given?

## Design pillars

1. **You are a military officer, not a god.** The player commands; the government decides. Tension comes from meeting someone else's goals with your own methods and limited resources.
2. **Captains matter as much as ships.** Ship commanders' skills, traits and loyalty weigh as heavily as hulls and weapons. Building a roster of trusted officers is the game's twist.
3. **Methods shape the state.** Every conquest or treaty moves the civilization along a Force/Diplomacy axis. The endgame civilization is a consequence, not a menu choice.
4. **War is Politics by Other Means.** Your ship commanders fight the adversary in space, while you fight the political battles with the council and the diplomats.
5. **Grounded scale.** Distances, travel times, logistics and colony growth feel physical and plausible. Ships take time to build and time to arrive. FTL has costs and constraints, particularly early on, and is more than just a magical plot device.
6. **Command, don't micromanage.** Combat and colony growth run themselves. The player makes strategic decisions: what to build, who commands it, where to send it, what posture to take, which deals to accept.
7. **Readable from sector to street.** Players can zoom from a sector of dozens of stars down to a single colony, and each level shows the decisions made at that level.
8. **The staff handles the routine; the Admiral decides.** What reaches the player is a decision, or news that changes one. Everything else is done, filed and easy to look up.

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

Everyone in the sector is human. Some groups mirror what the player's own state could become: raider clans are force with no order behind it, and a rival splinter state may already be a small Hegemony or Concord.

**Now:** the governing council has finally built up enough raw materials and technology to run an orderly colonization program. The player's office exists for that program. Order needs protecting in a sector full of armed claimants, so the government gives the job to the military.

**The theme:** the Rush was expansion without rules. The program promises order. Whether that order means law or tyranny is what the player decides.

**Starting era and the Rush:** in an Early start the Rush is recent, the sector is lawless and few splinter groups have organized. In a Late start the Rush is a century gone, and its claims have grown into established states with their own histories.

**Leftovers from the Rush** give the sector texture and something to find: abandoned stations, derelict ships, wrecks of early jump drives, old claim beacons and disputed land titles.

## The core idea

### The loop

Each review period, about a year of game time, repeats the same loop: receive the mandate, survey, build, dispatch, resolve, grow, and be reviewed. Aim for about 20 to 40 minutes of play per year: long enough for a fleet to go out and come back, and short enough that reviews come up often.

### Your methods reshape the state that grades you

1. The player acts: conquers, negotiates, takes a posture.
2. Those actions strengthen or weaken the factions: Hawks, Doves and Industrialists.
3. The factions move the state's alignment, from Force to Diplomacy, and so its regime.
4. The regime sets the mandates, the grading and the perks, which steer what the player does next.

The loop builds on itself: aggressive play strengthens the Hawks, the Hawks push for more conquest, and the next mandates reward even more aggression.

The extremes map onto the pitch: Martial Hegemony plays like a warrior empire, and Concord plays like an idealistic federation. Neither is a "win" state. Each comes with its own pressures and its own ways to lose.

The player never sees an alignment number. They see the state changing around them through cues that start subtle and become impossible to miss.

### Old news

No message travels faster than a ship. The government grades the player on reports that are weeks old, and the player acts on orders that are just as old. A commander far from the capital is on their own, and their relationship and traits decide what they do with that freedom.

### Diplomacy has to be as interesting as war

If it isn't, players will pick Force because it's more fun, and the core choice falls apart. Diplomacy works through ships and time just like war does: envoys travel, talks take months, and deals can fail. The council conducts diplomacy and the fleet carries it. The player should feel what the military often feels when drawn into diplomacy: responsibility without control.

### The economy is why the program exists

The home world needs more every year than its own system can supply, and the colonies make up the difference. That is why the player finds planets, settles them and protects them. The civilian government runs the economy. The player never sets a tax, a price or a trade route, but feels the result in the size of the fleet and the mood at home. Only what arrives counts, so protecting a lane matters as much as founding the colony at the end of it.

### Fuel ties the fleet to its bases

Ships burn deuterium to cross a system and iridium to jump between them. Stops cost the one and distance the other. Both come from worlds that somebody has to hold, so the fleet can only go as far as the program has built, and a rival can be worth fighting, or befriending, for what lies in its belts. Captains look after their own tanks. The player decides where the fuel is, and who goes without when there isn't enough.

### Attention is a resource

An Admiral has a staff, so the interface should act like one rather than make the player do its job. Every time the clock stops, the game spends some of the player's attention, and it should get a decision for it.

- **The clock stops for decisions and serious losses.** Other news is shown without stopping, or only logged. The target is at most 12 stops in a normal year. A crisis may take more.
- **One place to look.** Everything that waits for the Admiral is in one inbox, not spread over panels, bars and pop-ups.
- **A decision shows its price.** What happened, how old the news is, the choices, who will approve or object, and the deadline are on the card itself, not in a tooltip.
- **Routine work follows standing orders** that the Admiral sets once and can change at any time.

**The Chief of Staff** sorts the inbox and recommends an answer. The advice is biased, and the bias drifts with the regime: under a Hegemony it leans toward force, under a Concord toward talks. The player's own staff slowly becomes the state they built. The bias must be fair to the player: the raw report is always one click away, the advice never states anything false, and nothing is held back without a trace.

### A threat needs an answer

The fleet is always too small for everything asked of it, and choosing what to leave uncovered is part of the job. But when trouble comes there must be something to do about it, even for a poor fleet: fight, pay, bluff, call for help or accept the loss. Each has a price, and none is always right. A crisis that the player can only watch isn't hard, just frustrating. Missing a mandate because of a hard choice is fine. Losing a colony's supplies with no choice at all is not.

### The fleet remembers

Medals belong to officers and go where they go. Streamers belong to ships and stay as officers come and go. Two frigates with the same guns should feel different because one has 15 years of history on its flag.

Recognition is a leadership decision, not an upgrade. A medal never makes an officer better at the job. It changes how they feel about the Admiral and how others regard them, and it means less the more freely it is given. Honors a ship has earned are permanent, and a lost ship stays on record.

### The campaign outlasts any single Admiral

The player expects to play several Admirals in turn. A clean exit is rewarded. A removal costs personal bonds but not the fleet's know-how, so a restart is always surmountable.

## Endings

A campaign runs for a set length across several Admirals, and can end early in one of the outcomes below. The epilogue describes the civilization the player leaves behind: its regime, territory, population, allies and enemies, the line of Admirals who served, and a short history built from key events.

| Outcome | Trigger |
| --- | --- |
| Honorable conclusion | Campaign length reached with the state stable |
| Office abolished | Three Admirals in a row removed or court-martialed; the government hands the fleet to someone else |
| Coup (Force extreme) | Very high Hawk power with strong roster loyalty; the player can seize power, which is a dark ending |
| Founding Father (Diplomacy extreme) | Concord reached with a lasting alliance network |
| Collapse | Home stability fails from overcrowding, shortages or losses |

## Ships: mission against engineering

Navies didn't choose how their ships looked. They wanted the most guns they could bring to bear, a wooden hull could only be so long, and so they stacked the guns in decks: the ship of the line. Ours are designed the same way. Each ship's shape should be what its mission asks for, pushed up against what engineering allows. The look comes from that, and a regime's style goes on top.

Most of this is not in the game yet: [rules.md](rules.md) has what is, and the [roadmap](roadmap.md#ship-classes-and-modules-proposed) the rest. The numbers are first guesses. The sketches are in `reference/ship_jump_drive_sheet.html`, which isn't in git.

### What a warship is for

The goal is a bigger salvo. One ship's point defense can engage two torpedoes a round and stops each 60% of the time, so against a lone defender two torpedoes land 0.8 hits, four land 2.8 and six land 4.8. Salvo size is our broadside. It is why anyone builds something bigger than a frigate.

### What holds it back

- **The bore.** The jump drive is a drum, and the ship runs through the middle of it. Nothing may stick out past its bore during a jump, so radiators and dishes fold.
- **Length.** A hull that can't grow wider grows longer, and a long ship is slow to turn. It must turn to aim a railgun built along its spine.
- **Mass.** All ships cross a system in the same time, so they accelerate alike, and thrust and fuel follow mass. Deuterium a crossing *is* a ship's mass, with a frigate at 100. Every ton of weapons brings engine, fuel, radiator and frame with it.
- **Heat.** Drives and weapons make heat, and radiators are large and fragile. Warships fold them to fight.

### The jump drive

The shape is borrowed from a real proposal for making gravitational waves with electromagnetic fields (A. Füzfa, [arXiv:1702.06052](https://arxiv.org/abs/1702.06052)). Two cylinders sit one inside the other, and for the moments of a jump a wave stands between them. Superconducting magnets drive a strong field across it, at right angles to the ship.

- **A drum, not a hoop.** It is as long as its outer wall's radius, as in the paper's examples.
- **Not quite round.** The magnets are thickest on two opposite sides.
- **Generators** ring the stern end and feed the wave.
- **The crew is safe inside,** because the superconducting inner wall keeps the fields out of the bore.
- **Energy grows in step with width.** So does iridium, and so, we assume, does the drive's mass. A big ship therefore spends a smaller share of itself on jumping, which is the engineering case for capital ships.

| Drive | Bore | Across | Long | Mass | Iridium a jump | Ships |
| --- | --- | --- | --- | --- | --- | --- |
| Small | 18 m | 29 m | 13 m | 7 | 0.7 | Survey, envoy |
| Medium | 26 m | 42 m | 18 m | 10 | 1 | Frigate, destroyer, cargo transport, tanker |
| Large | 37 m | 59 m | 26 m | 14 | 1.4 | Cruiser, troop transport, colony ship |

**Where the physics stops:** the paper's waves are unimaginably faint, and it says nothing about traveling faster than light. We borrow the machine and how it scales, not its strength. Our gap between the walls is also thinner than in its examples.

### The mass budget

Engines take 12% of a ship's mass, radiators 8%, the frame 8%, and fuel 2% for each crossing the tank holds. The jump drive's mass depends only on its size. What is left is for the mission.

| | Frigate | Destroyer | Cruiser |
| --- | --- | --- | --- |
| Engines | 12 | 24 | 48 |
| Fuel, 12 crossings | 24 | 48 | 96 |
| Radiators | 8 | 16 | 32 |
| Frame | 8 | 16 | 32 |
| Jump drive | 10 | 10 | 14 |
| Crew and sensors | 12 | 20 | 36 |
| Weapons | 20 | 32 | 64 |
| Armor | 6 | 34 | 78 |
| **Total** | **100** | **200** | **400** |

The budget is ours, for designing classes. The player sees what comes of it, such as cost, fuel burn and looks, and never does the sums: see pillar 6.

### What that makes of each ship

Lengths include the engine bells.

| Ship | Mass | Length | Why it looks the way it does |
| --- | --- | --- | --- |
| Frigate | 100 | 85 m | One engine, and one collar of eight torpedo cells around the hull. Two torpedoes a salvo. |
| Destroyer | 200 | 140 m | The frigate's drive, so it can only grow longer. Two engines fill the bore. Two collars, four a salvo. |
| Cruiser | 400 | 160 m | Four engines don't fit the medium bore, so it needs the large drive, and grows wide instead of long. Three collars, six a salvo, and three railguns. |
| Corvette | 30 | 55 m | No jump drive, so over half of it is mission. Its hull is 9 m across, which is what fits beside a cargo transport's spine. |
| Survey ship | 50 | 95 m | Nearly half fuel. Its dish folds for each jump. |
| Envoy ship | 50 | 85 m | The survey ship's drive with a smaller tank. The difference is cabins and a docking collar. |
| Cargo transport | 150 | 150 m | The frigate's drive again, so a long, thin train of containers. |
| Tanker | 240 full | 180 m | Four spheres, each a full frigate tank. Three engines to move them. |
| Troop transport | 200 | 135 m | Stacked decks, with eight landers flat against the hull to clear the bore. |
| Colony ship | 200 | 140 m | Four habitat drums that fill the bore, then land one by one as the outpost. |

Rules for new ships and drawings:

- **Decks stack like a tower's,** at right angles to the thrust. No wings: what sticks out is a radiator, a dish or a gun.
- **Warships fight nose on.** The armor is at the bow, the railgun runs clear along the spine, and point defense covers every side.
- **Eras differ in proportion.** Early ships are mostly tank and radiator. Late ones are compact, with railguns small enough for turrets, so the ship no longer turns to aim.
- **Regimes differ in doctrine.** They choose what to give up within the same budget: a Hegemony spends on bow armor and salvo, a Concord on point defense and endurance, an Expansionist State on what is quickest to build. For now that shows only in the drawing.

## Art direction: the tactical console

The player sees the sector the way a commander would, through a tactical console. Maps, ships and charts are drawn in luminous vector lines on a dark field. It reads cleanly at every zoom level, it's generated in code, and it fits the fiction. People, emblems and council rooms are painted images, tinted to match the console.

### Look

- **Field:** near-black navy background with a faint grid
- **Lines:** thin, glowing strokes; fills only at low opacity; a soft bloom on selected and active elements
- **Type:** fixed-width for data and readouts, so that figures line up
- **Depth:** objects sit above or below a tilted reference plane, and turning the map shows the depth. Orbits are dashed ellipses.
- **Figures as graphics:** where a figure can be read at a glance it is drawn, with the word or number beside it.

### Contact symbols

Units use military-style symbology, so allegiance is shown by shape as well as color.

| Allegiance | Color | Frame shape |
| --- | --- | --- |
| Friendly | Cyan | Circle |
| Neutral | Green | Square |
| Unknown | Amber | Quatrefoil |
| Hostile | Red | Diamond |

**Regime colors never touch these.** The regime's pale-blue-to-crimson drift tints the console's frames, banners, headers and briefing screens, not the contacts. A Hegemony console still shows friendly ships in cyan.

### Information age

Because news only travels by ship, every contact shows how old its information is. Old contacts fade. The courier delay should be visible on the map: couriers travel the lanes, carrying orders out and news back. The map shows only what HQ could know, so a courier on its way in is not drawn before it arrives unless HQ was expecting it, and it never gives away what it carries.

### By view

| View | Treatment |
| --- | --- |
| Sector | Stars as glowing points sized by type; jump lanes as thin lines; territory as hatched outlines |
| System | Tilted orbital plane, dashed orbits, planets as outlined circles with a terminator line, jump-limit ring |
| World | Topographic contour lines, region outlines, landing-site markers |
| Colony | District outlines on a grid, infrastructure icons, readouts for population, morale and unrest |
| Battle | A tactical plot seen from above that gives a sense of vast distances: drive plumes, tracers as streaks, hits as expanding rings and debris |
| Ships up close | Line-art hull silhouettes with flat panels at low opacity; drive and weapon modules marked. Shapes follow [mission and engineering](#ships-mission-against-engineering) |

### How the state shows its drift

Two kinds of change work together. **Continuous cues** shift a little with every change in alignment. **Threshold cues** change only when the state crosses into a new regime.

| Cue | Toward Diplomacy (Concord) | Toward Force (Hegemony) | Kind |
| --- | --- | --- | --- |
| Briefing banners | Pale blue and white, light gold trim | Deep crimson and black, heavy gold | Continuous |
| Objective wording | "We ask that you explore…" | "You will secure…", "Failure will not be tolerated" | Continuous |
| Euphemisms in orders | "Settle", "assist", "welcome" | "Pacify", "liberate", "relocate" | Continuous |
| Government emblem | Open hands holding an olive branch | Sword over a spiked star | Threshold |
| Government name | Terran Commonwealth, Terran Concord | Terran Directorate, Terran Hegemony | Threshold |
| Player's title | Fleet Coordinator, Commissioner | Marshal, Lord Admiral | Threshold |
| Government liaison | Civilian clothes, office with a garden view | Uniform with medals, a war room | Continuous |
| Typography and UI chrome | Rounded type, soft panels | Condensed block capitals, hard angular frames | Continuous |
| Main theme music | Strings and woodwinds | Brass, snare and percussion; same melody | Continuous |
| Chief of Staff's advice | Urges talks, patience and restraint | Urges force, speed and a hard line | Continuous |
| News ticker | Debate, protests and dissent reported openly | Rallies, victories and official announcements only | Continuous |
| Automatic ship names | Explorers and scientists | Battles and weapons | Continuous |
| Colony views | Parks, plazas, markets | Barracks, statues, propaganda posters | Continuous |
| Map borders | Soft glowing edges | Thick hard lines | Continuous |

**Fleets as history:** a ship keeps the look of the regime that built it. A late-game fleet of pale explorers mixed with dark warships tells the player's history at a glance.

**Location changes the frame:** at headquarters the console has a command-center frame. Aboard a flagship it changes to a bridge frame, which reminds the player where they are and what they're risking.

### Painted art

Portraits, emblems and council rooms are made with Leonardo.Ai in black and white, and the game tints them.

- **Portraits** are dark oil paintings behind scanlines. A face suits the person's first name and roughly their age, and stays with them all game.
- **Emblems** are flat shapes: a rival's in its map color, the government's in the console's pale white so it can't be mistaken for a rival's.
- **Council rooms** are dim paintings that fill the screen, one for each regime: a vast hall lined with colossal armored statues (Martial Hegemony), a hall overlooking a shipyard (Expansionist State), a columned senate with tall windows (Republic), sweeping lit balconies (Commonwealth) and a garden under glass (Concord).
- **Government emblems** are a sword over a spiked star (Martial Hegemony), a rocket rising through a ring of stars (Expansionist State), a column under seven stars, one for each council seat (Republic), interlocking bands around a small sun (Commonwealth) and open hands holding an olive branch (Concord).

Rules for new art:

- A rival's emblem goes with its name only. It never hints at the rival's hidden intention or values.
- A backdrop keeps its interest at the top and sides, because the panel covers the middle.
- Shapes are crisp with strong contrast. Fine texture, such as loose leaves, turns to blobs once tinted.
- Images carry no text, signatures or real-world symbols.

### The sky

The sky behind the maps holds dark nebulae and faint stars under fine scanlines, in dim blue, teal, slate and moss green, chosen to stay clear of the colors that mark rivals. It turns with the camera but doesn't pan or zoom, because it is so far away. The scanlines cover only the sky, so ships, stars and labels stay sharp.

### Accessibility

Color is never the only cue. Every color shift is paired with a change in shape, wording or emblem, so colorblind players can follow the drift.

Text can be made larger, keys can be changed, and nothing the player needs in order to decide is found only in a tooltip.

## Sound direction

A quiet command center: a low synth pad that drifts slowly between four chords, and a soft click for each button. Two falling bells mean a courier's report has arrived. Three low rising notes mean something new and pressing needs the Admiral's decision. A low metallic swell is kept for battles and ultimatums. When several come at once, only the most important is heard.
