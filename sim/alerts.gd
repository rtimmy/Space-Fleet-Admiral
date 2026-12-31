class_name Alerts
extends RefCounted
## The kinds of important news. The interface decides for each whether it stops the clock: see AlertLevels.

## DECISION comes first because it is what a report is unless it says otherwise. News that nobody has
## sorted then stops the clock, rather than going by unseen.
enum Kind { DECISION, BATTLE, RAID, SIGHTING, CONTACT, SURVEY, SHIP, STATION, COLONY, OFFICER, TRAINING, HONORS, POLITICS }
