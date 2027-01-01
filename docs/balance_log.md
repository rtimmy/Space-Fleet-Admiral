# Space Fleet Admiral: balance log

**Append-only.** Add new entries at the end and never change old ones, even when a later change makes them wrong. The numbers in force today are in [rules.md](rules.md).

Entries up to "Retaking a seized colony" were moved here from `spec.md` on 2026-12-26. The spec didn't date them, so each takes the date of the commit that made the change it describes. Where the spec didn't say when a measurement was taken, the date is marked "about".

**The usual run** is `tools/balance.gd`: 20-year games on 6 seeds, for 9 bot styles in 3 eras. The "balance and starting-regime runs" together are 432 games. Bots aren't players, so read results as hints.

Run it with `godot --headless --path . --script res://tools/balance.gd`.

---

## 2026-12-15: prototype playtest

- Played as the [Sector command prototype](https://claude.ai/artifact/NbPByimxXgp26vjjLo4zAN), before the port to Godot. Verdict: the delays feel tense but not slow, even in an Early start.

## 2026-12-17: repairs

- A full repair takes a third of the build time instead of half.
- A damaged ship loses less firepower: 15% at half its hull.
- In playtests the first field repair yard appears around year 10 to 12.

## 2026-12-18: squadron bonus

- Raised to two points of skill.

## About 2026-12-17 to 18: one frigate against one raider

Before battles always opened at long range (see 2026-12-24).

| Posture | Wins | Destroys the clan | Frigate lost |
| --- | --- | --- | --- |
| Defensive | About 94% | About 27% | Under 1% |
| Aggressive | About 81% | About 46% | About 6% |

## 2026-12-21: regimes

- Reined in the Martial Hegemony. The Hawks now wait two years after a failed vote for war before moving again against that rival.

## 2026-12-22: probation under a Martial Hegemony

- Starts below 30 Confidence instead of 35.

## 2026-12-22: the readiness mandate

- The standard was first C2, with ships in the yard counting against it. In bot play it was met under 20% of the time, since C2 needs a captain with Tactics 3 on every frigate, which takes years of training.
- It is now C3, with ships in the yard excluded.
- Fleet reviews and drills were given time to gather frigates at Sol.

## 2026-12-22 to 23: forward shipyards

- **Basing mandate:** met 62 times and failed 33, mostly by bots that ignore mandates. Games with a shipyard did no worse than those without.
- **Raids:** the reach was raised to 4 jumps. Raids were rare in the balance and starting-regime runs, 20 across 9 of 432 games, because few shipyards stand near a hostile or opportunist rival that has climbed to clashes.
- **Demands to dismantle one:** 13 across 7 of 432 games, when no bot answered ultimatums.

## 2026-12-23: giving in to ultimatums

The bots that follow mandates now give in when the rival is thought to have more warships than the fleet has frigates, which was so for about nine ultimatums in ten. The 138 games where a bot gave in, against the same games with every ultimatum refused:

| | Refused | Gave in |
| --- | --- | --- |
| Wars | 129 | 42 |
| Frigates lost | — | Half as many |
| Average Confidence | 52 | 37 |
| Removals | 127 | 182 |

- Handing over a colony did the harm: Confidence fell by 19 where that was the first demand met.
- Where it was a promise to keep away, Confidence rose by 4, within the noise.
- Demands to dismantle a shipyard were too few to judge.
- At the time refusing never cost the colony, because rivals couldn't take one by force.

## 2026-12-23: half price when the fleet can't win

- Handing over a colony costs half the Confidence and review points when the staff say the fleet cannot win. The Industrialists' anger now scales with the colony's size.
- This changed little: where a colony was the first demand met, Confidence fell by 17 instead of 19.
- Most of the harm comes later, from the lost colony. In those games the fleet ended with 4.4 colonies instead of 6.0 and a yearly budget of 29 instead of 37, and home was worse off.

## 2026-12-23: blockades

Blockades were capped at three warships. The bots that follow mandates send as many frigates as there are warships, in one formation, when they have them.

- 43 blockades in 26 of 432 games: 38 took the colony, 14 of them after a fight, and 5 were broken.
- Average Confidence and removals hardly changed.
- In the 110 games where a bot handed a colony over, refusing instead ended with 40 Confidence against 35, a gap of 5 where it had been 17.
- In those games the fleet broke 16 of the 65 blockades it fought, against 8 of 61 when a rival could send four warships.
- Where refusing led to a blockade, the two came out level. Where it didn't, refusing was 16 better.
- Refusing also brought more than twice the wars and frigates lost.

## About 2026-12-23: barren sites

- In a 15-year trial with steady supplies, a barren exotic site gave 7.5 materials a year within 5 years, as much as a good world with common resources gave as a core world after 15.

## 2026-12-24: how often colonies petition

- A supplied colony beyond reach petitions in about its third year. One within reach that is kept supplied never does unless it is attacked or cut off.
- A colony left alone in revolt leaves in the second or third year of the revolt. A distant colony under a Martial Hegemony rises about two years sooner than elsewhere.

## 2026-12-24: fleet budget

- Before the fleet's pay is added, home gives 20 a year in the Early era, 22 in the Middle and 23 in the Late. It was 14, 15 and 18.
- The aim is two or three new ships a year while the fleet is small, and fewer as its upkeep grows.
- In Middle-era bot games the fleet builds 1.5 ships a year in Years 1–6, up from 0.9. The average grade rose from 1.98 to 2.29.
- If money still feels tight in play, frigate upkeep is the next number to lower.
- Mandate deadlines now allow for the years of saving a ship or shipyard needs.

## 2026-12-24: battles open at long range

3,000 test fights for each case. Win rates hardly moved overall, but an aggressive posture is a bigger gamble:

| Aggressive frigate alone against | Wins before | Wins now |
| --- | --- | --- |
| One raider | 80% | 85% |
| Two raiders | 20% | 14% |

## 2026-12-24: ships at Sol

- To watch in play: in the Early era scouts visit Sol up to about five times a year, which may be too often.

## 2026-12-26: money for intelligence

162 games of each effort.

| Effort | Intention read correctly | Colonies founded |
| --- | --- | --- |
| None | 24% | 11.0 |
| Modest | 34% | 10.5 |
| Major | 46% | 9.8 |

- Confidence and grades changed little overall, but in the Late era a major effort cost about 7 Confidence.

## 2026-12-26: retaking a seized colony

- With only the fixed days to hold a system, no Early-era counterattack could have arrived in time. The hold now lasts at least until the rival could answer, and 10 days more.
- Seizures are rare: in 48 bot games of 20 years, 2 of 4 blockades took the colony. The bots won both back, one after 872 days on a Hawk mandate and one after 113 days in a war.
- The games without a seizure came out as they did before these rules.

## 2026-12-26: what moves the state (spec review)

72 games: 20 years, 6 seeds, 3 eras, Republic start, and only the idle, steady, dutiful and hunter bots.

- In the 54 games with an active bot, failed mandates made up about 35% of all movement in alignment, keeping treaties about 23%, wars about 7% and firing first under 1%.
- The dutiful bot ended at an alignment of 20 or more in 11 of 18 games and the hunter in 9 of 18. Only 1 of those 36 games ended on the Force side.
- Those two bots ended with Confidence of 90 or more in 25 of 36 games.
- The idle bot had the office abolished in all 18 of its games.

## 2026-12-26: can the fleet relieve a blockade from Sol? (spec review)

6 seeds, systems within 5 jumps, frigates leaving Sol the day the news arrives.

| Era | Median trip | Outpost relieved in time | Settlement | Colony |
| --- | --- | --- | --- | --- |
| Early | 298 days | 0% | 0% | 68% |
| Middle | 156 days | 67% | 100% | 100% |
| Late | 41 days | 100% | 100% | 100% |

## 2026-12-26: is giving in to an ultimatum ever right?

20-year games with the dutiful and hunter bots from `tools/balance.gd`, Republic start, run in a scratch copy with only the answer to ultimatums changed. 56 seeds in the Early and Middle eras and 12 in the Late; 96 games had an ultimatum. Each game was played twice: refusing every ultimatum, and giving in to the first and refusing the rest. Figures are giving in minus refusing, with the standard error. Confidence is the average from the first ultimatum to the end.

| First ultimatum | Games | Confidence | Colonies at the end | Frigates lost |
| --- | --- | --- | --- | --- |
| All | 96 | −9.0 ± 2.0 | −0.9 ± 0.2 | −0.8 ± 0.2 |
| A colony, and the staff say the fleet can't win | 60 | −9.0 ± 2.6 | −1.1 ± 0.2 | −0.9 ± 0.3 |
| A colony, otherwise | 29 | −10.3 ± 3.6 | −0.9 ± 0.2 | −0.7 ± 0.3 |
| Refusing led to the colony being taken | 20 | −5.2 ± 3.5 | −0.9 ± 0.4 | −0.8 ± 0.5 |

- Refusing is better whether or not the fleet can win, and no worse even when the rival then takes the colony.
- **Tried, not adopted:** a rival means it more often (95% hostile and 80% expansionist, from 75% and 50%) and stays angry for two years instead of one; giving in buys four years of peace instead of two; handing over a colony costs no Confidence or review points when the fleet can't win.

| With all three changes | Games | Confidence | Colonies at the end |
| --- | --- | --- | --- |
| A colony, and the staff say the fleet can't win | 60 | −2.3 ± 2.9 | −0.9 ± 0.2 |
| A colony, otherwise | 29 | −6.9 ± 3.7 | −0.5 ± 0.3 |
| Refusing led to the colony being taken | 31 | +6.0 ± 3.6 | 0.0 ± 0.3 |

- The changes were picked on 71 of these games. The other 25, on new seeds, are too few to confirm them: the first row was −4.3 ± 4.6 there, the same as without the changes.
- They also nearly double the colonies taken in games that refuse, from 0.46 to 0.83 a game.

## 2026-12-26: do agents pay for themselves?

48 games for each row: 8 seeds, 3 eras, dutiful and hunter bots, agents always on the rival the Director rates worst. Figures are against the same games without agents. No agents: 19% of that rival's intentions read correctly.

| Effort | Intention read correctly | Colonies at the end | Average Confidence |
| --- | --- | --- | --- |
| Modest, 3% of the budget | 26% | −0.38 ± 0.18 | −1.5 ± 1.5 |
| Major, 6% | 37% | −1.33 ± 0.21 | −2.7 ± 1.2 |
| Major, free of charge | 36% | −0.06 ± 0.18 | −0.4 ± 1.2 |
| Modest at half price | not measured | −0.06 ± 0.19 | +0.3 ± 1.3 |
| Major at half price | not measured | −0.58 ± 0.16 | −2.1 ± 1.3 |

- Even free agents gain the bots nothing, so price isn't the whole problem. The bots only use the size of a rival's fleet, never its intention, so a player who acts on intentions could do better.
- Agents don't help with ultimatums either: without them the staff's count of the rival's fleet is usually sure, and led to the same answer as the true count nearly every time.

## 2026-12-26: ultimatums and agents changed, and measured on new seeds

**The changes**

- A rival decides whether it means it when it issues the ultimatum: 95% hostile and 80% expansionist, from 75% and 50%. It stays angry for two years after a refusal instead of one.
- Giving in buys four years of peace instead of two. Handing over a colony costs no Confidence or review points when the staff say the fleet can't win; it was half price.
- Agents may find out whether the rival is bluffing: 50% of the time for a modest effort, 90% for a major one. Their price is halved, to 1.5% and 3% of the budget.

**Ultimatums.** 60 new seeds, Early and Middle eras, dutiful and hunter bots; 106 games had an ultimatum. Giving in to the first and refusing the rest, minus refusing them all. Confidence is the average from the first ultimatum to the end.

| First ultimatum | Games | Confidence | Colonies at the end |
| --- | --- | --- | --- |
| All | 106 | −0.7 ± 1.8 | −0.6 ± 0.2 |
| A colony, and the staff say the fleet can't win | 62 | +1.5 ± 2.7 | −0.8 ± 0.2 |
| A colony, otherwise | 36 | −3.4 ± 2.3 | −0.4 ± 0.2 |
| It means it, and has more warships than the fleet has frigates | 47 | +4.5 ± 3.0 | −0.3 ± 0.2 |
| It is bluffing | 36 | −4.6 ± 3.4 | −1.2 ± 0.3 |

- The two answers are now about even overall; before, giving in cost 9.0 ± 2.0.
- Games that refuse lose 0.74 colonies each to blockades, up from 0.46 on the earlier seeds.

**Agents.** 16 of those seeds, all three eras, 96 games for each row, against the same bot without agents. The bot gives in when outgunned, unless agents say it is a bluff.

| Effort | Average Confidence | Colonies at the end | Colony ultimatums | Answers changed by agents |
| --- | --- | --- | --- | --- |
| Modest | +1.0 ± 1.0 | −0.28 ± 0.15 | 66 | 3 |
| Major | −1.4 ± 1.2 | −0.41 ± 0.14 | 64 | 8 |

- A modest effort is close to breaking even. A major one still costs more than it returns.
- Calling a bluff can't pay for agents by itself: there is less than one colony ultimatum a game, and agents changed the answer in 11 of 130.

## 2026-12-26: conduct, refusals, and two bots that take sides

**The changes.** The review scores the Admiral's own acts (1.5 points for each point of drift, up to 15 for each councillor). Orders about force or talks can be refused, which moves the state 3. Failed mandates no longer move it. In 60 games before the change they made up 33% of all movement.

**The test.** A forceful bot and a peaceful one, both new in `tools/balance.gd`, on the same seeds from a Republic start. The aim, set beforehand: at least 40 apart in alignment after 10 years, in most games. **It was missed.** 10 new seeds, 3 eras, 30 games for each bot.

| After | Forceful bot | Peaceful bot | Dutiful bot | Gap | Games with a gap of 40 or more |
| --- | --- | --- | --- | --- | --- |
| 10 years | −14.2 ± 1.7 | +18.4 ± 1.9 | +5.5 ± 1.8 | 32.6 ± 2.9 | 10 of 30 |
| 20 years | −39.2 ± 3.2 | +49.6 ± 4.8 | +23.2 ± 3.9 | 88.8 ± 6.7 | 28 of 30 |

- After 20 years the forceful bot has left the Republic for Force in 25 of 30 games, and the peaceful one for Diplomacy in 26 of 30.
- Over 20 years, refusals moved the state 22 points a game for each of the two. Next came showing the flag, 14, for the forceful bot and a kept treaty, 16, for the peaceful one. Uprisings crushed and first shots moved it less than 1 together: they hardly ever come up.
- Both refuse 7.5 orders in 20 years, 23% of them backed. Both are removed more than the dutiful bot: 0.5 and 0.8 times a game, against 0.07.

**Stronger refusals.** Same seeds, 10 years, 30 games for each bot. Not confirmed on other seeds.

| A refusal moves the state | Gap | Games with a gap of 40 or more | Refusals' share of the movement |
| --- | --- | --- | --- |
| 3 (built) | 32.6 ± 2.9 | 10 of 30 | 46% to 51% |
| 4 | 38.9 ± 3.3 | 12 of 30 | 52% to 58% |
| 5 | 44.5 ± 3.6 | 17 of 30 | 58% to 63% |

**Conduct barely changes grades.** Of the years after an Admiral's first review, in the 4-point and 5-point games it changed the grade in 11 of 1,064, though 33% of those years had acts that counted. In 32 games that started as a Hegemony or a Concord it changed 6 of 276, and 8 of 276 at 3 points instead of 1.5. The acts that come up are small, such as a flag shown.

## 2026-12-26: room for lost colonies and more envoys

Measured to size the draft in the roadmap; no rules changed. 10 new seeds, 3 eras, the forceful and the peaceful bot, 60 games of 10 years.

| Era | Named Rush sites | On livable worlds | Livable and within 4 jumps | Surveyed by year 2 / 5 / 10 |
| --- | --- | --- | --- | --- |
| Early | 12.9 | 5.4 | 1.4 | 0.6 / 1.5 / 3.4 |
| Middle | 23.5 | 8.6 | 2.6 | 1.4 / 3.1 / 5.8 |
| Late | 30.0 | 10.9 | 3.5 | 4.2 / 7.9 / 12.8 |

- Each sector had 2.4 rivals. After 5 years 2.0 to 2.2 of them had neither a treaty nor a war with the fleet.
- The council appointed 3 to 6 envoys in 10 years. The forceful bot refused nearly all of them.

## 2026-12-26: lost colonies and envoys built, and the two-bot test again

The forceful bot now occupies every lost colony it finds. The peaceful one sends aid, makes pacts, asks them to join and proposes envoys, in secret if the council is against it. 10 new seeds (93 to 98, 100 to 103), 3 eras, Republic start, 10 years, 30 games for each bot. "Before" is the previous build on the same seeds.

| | Before | After |
| --- | --- | --- |
| Forceful bot's alignment | −10.3 ± 1.6 | −24.8 ± 2.0 |
| Peaceful bot's | +18.5 ± 2.8 | +41.8 ± 4.0 |
| Gap | 28.7 ± 3.5 | 66.6 ± 5.1 |
| Games 40 or more apart | 5 of 30 | 26 of 30 |
| Refusals' share of the movement, forceful / peaceful | 47% / 44% | 36% / 15% |

| Era | Gap before | Gap after | Games 40 or more apart |
| --- | --- | --- | --- |
| Early | 20.4 ± 2.5 | 39.0 ± 5.0 | 6 of 10 |
| Middle | 30.4 ± 5.2 | 71.1 ± 4.2 | 10 of 10 |
| Late | 35.4 ± 8.6 | 89.7 ± 7.8 | 10 of 10 |

| Aim set in the draft | Result |
| --- | --- |
| 40 apart in most games | Met |
| Refusals under 40% of the movement | Met |
| A lost colony found by the end of year 3 in 8 games of 10 | Met: 8 of 10 or more in every era, for both bots |
| Neither way over one colony ahead after 10 years | Met: 5.9 ± 0.3 by force, 6.3 ± 0.5 by talks |
| Neither way over 5 Confidence ahead | Missed: 59.3 ± 5.6 by force, 66.3 ± 6.1 by talks. Too noisy to be sure. |

- **An earlier round** on seeds 83 to 92 gave a gap of 66.5 ± 5.5 (before: 31.5 ± 2.9) and Confidence 52.4 and 62.4. Only 4 Early games in 10 found a lost colony by year 3. After it, one of the council's first orders was made to name the nearest one.
- **Officers** refused to occupy 41 of the 201 times they were asked, over both rounds.
- **The dutiful bot** ends at +16.8 ± 3.0: in a Republic the Doves ask for lost colonies to be won over.
- **Rivals** took 4 of the 11 lost colonies found in Early games by the forceful bot, and 4 of 11 by the peaceful one. In the Middle and Late eras they took 3 of 62.
- **Proposed envoys:** the peaceful bot sent 5.8 a game and signed 0.9 treaties.
- **Under a Hegemony** (12 games, peaceful bot) nearly every envoy went in secret. All 9 treaties they signed were turned down, and the Admiral was removed 1.9 times a game.

## 2026-12-26: the ten-year term and the epilogue built

Do the forceful and the peaceful game on the same seed end in different epilogues? 10-year games from a Republic start, 3 eras, 10 seeds a round. The share is of the shorter epilogue's sentences that are also in the other one.

| | First round (111 to 120) | Final build (121 to 130) |
| --- | --- | --- |
| Pairs that share under half (aim: 9 of 10) | 29 of 30 | 28 of 30 |
| Median share | 25% | 27% |
| Most shared | 50%, Early | 56%, Early |
| Words, median and most (aim: at most 350) | 260 and 340 | 242 and 315 |

Headings and the regime at the end, final build, 30 games for each bot:

| Bot | With honor | Hands over | Under a cloud | Regime at the end |
| --- | --- | --- | --- | --- |
| Forceful | 13 | 12 | 5 | 1 Hegemony, 16 Expansionist, 13 Republic |
| Peaceful | 20 | 5 | 5 | 7 Republic, 14 Commonwealth, 9 Concord |
| Dutiful | 24 | 2 | 4 | 20 Republic, 10 Commonwealth |

- **Between the rounds** only wording changed, sightings of ships were dropped from the news still on its way, and the epilogue is now written the moment the term ends.
- **Not measured:** whether a person can tell the two states apart from the text.

## 2026-12-26: troop transports built

Games from a Republic start, 3 eras. The forceful bot lands wherever it can and advises keeping; "give back" does the same and advises giving back. "Before" is the previous build. The final build ran on seeds 181 to 200: 60 games for each of those two bots, and 30 (seeds 181 to 190) for the peaceful bot and for "before".

| Aim set in the draft, 10-year games | Result |
| --- | --- |
| Half the forceful bot's wars end within the term | Missed: 2 peaces in 20 wars |
| Gap in alignment over 40 in most games | Met: 72.1 ± 5.8, and 27 of 30 games |
| The gap grows by at most 15 | Met: 69.8 ± 5.9 before |
| Neither bot over one colony ahead | Met: 5.6 by force, 6.5 by talks |
| Neither bot over 5 Confidence ahead | Met: 54.0 ± 5.2 by force, 58.5 ± 5.8 by talks, too noisy to be sure |
| A rival's colony taken in 15 to 40% of forceful games | Missed: 6 of 60 (10%) |
| The bot that gives worlds back ends between the others | Barely: 0.3 toward Diplomacy, and only 1 game in 60 differed |

**Why the two misses.** Of the 17 games that went to war, 8 did so after year 8. Money and shipbuilding then take most of a year.

20-year games, Middle and Late eras, seeds 201 to 212, 24 for each bot:

| | Forceful, before | Forceful | Give back |
| --- | --- | --- | --- |
| Games that went to war | 17 | 19 | 19 |
| Still at war at the end | 17 | 14 | 12 |
| Wars voted / ended in peace | — | 37 / 19 | 33 / 18 |
| Games that took a world | — | 14 | 14 |
| Worlds taken | — | 24 | 25 |
| Kept / given back in a peace | — | 19 / 0 | 2 / 17 |
| Alignment at the end | — | −70.9 | −65.5 |

- **Tuned on the way** (seeds 131 to 180): transports were being lost on their way through systems with enemy warships, so only a stop is dangerous now. Losing a world made the rival hostile and so unwilling to talk: none of the 8 wars that took one ended. It now bargains as it did before. The council also leans toward peace once a world is held.
- **The forceful bots** now call their raider hunters home for a war. Before that they took a world in 3 of 60 games.
- **The dutiful bot** never took a world.

## 2026-12-27: 20 years becomes the default term

No rules changed. The reason is the entry above: in 10 years conquest and its peace usually come too late.

- **Do the endings still differ?** Forceful and peaceful bots, Republic start, 3 eras, seeds 213 to 216: the 12 pairs shared 0 to 10% of their sentences, and all 12 ended in different regimes, the 4 Early pairs included.
- **Length:** the middle epilogue of 72 twenty-year games had 284 words. Two went over the 350-word aim, both at 363.

## 2026-12-27: transport convoys built

The forceful bot, 20-year games from a Republic start, Middle and Late eras, seeds 201 to 212 and 221 to 240: 64 games for each build. "Before" sends frigates first and transports after them. "Convoys" gathers three transports at Sol, waiting up to 200 days, and sends one order.

| | Before | Convoys |
| --- | --- | --- |
| Transports built | 202 | 200 |
| Caught with no frigate there | 12 (5.9%) | 2 (1.0%) |
| Lost in all | 56 | 51 |
| Failed landings | 16 | 10 |
| Attacks the guard beat off | 13 | 28 |
| Games that took a world | 30 | 31 |
| Worlds taken | 47 | 48 |
| Wars ended in peace | 36 | 31 |
| Alignment at the end | −63.6 | −64.3 |

- **Aims:** caught uncovered under 2% of those built, met. No fewer games that take a world, met.
- **Gap between the forceful and peaceful bots** (seeds 221 to 230, 20 pairs): 147.1 ± 6.3, against 145.2 ± 6.1 before. Aim: within 10. Met.
- **The two still caught** were together, in one game.
- **Beaten-off attacks** come from a few games where the same frigates try again and again: 2 games before, 5 with convoys. Too few to say whether convoys cause it, and just as many worlds were taken.
- **Never seen:** no convoy lost its last frigate, so the 35% chance of getting away is tested but not played.

## 2026-12-27: open war built

20-year games from a Republic start, Middle and Late eras, seeds 251 to 270 for the forceful bot (40 games for each build) and 251 to 260 for the peaceful one (20). "Before" is the build with transport convoys. The numbers changed after a first round on seeds 241 to 250, where the bot lost 1.7 colonies a game: a rival now rests half a year between blockades, and starts open war half as often as the draft said (10% and 5% a quarter).

| Forceful bot | Before | Open war | Aim |
| --- | --- | --- | --- |
| Wars | 42 | 52 | |
| Ended within the term | 21% | 46% | Two in three: missed |
| Of those, by treaty | 9 | 5 | |
| Wars that became open | — | 42 (16 by the rival) | 20 to 40%: missed, 81% |
| Open wars won / lost | — | 11 / 8 of 42 | Rival wins 15 to 35%: met, 19% |
| Colonies lost to blockades, a game | 0.35 | 1.00 ± 0.20 | Under 1.5: met |
| Worlds taken | 32 | 30 | |
| Confidence, average | 61.4 | 61.4 | |
| Office abolished | 1 of 40 | 3 of 40 | Under 15%: met |
| Gap in alignment to the peaceful bot | 133.3 ± 6.4 | 137.5 ± 7.2 | Grows by 15 at most: met |

- **Wars that don't end:** the forceful bot refuses the council's orders to make peace, on both builds, so a war it can't win goes on.
- **Too many open wars** is partly the bot: it asks whenever it has half again as many frigates as the staff's highest count of the rival's warships.
- **The peaceful bot** fought no wars on either build, and its games were identical.
- **Early era:** only 4 games of the forceful bot. Both wars were opened by the rival and lost, and the office was abolished in 2 games, against 1 before. Too few to judge.
- **A freeze fixed:** in one game on the build before (Late, seed 267), two frigates ended up following each other and the game stopped. A frigate had taken the lead without headquarters hearing, and was then put under the old lead. The "before" column uses that one game replayed with the fix.

## 2026-12-27: faster learning in command

A commanding officer now learns a skill's next point in 182, 365, 548 and 548 days (from 1, 2, 3 and 4), instead of one, two, three and three years. From 1 to 5 takes 4.5 years, down from 9. Courses at Sol stay at 182 days.

The forceful bot played 20 twenty-year games on each build (Middle and Late, seeds 271 to 280):

| | Before | After |
| --- | --- | --- |
| Captains' main skill at the end, average | 4.64 | 4.75 |
| Worlds taken | 19 | 17 |
| Open wars won / lost | 10 / 8 of 29 | 6 / 7 of 24 |
| Attacks on a rival's home | 19 | 5 |
| Colonies, average | 10.9 | 10.6 |
| Confidence, average | 55.5 | 53.9 |
| Office abolished | 3 | 2 |

Too few games to read much into the differences in war. Most captains reach 5 by year 20 either way, so what changes is how soon; these games weren't measured partway.

## 2026-12-27: war-weariness built

20-year games from a Republic start, Middle and Late eras, seeds 291 to 300 (20 games for each bot on each build). "Before" is the build with faster learning.

| | Before | After | Aim |
| --- | --- | --- | --- |
| A bot that follows orders (hunter): Confidence / colonies | 84.6 / 13.8 | 84.8 / 13.7 | Loses 3 and half a colony at most: met |
| Forceful bot: weariness in a war's first two years | — | 27 | Under 40: met |
| After the fifth year | — | 84 | 60 or more: met |
| Its support in years 3 to 5 of a war / after the fifth | 48.7 / 48.1 | 38.8 / 33.1 | Falls by 8 or more: met |
| Office abolished | 3 of 20 | 2 of 20 | Under 15%: met |
| Gap in alignment to the peaceful bot | 156.8 ± 7.2 | 156.7 ± 6.3 | Grows by 10 at most: met |
| Its wars, and those still on at the end | 33, 16 | 33, 13 | |
| Its Confidence / colonies | 54.6 / 12.2 | 54.7 / 12.2 | |

- **Who gets exhausted:** the forceful bot in 10 of 20 games, the bot that follows orders in none.
- **It changes how a war feels at home, not how the bot fares.** Its Confidence and colonies stayed the same. The bot never weighs the cost, so whether weariness changes a decision is for a person to judge.
- **What tired Sol most** in the forceful bot's games: open war, then colonies cut off and colonies lost.
- **The peaceful bot** was run on 4 games before and 20 after. The 4 ended with the same alignment on both.

## 2026-12-27: rivals offer peace

20-year games from a Republic start, Middle and Late eras, seeds 321 to 340 for the forceful bots (40 games each) and 321 to 330 for the others (20 each). "Before" is the build with war-weariness. "Force" advises against every offer, "settle" plays the same way but advises taking every one. A first round on seeds 311 to 320 showed rivals giving in too soon in a second war, so the end of a war now gives back half their lost resolve.

| | Force, before | Force | Settle | Aim (for force) |
| --- | --- | --- | --- | --- |
| Wars | 65 | 70 | 83 | |
| Reached three years and never ended | 13 of 35 (37%) | 11 of 39 (28%) | 6 of 34 (18%) | At most a quarter: just missed |
| Offers / accepted | — | 44 / 17 | 29 / 28 | A third accepted: met |
| Offers in a war's first two years | — | 4 of 44 | 5 of 29 | One in ten at most: met |
| Open wars won / lost | 21 / 11 | 13 / 7 | 12 / 8 | |
| Attacks on a rival's home | 31 | 32 | 31 | |
| Confidence / colonies | 60.1 / 11.9 | 60.6 / 12.2 | 60.8 / 12.2 | |
| Office abolished | 3 | 2 | 2 | |

- **The bot that follows orders** (hunter): Confidence 82.0 before and 82.2 after, colonies 13.4 and 13.5. Aim: loses 3 and half a colony at most. Met. It had 2 offers.
- **Gap in alignment between the forceful and peaceful bots** (20 pairs): 150.1 ± 8.2 before, 148.2 ± 8.2 after. Aim: shrinks by 10 at most. Met.
- **Fewer outright victories.** The fleet attacks homes and closes yards as often as before, so offers aren't stopping sieges. The council takes peace in wars the bot might have won later.
- **Taking or refusing offers makes no difference to Confidence or colonies.** Settling frees the bot to start more wars.

## 2026-12-28: milestones for ships' streamers

20-year games from a Republic start, all three eras, for the hunter, convoy, force and peace bots: 48 games on seeds 401 to 404 to set the milestones, then 48 on seeds 411 to 414 to check them. Ships that reached each count by year 20, a game, in the first 48:

| Count | Ships a game that reached it | Most by one ship |
| --- | --- | --- |
| Battles won: 3 / 5 / 10 | 1.8 / 1.0 / 0.4 | 17 |
| Battles won at our colonies: 2 / 3 / 5 | 1.5 / 0.7 / 0.1 | 6 |
| Systems surveyed: 10 / 25 / 50 | 2.0 / 1.3 / 0.7 | 66 |
| Convoys, frigates only: 10 / 25 / 50 | 1.1 / 0.6 / 0.4 | 169 |
| Landings that held: 1 / 2 / 3 | 0.4 / 0.2 / 0.1 | 3 |
| Treaties brought back: 1 / 2 / 3 | 0.5 / 0.1 / 0.04 | 3 |

The writeup in `reference/awards.txt` asked for 10, 25 and 50 enemy ships, 5, 15 and 30 defenses, and 3, 6 and 9 missions. Nobody would have reached the higher ones. Its numbers for exploration and convoys were kept.

With the milestones in force, on the second 48 games:

| Streamers a game | Year 10 | Year 20 |
| --- | --- | --- |
| Bronze or better / silver or better / gold | 4.0 / 1.7 / 0.3 | 8.6 / 5.0 / 2.1 |
| Wars / other operations | 0.7 / 0.8 | 3.6 / 2.6 |
| Ships with any, of all ever built | 4.2 of 19.3 | 8.4 of 34.1 |

- **Most on one ship:** 8, in 20 years.
- **By bot, at year 20:** force 28.5, convoy 14.2, hunter 12.6, peace 3.7. The peaceful bot earns few, as it fights little and has no more than a few envoys to send. If streamers come to matter for reputation, that gap will need another look.
- **Frigates surveying** never showed up, because no bot orders it.

## 2026-12-28: what a fleet would burn, before fuel is built

24 games of 20 years from a Republic start: seeds 421 and 422, all three eras, for the hunter, convoy, force and peace bots. Nothing in the game changed. A ship passing through a system makes no crossing there. Fuel for the whole fleet a year, weighted by the ship sizes proposed in the roadmap, so that a frigate's crossing or jump counts 1:

| Years | Early: crossings / jumps | Middle | Late |
| --- | --- | --- | --- |
| 1 to 5 | 6 / 6 | 20 / 16 | 140 / 83 |
| 6 to 10 | 13 / 14 | 52 / 39 | 285 / 190 |
| 11 to 15 | 20 / 21 | 76 / 62 | 383 / 289 |
| 16 to 20 | 25 / 29 | 105 / 97 | 553 / 444 |

- **Cargo transports** made 68%, 77% and 89% of the crossings in years 16 to 20, by era, and 48%, 59% and 80% of the jumps.
- **Crossings a frigate made in a year,** from years 6 on: about 1.3 in the Early era, 2.5 in the Middle and 6 in the Late. The bots mostly keep frigates on guard.
- **Giants and belts:** 52 to 54% of systems have a gas or ice giant and 48 to 51% a belt. Within 3 jumps of Sol there were on average 6 systems with a giant and 4 with a belt in the Early era, 14.5 and 14 in the Middle, and 29 and 24 in the Late.

## 2026-12-28: fuel tanks, before and after

24 games of 20 years from a Republic start: seeds 421 and 422, all three eras, for the dutiful, patrol, force and peace bots, on the same seeds without and with tanks. Averages at year 20:

| | Colonies | Materials delivered | Systems surveyed | Ships lost | Stops at Sol for fuel a game |
| --- | --- | --- | --- | --- | --- |
| Early | 5.2 → 5.0 | 96 → 96 | 28 → 27 | 1.0 → 1.0 | 1.4 |
| Middle | 13.1 → 13.0 | 399 → 396 | 51 → 51 | 1.0 → 0.4 | 0.5 |
| Late | 17.2 → 17.5 | 706 → 706 | 127 → 127 | 1.8 → 2.1 | 5.2 |

- **The economy didn't move,** and no ship was ever stranded.
- **Fuel seldom matters to the bots.** Survey ships stopped for it most, about once in 4 years of service in the Late era, 10 in the Middle and 25 in the Early. Frigates almost never did, and cargo transports never, as their routes end at fuel. Stops are counted every 5 days, so a few short ones may be missed.
- **Hunting raiders** is unchanged: 60 games of 6 years in the Middle era, with a squadron of three hunting, beat 23 clans both before and after. Hunters wait at the jump limit, where moving on costs nothing.

## 2026-12-29: fuel stocks and iridium

Games of 20 years from a Republic start, on the same seeds before and after, for the dutiful, patrol, force and peace bots. Middle and Late: 16 games each, seeds 421, 422, 431 and 432. Early: 24 games, seeds 421, 422, 431, 432, 441 and 442. The bots settle a rich belt when the stockpile won't last eight years, and then put settlers first. Averages at year 20:

| | Home's condition (0 to 4) | Colonies | Materials delivered | Iridium mines | Iridium left | Time waiting for iridium: cargo transports / frigates |
| --- | --- | --- | --- | --- | --- | --- |
| Early | 1.9 → 2.0 | 5.0 → 5.5 | 85 → 84 | 1.0 | 93 | 4% / 3% |
| Middle | 3.2 → 3.1 | 12.3 → 12.2 | 349 → 331 | 1.6 | 48 | 7% / 5% |
| Late | 3.8 → 3.8 | 17.5 → 17.6 | 679 → 678 | 4.4 | 214 | 1% / 1% |

- **When it bites:** the stockpile grows until about year 8 to 12 in the Early and Middle eras and year 6 in the Late, then shrinks. Big fleets run short from about year 14. Deuterium at Sol almost never did, but in the Late era it was down to a third by year 20.
- **Changed from the plan:**
  - Sol makes 18 iridium a year in the Early era, not 12, and 45 in the Middle, not 35. With 12, home's condition in the Early era fell by about half a level on average and by three in the worst game: trips take years there, so a mine came too late to help. The Middle era was raised together with the new order of priority below.
  - Mines make 40% of what Sol does as outposts and 70% as settlements, not 20% and 40%. A cargo transport serving a mine burnt about as much as it brought.
  - Cargo transports go first by default, not warships. With warships first, patrols starved home in the Middle era.
- **Stranded ships:** 2 in the 56 games, both survey ships that reached a small colony after others had emptied it.

## 2026-12-29: depots and tankers

**A distant campaign.** Three frigates in one formation go back and forth between a system 4 jumps from Sol and one 5 jumps out for 10 years, with no raiders or rivals. Six seeds an era (421, 422, 431, 432, 441 and 442). The depot is ordered on day 0 at the nearer system, with one cargo transport to fill it. The tanker sails with the frigates. Averages a game:

| | Trips: alone / depot / tanker | Stops for fuel elsewhere: alone / depot / tanker |
| --- | --- | --- |
| Early | 8.3 / 9.5 / 8.0 | 2.0 / 0.8 / 1.7 |
| Middle | 16.2 / 19.0 / 17.3 | 2.3 / 0.0 / 1.5 |
| Late | 44.8 / 50.0 / 48.0 | 8.0 / 1.3 / 4.0 |

- **A depot** is worth 12 to 17% more trips, and nearly ends the long way back for fuel. No ship was stranded.
- **A tanker** is worth 7% in the Middle and Late eras and nothing in the Early era, where Sol can spare only a third of a load. Its use is where no depot can stand.

**Whole games.** 24 games of 20 years, seeds 431 and 432. The bots use neither, and in the Middle and Late eras every average is the same as before. With a depot ordered as soon as money and a cargo transport allowed, home's condition didn't move in any era. But bots rarely have a cargo transport without a route, so only about 4 games in 10 had one and few loads were hauled. What several depots cost home is not measured.

## 2026-12-29: raiders and rivals go after fuel

48 games of 20 years, seeds 431 to 434, 16 an era, on the same seeds before and after. The bots order one depot after day 1,000 and rarely manage to fill it. Averages a game, before → after:

| | Home's condition (0 to 4) | Materials delivered of those needed | Iridium mines | Ultimatums | Colonies lost to blockades |
| --- | --- | --- | --- | --- | --- |
| Early | 1.8 → 1.8 | 0.90 → 0.89 | 0.6 → 0.5 | 1.3 → 1.0 | 0.06 → 0.00 |
| Middle | 2.4 → 2.6 | 0.96 → 0.94 | 0.5 → 0.7 | 2.4 → 2.3 | 0.56 → 0.88 |
| Late | 3.1 → 2.9 | 1.14 → 1.07 | 3.1 → 3.3 | 1.2 → 1.8 | 0.38 → 0.38 |

- **Rich belts:** rivals claimed 2.2 of them a game by year 20, up from 1.0.
- **A first version was too harsh** (24 games, seeds 431 and 432): home's condition fell from 2.5 to 1.9. It let rivals reach a jump farther for anything to do with fuel, claim any rich belt first, and wreck empty depots. Now fuel only changes which target in reach they prefer, belts within 3 jumps of Sol don't draw claims, and empty depots are left alone.
- **Not measured:** how often filled depots are raided. The bots had few: raiders robbed 8 in the 48 games, and warships wrecked 4.

## 2026-12-29: fuel in mandates, treaties and readiness reports

48 games of 20 years, seeds 431 to 434, 16 an era, on the same seeds before and after. The bots that follow mandates now also settle a belt or build a depot when the council asks. Averages a game, before → after:

| | Home's condition (0 to 4) | Materials delivered of those needed | Iridium mines | Depots |
| --- | --- | --- | --- | --- |
| Early | 1.8 → 1.6 | 0.89 → 0.87 | 0.5 → 0.9 | 0.5 → 0.6 |
| Middle | 2.6 → 2.6 | 0.94 → 1.00 | 0.7 → 0.8 | 0.4 → 0.9 |
| Late | 2.9 → 2.6 | 1.07 → 1.02 | 3.3 → 3.1 | 0.4 → 1.2 |
| All | 2.4 → 2.3 | 0.97 → 0.96 | 1.5 → 1.6 | 0.4 → 0.9 |

- **Reviews:** the average grade and Confidence hardly moved (Confidence 57.7 → 58.9). Mandates met: 70% → 71%.
- **The new mandates:** a mine met 40 times and failed 11, a depot 27 and 4, a reserve 0 and 4. The bots do nothing to save iridium, so the reserve is not really tested.
- **Treaties:** 68 were signed; 17 traded iridium and 17 opened a port.
- **Stranded ships:** 9 → 31 days a game, all of them survey ships that reached a small colony whose fuel had just run out: 2 ships before and 4 after. The bots don't send help.

## 2026-12-29: medals

24 games of 20 years, seeds 431 and 432, 8 an era, on the same seeds before and after. The bots approve every recommendation and watch every battle.

| | Medals a game | Of them commendations | Officers' average relationship | Frigates lost |
| --- | --- | --- | --- | --- |
| Early | 7.5 | 5.0 | 50.8 → 49.0 | 1.1 → 1.0 |
| Middle | 17.9 | 10.2 | 48.9 → 50.0 | 2.0 → 2.0 |
| Late | 33.1 | 15.8 | 46.6 → 51.3 | 2.4 → 2.2 |

- **How often:** from one every two or three years in the Early era to almost two a year in the Late. Valor came up 0, 0.8 and 1.6 times a game.
- **Reconnaissance Medals** are common in the Late era (11 a game), where a few survey ships do dozens of systems each. Inflation makes them worth less there.
- **Not tested:** no Ambitious officer was let down, because the bots promote everyone who qualifies.

## 2026-12-30: resentment and unit citations

24 games of 20 years, seeds 431 and 432, 8 an era, played twice: once approving every recommendation, and once turning down half of the medals. Averages a game:

| | Unit citations | Passed over, approving all → half | Officers' average relationship, all → half | Headlines, all → half |
| --- | --- | --- | --- | --- |
| Early | 0.4 | 0 → 0.3 | 49.1 → 49.1 | 0 → 0 |
| Middle | 0.8 | 0 → 0.3 | 50.2 → 49.7 | 0.3 → 0 |
| Late | 1.6 | 0 → 2.8 | 51.6 → 49.1 | 1.3 → 1.0 |

- **The rule for citations** was set from what ships did in these games: 3 wins in a year came up 0.3 to 0.4 times a game, and beating a force a quarter stronger 0 to 0.5. Half of the Late era's citations are for surveys, which no Early or Middle ship did enough of.
- **Ships' reputations:** none became Legendary. In the Late era 3 a game were Respected and 0.4 Renowned.
- **Not tested:** no officer who fired first was decorated, as incidents are rare (one in the 24 games before).

## 2026-12-30: too few frigates

Why the player runs short of frigates, measured before changing anything.

**Battles:** 300 for each pairing, with officers of skill 3 and raiders of skill 2 and full hulls. Share won by the frigates:

| | 1 raider | 2 raiders | 3 raiders |
| --- | --- | --- | --- |
| 1 frigate | 94% | 34% | 0% |
| 2 frigates | 100% | 99% | 65% |
| 3 frigates | 100% | 100% | 99% |

**Raiders at colonies:** 12 games of 5 years with the bot that follows mandates, 4 an era. No bot had more than two frigates before year 4.

| | Days raiders spent at colonies, a game | Longest stay |
| --- | --- | --- |
| Early | 21 | 49 days |
| Middle | 135 | 59 days |
| Late | 320 | 60 days |

- Raiders had more ships than the guard on all but 2 of those 1,903 days. That is partly by design, as they leave where they are matched.
- **In play:** a Middle-era game on Day 787 had two outposts, one frigate left of two, and three raiders at one of the outposts, where both frigates had been beaten one after the other.

## 2026-12-30: raiders make demands

24 games of 20 years, 8 an era, before the change and with four ways of answering. In "a mix" the bot refuses if it has more frigates than the clan has ships, and otherwise pays. In "defend" it refuses and sends frigates if enough are free. The row for no answer was measured just before the last change, when a promise still bound every clan.

| | Materials delivered, as a share of need | Home's condition (0 to 4) | Confidence | Frigates lost | Unrest |
| --- | --- | --- | --- | --- | --- |
| Before | 0.95 | 2.3 | 55 | 1.8 | 8.5 |
| A mix | 0.95 | 2.2 | 62 | 1.5 | 6.8 |
| Always pay | 0.88 | 1.9 | 60 | 1.6 | 6.9 |
| Defend | 0.87 | 1.8 | 41 | 2.3 | 8.8 |
| Never answer | 0.79 | 1.4 | 46 | 1.5 | 21.8 |

**Raiders at colonies:** 12 games of 5 years, seeds 431 to 434 in each era.

| | Before | After |
| --- | --- | --- |
| Days raiders spent at colonies, a game | 246 | 130 |
| Days on which they outnumbered the guard, a game | 217 | 87 |
| Longest stay | 60 days | 59 days |

- **Demands:** about 22 a game in 20 years with a mix: 10 in the Early era, 25 in the Middle and 31 in the Late. The first version allowed two a year and made 32.
- **Changed on the way:** a payment kept every clan away for a year, and paying did as well as anything else. Now it binds only the clan that was paid, and each payment raises the price instead of only the last.
- **Not met:** paying every time was meant to cost more than guarding. They cost about the same, partly because the bot pulls frigates off other work to defend.
- **Raiders still visit** colonies between demands, as a clan makes only one a year.
- **Not tested:** bots never bluff or use standing orders.

## 2026-12-30: the reserve

24 games of 20 years, 8 an era, with the bot that gives a mix of answers to raiders. It calls the reserve whenever it is offered, for Confidence at 50 or more and otherwise out of the budget.

| | Before | After |
| --- | --- | --- |
| Materials delivered, as a share of need | 0.95 | 0.96 |
| Home's condition (0 to 4) | 2.2 | 2.2 |
| Confidence | 62 | 65 |
| Mandates met | 7.8 | 7.4 |
| Mandates failed | 0.4 | 0.3 |
| Frigates lost | 1.5 | 2.2 |
| Colonies robbed | 19.0 | 18.4 |

- **Calls:** 1.2 a game: 1.5 in the Early era, 1.2 in the Middle and 0.9 in the Late. 0.3 reserve frigates were lost a game.
- **Raiders at colonies:** in 12 games of 5 years, they outnumbered the guard on 74 days a game, against 87 before.
- **It hardly prevents robberies,** because the bots don't send the two frigates to the colony in trouble. They join the fleet like any others.

## 2026-12-30: corvettes

Battles won against raiders, 400 a pairing, with an average captain on the frigate:

| | 1 raider | 2 raiders | 3 raiders |
| --- | --- | --- | --- |
| 1 frigate | 95% | 40% | 1% |
| 2 corvettes | 96% | 51% | 12% |
| 4 corvettes | 100% | 99% | 82% |
| 1 frigate and 2 corvettes | 100% | 99% | 78% |

The plan gave them 4 salvos. With those, two won 60% against two raiders, so they have 2.

24 games of 20 years, 8 an era, seeds 431 and 432. The bots order a pair for an unguarded colony with raiders within two jumps, up to a pair for every three colonies.

| | Before | After |
| --- | --- | --- |
| Colonies robbed | 18.4 | 11.3 |
| Frigates lost | 2.2 | 1.6 |
| Mandates met | 7.4 | 9.5 |
| Mandates failed | 0.3 | 0.4 |
| Confidence | 65 | 66 |
| Unrest | 7.5 | 8.3 |
| Materials delivered, as a share of need | 0.96 | 0.89 |
| Home's condition (0 to 4) | 2.2 | 1.9 |
| Colonies | 10.8 | 9.3 |

- **Bought:** 10.9 a game, of which 7.2 were left at the end. They cost 65 a game in all.
- **The price is growth, in the Late era:** materials fell from 1.20 to 0.89 there and colonies from 17.4 to 12.9. In the Early and Middle eras materials rose slightly. With orders for corvettes switched off, the games are the same as before, so it is the spending.
- **A first bot** bought them for every threatened colony, 18 a game. Colonies robbed fell to 9.7, and home's condition to 1.7.
- **Raiders at colonies:** in 12 games of 5 years, they outnumbered the guard on 66 days a game, against 74 before.
- **Not tested:** the bots never bring corvettes home.

## 2026-12-31: what stops the clock

Games of 20 years in the Middle era, played by bots, counting how often the clock stops.

| Game | Stops a year before | After |
| --- | --- | --- |
| dutiful, seed 1977 | 34 | 6 |
| force, seed 42 | 37 | 8 |

- **Six games after the change** (dutiful on 1977, 7 and 99, force on 42 and 1234, peace on 5150): 97 years without war averaged 6.2 stops, at most 11. The 23 years with war averaged 10.3, at most 19. The goal is 12 in a normal year.
- **Most of what is left** is the four readiness reports a year, then raiders' demands.
- **Not tested:** whether a person misses something that no longer stops the clock. Only the Middle era was played.

## 2026-12-31: readiness by exception

The same six games of 20 years, 360 quarterly reports.

- **The first plan** was that a report files itself if it lists nothing. Only 11 of the 360 would have: nearly all repeat an old problem, most often an unguarded colony.
- **So it files itself if nothing is new.** 201 of the 360 did, from 25 to 45 of the 60 in a game.
- **Clock stops:** 4.5 in a year without war, from 6.2, and at most 10. With war 9.3, from 10.3, and at most 19.
- **Not tested:** whether a person wants a second chance to act on an old problem. The bots approve every report as drafted.

## 2026-12-31: standing orders

The same six games of 20 years in the Middle era, with the bots' own changes of officers switched off. Repair requests the staff leave are granted by the bot within 5 days.

| Average of the six | Staff ask | Staff act | Also from an only post |
| --- | --- | --- | --- |
| Officers past the end of their tour, at any time | 4.4 | 2.0 | 1.6 |
| Officers' relationship at the end | 39 | 59 | 60 |
| Ships called home for it, a game | 0 | 17 | 17 |

- **Most of those still overdue** sail with others, or are on a ship that is already busy.
- **Repair requests are rare,** 0 to 10 a game, so that order matters little to these bots.
- **Confidence, raids and colonies** vary more between games than between columns, so six games show no clear effect on them.
- **Not tested:** whether a player who rotates officers by hand does better. The bot that does wasn't in this comparison.
