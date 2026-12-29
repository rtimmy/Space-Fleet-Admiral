class_name Era
extends RefCounted
## Starting era: sets drive technology for the whole sector.

const NAMES: Array[String] = ["Early", "Middle", "Late"]

var name: String
## Longest jump, in light-years.
var jump_range: float
## Days for a ship to cross between the jump limit and orbit.
var cross_days: float
## Days for a courier to make the same crossing.
var courier_days: float
var drive: String
## How many stars the sector holds, and how far out from Sol they lie, in light-years.
## The sector grows with the jump range, keeping the same number of stars to a cubic
## light-year, so it is roughly as many jumps across in every era.
var star_count: int
var sector_radius: float


func _init(p_name := "", p_range := 0.0, p_cross := 0.0, p_courier := 0.0, p_drive := "",
		p_stars := 0, p_radius := 0.0) -> void:
	name = p_name
	jump_range = p_range
	cross_days = p_cross
	courier_days = p_courier
	drive = p_drive
	star_count = p_stars
	sector_radius = p_radius


static func by_name(era_name: String) -> Era:
	match era_name:
		"Early":
			return Era.new("Early", 4.0, 200.0, 80.0, "Early fusion", 60, 22.0)
		"Late":
			return Era.new("Late", 7.0, 10.0, 3.0, "Advanced fusion", 180, 39.0)
		_:
			return Era.new("Middle", 5.5, 90.0, 30.0, "Improved fusion", 115, 31.0)
