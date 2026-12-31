class_name SaveGame
extends RefCounted
## Keeps a game in a file and brings it back exactly as it was, luck included.
##
## The whole game is what can be reached from its Simulation. Rather than list what each class
## holds, this walks the variables of every object it finds, so a new variable is kept without a
## change here. A variable whose name ends in "_cache" is left out: it has to be something that can
## be worked out again. What can't be kept is a Node, a Resource, a signal, or a function written on
## the spot; see Simulation.Report.then() for those. Every class needs to be possible to make with no
## arguments.
##
## A file holds nothing but plain values. The classes it names are looked up among the classes in
## sim/, and the functions it names only by the prefix below, so a file from somebody else can't
## run anything.

## From the game's first name. Changing it would shut out every older save.
const MAGIC := "STARCOLONIES"
## Godot names the folder for saves and settings after the game, which had this name until 2026-12-31.
const OLD_NAME := "Star Colonies"
## Goes up when an older game could no longer read what this one writes.
const FORMAT := 2
## Until this one, cargo transports were called freighters.
const FREIGHTERS_UNTIL := 1
const ENDING := ".save"
const AUTOSAVES := 3
const MOST_NAME := 48
## Bytes of a saved game once unpacked. Far more than a real one, and a limit for a damaged one.
const MOST_BYTES := 1 << 28
## How deep lists may lie within lists. The game's go two or three deep.
const MOST_DEPTH := 20
## What sorts of saves there are.
enum Kind { NAMED, QUICK, AUTO }

const DAMAGED := "This save is damaged and can't be opened."
const NEWER := "This save was made by a newer version of the game."
const OTHER_VERSION := "This save doesn't fit this version of the game."

# How a value that isn't plain is written: an array that starts with one of these.
enum Mark { OBJECT, ARRAY, OBJECTS, DICTIONARY, FUNCTION }

## Where saves are kept. Tests and scripts get a folder of their own, and never the player's.
static var folder := "":
	get:
		# Not worked out sooner, as this can be loaded before the game has started.
		if folder == "":
			folder = _usual_folder()
		return folder

static var _classes := {}
static var _names := {}
static var _fields := {}


## What a list of saves shows about one of them.
class Info:
	var path := ""
	var kind := Kind.NAMED
	var name := ""
	var day := 0.0
	var era := ""
	var regime := ""
	var seed_value := 0
	## When it was saved, in seconds since 1970.
	var saved := 0.0
	## Why it can't be opened, or "".
	var error := ""


## A game brought back from a file.
class Loaded:
	## Null if it couldn't be opened.
	var sim: Simulation
	## What the screens were showing, as given to save(). From a file, so nothing in it is certain.
	var view := {}
	var info: Info
	## Why it couldn't be opened, or "".
	var error := ""


# ---------- Files ----------

static func _usual_folder() -> String:
	# The game itself runs without a script of its own; tests and photographs run with -s.
	var loop := Engine.get_main_loop()
	if loop and loop.get_script() == null:
		bring_from("user://".path_join("..").path_join(OLD_NAME), "user://")
		return "user://saves"
	return OS.get_temp_dir().path_join("space_fleet_admiral_test_saves_%d" % OS.get_process_id())


## Copies the saves and settings the game kept under its old name, the first time it starts under the new
## one. The old folder stays as it was.
static func bring_from(old: String, new: String) -> void:
	old = ProjectSettings.globalize_path(old).simplify_path()
	new = ProjectSettings.globalize_path(new).simplify_path()
	if DirAccess.dir_exists_absolute(new.path_join("saves")) or not DirAccess.dir_exists_absolute(old.path_join("saves")):
		return
	DirAccess.make_dir_recursive_absolute(new.path_join("saves"))
	for file in DirAccess.get_files_at(old.path_join("saves")):
		if file.ends_with(ENDING):
			DirAccess.copy_absolute(old.path_join("saves").path_join(file), new.path_join("saves").path_join(file))
	if FileAccess.file_exists(old.path_join("lists.cfg")) and not FileAccess.file_exists(new.path_join("lists.cfg")):
		DirAccess.copy_absolute(old.path_join("lists.cfg"), new.path_join("lists.cfg"))


## Saves a game. With a path it replaces that save, otherwise it makes a new one. Returns what
## went wrong, or "".
static func save(sim: Simulation, kind: Kind, its_name: String, view := {}, path := "") -> String:
	var job := Job.new(sim, kind, its_name, view, path)
	job.finish()
	return job.error


## Saving a game a little at a time, so that the screen doesn't stop for it. The game mustn't
## change before the job is done.
class Job:
	## What went wrong, or "". Known once the job is done.
	var error := ""
	## Tells this state of the game from any other: see fingerprint().
	var fingerprint := PackedByteArray()

	var _writer := Writer.new()
	var _about: Dictionary
	var _kind: Kind
	var _path: String
	var _body := PackedByteArray()
	var _done := false

	func _init(sim: Simulation, kind: Kind, its_name: String, view: Dictionary, path := "") -> void:
		_kind = kind
		_path = path
		_about = {
			"kind": kind, "name": its_name.strip_edges().left(MOST_NAME), "day": sim.now, "era": sim.era.name,
			"regime": sim.government.regime_name() if sim.government else "", "seed": sim.seed_value,
			"saved": Time.get_unix_time_from_system(), "view": view,
		}
		_writer.start(sim)

	## Works for about this long, in seconds. Returns true once the job is done.
	func step(seconds: float) -> bool:
		if _done:
			return true
		if not _writer.is_done():
			_writer.work(seconds)
		elif not _writer.problems.is_empty():
			for problem in _writer.problems.slice(0, 10):
				push_error("Can't save " + problem)
			error = "The game can't be saved: %s." % _writer.problems[0]
			_done = true
		elif _body.is_empty():
			_body = _writer.bytes()
		else:
			fingerprint = SaveGame._sum([_body])
			error = SaveGame._put(_kind, _path, var_to_bytes(_about), _body)
			_done = true
		return _done

	func finish() -> void:
		while not step(INF):
			pass


static func _put(kind: Kind, path: String, about: PackedByteArray, body: PackedByteArray) -> String:
	if DirAccess.make_dir_recursive_absolute(folder) != OK:
		return "The folder for saves can't be made."
	var error := _write(_new_path(kind) if path == "" else path, about, body)
	if error == "" and kind == Kind.AUTO:
		_drop_old_autosaves()
	return error


# Writes beside the old save and only then puts the new one in its place.
static func _write(path: String, about: PackedByteArray, body: PackedByteArray) -> String:
	var packed := body.compress(FileAccess.COMPRESSION_ZSTD)
	var unfinished := path + ".tmp"
	var file := FileAccess.open(unfinished, FileAccess.WRITE)
	if file == null:
		return "The save can't be written: %s." % error_string(FileAccess.get_open_error()).to_lower()
	file.store_buffer(MAGIC.to_ascii_buffer())
	file.store_32(FORMAT)
	file.store_32(about.size())
	file.store_32(packed.size())
	file.store_32(body.size())
	file.store_buffer(_sum([about, packed]))
	file.store_buffer(about)
	file.store_buffer(packed)
	file.flush()
	var error := file.get_error()
	var length := file.get_position()
	file.close()
	if error == OK and FileAccess.get_size(unfinished) == length:
		error = DirAccess.rename_absolute(unfinished, path)
	elif error == OK:
		error = ERR_FILE_CANT_WRITE
	if error != OK:
		DirAccess.remove_absolute(unfinished)
		return "The save can't be written: %s." % error_string(error).to_lower()
	return ""


static func _sum(parts: Array[PackedByteArray]) -> PackedByteArray:
	var context := HashingContext.new()
	context.start(HashingContext.HASH_SHA256)
	for part in parts:
		if not part.is_empty():
			context.update(part)
	return context.finish()


## Every save, newest first.
static func list() -> Array[Info]:
	var found: Array[Info] = []
	if not DirAccess.dir_exists_absolute(folder):
		return found
	for file_name in DirAccess.get_files_at(folder):
		var path := folder.path_join(file_name)
		if file_name.ends_with(ENDING + ".tmp") and not FileAccess.file_exists(path.trim_suffix(".tmp")):
			# The game stopped just before it could put a finished save in its place.
			if read_info(path).error != "" or DirAccess.rename_absolute(path, path.trim_suffix(".tmp")) != OK:
				continue
			path = path.trim_suffix(".tmp")
		if path.ends_with(ENDING):
			found.append(read_info(path))
	found.sort_custom(func(a: Info, b: Info) -> bool: return a.saved > b.saved)
	return found


static func quick_save() -> Info:
	var path := _new_path(Kind.QUICK)
	return read_info(path) if FileAccess.file_exists(path) else null


static func delete(path: String) -> String:
	return "" if DirAccess.remove_absolute(path) == OK else "The save can't be deleted."


static func _new_path(kind: Kind) -> String:
	if kind == Kind.QUICK:
		return folder.path_join("quick" + ENDING)
	var stem := "%s_%d" % ["auto" if kind == Kind.AUTO else "game", int(Time.get_unix_time_from_system() * 1000.0)]
	var path := folder.path_join(stem + ENDING)
	var again := 1
	while FileAccess.file_exists(path):
		again += 1
		path = folder.path_join("%s_%d%s" % [stem, again, ENDING])
	return path


static func _drop_old_autosaves() -> void:
	var autosaves := list().filter(func(i: Info) -> bool:
		return i.kind == Kind.AUTO and i.path.get_file().begins_with("auto_"))
	for info: Info in autosaves.slice(AUTOSAVES):
		delete(info.path)


## What a file says about itself. It isn't opened any further.
static func read_info(path: String) -> Info:
	return _read(path, false).info


## Opens a save. Nothing here touches the game being played.
static func open(path: String) -> Loaded:
	return _read(path, true)


static func _read(path: String, whole: bool) -> Loaded:
	var loaded := Loaded.new()
	loaded.info = Info.new()
	loaded.info.path = path
	loaded.info.name = path.get_file().trim_suffix(ENDING)
	loaded.info.saved = FileAccess.get_modified_time(path)
	loaded.error = _read_into(loaded, path, whole)
	loaded.info.error = loaded.error
	return loaded


static func _read_into(loaded: Loaded, path: String, whole: bool) -> String:
	var file := FileAccess.open(path, FileAccess.READ)
	if file == null:
		return "This save can't be read: %s." % error_string(FileAccess.get_open_error()).to_lower()
	if file.get_buffer(MAGIC.length()) != MAGIC.to_ascii_buffer():
		return DAMAGED
	var format := file.get_32()
	if format > FORMAT:
		return NEWER
	var about_size := file.get_32()
	var packed_size := file.get_32()
	var size := file.get_32()
	var sum := file.get_buffer(32)
	if format < 1 or size > MOST_BYTES or file.get_position() + about_size + packed_size != file.get_length():
		return DAMAGED
	var about := file.get_buffer(about_size)
	var says: Variant = bytes_to_var(about) if _is_plain(about) else null
	if not says is Dictionary or not _read_about(loaded, says):
		return DAMAGED
	if not whole:
		return ""
	var packed := file.get_buffer(packed_size)
	if sum != _sum([about, packed]):
		return DAMAGED
	var body := packed.decompress(size, FileAccess.COMPRESSION_ZSTD)
	if body.size() != size or not _is_plain(body):
		return DAMAGED
	var reader := Reader.new()
	reader.renames = format <= FREIGHTERS_UNTIL
	loaded.sim = reader.unpack(bytes_to_var(body))
	return reader.error


# Decoding starts with the kind of value, and only an array or a dictionary is ever written.
static func _is_plain(bytes: PackedByteArray) -> bool:
	return bytes.size() >= 8 and bytes.decode_u32(0) in [TYPE_ARRAY, TYPE_DICTIONARY]


static func _read_about(loaded: Loaded, says: Dictionary) -> bool:
	var info := loaded.info
	var kinds := {"kind": TYPE_INT, "name": TYPE_STRING, "day": TYPE_FLOAT, "era": TYPE_STRING,
			"regime": TYPE_STRING, "seed": TYPE_INT, "saved": TYPE_FLOAT, "view": TYPE_DICTIONARY}
	for key: String in kinds:
		if typeof(says.get(key)) != kinds[key]:
			return false
	if not says.kind in Kind.values() or not is_finite(says.day) or not is_finite(says.saved):
		return false
	info.kind = says.kind
	info.name = says.name.left(MOST_NAME)
	info.day = says.day
	info.era = says.era.left(MOST_NAME)
	info.regime = says.regime.left(MOST_NAME)
	info.seed_value = says.seed
	info.saved = says.saved
	loaded.view = says.view
	return true


## The same for two games only if everything in them is the same.
static func fingerprint(sim: Simulation) -> PackedByteArray:
	return _sum([Writer.new().pack(sim)])


# ---------- The game's classes ----------

## Every class in sim/ by name, such as "Battle" and "Battle.Unit".
static func classes() -> Dictionary:
	if _classes.is_empty():
		var found := {}
		for entry in ProjectSettings.get_global_class_list():
			if entry["path"].begins_with("res://sim/") and entry["class"] != &"SaveGame":
				found[str(entry["class"])] = load(entry["path"])
		var outer := found.keys()
		for its_name: String in outer:
			_add_inner(found, its_name)
		for its_name: String in found:
			_names[found[its_name]] = its_name
		_classes = found
	return _classes


static func _add_inner(found: Dictionary, outer: String) -> void:
	var constants: Dictionary = found[outer].get_script_constant_map()
	for its_name: StringName in constants:
		if not constants[its_name] is GDScript:
			continue
		var script: GDScript = constants[its_name]
		# A constant can also hold a script from another file.
		if not script.resource_path.ends_with(".gd") and not found.values().has(script):
			var full := "%s.%s" % [outer, its_name]
			found[full] = script
			_add_inner(found, full)


static func _name_of(script: Script) -> String:
	classes()
	return _names.get(script, "")


## The variables of a class that are kept, by name, each with its entry in the property list.
static func fields(script: Script) -> Dictionary:
	if not _fields.has(script):
		var found := {}
		for property in script.get_script_property_list():
			if property.usage & PROPERTY_USAGE_SCRIPT_VARIABLE and not property.name.ends_with("_cache"):
				found[StringName(property.name)] = property
		_fields[script] = found
	return _fields[script]


## Can a saved game bring this function back? Only a method of one of the game's own objects, named
## as something headquarters hears.
static func can_keep(function: Callable) -> bool:
	var method := String(function.get_method())
	var target := function.get_object()
	return (target != null and _name_of(target.get_script()) != "" and target.has_method(method)
			and method.trim_prefix("_").begins_with("heard_"))


# ---------- Writing ----------

## Turns a game into plain values.
class Writer:
	## What couldn't be kept, such as "Ship.portrait: a Texture2D".
	var problems: Array[String] = []

	var _ids := {}
	var _found: Array[Object] = []
	var _kinds := {}
	# [name, its variables] for each class, and the places in its rows that need more than copying
	# or are left out.
	var _kept := []
	var _involved: Array[PackedInt32Array] = []
	var _left_out: Array[PackedInt32Array] = []

	var _rows := []

	func pack(root: Object) -> PackedByteArray:
		start(root)
		work(INF)
		return bytes()

	func start(root: Object) -> void:
		_id(root)

	func is_done() -> bool:
		return _rows.size() == _found.size()

	func bytes() -> PackedByteArray:
		return var_to_bytes([_kept, _rows])

	## Goes on for about this many seconds, or until everything has been written.
	func work(seconds: float) -> void:
		var until := Time.get_ticks_usec() + seconds * 1e6
		while _rows.size() < _found.size():
			# Looking at the clock takes time too.
			for i in range(_rows.size(), mini(_rows.size() + 50, _found.size())):
				_write_row(_found[i])
			if Time.get_ticks_usec() >= until:
				return

	func _write_row(object: Object) -> void:
		var kind: int = _kinds[object.get_script()]
		# Much faster than asking for each variable. It starts with the script's file and class.
		var row := inst_to_dict(object).values()
		row.remove_at(0)
		row[0] = kind
		for at: int in _involved[kind]:
			var value: Variant = row[at]
			var type := typeof(value)
			if type >= TYPE_RID and type <= TYPE_ARRAY:
				row[at] = _mark(value, kind, _kept[kind][1][at - 1])
		for at: int in _left_out[kind]:
			row[at] = null
		_rows.append(row)

	# Notes which variables need more than copying, by their place in a row.
	func _add_kind(script: Script, names: Array) -> void:
		var known := SaveGame.fields(script)
		var involved := PackedInt32Array()
		var left_out := PackedInt32Array()
		var kept := []
		for i in range(2, names.size()):
			var field: StringName = names[i]
			kept.append(field)
			if not known.has(field):
				left_out.append(i - 1)
			elif known[field].type == TYPE_NIL or known[field].type >= TYPE_RID and known[field].type <= TYPE_ARRAY:
				involved.append(i - 1)
		_kinds[script] = _kept.size()
		_kept.append([SaveGame._name_of(script), kept])
		_involved.append(involved)
		_left_out.append(left_out)

	# The number an object goes by, or -1 for null. A new one is put in line to be written.
	func _id(object: Object, kind := -1, field := &"") -> int:
		if object == null:
			return -1
		var id: int = _ids.get(object, -1)
		if id < 0:
			var script: Script = object.get_script()
			if not _kinds.has(script):
				if SaveGame._name_of(script) == "":
					problems.append("%s: a %s" % [_where(kind, field), object.get_class()])
					return -1
				_add_kind(script, inst_to_dict(object).keys())
			id = _found.size()
			_ids[object] = id
			_found.append(object)
		return id

	func _mark(value: Variant, kind: int, field: StringName) -> Variant:
		match typeof(value):
			TYPE_OBJECT:
				return [Mark.OBJECT, _id(value, kind, field)]
			TYPE_ARRAY:
				if value.get_typed_builtin() == TYPE_OBJECT:
					var ids := PackedInt32Array()
					for item: Object in value:
						var id: int = _ids.get(item, -1)
						ids.append(id if id >= 0 else _id(item, kind, field))
					return [Mark.OBJECTS, _type(TYPE_OBJECT, value.get_typed_script(), kind, field), ids]
				return [Mark.ARRAY, value.get_typed_builtin(), _list(value, kind, field)]
			TYPE_DICTIONARY:
				return [Mark.DICTIONARY, _type(value.get_typed_key_builtin(), value.get_typed_key_script(), kind, field),
						_type(value.get_typed_value_builtin(), value.get_typed_value_script(), kind, field),
						_list(value.keys(), kind, field), _list(value.values(), kind, field)]
			TYPE_CALLABLE:
				if SaveGame.can_keep(value):
					return [Mark.FUNCTION, _id(value.get_object(), kind, field), String(value.get_method()),
							_list(value.get_bound_arguments(), kind, field)]
		problems.append("%s: a %s" % [_where(kind, field), type_string(typeof(value))])
		return null

	func _list(values: Array, kind: int, field: StringName) -> Array:
		var result := []
		for value: Variant in values:
			var type := typeof(value)
			result.append(value if type < TYPE_RID or type > TYPE_ARRAY else _mark(value, kind, field))
		return result

	# The declared type of what an array or a dictionary holds: a class by name, or else a Variant.Type.
	func _type(builtin: int, script: Script, kind: int, field: StringName) -> Variant:
		if builtin != TYPE_OBJECT:
			return builtin
		var its_name := SaveGame._name_of(script)
		if its_name == "":
			problems.append("%s: a list of something from outside the game" % _where(kind, field))
		return its_name

	func _where(kind: int, field: StringName) -> String:
		return "%s.%s" % [_kept[kind][0], field] if kind >= 0 else "the game"


# ---------- Reading ----------

## Turns plain values back into a game, trusting none of them.
class Reader:
	## What was wrong, or "".
	var error := ""
	## The game is from when cargo transports were called freighters.
	var renames := false

	var _objects: Array[Object] = []
	# [script, the fields in the file, their property list entries or null] for each kind of object.
	var _kinds := []
	# Objects without a field that is new since they were saved: [object, property].
	var _missing := []
	var _depth := 0

	func unpack(data: Variant) -> Simulation:
		if not (data is Array and data.size() == 2 and data[0] is Array and data[1] is Array and not data[1].is_empty()):
			return _fail(SaveGame.DAMAGED)
		for kind: Variant in data[0]:
			if not _read_kind(kind):
				return null
		for row: Variant in data[1]:
			if not (row is Array and not row.is_empty() and row[0] is int and row[0] >= 0 and row[0] < _kinds.size()
					and row.size() == _kinds[row[0]][1].size() + 1):
				return _fail(SaveGame.DAMAGED)
			_objects.append(_kinds[row[0]][0].new())
		var sim := _objects[0] as Simulation
		if sim == null:
			return _fail(SaveGame.DAMAGED)
		for i in _objects.size():
			if not _fill(_objects[i], data[1][i]):
				return null
		for gap: Array in _missing:
			_start_new(sim, gap[0], gap[1])
		# From when ships had tanks, but nothing ran out.
		if sim.fuel and sim.fuel.began < 0.0:
			sim.fuel.begin(sim)
		if not _makes_sense(sim):
			return _fail(SaveGame.DAMAGED)
		return sim

	func _fail(why: String) -> Simulation:
		if error == "":
			error = why
		return null

	func _read_kind(kind: Variant) -> bool:
		if not (kind is Array and kind.size() == 2 and kind[0] is String and kind[1] is Array):
			_fail(SaveGame.DAMAGED)
			return false
		var script: GDScript = SaveGame.classes().get(kind[0])
		if script == null:
			_fail(SaveGame.OTHER_VERSION)
			return false
		var known := SaveGame.fields(script)
		var properties := []
		for field: Variant in kind[1]:
			if not field is StringName:
				_fail(SaveGame.DAMAGED)
				return false
			# One that the game no longer has is passed over.
			properties.append(known.get(field))
		var added := known.keys().filter(func(field: StringName) -> bool: return not kind[1].has(field))
		_kinds.append([script, kind[1], properties, added])
		return true

	func _fill(object: Object, row: Array) -> bool:
		var kind: Array = _kinds[row[0]]
		for i in kind[1].size():
			var property: Variant = kind[2][i]
			if property == null:
				continue
			var value: Variant = _renamed(row[i + 1])
			var type := typeof(value)
			var wanted: int = property.type
			if type == TYPE_ARRAY:
				value = _unmark(value)
				type = typeof(value)
				object.set(kind[1][i], value)
				# A variable of another type refuses the value.
				if error or not is_same(object.get(kind[1][i]), value):
					_fail(SaveGame.OTHER_VERSION)
					return false
			elif type == wanted or wanted == TYPE_NIL and type != TYPE_DICTIONARY \
					or wanted == TYPE_FLOAT and type == TYPE_INT or wanted == TYPE_OBJECT and type == TYPE_NIL:
				object.set(kind[1][i], value)
			else:
				_fail(SaveGame.OTHER_VERSION)
				return false
		for field: StringName in kind[3]:
			_missing.append([object, SaveGame.fields(kind[0])[field]])
		return true

	# Both the role itself and what was written about such ships, in the log for one.
	func _renamed(value: Variant) -> Variant:
		if not renames or not value is String:
			return value
		return "cargo" if value == "freighter" else value.replace("freighter", "cargo transport").replace("Freighter", "Cargo transport")

	func _object(id: Variant) -> Object:
		if id is int and id >= 0 and id < _objects.size():
			return _objects[id]
		if not (id is int and id == -1):
			_fail(SaveGame.DAMAGED)
		return null

	func _unmark(marked: Array) -> Variant:
		var size := marked.size()
		if size == 2 and marked[0] is int and marked[0] == Mark.OBJECT:
			return _object(marked[1])
		if size < 3 or not marked[0] is int:
			return _fail(SaveGame.DAMAGED)
		match marked[0]:
			Mark.OBJECTS:
				var script := _script(marked[1])
				if script == null or not marked[2] is PackedInt32Array:
					return _fail(SaveGame.DAMAGED)
				var items: Array = []
				for id: int in marked[2]:
					var object := _object(id)
					if object and not is_instance_of(object, script):
						return _fail(SaveGame.DAMAGED)
					items.append(object)
				return Array(items, TYPE_OBJECT, script.get_instance_base_type(), script)
			Mark.ARRAY:
				if marked[1] is int and marked[2] is Array and marked[1] >= 0 and marked[1] < TYPE_MAX and marked[1] != TYPE_OBJECT:
					var items := _list(marked[2])
					if marked[1] == TYPE_NIL:
						return items
					if items.all(func(item: Variant) -> bool: return typeof(item) == marked[1]):
						return Array(items, marked[1], &"", null)
			Mark.DICTIONARY:
				if size == 5 and marked[3] is Array and marked[4] is Array and marked[3].size() == marked[4].size():
					return _dictionary(marked)
			Mark.FUNCTION:
				if size == 4 and marked[2] is String and marked[3] is Array:
					var target := _object(marked[1])
					var arguments := _list(marked[3])
					if target:
						var function := Callable(target, marked[2])
						if SaveGame.can_keep(function) and target.get_method_argument_count(marked[2]) == arguments.size():
							return function.bindv(arguments)
		return _fail(SaveGame.DAMAGED)

	func _list(values: Array) -> Array:
		var result := []
		if _depth >= SaveGame.MOST_DEPTH:
			_fail(SaveGame.DAMAGED)
			return result
		_depth += 1
		for value: Variant in values:
			if value is Array:
				value = _unmark(value)
			elif value is Dictionary:
				_fail(SaveGame.DAMAGED)
			result.append(_renamed(value))
		_depth -= 1
		return result

	func _dictionary(marked: Array) -> Variant:
		var keys := _list(marked[3])
		var values := _list(marked[4])
		var result := {}
		for i in keys.size():
			result[keys[i]] = values[i]
		var types := []
		for part: Array in [[marked[1], keys], [marked[2], values]]:
			var script := _script(part[0])
			if script == null and not (part[0] is int and part[0] >= 0 and part[0] < TYPE_MAX and part[0] != TYPE_OBJECT):
				return _fail(SaveGame.DAMAGED)
			for item: Variant in part[1]:
				var fits: bool = (item == null or is_instance_of(item, script)) if script else part[0] == TYPE_NIL or typeof(item) == part[0]
				if not fits:
					return _fail(SaveGame.DAMAGED)
			types.append_array([TYPE_OBJECT, script.get_instance_base_type(), script] if script else [part[0], &"", null])
		if marked[1] is int and marked[1] == TYPE_NIL and marked[2] is int and marked[2] == TYPE_NIL:
			return result
		return Dictionary(result, types[0], types[1], types[2], types[3], types[4], types[5])

	func _script(its_name: Variant) -> GDScript:
		return SaveGame.classes().get(its_name) if its_name is String else null

	# A field added since the game was saved already has its default. That leaves what the
	# constructors make: luck, and whole parts of the game.
	func _start_new(sim: Simulation, object: Object, property: Dictionary) -> void:
		if object.get(property.name) != null or property.type != TYPE_OBJECT or sim.economy == null:
			return
		var its_class := String(property["class_name"])
		if its_class == "SimRng":
			object.set(property.name, SimRng.new(hash([sim.seed_value, SaveGame._name_of(object.get_script()), property.name])))
		elif object == sim and SaveGame.classes().has(its_class):
			var script: GDScript = SaveGame.classes()[its_class]
			for method in script.get_script_method_list():
				if method.name == "_init" and method.args.size() == 1 and method.args[0]["class_name"] == &"Simulation":
					object.set(property.name, script.new(sim))

	# The sum in the file shows that it is as it was written. This is for one made by hand.
	func _makes_sense(sim: Simulation) -> bool:
		var parts := [sim.era, sim.economy, sim.freight, sim.roster, sim.combat, sim.government, sim.readiness, sim.rivals,
				sim.intel, sim.war, sim.diplomacy, sim.credibility, sim.separatism, sim.uprisings, sim.independence, sim.opinion,
				sim.news, sim.watch, sim.lost_colonies, sim.landings, sim.open_war, sim.weariness, sim.overtures, sim.chronicle, sim.records, sim.fuel, sim.depots,
				sim._patrol_rng]
		return (not parts.has(null) and not sim.stars.is_empty() and not sim.stars.has(null) and not sim.ships.is_empty()
				and not sim.ships.has(null) and not sim.government.councillors.has(null) and is_finite(sim.now) and sim.now >= 0.0
				and sim.lanes.size() == sim.stars.size() and sim.hops.size() == sim.stars.size())
