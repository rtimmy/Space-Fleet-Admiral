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


func _init(p_name: String, p_range: float, p_cross: float, p_courier: float, p_drive: String,
		p_stars: int, p_radius: float) -> void:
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
			return Era.new("Early", 4.0, 200.0, 80.0, "Chemical", 60, 22.0)
		"Late":
			return Era.new("Late", 7.0, 10.0, 3.0, "Fusion", 180, 39.0)
		_:
			return Era.new("Middle", 5.5, 90.0, 30.0, "Nuclear thermal", 115, 31.0)
