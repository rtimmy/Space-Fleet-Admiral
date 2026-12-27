class_name Review
extends RefCounted
## The council's verdict on one year.

## Grades from best to worst, the lowest score for each and what it does to Confidence.
const GRADES: Array[String] = ["A", "B", "C", "D", "F"]
const GRADE_SCORES: Array[float] = [85.0, 70.0, 55.0, 40.0, 0.0]
const CONFIDENCE_CHANGES: Array[float] = [10.0, 5.0, 0.0, -8.0, -15.0]
const PASSING := 2
## The fleet's routine work: always part of the score, and all of it when no mandate
## came due. It keeps one small mandate from deciding a whole year.
const ROUTINE_SCORE := 0.7
const ROUTINE_WEIGHT := 1.5

var year: int
## Mandates that were met or failed this year.
var settled: Array[Mandate] = []
## How far each of those had got, from 0 to 1.
var partial := {}
## What the Admiral did by force or by diplomacy this year.
var conduct: Array[Conduct.Act] = []
## Points for things other than mandates, with the reason for each.
var notes: Array[String] = []
var adjustment := 0.0
## Points lost for ships lost with their crews, already negative. Doves count them half again.
var crew_losses := 0.0
## Points lost over rivals that Doves mind twice as much, already negative.
var dove_double := 0.0
## Shading of the threat assessment found out this year, already negative: a threat played
## down, which Hawks mind twice as much, and one played up, which Industrialists do.
var hawk_double := 0.0
var industrialist_double := 0.0
## Points only the Hawks count.
var hawk_only := 0.0
## Misreported readiness the council found out about this year. Hawks mind it twice as much.
var misreports := 0
## Fixes the Admiral committed to and didn't deliver this year. Industrialists mind it twice as much.
var broken := 0
## For each Economy.Priority: the council cut it this year, so it shares the blame for
## the failures the cut explains.
var cuts: Array = [false, false, false]
## Each councillor's grade, in council order.
var votes: Array[int] = []
var grade: int
var confidence_before: float
var confidence_after: float
## New mandates for the year ahead.
var issued: Array[Mandate] = []
## What it means for the Admiral, or "".
var verdict := ""
## A word from the council in the tone of the day, when there is no verdict, or "".
var remark := ""


func add_note(text: String, points: float) -> void:
	notes.append("%s (%s%d)" % [text, "+" if points > 0.0 else "−", absf(points)])
	adjustment += points


## A loss of ships and crews: shown with the other notes, scored apart for the Doves.
func add_loss_note(text: String, points: float) -> void:
	notes.append("%s (−%d, half again for Doves)" % [text, absf(points)])
	crew_losses += points


## Something about a rival that Doves mind twice as much.
func add_dove_note(text: String, points: float) -> void:
	notes.append("%s (−%d, twice that for Doves)" % [text, absf(points)])
	dove_double += points


func add_hawk_note(text: String, points: float) -> void:
	notes.append("%s (−%d, twice that for Hawks)" % [text, absf(points)])
	hawk_double += points


func add_hawk_only_note(text: String, points: float) -> void:
	notes.append("%s (%s%d, Hawks only)" % [text, "+" if points > 0.0 else "−", absf(points)])
	hawk_only += points


func add_industrialist_note(text: String, points: float) -> void:
	notes.append("%s (−%d, twice that for Industrialists)" % [text, absf(points)])
	industrialist_double += points


func failed_count() -> int:
	return settled.filter(func(m: Mandate) -> bool: return m.state == Mandate.State.FAILED).size()


func is_failing() -> bool:
	return grade > PASSING


static func grade_for(score: float) -> int:
	for i in GRADES.size():
		if score >= GRADE_SCORES[i]:
			return i
	return GRADES.size() - 1
