# Stellar Fleet Admiral: balance log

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
