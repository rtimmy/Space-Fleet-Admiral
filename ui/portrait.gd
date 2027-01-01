class_name Portrait
extends TextureRect
## The face of an officer or a councillor. Each person is given one that suits their first name
## and age the first time anyone is shown, and keeps it. Its tones shift with the state's
## alignment, as the rest of the console does.

const FOLDER := "res://art/portraits/"
const SHADER := preload("res://ui/portrait.gdshader")
## The age each face looks.
const AGES := {
	"east_asian_woman_30s": 35, "east_asian_woman_40s": 42, "east_asian_woman_50s": 58, "east_asian_woman_60s": 68,
	"south_asian_woman_30s": 33, "south_asian_woman_40s": 45, "south_asian_woman_60s": 63,
	"african_woman_30s": 33, "african_woman_40s": 40, "african_woman_50s": 58, "african_woman_60s": 68,
	"latin_woman_30s": 33, "latin_woman_40s": 44, "latin_woman_50s": 54, "latin_woman_60s": 67,
	"mideast_woman_30s": 34, "mideast_woman_40s": 42, "mideast_woman_50s": 54,
	"nordic_woman_30s": 34, "nordic_woman_60s": 62,
	"african_man_30s": 33, "african_man_40s": 42, "african_man_50s": 53, "african_man_60s": 68,
	"nordic_man_30s": 40, "european_man_30s": 32, "european_man_40s": 45, "european_man_50s": 58, "european_man_70s": 72,
	"slavic_man_30s": 35, "slavic_man_40s": 46, "slavic_man_50s": 56, "slavic_man_60s": 66,
	"latin_man_30s": 32, "latin_man_40s": 43, "latin_man_60s": 60,
}
## The faces that suit each first name, by how their names begin.
const SUITS := {
	"Ines": ["latin_woman", "south_asian_woman_40s"],
	"Tomas": ["slavic_man", "latin_man"],
	"Adaeze": ["african_woman"],
	"Henrik": ["nordic_man", "european_man_50s", "european_man_70s"],
	"Mei": ["east_asian_woman"],
	"Rafael": ["latin_man"],
	"Noor": ["mideast_woman", "south_asian_woman_30s"],
	"Callum": ["european_man"],
	"Yuki": ["east_asian_woman"],
	"Priya": ["south_asian_woman"],
	"Anton": ["slavic_man", "european_man_40s"],
	"Leila": ["mideast_woman", "south_asian_woman_40s"],
	"Samuel": ["african_man", "european_man_40s", "european_man_70s"],
	"Ingrid": ["nordic_woman", "latin_woman_50s", "latin_woman_60s"],
	"Kofi": ["african_man"],
	"Marisol": ["latin_woman"],
	"Dmitri": ["slavic_man", "nordic_man"],
	"Hana": ["east_asian_woman", "mideast_woman_30s"],
	"Owen": ["european_man", "nordic_man"],
	"Zanele": ["african_woman"],
}
## The thin frame around a face at full Force, in the center and at full Diplomacy.
const EDGES: Array[Color] = [Color(0.42, 0.17, 0.20), Color(0.17, 0.33, 0.48), Color(0.25, 0.42, 0.54)]
const COUNCILLOR_AGE := 58
## Being taken already counts as much against a face as this many years.
const TAKEN := 100.0
## Chance can outweigh this many years.
const CHANCE := 12.0


func _init(side: int) -> void:
	expand_mode = EXPAND_IGNORE_SIZE
	texture_filter = TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	size_flags_vertical = SIZE_SHRINK_BEGIN
	mouse_filter = MOUSE_FILTER_IGNORE
	var tint := ShaderMaterial.new()
	tint.shader = SHADER
	material = tint
	resize_to(side)


# The console builds its theme again whenever its colors shift.
func _notification(what: int) -> void:
	if what == NOTIFICATION_THEME_CHANGED and material:
		CouncilRoom.tint(material, ConsoleTheme.shown_alignment)
		(material as ShaderMaterial).set_shader_parameter("edge", ConsoleTheme.shifted(EDGES, ConsoleTheme.shown_alignment))


func resize_to(side: int) -> void:
	custom_minimum_size = Vector2(side, side)
	(material as ShaderMaterial).set_shader_parameter("side", float(side))


## Shows an Officer or a Councillor.
func show_person(sim: Simulation, person: RefCounted) -> void:
	texture = load(FOLDER + face_of(sim, person) + ".jpg")


static func face_of(sim: Simulation, person: RefCounted) -> String:
	if not person.has_meta("face"):
		_give_faces(sim, person)
	return person.get_meta("face")


static func faces_for(first_name: String) -> Array[String]:
	var found: Array[String] = []
	for face: String in AGES:
		for start: String in SUITS.get(first_name, [""]):
			if face.begins_with(start):
				found.append(face)
				break
	return found


## The face of the Chief of Staff, who is on no list and so has the same one from the start.
static func chief_face(sim: Simulation) -> String:
	var full := ChiefOfStaff.name_of(sim)
	var faces := faces_for(full.get_slice(" ", 0)).filter(func(face: String) -> bool: return AGES[face] >= 40)
	return faces[absi(full.hash()) % faces.size()]


# Gives a face to everyone who has none, always in the same order, so that a game's faces
# don't depend on which screen is opened first.
static func _give_faces(sim: Simulation, asked: RefCounted) -> void:
	var people: Array[RefCounted] = []
	people.append_array(sim.government.councillors)
	people.append_array(sim.roster.serving())
	people.append_array(sim.roster.candidates)
	if asked not in people:
		people.append(asked)
	var taken := {chief_face(sim): 1}
	for person in people:
		if person.has_meta("face"):
			taken[person.get_meta("face")] = taken.get(person.get_meta("face"), 0) + 1
	for person in people:
		if person.has_meta("face"):
			continue
		var full: String = person.name
		var age: int = person.age if person is Officer else COUNCILLOR_AGE
		var best := ""
		var least := INF
		for face in faces_for(full.get_slice(" ", 0)):
			var against: float = taken.get(face, 0) * TAKEN + absf(AGES[face] - age) + absi((full + face).hash()) % 100 / 100.0 * CHANCE
			if against < least:
				least = against
				best = face
		person.set_meta("face", best)
		taken[best] = taken.get(best, 0) + 1
